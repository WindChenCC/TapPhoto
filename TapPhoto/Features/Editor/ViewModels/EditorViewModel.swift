import SwiftUI
import Combine

class EditorViewModel: ObservableObject {
    // 输入
    @Published var originalImage: UIImage? {
        didSet {
            editState.reset()
            textLayers.removeAll()
            
            // 异步生成缩略图
            if let img = originalImage {
                DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                    let thumb = self?.processingService.resize(image: img, to: CGSize(width: 100, height: 100))
                    DispatchQueue.main.async {
                        self?.thumbnailImage = thumb
                    }
                }
                // 初始化裁剪框为全图
                currentCropRect = CGRect(x: 0, y: 0, width: 1, height: 1)
            } else {
                thumbnailImage = nil
            }
            
            renderImage(debounce: false)
        }
    }
    
    // 编辑状态
    @Published var editState = EditState()
    @Published var textLayers: [TextLayerModel] = []
    
    // 视图控制
    @Published var previewImage: UIImage?
    @Published var thumbnailImage: UIImage?
    
    @Published var canvasScale: CGFloat = 1.0
    @Published var canvasOffset: CGSize = .zero
    
    // 当前 UI 上显示的裁剪框
    @Published var currentCropRect: CGRect = CGRect(x: 0, y: 0, width: 1, height: 1)
    
    @Published var showSaveSuccessAlert = false
    @Published var isSaving = false
    
    // 分享
    var sharingImage: UIImage?
    
    // 依赖服务
    let processingService = ImageProcessingService()
    private let photoService = PhotoLibraryService()
    private var cancellables = Set<AnyCancellable>()
    private let filterTrigger = PassthroughSubject<Void, Never>()
    
    init() {
        setupFilterPipeline()
    }
    
    private func setupFilterPipeline() {
        filterTrigger
            .debounce(for: .milliseconds(100), scheduler: DispatchQueue.main)
            .compactMap { [weak self] _ -> (UIImage, EditState)? in
                guard let self = self, let img = self.originalImage else { return nil }
                return (img, self.editState)
            }
            .receive(on: DispatchQueue.global(qos: .userInteractive))
            .map { [weak self] (image, state) -> UIImage? in
                return self?.processingService.processPreview(image: image, state: state)
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] processedImage in
                if let img = processedImage {
                    self?.previewImage = img
                }
            }
            .store(in: &cancellables)
    }
    
    func applyChanges() {
        renderImage(debounce: true)
    }
    
    private func renderImage(debounce: Bool) {
        if debounce {
            filterTrigger.send()
        } else {
            guard let input = originalImage else { return }
            let state = editState
            DispatchQueue.global(qos: .userInteractive).async {
                if let res = self.processingService.processPreview(image: input, state: state) {
                    DispatchQueue.main.async { self.previewImage = res }
                }
            }
        }
    }
    
    // 设置比例裁剪 (1:1, 4:3 等)
    func setCropRatio(_ ratio: CGFloat?) {
        guard let img = originalImage else { return }
        
        if let ratio = ratio {
            // 计算居中裁剪框
            let imgW = img.size.width
            let imgH = img.size.height
            let currentRatio = imgW / imgH
            
            var w: CGFloat = 1.0
            var h: CGFloat = 1.0
            
            if currentRatio > ratio {
                // 图片比目标更宽，以高度为基准
                w = (imgH * ratio) / imgW
            } else {
                // 图片比目标更高，以宽度为基准
                h = (imgW / ratio) / imgH
            }
            
            let x = (1.0 - w) / 2.0
            let y = (1.0 - h) / 2.0
            
            // 更新 UI 和 State
            self.currentCropRect = CGRect(x: x, y: y, width: w, height: h)
            self.editState.cropRect = self.currentCropRect
        } else {
            // 原图 / 自由模式初始状态
            self.currentCropRect = CGRect(x: 0, y: 0, width: 1, height: 1)
            self.editState.cropRect = nil
        }
        applyChanges()
    }
    
    // 更新自由裁剪框
    func updateFreeCrop(_ rect: CGRect) {
        self.currentCropRect = rect
        self.editState.cropRect = rect
        applyChanges()
    }
    
    // 旋转
    func leftRotate() {
        editState.rotation -= 90
    }
    func rightRotate() {
        editState.rotation += 90
    }

    
    func flipHorizontal() { editState.isFlippedH.toggle() }
    func flipVertical() { editState.isFlippedV.toggle() }
    
    func addText(_ text: String, color: Color, fontSize: CGFloat, fontName: String, opacity: Double) {
            // 反向旋转角度  考虑图片的旋转
            let counterRotation = Angle.degrees(-editState.rotation)
            
            let newLayer = TextLayerModel(
                text: text,
                color: color,
                fontSize: fontSize,
                fontName: fontName,
                opacity: opacity,
                scale: 1.0,
                rotation: counterRotation,
                position: CGPoint(x: 0.5, y: 0.5)
            )
            textLayers.append(newLayer)
        }
    
    func updateTextAttributes(id: UUID, text: String, color: Color, fontSize: CGFloat, fontName: String, opacity: Double) {
        if let index = textLayers.firstIndex(where: { $0.id == id }) {
            textLayers[index].text = text
            textLayers[index].color = color
            textLayers[index].fontSize = fontSize
            textLayers[index].fontName = fontName
            textLayers[index].opacity = opacity
        }
    }
    
    func updateTextLayer(id: UUID, position: CGPoint? = nil, scale: CGFloat? = nil, rotation: Angle? = nil) {
        if let index = textLayers.firstIndex(where: { $0.id == id }) {
            if let pos = position { textLayers[index].position = pos }
            if let s = scale { textLayers[index].scale = s }
            if let r = rotation { textLayers[index].rotation = r }
        }
    }
    
    func saveImage() {
        guard let processed = previewImage else { return }
        isSaving = true
        
        DispatchQueue.global(qos: .userInitiated).async {
            let finalImage = self.processingService.renderFinalImage(
                baseImage: processed,
                state: self.editState,
                textLayers: self.textLayers
            )
            
            self.photoService.saveImageToAlbum(image: finalImage) { success, _ in
                DispatchQueue.main.async {
                    self.isSaving = false
                    if success {
                        self.sharingImage = finalImage
                        self.showSaveSuccessAlert = true
                    }
                }
            }
        }
    }
}

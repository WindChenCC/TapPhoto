import SwiftUI

struct EditorView: View {
    @Environment(\.colorScheme) var colorScheme
    var image: UIImage?
    @StateObject private var viewModel = EditorViewModel()
    @Environment(\.presentationMode) var presentationMode
    
    // 当前选中的工具模式
    @State private var currentTool: ToolType = .adjust
    
    // 调节模式下的选中项
    @State private var selectedAdjustTool: AdjustToolType = .brightness
    
    // 文字输入控制
    @State private var showTextInput = false
    @State private var tempText = ""
    @State private var tempTextColor: Color = .white
    
    @State private var tempFontSize: CGFloat = 30
    @State private var tempFontName: String = "System"
    @State private var tempOpacity: Double = 1.0
    
    @State private var editingLayerId: UUID? = nil
    
    
    // 系统分享表单显示
    @State private var showShareSheet = false
    
    // 画布交互状态
    @State private var canvasScale: CGFloat = 1.0
    @State private var lastCanvasScale: CGFloat = 1.0
    @State private var canvasOffset: CGSize = .zero
    @State private var lastCanvasOffset: CGSize = .zero

    
    private let topBarHeight: CGFloat = 180
    private let bottomToolHeight: CGFloat = 200
    
    enum ToolType {
        case filter, crop, rotate, adjust, text
    }
    
    // 调节工具枚举
    enum AdjustToolType: String, CaseIterable, Identifiable {
        case brightness = "亮度"
        case contrast = "对比度"
        case saturation = "饱和度"
        
        var id: String { rawValue }
        
        var icon: String {
            switch self {
            case .brightness: return "sun.max"
            case .contrast: return "circle.lefthalf.filled"
            case .saturation: return "drop.fill"
            }
        }
        
        // 定义调节范围
        var range: ClosedRange<Double> {
            switch self {
            case .brightness: return -100.0...100.0
            case .contrast: return -50.0...150.0
            case .saturation: return -100.0...100.0
            }
        }
        
        // 默认值
        var defaultValue: Double {
            switch self {
            case .brightness: return 0.0
            case .contrast: return 0.0
            case .saturation: return 0.0
            }
        }
        

        func displayValue(for value: Double) -> Int {
            return Int(round(value))
        }
    }
    
    var body: some View {
/////////////////////////// 布局
        ZStack {
            // 深色背景 (纯黑)
            Color.black.edgesIgnoringSafeArea(.all)
            VStack(spacing: 0) {
//////////////////////////// -- 上方 取消/保存
                HStack {
                
                    Button("取消") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(.white)
                    
                    Spacer()
                    
                    if viewModel.isSaving {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Button("保存") {
                            viewModel.saveImage()
                        }
                        .foregroundColor(.green)
                        .font(.headline)
                    }
                }
                .padding()
                .background(Color.black)
                .zIndex(10)
                Spacer()
                
/////////////////////////// -- 图片区域
                GeometryReader { geo in
                    ZStack {
                        if let preview = viewModel.previewImage {
                            ZStack {
                                // 图片层
                                Image(uiImage: preview)
                                    .resizable()
                                    .scaledToFit()
                                // 文字层
                                ForEach(viewModel.textLayers) { layer in
                                    TextLayer(
                                        layer: layer,
                                        viewModel: viewModel,
                                        imageSize: preview.size,
                                        viewSize: geo.size,
                                        onDoubleTap: {
                                            self.editingLayerId = layer.id
                                            self.tempText = layer.text
                                            self.tempTextColor = layer.color
                                            self.tempFontSize = layer.fontSize
                                            self.tempFontName = layer.fontName
                                            self.tempOpacity = layer.opacity
                                            self.showTextInput = true
                                        },
                                        
                                    )
                                }
                            }
                            .position(x: geo.size.width / 2, y: geo.size.height / 2)
                            .rotationEffect(.degrees(viewModel.editState.rotation))
                            .scaleEffect(
                                x: viewModel.editState.isFlippedH ? -1 : 1,
                                y: viewModel.editState.isFlippedV ? -1 : 1
                            )
                            .scaleEffect(canvasScale)
                            .offset(canvasOffset)
                            .gesture(
                                SimultaneousGesture(
                                    MagnificationGesture()
                                        .onChanged { val in
                                            canvasScale = lastCanvasScale * val
                                        }
                                        .onEnded { val in
                                            lastCanvasScale *= val
                                            canvasScale = lastCanvasScale
                                        },
                                    DragGesture()
                                        .onChanged { val in
                                            canvasOffset = CGSize (
                                                width: lastCanvasOffset.width + val.translation.width,
                                                height: lastCanvasOffset.height + val.translation.height
                                            )
                                        }
                                        .onEnded { val in
                                            lastCanvasOffset.width += val.translation.width
                                            lastCanvasOffset.height += val.translation.height
                                            canvasOffset = lastCanvasOffset
                                        }
                                )
                            )
                            
                            // 裁剪覆盖层
                            if currentTool == .crop {
                                CropOverlayView(
                                    cropRect: $viewModel.currentCropRect,
                                    imageSize: preview.size,
                                    viewSize: geo.size,
                                    onCropCommit: { rect in
                                        viewModel.updateFreeCrop(rect)
                                    }
                                )
                            }
                        } else {
                            ProgressView("处理中...")
                                .foregroundColor(.white)
                        }
                    }
                }
                .frame(height: UIScreen.main.bounds.height - topBarHeight - bottomToolHeight)
                Spacer()

/////////////////////////// -- 底部工具区
                VStack(spacing: 0) {
                    toolDetailPanel
                        .frame(height: 150)
                        .padding(.bottom, -10)
                    
                    Divider().background(Color.white.opacity(0.15))
                    
                    // 主菜单 Tab
                    HStack(spacing: 0) {
                        TabButton(icon: "slider.horizontal.3", text: "调节", isSelected: currentTool == .adjust) {
                            currentTool = .adjust
                        }
                        TabButton(icon: "wand.and.stars", text: "滤镜", isSelected: currentTool == .filter) {
                            currentTool = .filter
                        }
                        TabButton(icon: "crop", text: "裁剪", isSelected: currentTool == .crop) {
                            currentTool = .crop
                        }
                        TabButton(icon: "rotate.right", text: "旋转", isSelected: currentTool == .rotate) {
                            currentTool = .rotate
                        }
                        TabButton(icon: "textformat", text: "文字", isSelected: currentTool == .text) {
                            currentTool = .text
                            tempText = ""
                            showTextInput = true
                        }.environment(\.locale, Locale.init(identifier: "en"))
                    }
                }
                .background(Color.black)
            }
//////////////////////////////////////////////////////
            if viewModel.showSaveSuccessAlert {
                Color.black.opacity(0.7)
                    .edgesIgnoringSafeArea(.all)
                    .onTapGesture {
                        viewModel.showSaveSuccessAlert = false
                    }
                VStack(spacing: 20) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.green)
                    
                    Text("保存成功！")
                        .font(.title2.bold())
                        .foregroundColor(colorScheme == .dark ? .white : .black)
                    
                    Text("图片已保存至系统相册")
                        .font(.subheadline)
                        .foregroundColor(colorScheme == .dark ? .white : .black)
                    
                    Divider().background(Color.gray)
                    
                    Button(action:{
                        viewModel.showSaveSuccessAlert = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                            showShareSheet = true
                        }
                    }) {
                        HStack {
                            ZStack {
                                Circle().fill(Color.black)
                                Image(systemName: "music.note")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            .frame(width: 30, height: 30)
                            
                            Text("分享到抖音")
                                .fontWeight(.bold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white)
                        .foregroundColor(.black)
                        .cornerRadius(12)
                    }
                    
                    Button("完成") {
                        viewModel.showSaveSuccessAlert = false
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(.gray)
                    .padding(.top, 5)
                }
                .padding(30)
                .background(Color(UIColor.systemGray6))
                .cornerRadius(20)
                .padding(.horizontal, 40)
                .transition(.scale.combined(with: .opacity))
            }
        }
    
        .navigationBarHidden(true)
        .onAppear {
            if let img = image {
                viewModel.originalImage = img
            }
        }
        .sheet(isPresented: $showTextInput) {
            TextInputView(
                text: $tempText,
                color: $tempTextColor,
                fontSize: $tempFontSize,
                fontName: $tempFontName,
                opacity: $tempOpacity
            ) {
                if !tempText.isEmpty {
                    if let id = editingLayerId {
                        // 重新编辑文本
                        viewModel.updateTextAttributes(
                            id: id,
                            text: tempText,
                            color: tempTextColor,
                            fontSize: tempFontSize,
                            fontName: tempFontName,
                            opacity: tempOpacity
                        )
                    } else {
                        // 新添加文本
                        viewModel.addText(
                            tempText,
                            color: tempTextColor,
                            fontSize: tempFontSize,
                            fontName: tempFontName,
                            opacity: tempOpacity
                        )
                    }
                }
                editingLayerId = nil
            }
        }
        // 系统分享
        .sheet(isPresented: $showShareSheet) {
            if let img = viewModel.sharingImage {
                ShareSheet(items: [img])
            }
        }
    }
    
    // 工具详情面板
    @ViewBuilder
    var toolDetailPanel: some View {
        switch currentTool {
        case .filter:
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 20) {
                    ForEach(FilterType.allCases) { filter in
                        FilterThumbnailView(
                            filter: filter,
                            sourceImage: viewModel.thumbnailImage,
                            isSelected: viewModel.editState.filterType == filter,
                            service: viewModel.processingService
                        )
                        .onTapGesture {
                            viewModel.editState.filterType = filter
                            viewModel.applyChanges()
                        }
                    }
                }
                .padding(.vertical)
            }
            
        case .crop:
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 20) {
                    RatioButton(
                        label: "自由",
                        ratio: nil,
                        isSelected: viewModel.editState.cropRect == nil
                    ) {
                        viewModel.setCropRatio(nil)
                    }
                    
                    RatioButton(
                        label: "1:1",
                        ratio: 1.0,
                        isSelected: false
                    ) {
                        viewModel.setCropRatio(1.0)
                    }
                    
                    RatioButton(
                        label: "4:3",
                        ratio: 4.0/3.0,
                        isSelected: false
                    ) {
                        viewModel.setCropRatio(4.0/3.0)
                    }
                    
                    RatioButton(
                        label: "16:9",
                        ratio: 16.0/9.0,
                        isSelected: false
                    ) {
                        viewModel.setCropRatio(16.0/9.0)
                    }
                    
                    RatioButton(
                        label: "3:4",
                        ratio: 3.0/4.0,
                        isSelected: false
                    ) {
                        viewModel.setCropRatio(3.0/4.0)
                    }
                    
                    RatioButton(
                        label: "9:16",
                        ratio: 9.0/16.0,
                        isSelected: false
                    ) {
                        viewModel.setCropRatio(9.0/16.0)
                    }
                }
                .padding(.vertical)
            }
            
        case .rotate:
            HStack(spacing: 20) {
                IconButton(icon: "rotate.left", label: "左旋90°") {
                    withAnimation { viewModel.leftRotate() }
                }
                IconButton(icon: "rotate.right", label: "右旋90°") {
                    withAnimation { viewModel.rightRotate() }
                }
                IconButton(icon: "arrow.left.and.right.righttriangle.left.righttriangle.right", label: "水平翻转") {
                    withAnimation { viewModel.flipHorizontal() }
                }
                IconButton(icon: "arrow.up.and.down.righttriangle.up.righttriangle.down", label: "垂直翻转") {
                    withAnimation { viewModel.flipVertical() }
                }
            }
            
        case .adjust:
            VStack(spacing: 10) {
                // 调节项图标列表
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 20) {
                        ForEach(AdjustToolType.allCases) { tool in
                            let isSelected = selectedAdjustTool == tool
                            let currentValue = getValue(for: tool)
                            let isEdited = abs(currentValue - tool.defaultValue) > 0.01
                            
                            VStack(spacing: 5) {
                                // 圆圈包裹的图标
                                ZStack {
                                    // 背景圆圈（
                                    Circle()
                                        .fill(Color.black)
                                        .frame(width: 50, height: 50)
                                        .padding(2)
                                    
                                    // 边框圆圈
                                    Circle()
                                        .stroke(isSelected ? Color.yellow : (isEdited ? Color.white : Color.gray), lineWidth: 1.5)
                                        .frame(width: 50, height: 50)
                                    
                                    if !isSelected {
                                        // 未选中时的内层边框
                                        Circle()
                                            .stroke(Color.gray.opacity(0.6), lineWidth: 1.5)
                                            .frame(width: 50, height: 50)
                                    }
                                    
                                    if isEdited && !isSelected {
                                        // 编辑进度圈
                                        let (progress, isPositive) = getProgress(for: tool, value: currentValue)
                                        Circle()
                                            .trim(from: 0, to: progress)
                                            .rotation(.degrees(-90))
                                            .scale(x: isPositive ? 1 : -1, y: 1)
                                            .stroke(
                                                isPositive ? Color.yellow : Color.white,
                                                style: StrokeStyle(lineWidth: 2, lineCap: .round)
                                            )
                                            .frame(width: 50, height: 50)
                                    }
                                    
                                    // 选中数值
                                    if isSelected {
                                        Text("\(tool.displayValue(for: currentValue))")
                                            .font(.caption)
                                            .foregroundColor(.yellow)
                                    } else {
                                        Image(systemName: tool.icon)
                                            .font(.system(size: 20))
                                            .foregroundColor(isEdited ? .white : .gray)
                                    }
                                }
                                
                                Text(tool.rawValue)
                                    .font(.caption2)
                                    .foregroundColor(isSelected ? .yellow : .gray)
                            }
                            .onTapGesture {
                                selectedAdjustTool = tool
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                
                // 数值滑块
                // 动态绑定到当前选中的 AdjustToolType 对应的 EditState 属性
                let binding = Binding<Double>(
                    get: {
                        switch selectedAdjustTool {
                        case .brightness: return viewModel.editState.brightness
                        case .contrast: return viewModel.editState.contrast
                        case .saturation: return viewModel.editState.saturation
                        }
                    },
                    set: { val in
                        switch selectedAdjustTool {
                        case .brightness: viewModel.editState.brightness = val
                        case .contrast: viewModel.editState.contrast = val
                        case .saturation: viewModel.editState.saturation = val
                        }
                        viewModel.applyChanges()
                    }
                )
                
                Slider(value: binding, in: selectedAdjustTool.range)
                    .accentColor(.yellow)
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                    
                
            }
            
        case .text:
            Button(action: {
                tempText = ""
                tempTextColor = .red
                tempFontSize = 30
                tempFontName = "System"
                tempOpacity = 1.0
                showTextInput = true
            }) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("添加文本")
                }
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Color.blue)
                .cornerRadius(20)
            }
        }
    }
    
    // 获取当前工具的值
    func getValue(for tool: AdjustToolType) -> Double {
        switch tool {
        case .brightness: return viewModel.editState.brightness
        case .contrast: return viewModel.editState.contrast
        case .saturation: return viewModel.editState.saturation
        }
    }
    
    // 计算圆圈比例和方向
    func getProgress(for tool: AdjustToolType, value: Double) -> (CGFloat, Bool) {
        let def = tool.defaultValue
        let range = tool.range
        
        if abs(value - def) < 0.001 {return (0, true)}
        if value > def {
            let percentage = CGFloat((value - def) / (range.upperBound - def))
            return (percentage, true)
        } else {
            let percentage = CGFloat((def - value) / (def - range.lowerBound))
            return (percentage, false)
        }
    }
}

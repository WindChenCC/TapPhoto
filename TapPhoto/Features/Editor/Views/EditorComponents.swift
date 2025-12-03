import SwiftUI
import UIKit

// 文字图层视图
struct TextLayer: View {
    let layer: TextLayerModel
    var viewModel: EditorViewModel
    let imageSize: CGSize
    let viewSize: CGSize
    
    // 双击回调
    var onDoubleTap: () -> Void
    
    @State private var currentScale: CGFloat = 1.0
    @State private var currentRotation: Angle = .zero
    @State private var dragOffset: CGSize = .zero
    
    private var textFont: Font {
        if layer.fontName == "System" {
            return .system(size: layer.fontSize, weight: .bold)
        } else {
            return .custom(layer.fontName, size: layer.fontSize)
        }
    }
    
    var imageDIsplayRect: CGRect {
        let widthRation = viewSize.width / imageSize.width
        let heightRation = viewSize.height / imageSize.height
        let scale = min(widthRation, heightRation)
        
        let w = imageSize.width * scale
        let h = imageSize.height * scale
        let x = (viewSize.width - w) / 2
        let y = (viewSize.width - h) / 2
        
        return CGRect(x: x, y: y, width: w, height: h)
    }
    
    var body: some View {
        let displayRect = imageDIsplayRect
        let screenX = displayRect.minX + layer.position.x * displayRect.width
        let screenY = displayRect.minY + layer.position.y * displayRect.height
        Text(layer.text)
            .font(textFont)
            .foregroundColor(layer.color)
            .opacity(layer.opacity)
            .padding(8)
            .background(Color.white.opacity(0.001)) // 扩大点击区域
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Color.white.opacity(0.5), lineWidth: 1)
            )
            .scaleEffect(layer.scale * currentScale)
            .rotationEffect(layer.rotation + currentRotation)
            .position(x: screenX + dragOffset.width, y: screenY + dragOffset.height)
            .onTapGesture(count: 2) { onDoubleTap() }
            .gesture(
                SimultaneousGesture(
                    // 拖拽
                    DragGesture()
                        .onChanged { val in dragOffset = val.translation }
                        .onEnded { val in
                            let deltaX = val.translation.width / displayRect.width
                            let deltaY = val.translation.height / displayRect.height
                            
                            let newPos = CGPoint(x: layer.position.x + deltaX,
                                                 y: layer.position.y + deltaY)
                            viewModel.updateTextLayer(id: layer.id, position: newPos)
                            dragOffset = .zero
                        },
                    // 旋转和缩放
                    MagnificationGesture()
                        .onChanged { val in currentScale = val }
                        .onEnded { val in
                            viewModel.updateTextLayer(id: layer.id, scale: layer.scale * val)
                            currentScale = 1.0
                        }
                )
                .simultaneously(with: RotationGesture()
                    .onChanged { val in currentRotation = val }
                    .onEnded { val in
                        viewModel.updateTextLayer(id: layer.id, rotation: layer.rotation + val)
                        currentRotation = .zero
                    }
                )
            )
    }
}

// 文字输入弹窗
struct TextInputView: View {
    @Binding var text: String
    @Binding var color: Color
    @Binding var fontSize: CGFloat
    @Binding var fontName: String
    @Binding var opacity: Double
    
    var onCommit: () -> Void
    @Environment(\.presentationMode) var presentationMode
    // 控制输入框动态高度
    @State private var inputHeight: CGFloat = 40
    
    let colors: [Color] = [.red, .white, .black, .orange, .yellow, .green, .blue, .purple]
    let fonts: [String] = ["System", "Courier", "Times New Roman", "Arial"]
    
    // SwiftUI Font 转换为 UIFont
    private var uiFont: UIFont {
        if fontName == "System" {
            return UIFont.systemFont(ofSize: fontSize, weight: .bold)
        } else {
            return UIFont(name: fontName, size: fontSize) ?? UIFont.systemFont(ofSize: fontSize)
        }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                ZStack(alignment: .topLeading) {
                    if text.isEmpty {
                        Text("请输入文本...")
                            .foregroundColor(.white.opacity(0.5))
                            .padding(.top, 16)
                            .padding(.leading, 12)
                            .font(.system(size: 20))
                            .zIndex(10)
                    }
                    
                    MultilineTextInputWrapper(
                        text: $text,
                        textColor: UIColor(color),
                        font: uiFont,
                        dynamicHeight: $inputHeight
                    )
                    .frame(height: inputHeight)
                    .opacity(opacity)
                }
                .padding(12)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(10)
                .frame(minHeight: 60)
                .padding(.horizontal)
                .padding(.bottom, 20)
                
                
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        TextInputSectionHeader(title: "颜色")
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(colors, id: \.self) { c in
                                    Circle()
                                        .fill(c)
                                        .frame(width: 40, height: 40)
                                        .overlay(
                                            Circle().stroke(Color.gray, lineWidth: color == c ? 3 : 0)
                                        )
                                        .onTapGesture { color = c }
                                }
                                ColorPicker("", selection: $color).labelsHidden()
                            }
                            .padding(.horizontal)
                            .padding(5)
                        }
                        
                        TextInputSectionHeader(title: "字号：\(Int(fontSize))")
                        Slider(value: $fontSize, in: 12...36, step: 1)
                            .accentColor(.blue)
                            .padding(.horizontal)
                        
                        TextInputSectionHeader(title: "透明度：\(Int(opacity * 100))%")
                        Slider(value: $opacity, in: 0.5...1.0, step: 0.05)
                            .accentColor(.blue)
                            .padding(.horizontal)
                        
                        TextInputSectionHeader(title: "字体")
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(fonts, id: \.self) { f in
                                    Text(f == "System" ? "默认" : f)
                                        .font(f == "System" ? .system(size: 16) : .custom(f, size: 16))
                                        .padding(.horizontal, 15)
                                        .padding(.vertical, 8)
                                        .background(fontName == f ? Color.blue : Color.white)
                                        .foregroundColor(fontName == f ? .white : .black)
                                        .cornerRadius(8)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 8)
                                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                        )
                                        .onTapGesture { fontName = f }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
            }
            .navigationTitle("编辑文字")
            .navigationBarItems(
                leading: Button("取消") { presentationMode.wrappedValue.dismiss() },
                trailing: Button("确定") {
                    onCommit()
                    presentationMode.wrappedValue.dismiss()
                }
            )
        }
        .preferredColorScheme(.dark)
    }
}

// 底部 Tab 按钮
struct TabButton: View {
    let icon: String
    let text: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                Text(text)
                    .font(.system(size: 10))
            }
            .frame(maxWidth: .infinity)
            .foregroundColor(isSelected ? .white : .gray)
            .padding(.vertical, 8)
        }
    }
}

// 比例按钮
struct RatioButton: View {
    let label: String
    let ratio: CGFloat?
    var currentRatio: CGFloat? = nil
    var isSelected: Bool? = nil
    let action: () -> Void
    
    // 计算属性：判断是否选中
    private var active: Bool {
        if let sel = isSelected { return sel }
        if ratio == nil && currentRatio == nil { return true }
        guard let r1 = ratio, let r2 = currentRatio else { return false }
        return abs(r1 - r2) < 0.01
    }
    
    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(active ? .black : .white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(active ? Color.white : Color.gray.opacity(0.3))
                .cornerRadius(15)
        }
    }
}

// 图标按钮 (旋转/翻转)
struct IconButton: View {
    let icon: String
    let label: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.white)
                Text(label)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
    }
}

// 滤镜缩略图
struct FilterThumbnailView: View {
    let filter: FilterType
    let sourceImage: UIImage?
    let isSelected: Bool
    let service: ImageProcessingService
    
    @State private var filteredThumbnail: UIImage?
    
    var body: some View {
        VStack(spacing: 5) {
            ZStack {
                if let thumb = filteredThumbnail {
                    Image(uiImage: thumb)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 60, height: 60)
                        .cornerRadius(5)
                        .clipped()
                } else {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 60, height: 60)
                }
            }
            .overlay(
                RoundedRectangle(cornerRadius: 5)
                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
            )
            
            Text(filter.rawValue)
                .font(.caption)
                .foregroundColor(isSelected ? .blue : .gray)
        }
        .onAppear { generateThumbnail() }
        .onChange(of: sourceImage) { _ in generateThumbnail() }
    }
    
    private func generateThumbnail() {
        guard let source = sourceImage else { return }
        DispatchQueue.global(qos: .userInteractive).async {
            let result = service.generateFilteredImage(from: source, type: filter)
            DispatchQueue.main.async { self.filteredThumbnail = result }
        }
    }
}

// 裁剪层
struct CropOverlayView: View {
    @Binding var cropRect: CGRect // 归一化坐标 0~1
    let imageSize: CGSize
    let viewSize: CGSize
    var onCropCommit: (CGRect) -> Void
    
    var imageDisplayRect: CGRect {
        let widthRatio = viewSize.width / imageSize.width
        let heightRatio = viewSize.height / imageSize.height
        let scale = min(widthRatio, heightRatio)
        
        let w = imageSize.width * scale
        let h = imageSize.height * scale
        let x = (viewSize.width - w) / 2
        let y = (viewSize.height - h) / 2
        
        return CGRect(x: x, y: y, width: w, height: h)
    }
    
    var body: some View {
        let displayRect = imageDisplayRect
        let activeRect = CGRect(
            x: displayRect.minX + cropRect.minX * displayRect.width,
            y: displayRect.minY + cropRect.minY * displayRect.height,
            width: cropRect.width * displayRect.width,
            height: cropRect.height * displayRect.height
        )
        
        ZStack {
            // 裁剪框边框
            Rectangle()
                .stroke(Color.white, lineWidth: 2)
                .frame(width: max(0, activeRect.width), height: max(0, activeRect.height))
                .position(x: activeRect.midX, y: activeRect.midY)
            
            // 九宫格
            if activeRect.width > 0 {
                VStack {
                    Divider().background(Color.white.opacity(0.5))
                    Spacer()
                    Divider().background(Color.white.opacity(0.5))
                }
                .frame(width: activeRect.width, height: activeRect.height)
                .position(x: activeRect.midX, y: activeRect.midY)
                
                HStack {
                    Divider().background(Color.white.opacity(0.5))
                    Spacer()
                    Divider().background(Color.white.opacity(0.5))
                }
                .frame(width: activeRect.width, height: activeRect.height)
                .position(x: activeRect.midX, y: activeRect.midY)
            }
            
            // 四角手柄
            CornerHandle(position: CGPoint(x: activeRect.minX, y: activeRect.minY)) { drag in
                updateRect(drag: drag, corner: .topLeft, displayRect: displayRect)
            }
            CornerHandle(position: CGPoint(x: activeRect.maxX, y: activeRect.minY)) { drag in
                updateRect(drag: drag, corner: .topRight, displayRect: displayRect)
            }
            CornerHandle(position: CGPoint(x: activeRect.minX, y: activeRect.maxY)) { drag in
                updateRect(drag: drag, corner: .bottomLeft, displayRect: displayRect)
            }
            CornerHandle(position: CGPoint(x: activeRect.maxX, y: activeRect.maxY)) { drag in
                updateRect(drag: drag, corner: .bottomRight, displayRect: displayRect)
            }
        }
    }
    
    enum Corner { case topLeft, topRight, bottomLeft, bottomRight }
    
    func updateRect(drag: CGSize, corner: Corner, displayRect: CGRect) {
        let deltaX = drag.width / displayRect.width
        let deltaY = drag.height / displayRect.height
        
        var newRect = cropRect
        
        switch corner {
        case .topLeft:
            newRect.origin.x += deltaX
            newRect.origin.y += deltaY
            newRect.size.width -= deltaX
            newRect.size.height -= deltaY
        case .topRight:
            newRect.origin.y += deltaY
            newRect.size.width += deltaX
            newRect.size.height -= deltaY
        case .bottomLeft:
            newRect.origin.x += deltaX
            newRect.size.width -= deltaX
            newRect.size.height += deltaY
        case .bottomRight:
            newRect.size.width += deltaX
            newRect.size.height += deltaY
        }
        
        // 安全性检查
        if newRect.width > 0.1 && newRect.height > 0.1 &&
            newRect.minX >= 0 && newRect.minY >= 0 &&
            newRect.maxX <= 1.0 && newRect.maxY <= 1.0 {
            cropRect = newRect
            onCropCommit(newRect)
        }
    }
}

struct CornerHandle: View {
    var position: CGPoint
    var onDrag: (CGSize) -> Void
    
    var body: some View {
        Circle()
            .fill(Color.white)
            .frame(width: 20, height: 20)
            .position(position)
            .gesture(
                DragGesture()
                    .onChanged { val in
                        onDrag(val.translation)
                    }
            )
    }
}

import SwiftUI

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


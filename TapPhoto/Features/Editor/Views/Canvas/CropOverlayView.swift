import SwiftUI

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

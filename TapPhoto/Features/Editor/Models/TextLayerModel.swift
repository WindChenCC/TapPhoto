import SwiftUI

struct TextLayerModel: Identifiable {
    let id = UUID()
    var text: String
    var color: Color = .red
    var fontSize: CGFloat = 24
    var fontName: String = "System"
    var opacity: Double = 1.0
    var scale: CGFloat = 1.0
    var rotation: Angle = .zero
    // 归一化坐标  在图片上的位置
    var position: CGPoint = CGPoint(x: 0.5, y: 0.5)
}

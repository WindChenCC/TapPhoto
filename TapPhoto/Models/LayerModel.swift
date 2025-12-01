import SwiftUI

struct TextLayerModel: Identifiable {
    let id = UUID()
    var text: String
    var position: CGPoint = CGPoint(x: 200, y: 200)
    var scale: CGFloat = 1.0
    var rotation: Angle = .zero
    var color: Color = .red
    var fontSize: CGFloat = 24
    var opacity: Double = 1.0
}

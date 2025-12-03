import SwiftUI

struct RotateToolView: View {
    @ObservedObject var viewModel: EditorViewModel
    
    var body: some View {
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
    }
}

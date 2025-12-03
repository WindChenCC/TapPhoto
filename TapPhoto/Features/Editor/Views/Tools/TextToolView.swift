import SwiftUI

struct TextToolView: View {
    @ObservedObject var viewModel: EditorViewModel
    
    var body: some View {
        Button(action: {
            viewModel.startAddingText()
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
        .padding(.vertical, 20) // 给一点垂直间距让它居中
    }
}

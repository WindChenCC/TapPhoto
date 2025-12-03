import SwiftUI
// 用于添加文本时 字体、颜色等选项的标题
struct TextInputSectionHeader: View {
    let title: String
    var body: some View {
        Text(title)
            .font(.system(size: 20, weight: .bold))
            .foregroundColor(.gray)
            .padding(.leading)
    }
}

import SwiftUI
import UIKit
// 多行文本输入框
struct MultilineTextInputWrapper: UIViewRepresentable {
    @Binding var text: String
    var textColor: UIColor
    var font: UIFont
    
    // 传递动态高度
    @Binding var dynamicHeight: CGFloat
    
    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()
        // 禁用滚动 允许内容撑开高度
        textView.isScrollEnabled = false
        // 背景透明
        textView.backgroundColor = .clear
        textView.delegate = context.coordinator
        
        // 设置压缩阻力
        textView.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return textView
    }
    
    func updateUIView(_ uiView: UITextView, context: Context) {
        if uiView.text != text {
            uiView.text = text
        }
        uiView.textColor = textColor
        uiView.font = font
        
        // 计算高度
        DispatchQueue.main.async {
            let size = uiView.sizeThatFits(CGSize(width: uiView.bounds.width, height: .infinity))
            // 避免微小误差导致的循环更新
            if abs(self.dynamicHeight - size.height) > 1 {
                self.dynamicHeight = size.height
            }
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UITextViewDelegate {
        var parent: MultilineTextInputWrapper
        
        init(_ parent: MultilineTextInputWrapper) {
            self.parent = parent
        }
        
        func textViewDidChange(_ textView: UITextView) {
            self.parent.text = textView.text
        }
    }
}

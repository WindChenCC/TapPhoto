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
        // 添加键盘 “收起” 按钮
        let toolBar = UIToolbar(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: 44))
        let spacer = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let doneButton = UIBarButtonItem(title: "收起", style: .done, target: context.coordinator, action: #selector(Coordinator.dismissKeyboard))
        
        toolBar.items = [spacer, doneButton]
        toolBar.sizeToFit()
        textView.inputAccessoryView = toolBar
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
        
        @objc func dismissKeyboard() {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
}

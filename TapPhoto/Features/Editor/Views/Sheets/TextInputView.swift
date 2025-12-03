import SwiftUI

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


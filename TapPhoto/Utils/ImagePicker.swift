import SwiftUI
import UIKit

struct ImagePickerWrapper: UIViewControllerRepresentable {
    // 图片来源: 相册(photoLibrary)  相机(camera)
    var sourceType: UIImagePickerController.SourceType
    // 选中的图片
    @Binding var selectedImage: UIImage?
    // 选中图片后的回调函数
    var onImagePicked: () -> Void
    // 控制界面显示/隐藏
    @Environment(\.presentationMode) private var presentationMode
    
    // 创建 UIKit 控制器实例
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        // 注：可能会无法访问相册或者相机  上层需要进行检测
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        // 不允许编辑图片
        picker.allowsEditing = false
        return picker
    }
    
    // 更新 UIKit 控制器  （用不上）
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    // 协调器 处理图片选择器回调事件
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    
    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: ImagePickerWrapper
        
        init(_ parent: ImagePickerWrapper) { self.parent = parent }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.selectedImage = image
                parent.onImagePicked()
            }
            // 关闭图片选择器
            parent.presentationMode.wrappedValue.dismiss()
        }
        
        // 选择取消时调用
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.presentationMode.wrappedValue.dismiss()
        }
    }
}

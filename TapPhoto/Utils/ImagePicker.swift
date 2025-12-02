import SwiftUI
import UIKit
import PhotosUI

struct ImagePickerWrapper: UIViewControllerRepresentable {
    // 图片来源: 相册(photoLibrary)  相机(camera)
    var sourceType: UIImagePickerController.SourceType
    // 选中的图片
    @Binding var selectedImage: UIImage?
    // 选中图片后的回调函数
    var onImagePicked: () -> Void
    // 控制界面显示/隐藏
    @Environment(\.presentationMode) private var presentationMode
    
    // 创建控制器实例
    func makeUIViewController(context: Context) -> UIViewController {
        if sourceType == .camera {

            let picker = UIImagePickerController()
            picker.sourceType = .camera
            picker.delegate = context.coordinator
            picker.allowsEditing = false
            
            // 控制默认的所有控件
            picker.showsCameraControls = true
            
            // 创建全屏覆盖层
            let overlay = UIView(frame: UIScreen.main.bounds)
            overlay.backgroundColor = .clear
            
            
            return picker
            
        } else {
            // 相册模式
            var config = PHPickerConfiguration()
            config.filter = .images // 只显示图片
            config.selectionLimit = 1 // 只能选一张
            config.preferredAssetRepresentationMode = .current
            
            let picker = PHPickerViewController(configuration: config)
            picker.delegate = context.coordinator
            return picker
        }
    }
    
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    
    // 协调器
    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate, PHPickerViewControllerDelegate {
        let parent: ImagePickerWrapper
        weak var cameraPicker: UIImagePickerController?
        
        init(_ parent: ImagePickerWrapper) { self.parent = parent }
        
        @objc func takePicture() { cameraPicker?.takePicture() }
        @objc func cancel() { parent.presentationMode.wrappedValue.dismiss() }
        @objc func switchCamera() {
            guard let picker = cameraPicker else { return }
            picker.cameraDevice = (picker.cameraDevice == .rear) ? .front : .rear
        }
        
        // 相机回调
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.selectedImage = image
                parent.onImagePicked()
            }
            parent.presentationMode.wrappedValue.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.presentationMode.wrappedValue.dismiss()
        }
        
        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            // 先关闭界面，让 UI 响应更灵敏
            picker.dismiss(animated: true)
            
            guard let provider = results.first?.itemProvider else { return }
            
            // 异步加载图片
            if provider.canLoadObject(ofClass: UIImage.self) {
                provider.loadObject(ofClass: UIImage.self) { [weak self] image, error in
                    DispatchQueue.main.async {
                        if let selectedImage = image as? UIImage {
                            self?.parent.selectedImage = selectedImage
                            self?.parent.onImagePicked()
                        }
                    }
                }
            }
        }
    }
}

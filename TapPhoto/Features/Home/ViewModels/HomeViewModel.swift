import SwiftUI
import UIKit
import Photos
import Combine

class HomeViewModel: ObservableObject {
    @Published var showImagePicker = false
    @Published var showCamera = false
    @Published var selectedImage: UIImage?
    
    // 错误提示
    @Published var showSourceErrorAlert = false
    @Published var errorMessage = ""
    
    // 导航跳转
    @Published var navigateToEditor = false
    @Published var navigateToCollage = false
    
    // MARK: - 用户意图 (Actions)
    
    // 点击“图片美化”
    func onImageEnhanceTapped() {
        showImagePicker = true
    }
    
    // 点击“相机”
    func onCameraTapped() {
        // 将检查逻辑移至 ViewModel
        if UIImagePickerController.isSourceTypeAvailable(.camera) {
            showCamera = true
        } else {
            errorMessage = "当前设备不支持相机或相机不可用"
            showSourceErrorAlert = true
        }
    }
    
    // 点击“拼图”
    func onCollageTapped() {
        navigateToCollage = true
    }
    
    // 图片选择完成后的回调
    func onImagePicked() {
        if selectedImage != nil {
            navigateToEditor = true
        }
    }
    
    // 视图出现时的初始化逻辑
    func onAppear() {
        PHPhotoLibrary.requestAuthorization { status in
            // TODO:
        }
    }
}

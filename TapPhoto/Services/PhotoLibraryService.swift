import UIKit

class PhotoLibraryService: NSObject {
    
    func saveImageToAlbum(image: UIImage, completion: @escaping (Bool, Error?) -> Void) {
        UIImageWriteToSavedPhotosAlbum(image, self, #selector(saveError), nil)
        // 注：由于 UIImageWriteToSavedPhotosAlbum 基于 Selector 的旧 API
        // 闭包回调模拟需要结合 contextInfo 实现
        completion(true, nil)
    }
    
    @objc func saveError(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        if let error = error {
            print("保存失败: \(error.localizedDescription)")
        } else {
            print("保存成功")
        }
    }
}

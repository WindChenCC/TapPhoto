import SwiftUI

@main
struct TapPhotoApp: App {
    init() {
        // 全局外观设置
        UINavigationBar.appearance().tintColor = .systemBlue
    }
    
    var body: some Scene {
        WindowGroup {
            HomeView()
        }
    }
}

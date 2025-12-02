import SwiftUI

struct EditState {
    // 亮度
    var brightness: Double = 0.0 // -100 ~ 100
    // 对比度
    var contrast: Double = 0.0   // -50 ~ 150
    // 饱和度
    var saturation: Double = 0.0  // -100 ~ 100
    var rotation: Double = 0.0
    var isFlippedH: Bool = false
    var isFlippedV: Bool = false
    
    var cropRect: CGRect? = nil
    var filterType: FilterType = .original
    
    mutating func reset() {
        self = EditState()
    }
}

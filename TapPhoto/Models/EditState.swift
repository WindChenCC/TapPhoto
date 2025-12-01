import SwiftUI

struct EditState {
    var brightness: Double = 0.0
    var contrast: Double = 1.0
    var rotation: Double = 0.0
    var isFlippedH: Bool = false
    var isFlippedV: Bool = false
    
    // nil 代表无裁剪（原图） 使用 CGRect 表示裁剪框
    var cropRect: CGRect? = nil
    
    var filterType: FilterType = .original
    
    mutating func reset() {
        self = EditState()
    }
}

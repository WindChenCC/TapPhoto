import SwiftUI

// 调节工具枚举
enum AdjustToolType: String, CaseIterable, Identifiable {
    case brightness = "亮度"
    case contrast = "对比度"
    case saturation = "饱和度"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .brightness: return "sun.max"
        case .contrast: return "circle.lefthalf.filled"
        case .saturation: return "drop.fill"
        }
    }
    
    // 定义调节范围
    var range: ClosedRange<Double> {
        switch self {
        case .brightness: return -100.0...100.0
        case .contrast: return -50.0...150.0
        case .saturation: return -100.0...100.0
        }
    }
    
    // 默认值
    var defaultValue: Double {
        switch self {
        case .brightness: return 0.0
        case .contrast: return 0.0
        case .saturation: return 0.0
        }
    }
    
    
    func displayValue(for value: Double) -> Int {
        return Int(round(value))
    }
}


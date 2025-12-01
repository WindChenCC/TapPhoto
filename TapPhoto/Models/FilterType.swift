import Foundation

enum FilterType: String, CaseIterable, Identifiable {
    case original = "原图"
    case mono = "黑白"
    case vintage = "复古"
    case fresh = "清新"
    case warm = "暖色调"
    case cold = "冷色调"
    
    var id: String { rawValue }
}

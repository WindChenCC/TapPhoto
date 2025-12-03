import SwiftUI

// Editor 按钮

// 图片美化：底部 Tab 按钮
struct TabButton: View {
    let icon: String
    let text: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                Text(text)
                    .font(.system(size: 10))
            }
            .frame(maxWidth: .infinity)
            .foregroundColor(isSelected ? .white : .gray)
            .padding(.vertical, 8)
        }
    }
}

// 裁剪：比例按钮
struct RatioButton: View {
    let label: String
    let ratio: CGFloat?
    var currentRatio: CGFloat? = nil
    var isSelected: Bool? = nil
    let action: () -> Void
    
    // 判断是否选中
    private var active: Bool {
        if let sel = isSelected { return sel }
        if ratio == nil && currentRatio == nil { return true }
        guard let r1 = ratio, let r2 = currentRatio else { return false }
        return abs(r1 - r2) < 0.01
    }
    
    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(active ? .black : .white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(active ? Color.white : Color.gray.opacity(0.3))
                .cornerRadius(15)
        }
    }
}

// 旋转：图标按钮
struct IconButton: View {
    let icon: String
    let label: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.white)
                Text(label)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
    }
}

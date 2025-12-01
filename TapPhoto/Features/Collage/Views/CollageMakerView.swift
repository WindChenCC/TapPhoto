import SwiftUI

struct CollageMakerView: View {
    var body: some View {
        ZStack {
            Color(UIColor.systemGroupedBackground).edgesIgnoringSafeArea(.all)
            VStack(spacing: 20) {
                Image(systemName: "square.grid.2x2.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.gray)
                
                Text("拼图功能开发中...")
                    .font(.title2)
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle("拼图")
    }
}

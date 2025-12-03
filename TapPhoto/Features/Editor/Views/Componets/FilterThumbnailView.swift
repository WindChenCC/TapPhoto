import SwiftUI

// 滤镜缩略图
struct FilterThumbnailView: View {
    let filter: FilterType
    let sourceImage: UIImage?
    let isSelected: Bool
    let service: ImageProcessingService
    
    @State private var filteredThumbnail: UIImage?
    
    var body: some View {
        VStack(spacing: 5) {
            ZStack {
                if let thumb = filteredThumbnail {
                    Image(uiImage: thumb)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 60, height: 60)
                        .cornerRadius(5)
                        .clipped()
                } else {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 60, height: 60)
                }
            }
            .overlay(
                RoundedRectangle(cornerRadius: 5)
                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
            )
            
            Text(filter.rawValue)
                .font(.caption)
                .foregroundColor(isSelected ? .blue : .gray)
        }
        .onAppear { generateThumbnail() }
        .onChange(of: sourceImage) { _ in generateThumbnail() }
    }
    
    private func generateThumbnail() {
        guard let source = sourceImage else { return }
        DispatchQueue.global(qos: .userInteractive).async {
            let result = service.generateFilteredImage(from: source, type: filter)
            DispatchQueue.main.async { self.filteredThumbnail = result }
        }
    }
}


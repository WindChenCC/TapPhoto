import SwiftUI

struct FilterToolView: View {
    @ObservedObject var viewModel: EditorViewModel
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 20) {
                ForEach(FilterType.allCases) { filter in
                    FilterThumbnailView(
                        filter: filter,
                        sourceImage: viewModel.thumbnailImage,
                        isSelected: viewModel.editState.filterType == filter,
                        service: viewModel.processingService
                    )
                    .onTapGesture {
                        viewModel.editState.filterType = filter
                        viewModel.applyChanges()
                    }
                }
            }
            .padding(.vertical)
        }
    }
}

import SwiftUI

struct CropToolView: View {
    @ObservedObject var viewModel: EditorViewModel
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 20) {
                RatioButton(
                    label: "自由",
                    ratio: nil,
                    isSelected: viewModel.editState.cropRect == nil
                ) {
                    viewModel.setCropRatio(nil)
                }
                
                RatioButton(
                    label: "1:1",
                    ratio: 1.0,
                    isSelected: false
                ) {
                    viewModel.setCropRatio(1.0)
                }
                
                RatioButton(
                    label: "4:3",
                    ratio: 4.0/3.0,
                    isSelected: false
                ) {
                    viewModel.setCropRatio(4.0/3.0)
                }
                
                RatioButton(
                    label: "16:9",
                    ratio: 16.0/9.0,
                    isSelected: false
                ) {
                    viewModel.setCropRatio(16.0/9.0)
                }
                
                RatioButton(
                    label: "3:4",
                    ratio: 3.0/4.0,
                    isSelected: false
                ) {
                    viewModel.setCropRatio(3.0/4.0)
                }
                
                RatioButton(
                    label: "9:16",
                    ratio: 9.0/16.0,
                    isSelected: false
                ) {
                    viewModel.setCropRatio(9.0/16.0)
                }
            }
            .padding(.vertical)
        }
        
    }
}

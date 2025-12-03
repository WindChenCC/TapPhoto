import SwiftUI

struct AdjustToolView: View {
    @ObservedObject var viewModel: EditorViewModel
    @Binding var selectedTool: AdjustToolType
    
    var body: some View {
        VStack(spacing: 10) {
            // 调节项图标列表
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 20) {
                    ForEach(AdjustToolType.allCases) { tool in
                        let isSelected = selectedTool == tool
                        let currentValue = getValue(for: tool)
                        let isEdited = abs(currentValue - tool.defaultValue) > 0.01
                        
                        VStack(spacing: 5) {
                            // 圆圈包裹的图标
                            ZStack {
                                // 背景圆圈
                                Circle()
                                    .fill(Color.black)
                                    .frame(width: 50, height: 50)
                                    .padding(2)
                                
                                // 边框圆圈
                                Circle()
                                    .stroke(isSelected ? Color.yellow : (isEdited ? Color.white : Color.gray), lineWidth: 1.5)
                                    .frame(width: 50, height: 50)
                                
                                if !isSelected {
                                    // 未选中时的内层边框
                                    Circle()
                                        .stroke(Color.gray.opacity(0.6), lineWidth: 1.5)
                                        .frame(width: 50, height: 50)
                                }
                                
                                if isEdited && !isSelected {
                                    // 编辑进度圈
                                    let (progress, isPositive) = getProgress(for: tool, value: currentValue)
                                    Circle()
                                        .trim(from: 0, to: progress)
                                        .rotation(.degrees(-90))
                                        .scale(x: isPositive ? 1 : -1, y: 1)
                                        .stroke(
                                            isPositive ? Color.yellow : Color.white,
                                            style: StrokeStyle(lineWidth: 2, lineCap: .round)
                                        )
                                        .frame(width: 50, height: 50)
                                }
                                
                                // 选中数值
                                if isSelected {
                                    Text("\(tool.displayValue(for: currentValue))")
                                        .font(.caption)
                                        .foregroundColor(.yellow)
                                } else {
                                    Image(systemName: tool.icon)
                                        .font(.system(size: 20))
                                        .foregroundColor(isEdited ? .white : .gray)
                                }
                            }
                            
                            Text(tool.rawValue)
                                .font(.caption2)
                                .foregroundColor(isSelected ? .yellow : .gray)
                        }
                        .onTapGesture {
                            selectedTool = tool
                        }
                    }
                }
                .padding(.horizontal)
            }
            
            // 数值滑块
            // 动态绑定到当前选中的 AdjustToolType 对应的 EditState 属性
            let binding = Binding<Double>(
                get: {
                    switch selectedTool {
                    case .brightness: return viewModel.editState.brightness
                    case .contrast: return viewModel.editState.contrast
                    case .saturation: return viewModel.editState.saturation
                    }
                },
                set: { val in
                    switch selectedTool {
                    case .brightness: viewModel.editState.brightness = val
                    case .contrast: viewModel.editState.contrast = val
                    case .saturation: viewModel.editState.saturation = val
                    }
                    viewModel.applyChanges()
                }
            )
            
            Slider(value: binding, in: selectedTool.range)
                .accentColor(.yellow)
                .padding(.horizontal)
                .padding(.bottom, 20)
        }
    }
    
    
    // 获取当前工具的值
    private func getValue(for tool: AdjustToolType) -> Double {
        switch tool {
        case .brightness: return viewModel.editState.brightness
        case .contrast: return viewModel.editState.contrast
        case .saturation: return viewModel.editState.saturation
        }
    }
    
    // 计算圆圈比例和方向
    private func getProgress(for tool: AdjustToolType, value: Double) -> (CGFloat, Bool) {
        let def = tool.defaultValue
        let range = tool.range
        
        if abs(value - def) < 0.001 { return (0, true) }
        if value > def {
            let percentage = CGFloat((value - def) / (range.upperBound - def))
            return (percentage, true)
        } else {
            let percentage = CGFloat((def - value) / (def - range.lowerBound))
            return (percentage, false)
        }
    }
}

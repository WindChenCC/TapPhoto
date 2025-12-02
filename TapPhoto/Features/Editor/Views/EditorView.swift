import SwiftUI

struct EditorView: View {
    var image: UIImage?
    @StateObject private var viewModel = EditorViewModel()
    @Environment(\.presentationMode) var presentationMode
    
    // 当前选中的工具模式
    @State private var currentTool: ToolType = .adjust
    
    // 文字输入控制
    @State private var showTextInput = false
    @State private var tempText = ""
    @State private var tempTextColor: Color = .white
    
    enum ToolType {
        case filter
        case crop
        case rotate
        case adjust
        case text
    }
    
    var body: some View {
        ZStack {
            // 1. 深色背景 (纯黑)
            Color.black.edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 0) {
                // MARK: - Top Bar
                HStack {
                    Button("取消") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(.white)
                    
                    Spacer()
                    
                    if viewModel.isSaving {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Button("保存") {
                            viewModel.saveImage()
                        }
                        .foregroundColor(.green)
                        .font(.headline)
                    }
                }
                .padding()
                .background(Color.black.opacity(0.5))
                
                Spacer()
                
                // MARK: - Canvas Area (Image + Gestures)
                GeometryReader { geo in
                    ZStack {
                        if let preview = viewModel.previewImage {
                            // 1. 图片层
                            Image(uiImage: preview)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .rotationEffect(.degrees(viewModel.editState.rotation))
                                .scaleEffect(
                                    x: viewModel.editState.isFlippedH ? -1 : 1,
                                    y: viewModel.editState.isFlippedV ? -1 : 1
                                )
                                // 非裁剪模式下支持缩放
                                .scaleEffect(currentTool == .crop ? 1.0 : viewModel.canvasScale)
                                .offset(currentTool == .crop ? .zero : viewModel.canvasOffset)
                                .gesture(
                                    currentTool == .crop ? nil :
                                    MagnificationGesture()
                                        .onChanged { val in viewModel.canvasScale = val }
                                        .onEnded { _ in withAnimation { viewModel.canvasScale = 1.0 } }
                                )
                                .frame(width: geo.size.width, height: geo.size.height)
                            
                            // 2. 文字层 (非裁剪模式下显示)
                            if currentTool != .crop {
                                ForEach(viewModel.textLayers) { layer in
                                    TextLayer(layer: layer, viewModel: viewModel)
                                }
                            }
                            
                            // 3. 裁剪覆盖层 (仅裁剪模式显示)
                            if currentTool == .crop {
                                CropOverlayView(
                                    cropRect: $viewModel.currentCropRect,
                                    imageSize: preview.size,
                                    viewSize: geo.size,
                                    onCropCommit: { rect in
                                        viewModel.updateFreeCrop(rect)
                                    }
                                )
                            }
                        } else {
                            ProgressView("处理中...")
                                .foregroundColor(.white)
                        }
                    }
                    .clipped()
                }
                
                Spacer()
                
                // MARK: - Bottom Toolbar Area
                VStack(spacing: 0) {
                    // Level 2: 具体工具面板
                    toolDetailPanel
                        .frame(height: 100)
                        .padding(.horizontal)
                    
                    Divider().background(Color.white.opacity(0.15))
                    
                    // Level 1: 主菜单 Tab
                    HStack(spacing: 0) {
                        TabButton(icon: "slider.horizontal.3", text: "调节", isSelected: currentTool == .adjust) {
                            currentTool = .adjust
                        }
                        TabButton(icon: "wand.and.stars", text: "滤镜", isSelected: currentTool == .filter) {
                            currentTool = .filter
                        }
                        TabButton(icon: "crop", text: "裁剪", isSelected: currentTool == .crop) {
                            currentTool = .crop
                        }
                        TabButton(icon: "rotate.right", text: "旋转", isSelected: currentTool == .rotate) {
                            currentTool = .rotate
                        }
                        TabButton(icon: "textformat", text: "文字", isSelected: currentTool == .text) {
                            currentTool = .text
                            tempText = ""
                            showTextInput = true
                        }.environment(\.locale, Locale.init(identifier: "en"))
                    }
                    .padding(.top, 10)
                    .padding(.bottom, 20)
                }
                .background(Color.black)
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            if let img = image {
                viewModel.originalImage = img
            }
        }
        .alert(isPresented: $viewModel.showSaveSuccessAlert) {
            Alert(title: Text("保存成功"), message: Text("图片已保存到相册"), dismissButton: .default(Text("好的")) {
                presentationMode.wrappedValue.dismiss()
            })
        }
        .sheet(isPresented: $showTextInput) {
            TextInputView(text: $tempText, color: $tempTextColor) {
                if !tempText.isEmpty {
                    viewModel.addText(tempText, color: tempTextColor)
                }
            }
        }
    }
    
    // MARK: - 工具详情面板
    @ViewBuilder
    var toolDetailPanel: some View {
        switch currentTool {
        case .filter:
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 15) {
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
            
        case .crop:
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 20) {
                    // 修复：补全 ratio 参数，并正确传递 isSelected 状态
                    RatioButton(
                        label: "自由",
                        ratio: nil, // nil 表示自由/原图
                        isSelected: viewModel.editState.cropRect == nil
                    ) {
                        viewModel.setCropRatio(nil)
                    }
                    
                    RatioButton(
                        label: "1:1",
                        ratio: 1.0,
                        isSelected: false // 这里可以改进为判断当前比例，暂时设为 false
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
                }
                .padding(.vertical)
            }
            
        case .rotate:
            HStack(spacing: 30) {
                IconButton(icon: "rotate.left", label: "左旋90°") {
                    withAnimation { viewModel.leftRotate() }
                }
                IconButton(icon: "rotate.right", label: "右旋90°") {
                    withAnimation { viewModel.rightRotate() }
                }
                IconButton(icon: "arrow.left.and.right.righttriangle.left.righttriangle.right", label: "水平翻转") {
                    withAnimation { viewModel.flipHorizontal() }
                }
                IconButton(icon: "arrow.up.and.down.righttriangle.up.righttriangle.down", label: "垂直翻转") {
                    withAnimation { viewModel.flipVertical() }
                }
            }
            
        case .adjust:
            VStack(spacing: 15) {
                HStack {
                    Image(systemName: "sun.max").foregroundColor(.gray)
                    Slider(value: $viewModel.editState.brightness, in: -0.5...0.5)
                        .onChange(of: viewModel.editState.brightness) { _ in viewModel.applyChanges() }
                        .accentColor(.white)
                }
                HStack {
                    Image(systemName: "circle.lefthalf.filled").foregroundColor(.gray)
                    Slider(value: $viewModel.editState.contrast, in: 0.5...1.5)
                        .onChange(of: viewModel.editState.contrast) { _ in viewModel.applyChanges() }
                        .accentColor(.white)
                }
            }
            
        case .text:
            Button(action: {
                tempText = ""
                showTextInput = true
            }) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("添加新文字")
                }
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Color.blue)
                .cornerRadius(20)
            }
        }
    }
}

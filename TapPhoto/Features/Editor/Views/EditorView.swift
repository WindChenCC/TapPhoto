import SwiftUI

struct EditorView: View {
    @Environment(\.colorScheme) var colorScheme
    var image: UIImage?
    @StateObject private var viewModel = EditorViewModel()
    @Environment(\.presentationMode) var presentationMode
    
    // 当前选中的工具模式
    @State private var currentTool: ToolType = .adjust
    
    // 调节模式下的选中项
    @State private var selectedAdjustTool: AdjustToolType = .brightness
    

    // 系统分享表单显示
    @State private var showShareSheet = false
    
    // 画布交互状态
    @State private var canvasScale: CGFloat = 1.0
    @State private var lastCanvasScale: CGFloat = 1.0
    @State private var canvasOffset: CGSize = .zero
    @State private var lastCanvasOffset: CGSize = .zero

    
    private let topBarHeight: CGFloat = 180
    private let bottomToolHeight: CGFloat = 200
    
    enum ToolType {
        case filter, crop, rotate, adjust, text
    }
    

    var body: some View {
/////////////////////////// 布局
        ZStack {
            // 深色背景 (纯黑)
            Color.black.edgesIgnoringSafeArea(.all)
            VStack(spacing: 0) {
//////////////////////////// -- 上方 取消/保存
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
                .background(Color.black)
                .zIndex(10)
                Spacer()
                
/////////////////////////// -- 图片区域
                GeometryReader { geo in
                    ZStack {
                        if let preview = viewModel.previewImage {
                            ZStack {
                                // 图片层
                                Image(uiImage: preview)
                                    .resizable()
                                    .scaledToFit()
                                // 文字层
                                ForEach(viewModel.textLayers) { layer in
                                    TextLayer(
                                        layer: layer,
                                        viewModel: viewModel,
                                        imageSize: preview.size,
                                        viewSize: geo.size,
                                        onDoubleTap: {
                                            viewModel.startEditingText(layer: layer)
                                        }
                                        
                                    )
                                }
                            }
                            .position(x: geo.size.width / 2, y: geo.size.height / 2)
                            .rotationEffect(.degrees(viewModel.editState.rotation))
                            .scaleEffect(
                                x: viewModel.editState.isFlippedH ? -1 : 1,
                                y: viewModel.editState.isFlippedV ? -1 : 1
                            )
                            .scaleEffect(canvasScale)
                            .offset(canvasOffset)
                            .gesture(
                                SimultaneousGesture(
                                    MagnificationGesture()
                                        .onChanged { val in
                                            canvasScale = lastCanvasScale * val
                                        }
                                        .onEnded { val in
                                            lastCanvasScale *= val
                                            canvasScale = lastCanvasScale
                                        },
                                    DragGesture()
                                        .onChanged { val in
                                            canvasOffset = CGSize (
                                                width: lastCanvasOffset.width + val.translation.width,
                                                height: lastCanvasOffset.height + val.translation.height
                                            )
                                        }
                                        .onEnded { val in
                                            lastCanvasOffset.width += val.translation.width
                                            lastCanvasOffset.height += val.translation.height
                                            canvasOffset = lastCanvasOffset
                                        }
                                )
                            )
                            
                            // 裁剪覆盖层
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
                }
                .frame(height: UIScreen.main.bounds.height - topBarHeight - bottomToolHeight)
                Spacer()

/////////////////////////// -- 底部工具区
                VStack(spacing: 0) {
                    toolDetailPanel
                        .frame(height: 150)
                        .padding(.bottom, -10)
                    
                    Divider().background(Color.white.opacity(0.15))
                    
                    // 主菜单 Tab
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
                        }.environment(\.locale, Locale.init(identifier: "en"))
                    }
                }
                .background(Color.black)
            }
//////////////////////////////////////////////////////
            if viewModel.showSaveSuccessAlert {
                Color.black.opacity(0.7)
                    .edgesIgnoringSafeArea(.all)
                    .onTapGesture {
                        viewModel.showSaveSuccessAlert = false
                    }
                VStack(spacing: 20) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.green)
                    
                    Text("保存成功！")
                        .font(.title2.bold())
                        .foregroundColor(colorScheme == .dark ? .white : .black)
                    
                    Text("图片已保存至系统相册")
                        .font(.subheadline)
                        .foregroundColor(colorScheme == .dark ? .white : .black)
                    
                    Divider().background(Color.gray)
                    
                    Button(action:{
                        viewModel.showSaveSuccessAlert = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                            showShareSheet = true
                        }
                    }) {
                        HStack {
                            ZStack {
                                Circle().fill(Color.black)
                                Image(systemName: "music.note")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            .frame(width: 30, height: 30)
                            
                            Text("分享到抖音")
                                .fontWeight(.bold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white)
                        .foregroundColor(.black)
                        .cornerRadius(12)
                    }
                    
                    Button("完成") {
                        viewModel.showSaveSuccessAlert = false
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(.gray)
                    .padding(.top, 5)
                }
                .padding(30)
                .background(Color(UIColor.systemGray6))
                .cornerRadius(20)
                .padding(.horizontal, 40)
                .transition(.scale.combined(with: .opacity))
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            if let img = image {
                viewModel.originalImage = img
            }
        }
        .sheet(isPresented: $viewModel.showTextInput) {
            TextInputView(
                text: $viewModel.editingText,
                color: $viewModel.editingColor,
                fontSize: $viewModel.editingFontSize,
                fontName: $viewModel.editingFontName,
                opacity: $viewModel.editingOpacity
            ) {
                // 点击确定时的回调
                viewModel.saveText()
            }
        }
        // 系统分享
        .sheet(isPresented: $showShareSheet) {
            if let img = viewModel.sharingImage {
                ShareSheet(items: [img])
            }
        }
    }
    
    // 工具详情面板
    @ViewBuilder
    var toolDetailPanel: some View {
        switch currentTool {
        case .filter:
            FilterToolView(viewModel: viewModel)
        case .crop:
            CropToolView(viewModel: viewModel)
        case .rotate:
            RotateToolView(viewModel: viewModel)
        case .adjust:
            AdjustToolView(viewModel: viewModel, selectedTool: $selectedAdjustTool)
        case .text:
            TextToolView(viewModel: viewModel)
        }
    }
    
}

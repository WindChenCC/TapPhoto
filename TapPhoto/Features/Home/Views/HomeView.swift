import SwiftUI
import Photos
import Combine

struct HomeView: View {
    // 获取系统当前的颜色模式 (Light/Dark)
    @Environment(\.colorScheme) var colorScheme
    @StateObject private var viewModel = HomeViewModel()
    
    let cardBlue = Color(red: 0.3, green: 0.6, blue: 0.95)
    let cardHeight: Double = 160
    let cardVSpacing: Double = 15
    let cardHSpacing: Double = 15
    
    var body: some View {
        NavigationView {
            ZStack {
                // 背景颜色适配
                Group {
                    if colorScheme == .dark {
                        Color.black
                    } else {
                        Color.white
                    }
                }
                .edgesIgnoringSafeArea(.all)
                
                VStack(spacing: 0) {
                    // 顶部标题区域
                    HStack {
                        Text("TapPhoto")
                            .font(.system(size: 28, weight: .heavy, design: .rounded))
                            .foregroundColor(colorScheme == .dark ? .white : .blue)
                        Spacer()
                        Image(systemName: "gearshape.fill")
                            .foregroundColor(colorScheme == .dark ? .white : .blue)
                            .font(.title2)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 30)
                    
                    // 核心功能网格区
                    VStack(spacing: cardVSpacing) {
                        // 第一排：图片美化 + 相机
                        HStack(spacing: cardHSpacing) {
                            HomeCardButton(
                                title: "图片美化",
                                icon: "wand.and.stars",
                                color: cardBlue,
                                action: {
                                    viewModel.onImageEnhanceTapped()
                                }
                            )
                            
                            HomeCardButton(
                                title: "相机",
                                icon: "camera.fill",
                                color: cardBlue,
                                action: {
                                    viewModel.onCameraTapped()
                                }
                            )
                        }
                        .frame(height: cardHeight)
                        
                        // 第二排：拼图 + 更多功能
                        HStack(spacing: cardHSpacing) {
                            HomeCardButton(
                                title: "拼图",
                                icon: "square.grid.2x2.fill",
                                color: cardBlue,
                                action: {
                                    viewModel.onCollageTapped()
                                }
                            )
                            
                            HomeCardButton(
                                title: "更多功能",
                                icon: "ellipsis.circle.fill",
                                color: cardBlue,
                                action: {}
                            )
                        }
                        .frame(height: cardHeight)
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer()
                    
                    // 底部版权信息
                    Text("客户端工程训练营作业 IC-TT-Camera")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .padding(.bottom, 20)
                }
            }
            .navigationBarHidden(true)
            
            // 导航链接 (绑定到 ViewModel)
            .background(
                VStack {
                    // 跳转图片编辑
                    NavigationLink(
                        destination: EditorView(image: viewModel.selectedImage),
                        isActive: $viewModel.navigateToEditor
                    ) {
                        EmptyView()
                    }
                    // 跳转拼图
                    NavigationLink(
                        destination: CollageMakerView(),
                        isActive: $viewModel.navigateToCollage
                    ) {
                        EmptyView()
                    }
                }
            )
            
            // 弹窗警告 (绑定到 ViewModel)
            .alert(isPresented: $viewModel.showSourceErrorAlert) {
                Alert(
                    title: Text("功能不可用"),
                    message: Text(viewModel.errorMessage),
                    dismissButton: .default(Text("好"))
                )
            }
            
            // 相册选择器 (绑定到 ViewModel)
            .sheet(isPresented: $viewModel.showImagePicker) {
                ImagePickerWrapper(
                    sourceType: .photoLibrary,
                    selectedImage: $viewModel.selectedImage
                ) {
                    viewModel.onImagePicked()
                }
            }
            // 相机全屏 (绑定到 ViewModel)
            .fullScreenCover(isPresented: $viewModel.showCamera) {
                ImagePickerWrapper(
                    sourceType: .camera,
                    selectedImage: $viewModel.selectedImage
                ) {
                    viewModel.onImagePicked()
                }
                .ignoresSafeArea()
            }
        }
        .onAppear {
            viewModel.onAppear()
        }
    }
}

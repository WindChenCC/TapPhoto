import SwiftUI

struct HomeView: View {
    // 获取系统当前的颜色模式 (Light/Dark)
    @Environment(\.colorScheme) var colorScheme
    
    // 状态管理
    @State private var showImagePicker = false
    @State private var showCamera = false
    @State private var selectedImage: UIImage?
    
    // 错误提示状态
    @State private var showSourceErrorAlert = false
    @State private var errorMessage = ""
    
    // 导航跳转状态
    @State private var navigateToEditor = false
    @State private var navigateToCollage = false
    
    let cardBlue = Color(red: 0.3, green: 0.6, blue: 0.95)
    
    let cardHeight: Double = 160
    let cardVSpacing: Double = 15
    let cardHSpacing: Double = 15
    
    var body: some View {
        NavigationView {
            ZStack {
                // Dark模式：使用纯黑
                // Light模式：使用纯白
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
                        // 图片美化 + 相机
                        HStack(spacing: cardHSpacing) {
                            // 图片美化
                            HomeCardButton(
                                title: "图片美化",
                                icon: "wand.and.stars",
                                color: cardBlue,
                                action: {
                                    // 检查相册权限/可用性
                                    if UIImagePickerController.isSourceTypeAvailable(.photoLibrary) {
                                        showImagePicker = true
                                    } else {
                                        errorMessage = "当前设备不支持访问相册"
                                        showSourceErrorAlert = true
                                    }
                                }
                            )
                            
                            // 相机
                            HomeCardButton(
                                title: "相机",
                                icon: "camera.fill",
                                color: cardBlue,
                                action: {
                                    // 检查相机可用性
                                    if UIImagePickerController.isSourceTypeAvailable(.camera) {
                                        showCamera = true
                                    } else {
                                        errorMessage = "当前设备不支持相机或相机不可用"
                                        showSourceErrorAlert = true
                                    }
                                }
                            )
                        }
                        .frame(height: cardHeight)
                        
                        // 第二排：拼图 + 更多功能
                        HStack(spacing: cardHSpacing) {
                            // 按钮 3: 拼图
                            HomeCardButton(
                                title: "拼图",
                                icon: "square.grid.2x2.fill",
                                color: cardBlue,
                                action: { navigateToCollage = true }
                            )
                            
                            // 按钮 4: 更多功能
                            HomeCardButton(
                                title: "更多功能",
                                icon: "ellipsis.circle.fill",
                                color: cardBlue,
                                action: { }
                            )
                        }
                        .frame(height: cardHeight)
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer()
                    
                    // 底部
                    Text("客户端工程训练营作业 IC-TT-Camera")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .padding(.bottom, 20)
                }
            }
            .navigationBarHidden(true)
            
            // 导航链接
            .background(
                VStack {
                    // 跳转图片编辑
                    NavigationLink(destination: EditorView(image: selectedImage), isActive: $navigateToEditor) {
                        EmptyView()
                    }
                    // 跳转拼图
                    NavigationLink(destination: CollageMakerView(), isActive: $navigateToCollage) {
                        EmptyView()
                    }
                }
            )
            
            // 弹窗警告
            .alert(isPresented: $showSourceErrorAlert) {
                Alert(
                    title: Text("功能不可用"),
                    message: Text(errorMessage),
                    dismissButton: .default(Text("好"))
                )
            }
            
            // 相册选择器
            .sheet(isPresented: $showImagePicker) {
                ImagePickerWrapper(sourceType: .photoLibrary, selectedImage: $selectedImage) {
                    navigateToEditor = true
                }
            }
            // 相机全屏
            .fullScreenCover(isPresented: $showCamera) {
                ImagePickerWrapper(sourceType: .camera, selectedImage: $selectedImage) {
                    navigateToEditor = true
                }
                .ignoresSafeArea()
            }
        }
    }
}


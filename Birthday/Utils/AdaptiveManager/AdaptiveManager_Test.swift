////
////  AdaptiveManager_Test.swift
////  Birthday
////
////  Created by luckly on 2025/8/30.
////
//
////测试缩放功能
//
//import SwiftUI
//
//struct AdaptiveManager_Test: View {
//    @State private var showDeviceInfo = true
//    @State private var scaleValue: CGFloat = 1.0
//    
//    // 自适应间距，基于缩放因子调整
//    private var adaptiveSpacing: CGFloat {
//        let baseSpacing: CGFloat = 16 // 基准间距
//        return baseSpacing * DevicebasedScaler.shared.scaleFactor
//    }
//    
//    var body: some View {
//        ScrollView {
//
//            VStack(spacing: adaptiveSpacing) {
//                // 添加顶部间距避免与导航标题重叠，使用相对于缩放的间距
//                // Spacer()
//                    // .frame(height: max(10 / scaleValue, 8))
//                
//                // 设备信息显示
//                if showDeviceInfo {
//                    DeviceInfoCard(scaleValue: $scaleValue)
//                }
//                
//                // 缩放测试区域
//                ScalingTestSection()
//                
//                // 不同尺寸元素测试
//                ElementSizeTestSection()
//                
//                // 布局测试
//                LayoutTestSection()
//                
//                // 控制按钮
//                ControlSection(showDeviceInfo: $showDeviceInfo)
//            }
//            .padding()
//        }
//        .applyBaselineDevice() // 应用缩放
//        .navigationTitle("缩放测试")
//        .navigationBarTitleDisplayMode(.inline) // 使用内联模式避免大标题占用过多空间
//        .onAppear {
//            // 获取当前缩放值用于显示
//            updateScaleValue()
//        }
//    }
//    
//    private func updateScaleValue() {
//        // 获取实际的缩放值
//        let screenWidth = UIScreen.main.bounds.width
//        let screenHeight = UIScreen.main.bounds.height
//        let baselineWidth: CGFloat = 390 // iPhone 13 基准宽度
//        let baselineHeight: CGFloat = 844 // iPhone 13 基准高度
//        
//        let widthRatio = screenWidth / baselineWidth
//        let heightRatio = screenHeight / baselineHeight
//        scaleValue = min(widthRatio, heightRatio) // 使用与AdaptiveManager相同的计算方式
//    }
//}
//
//// 设备信息卡片
//struct DeviceInfoCard: View {
//    @Binding var scaleValue: CGFloat
//    
//    var body: some View {
//        VStack(alignment: .leading, spacing: 8) {
//            Text("设备信息")
//                .font(.headline)
//                .foregroundColor(.primary)
//            
//            Group {
//                InfoRow(title: "屏幕宽度", value: "\(Int(UIScreen.main.bounds.width))pt")
//                InfoRow(title: "屏幕高度", value: "\(Int(UIScreen.main.bounds.height))pt")
//                InfoRow(title: "基准设备", value: "iPhone 13 (390×844)")
//                InfoRow(title: "精确缩放因子", value: String(format: "%.3f", scaleValue))
//                InfoRow(title: "宽度比例", value: String(format: "%.3f", UIScreen.main.bounds.width / 390))
//                InfoRow(title: "高度比例", value: String(format: "%.3f", UIScreen.main.bounds.height / 844))
//                InfoRow(title: "设备类型", value: getDeviceType())
//                InfoRow(title: "缩放状态", value: scaleValue > 1.0 ? "放大" : scaleValue < 1.0 ? "缩小" : "无缩放")
//                InfoRow(title: "内容一致性", value: "所有设备显示相同内容")
//            }
//        }
//        .padding()
//        .background(Color.gray.opacity(0.1))
//        .cornerRadius(12)
//    }
//    
//    private func getDeviceType() -> String {
//        let width = UIScreen.main.bounds.width
//        switch width {
//        case 375: return "紧凑型 (SE/mini)"
//        case 390...393: return "标准型 (iPhone 13-16)"
//        case 414...428: return "大屏型 (Plus)"
//        case 430: return "超大屏型 (Pro Max)"
//        default: return "未知设备"
//        }
//    }
//}
//
//struct InfoRow: View {
//    let title: String
//    let value: String
//    
//    var body: some View {
//        HStack {
//            Text(title + ":")
//                .font(.caption)
//                .foregroundColor(.secondary)
//            Spacer()
//            Text(value)
//                .font(.caption)
//                .fontWeight(.medium)
//        }
//    }
//}
//
//// 缩放测试区域
//struct ScalingTestSection: View {
//    var body: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            Text("缩放测试")
//                .font(.headline)
//            
//            // 文字缩放测试
//            VStack(alignment: .leading, spacing: 8) {
//                Text("标题文字 (Title)")
//                    .font(.title)
//                    .fontWeight(.bold)
//                
//                Text("正文文字 (Body Text)")
//                    .font(.body)
//                
//                Text("小字体 (Caption)")
//                    .font(.caption)
//                    .foregroundColor(.secondary)
//            }
//            
//            // 固定尺寸容器测试
//            HStack(spacing: 12) {
//                RoundedRectangle(cornerRadius: 8)
//                    .fill(Color.blue)
//                    .frame(width: 60, height: 60)
//                    .overlay(
//                        Text("60×60")
//                            .font(.caption2)
//                            .foregroundColor(.white)
//                    )
//                
//                RoundedRectangle(cornerRadius: 8)
//                    .fill(Color.green)
//                    .frame(width: 80, height: 40)
//                    .overlay(
//                        Text("80×40")
//                            .font(.caption2)
//                            .foregroundColor(.white)
//                    )
//                
//                RoundedRectangle(cornerRadius: 8)
//                    .fill(Color.orange)
//                    .frame(width: 100, height: 80)
//                    .overlay(
//                        Text("100×80")
//                            .font(.caption2)
//                            .foregroundColor(.white)
//                    )
//            }
//        }
//        .padding()
//        .background(Color.blue.opacity(0.1))
//        .cornerRadius(12)
//    }
//}
//
//// 不同尺寸元素测试
//struct ElementSizeTestSection: View {
//    var body: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            Text("元素尺寸测试")
//                .font(.headline)
//            
//            // 按钮测试
//            HStack(spacing: 12) {
//                Button("小按钮") {}
//                    .font(.caption)
//                    .padding(.horizontal, 12)
//                    .padding(.vertical, 6)
//                    .background(Color.gray.opacity(0.2))
//                    .cornerRadius(6)
//                
//                Button("中等按钮") {}
//                    .font(.body)
//                    .padding(.horizontal, 16)
//                    .padding(.vertical, 8)
//                    .background(Color.blue.opacity(0.2))
//                    .cornerRadius(8)
//                
//                Button("大按钮") {}
//                    .font(.title3)
//                    .padding(.horizontal, 20)
//                    .padding(.vertical, 10)
//                    .background(Color.green.opacity(0.2))
//                    .cornerRadius(10)
//            }
//            
//            // 图标测试
//            HStack(spacing: 16) {
//                Image(systemName: "heart.fill")
//                    .font(.system(size: 16))
//                    .foregroundColor(.red)
//                
//                Image(systemName: "star.fill")
//                    .font(.system(size: 24))
//                    .foregroundColor(.yellow)
//                
//                Image(systemName: "gear")
//                    .font(.system(size: 32))
//                    .foregroundColor(.gray)
//            }
//        }
//        .padding()
//        .background(Color.green.opacity(0.1))
//        .cornerRadius(12)
//    }
//}
//
//// 布局测试区域
//struct LayoutTestSection: View {
//    var body: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            Text("布局测试")
//                .font(.headline)
//            
//            // 网格布局测试
//            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 8) {
//                ForEach(1...9, id: \.self) { number in
//                    RoundedRectangle(cornerRadius: 6)
//                        .fill(Color.purple.opacity(0.3))
//                        .frame(height: 40)
//                        .overlay(
//                            Text("\(number)")
//                                .font(.caption)
//                                .fontWeight(.semibold)
//                        )
//                }
//            }
//            
//            // 间距测试
//            VStack(spacing: 4) {
//                Text("间距测试 - 4pt")
//                Text("间距测试 - 4pt")
//                Text("间距测试 - 4pt")
//            }
//            .font(.caption)
//            .foregroundColor(.secondary)
//        }
//        .padding()
//        .background(Color.purple.opacity(0.1))
//        .cornerRadius(12)
//    }
//}
//
//// 控制区域
//struct ControlSection: View {
//    @Binding var showDeviceInfo: Bool
//    
//    var body: some View {
//        VStack(spacing: 12) {
//            Text("测试控制")
//                .font(.headline)
//            
//            Toggle("显示设备信息", isOn: $showDeviceInfo)
//                .toggleStyle(SwitchToggleStyle())
//            
//            Text("所有设备应显示相同内容，仅尺寸按比例缩放。测试时观察元素数量和布局是否完全一致")
//                .font(.caption)
//                .foregroundColor(.secondary)
//                .multilineTextAlignment(.center)
//        }
//        .padding()
//        .background(Color.orange.opacity(0.1))
//        .cornerRadius(12)
//    }
//}
//
//struct AdaptiveManager_Test_Previews: PreviewProvider {
//    static var previews: some View {
//        NavigationView {
//            AdaptiveManager_Test()
//        }
//        .previewDevice("iPhone 14")
//        .previewDisplayName("iPhone 14 (基准)")
//        
//        NavigationView {
//            AdaptiveManager_Test()
//        }
//        .previewDevice("iPhone 14 Plus")
//        .previewDisplayName("iPhone 14 Plus")
//
//        NavigationView {
//            AdaptiveManager_Test()
//        }
//        .previewDevice("iPhone 12 mini")
//        .previewDisplayName("iPhone 12 mini")
//    }
//}

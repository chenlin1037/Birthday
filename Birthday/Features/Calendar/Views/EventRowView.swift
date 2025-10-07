import Foundation
import SwiftUI

struct EventRowView: View {
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager
    let event: BirthdayEventModel
    @State private var isPressed = false
    @State private var currentDate = Date()

    // Callbacks for edit and delete operations
    let onSave: ((BirthdayEventModel) -> Void)?
    let onDelete: ((BirthdayEventModel) -> Void)?

    // 静态日历实例，避免重复创建
    private static let calendar = Calendar.current
    
    // 定时器用于更新当前日期
    let timer = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    init(
        event: BirthdayEventModel,
        onSave: ((BirthdayEventModel) -> Void)? = nil,
        onDelete: ((BirthdayEventModel) -> Void)? = nil
    ) {
        self.event = event
        self.onSave = onSave
        self.onDelete = onDelete
    }

    var body: some View {
        NavigationLink(destination: EventDetailView(
            event: event,
            onSave: onSave,
            onDelete: onDelete
        ).environmentObject(adaptiveManager)) {
            HStack(spacing: adaptiveManager.spacing(12)) {
            // 头像或图标
            Circle()
                .fill(Color.blue.gradient)
                .frame(
                    width: adaptiveManager.spacing(40),
                    height: adaptiveManager.spacing(40)
                )
                .overlay(
                    Text(String(event.name.prefix(1)))
                        .font(.system(size: adaptiveManager.fontSize(16), weight: .semibold))
                        .foregroundColor(.white)
                )
            
            // 主要信息
            VStack(alignment: .leading, spacing: adaptiveManager.spacing(4)) {
                Text(event.name)
                    .font(.system(size: adaptiveManager.fontSize(16), weight: .medium))
                    .foregroundColor(.primary)
                
                Text(formatDate(event.birthdayDate))
                    .font(.system(size: adaptiveManager.fontSize(14)))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // 倒计时信息
            VStack(alignment: .trailing, spacing: adaptiveManager.spacing(2)) {
                Text(birthdayStatus.text)
                    .font(.system(size: adaptiveManager.fontSize(14), weight: .medium))
                    .foregroundColor(.primary)
                
                

                //显示年龄
                Text(" \(BirthdayCalculator.nextBirthdayAge(from: event.birthdayDate)) 岁")
                    .font(.system(size: adaptiveManager.fontSize(14)))
                    .foregroundColor(.primary)
            }
        }
        .padding(.vertical, adaptiveManager.spacing(12))
        .padding(.horizontal, adaptiveManager.spacing(16))
        .contentShape(Rectangle())
        }
        // 以下是原有的手势和样式，可以根据需要保留或调整
        // .simultaneousGesture(
        //     LongPressGesture(minimumDuration: 0, maximumDistance: .infinity)
        //         .onChanged { pressing in
        //             withAnimation(.easeInOut(duration: 0.1)) {
        //                 isPressed = pressing
        //             }
        //         }
        // )
        // .scaleEffect(isPressed ? 0.98 : 1.0)
        // .animation(.easeInOut(duration: 0.1), value: isPressed)
        // .buttonStyle(.plain)
        .onReceive(timer) { _ in
            // 每分钟更新一次当前日期
            currentDate = Date()
        }
        .onAppear {
            // 视图出现时更新日期
            currentDate = Date()
        }
    }
}

// MARK: - View Components




// MARK: - Computed Properties
private extension EventRowView {
    private var daysUntilBirthday: Int {
        BirthdayCalculator.daysUntilBirthday(event.birthdayDate, currentDate: currentDate)
    }
    
    private var birthdayStatus: (text: String, color: Color) {
        let status = BirthdayCalculator.birthdayStatus(for: event.birthdayDate, currentDate: currentDate)
        
        // 将字符串颜色转换为SwiftUI Color
        let color: Color = {
            switch status.color {
            case "red": return .red
            case "orange": return .orange
            case "blue": return .blue
            default: return .secondary
            }
        }()
        
        return (status.text, color)
    }

    private func formatDate(_ date: Date) -> String {
        BirthdayCalculator.formatBirthdayDate(date)
    }
    
}

// 预览
#Preview("普通生日") {
    EventRowView(
        event: testBirthdayEventModel,
        onSave: { _ in },
        onDelete: { _ in }
    )
    .padding()
    .background(Color(.systemGroupedBackground))
    .environmentObject(AdaptiveLayoutManager.shared)
}

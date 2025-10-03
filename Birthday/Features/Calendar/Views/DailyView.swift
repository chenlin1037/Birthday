import SwiftUI

struct DailyView: View {
    let date: Date
    let isInCurrentMonth: Bool
    let isToday: Bool
    let isSelected: Bool
    let events: [BirthdayEventModel]
    @AppStorage("showLunarCalendar") private var showLunar = false
    let onTapAction: () -> Void

    // 静态日历实例，优化性能
    private static let gregorian = Calendar(identifier: .gregorian)
    private static let chinese = Calendar(identifier: .chinese)

    // 状态管理
    @State private var isPressed = false

    // 适配管理器
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager

    var body: some View {
        Button(action: {
            // 优化的触觉反馈
            if isInCurrentMonth {
                let generator = UISelectionFeedbackGenerator()
                generator.selectionChanged()
            }
            onTapAction()
        }) {
            VStack(spacing: adaptiveManager.spacing(4)) {
                // 统一的日期容器（正方形）
                dateContainerView

                // 事件指示器
                eventIndicatorsView
                    .frame(height: hasEvents ? adaptiveManager.height(8) : adaptiveManager.height(4))
            }
            .adaptivePadding(.horizontal, 3)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .scaleEffect(isPressed ? 0.95 : (isSelected ? 1.02 : 1.0))
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
        .animation(.easeInOut(duration: 0.1), value: isPressed)
    }
}

// MARK: - View Components

private extension DailyView {
    /// 核心日期容器 - 统一的正方形设计
    @ViewBuilder
    var dateContainerView: some View {
        ZStack {
            // 背景形状 - 使用渐变和阴影效果
            Group {
                let shouldShowBorder = hasEvents && !isSelected && !isToday
                let shouldShowBackground = isToday || isSelected

                Circle()
                    .fill(shouldShowBackground ? containerGradient : LinearGradient(colors: [.clear], startPoint: .top, endPoint: .bottom))
                    .shadow(
                        color: shouldShowBackground ? containerBackgroundColor.opacity(0.3) : .clear,
                        radius: shouldShowBackground ? 4 : 0,
                        x: 0,
                        y: shouldShowBackground ? 2 : 0
                    )
                    .overlay(
                        Circle()
                            .stroke(
                                shouldShowBorder ? 
                                    LinearGradient(
                                        colors: [Color.blue, Color.blue.opacity(0.6)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ) : 
                                    LinearGradient(colors: [.clear], startPoint: .top, endPoint: .bottom),
                                lineWidth: shouldShowBorder ? adaptiveManager.spacing(2) : 0
                            )
                    )
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: isSelected || isToday)

            // 日期内容
            VStack(spacing: showLunar ? adaptiveManager.spacing(2) : 0) {
                // 公历日期
                gregorianDateView

                // 农历日期（仅在需要时显示）
                if showLunar {
                    lunarDateView
                }
            }
        }
        .adaptiveSize(width: 48, height: 48) // 统一的容器尺寸
    }

    @ViewBuilder
    var gregorianDateView: some View {
        Text("\(dayNumber)")
            .adaptiveFont(size: dayFontSize, weight: dayFontWeight)
            .foregroundStyle(dateTextColor)
            .animation(.easeInOut(duration: 0.2), value: isSelected)
            .animation(.easeInOut(duration: 0.2), value: isToday)
    }

    @ViewBuilder
    var lunarDateView: some View {
        Text(lunarDay)
            .adaptiveFont(size: 10, weight: .medium)
            .foregroundStyle(lunarTextColor)
            .frame(maxWidth: adaptiveManager.width(40))
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .allowsTightening(true)
            .multilineTextAlignment(.center)
    }

    @ViewBuilder
    var eventIndicatorsView: some View {
        if hasEvents {
            HStack(spacing: adaptiveManager.spacing(3)) {
                ForEach(Array(events.prefix(3).enumerated()), id: \.offset) { index, event in
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [event.color, event.color.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .adaptiveSize(width: indicatorSize, height: indicatorSize)
                        .scaleEffect(isSelected ? 1.3 : 1.0)
                        .shadow(
                            color: event.color.opacity(0.3),
                            radius: isSelected ? 2 : 1,
                            x: 0,
                            y: 1
                        )
                        .animation(
                            .spring(response: 0.4, dampingFraction: 0.7)
                                .delay(Double(index) * 0.08),
                            value: isSelected
                        )
                        .animation(
                            .spring(response: 0.3, dampingFraction: 0.8)
                                .delay(Double(index) * 0.05),
                            value: isToday
                        )
                }

                // 更多事件指示 - 改进样式
                if events.count > 3 {
                    Text("+\(events.count - 3)")
                        .adaptiveFont(size: 7, weight: .bold)
                        .foregroundStyle(.white)
                        .adaptivePadding(.horizontal, 4)
                        .adaptivePadding(.vertical, 2)
                        .background(
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [.blue, .blue.opacity(0.8)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                        )
                        .scaleEffect(isSelected ? 1.1 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSelected)
                }
            }
        } else {
            // 占位空间 - 减少高度
            Rectangle()
                .fill(.clear)
                .frame(height: adaptiveManager.height(1))
        }
    }
}

// MARK: - Computed Properties

private extension DailyView {
    var dayNumber: Int {
        Self.gregorian.component(.day, from: date)
    }

    var hasEvents: Bool {
        !events.isEmpty
    }

    var hasFestival: Bool {
        let components = Self.chinese.dateComponents([.day, .month], from: date)
        guard let day = components.day, let month = components.month else {
            return false
        }
        return ChineseLunarCalendar.festivalName(month: month, day: day) != nil
    }

    // MARK: - 自适应尺寸计算

    var dayFontSize: CGFloat {
        let baseFontSize: CGFloat = showLunar ? 16 : 20
        let selectedFontSize: CGFloat = showLunar ? 18 : 22

        return (isSelected || isToday) ? selectedFontSize : baseFontSize
    }

    var dayFontWeight: Font.Weight {
        return .bold
    }

    var indicatorSize: CGFloat {
        return hasEvents ? (isSelected ? 6 : 5) : 3
    }

    var containerBackgroundColor: Color {
        if isToday && isSelected {
            return Color.red
        } else if isToday {
            return Color.red
        } else if isSelected {
            return Color.blue
        } else {
            return .clear
        }
    }
    
    var containerGradient: LinearGradient {
        if isToday && isSelected {
            return LinearGradient(
                colors: [Color.red, Color.red.opacity(0.8)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        } else if isToday {
            return LinearGradient(
                colors: [Color.red, Color.red.opacity(0.8)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        } else if isSelected {
            return LinearGradient(
                colors: [Color.blue, Color.blue.opacity(0.8)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        } else {
            return LinearGradient(
                colors: [Color.clear, Color.clear],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    var dateTextColor: Color {
        if isToday && isSelected {
            return .white
        } else if isSelected {
            return .white
        } else if isWeekend && isInCurrentMonth {
            return .red.opacity(0.8)
        } else if isInCurrentMonth {
            return Color.primary
        } else {
            return Color(UIColor.tertiaryLabel)
        }
    }

    var lunarTextColor: Color {
        if hasFestival && !isSelected && !isToday {
            return Color.red
        } else if isToday && isSelected {
            return .white.opacity(0.8)
        } else if isSelected {
            return .white.opacity(0.8)
        } else if isInCurrentMonth {
            return Color.secondary
        } else {
            return Color(UIColor.quaternaryLabel)
        }
    }

    var lunarDay: String {
        let components = Self.chinese.dateComponents([.day, .month], from: date)
        guard let day = components.day, let month = components.month else {
            return ""
        }

        // 初一显示月份名称
        if day == 1 {
            return ChineseLunarCalendar.monthName(for: month)
        }

        // 特殊节日
        if let festival = ChineseLunarCalendar.festivalName(month: month, day: day) {
            return festival
        }

        // 其他日期显示农历日
        return ChineseLunarCalendar.dayName(for: day)
    }

    var isWeekend: Bool {
        let weekday = Self.gregorian.component(.weekday, from: date)
        return weekday == 1 || weekday == 7
    }
}

// MARK: - 增强的中文农历工具类

enum ChineseLunarCalendar {
    static func monthName(for month: Int) -> String {
        let monthNames = ["正月", "二月", "三月", "四月", "五月", "六月",
                          "七月", "八月", "九月", "十月", "冬月", "腊月"]
        return (1 ... monthNames.count).contains(month) ? monthNames[month - 1] : ""
    }

    static func dayName(for day: Int) -> String {
        let lunarDays = [
            "初一", "初二", "初三", "初四", "初五", "初六", "初七", "初八", "初九", "初十",
            "十一", "十二", "十三", "十四", "十五", "十六", "十七", "十八", "十九", "二十",
            "廿一", "廿二", "廿三", "廿四", "廿五", "廿六", "廿七", "廿八", "廿九", "三十",
        ]
        return (1 ... lunarDays.count).contains(day) ? lunarDays[day - 1] : ""
    }

    // 传统节日
    static func festivalName(month: Int, day: Int) -> String? {
        switch (month, day) {
        case (1, 1): return "春节"
        case (1, 15): return "元宵"
        case (5, 5): return "端午"
        case (7, 7): return "七夕"
        case (7, 15): return "中元"
        case (8, 15): return "中秋"
        case (9, 9): return "重阳"
        case (12, 8): return "腊八"
        case (12, 23): return "小年"
        default: return nil
        }
    }
}

// MARK: - 预览

struct DailyView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            // 显示农历 - 普通日期
            DailyView(
                date: Date(),
                isInCurrentMonth: true,
                isToday: false,
                isSelected: false,
                events: [],
                onTapAction: {}
            )
            .previewDisplayName("显示农历 - 普通")

            // 显示农历 - 今天（红色圆形背景）
            DailyView(
                date: Date(),
                isInCurrentMonth: true,
                isToday: true,
                isSelected: false,
                events: [testBirthdayEventModel],
                onTapAction: {}
            )
            .previewDisplayName("显示农历 - 今天")

            // 显示农历 - 选中状态（蓝色圆形背景）
            DailyView(
                date: Date(),
                isInCurrentMonth: true,
                isToday: false,
                isSelected: true,
                events: [testBirthdayEventModel],
                onTapAction: {}
            )
            .previewDisplayName("显示农历 - 选中")

            // 不显示农历 - 普通日期
            DailyView(
                date: Date(),
                isInCurrentMonth: true,
                isToday: false,
                isSelected: false,
                events: [],
                onTapAction: {}
            )
            .previewDisplayName("不显示农历 - 普通")

            // 不显示农历 - 今天（红色正方形背景）
            DailyView(
                date: Date(),
                isInCurrentMonth: true,
                isToday: true,
                isSelected: false,
                events: [testBirthdayEventModel],
                onTapAction: {}
            )
            .previewDisplayName("不显示农历 - 今天")

            // 不显示农历 - 选中状态（蓝色正方形背景）
            DailyView(
                date: Date(),
                isInCurrentMonth: true,
                isToday: false,
                isSelected: true,
                events: [testBirthdayEventModel],
                onTapAction: {}
            )
            .previewDisplayName("不显示农历 - 选中")
        }
        .padding()
        .background(Color(.systemGroupedBackground))
    }
}

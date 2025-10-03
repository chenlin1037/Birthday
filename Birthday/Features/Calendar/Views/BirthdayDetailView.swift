import EventKit
import Foundation
import SwiftUI

struct BirthdayDetailView: View {
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager
    let event: BirthdayEventModel

    let store: EventStore
    let onEdit: () -> Void
    let onDelete: ((BirthdayEventModel) -> Void)?

    // 静态日历实例，避免重复创建
    private static let calendar = Calendar.current
    @Environment(\.dismiss) private var dismiss

    // 状态管理
    @State private var showDeleteAlert = false
    @State private var showCalendarResult = false
    @State private var calendarMessage = ""
    @State private var headerOffset: CGFloat = 0
    @State private var showShareSheet = false
    @State private var celebrationTrigger = false
    @State private var currentDate = Date()
    
    // 定时器用于实时更新时间相关显示
    let timer = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationStack {
            mainContentView
                .navigationTitle("生日详情")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    toolbarContent
                }
                .toolbar(.hidden, for: .tabBar)
                .alert("确认删除", isPresented: $showDeleteAlert) {
                    deleteAlertButtons
                } message: {
                    deleteAlertMessage
                }
                .alert("日历操作", isPresented: $showCalendarResult) {
                    Button("好的") {}
                } message: {
                    Text(calendarMessage)
                }
                .sheet(isPresented: $showShareSheet) {
                    ShareView(event: event)
                }
                .onAppear {
                    // 初始化当前时间
                    currentDate = Date()
                    handleAppearAnimation
                }
                .onReceive(timer) { _ in
                    // 更新当前时间，刷新所有时间显示
                    currentDate = Date()
                }
        }
    }
    
    @ViewBuilder
    private var mainContentView: some View {
        ZStack {
            scrollContentView
            
            // 庆祝动画覆盖层
            if isToday && celebrationTrigger {
                CelebrationOverlayView()
                    .allowsHitTesting(false)
            }
        }
    }
    
    @ViewBuilder
    private var scrollContentView: some View {
        ScrollView {
            contentVStack
                .padding(.horizontal)
                .padding(.top, 10)
                .background(geometryReaderBackground)
        }
    }
    
    @ViewBuilder
    private var contentVStack: some View {
        LazyVStack(spacing: adaptiveManager.spacing(24)) {
            // 头像和基本信息区域 - 添加视差效果
            headerSection
                .offset(y: headerOffset * 0.2)
                .scaleEffect(1 - abs(headerOffset) / 1000)

            // 年龄和天数信息
            ageAndDaysCard
                .transition(.slide.combined(with: .opacity))

            // 特殊提醒卡片
            if isToday || isUpcoming {
                specialReminderCard
            }

            // 生日历史统计
            birthdayStatsCard

            // 备注信息
            if !event.note.isEmpty {
                noteCard
            }

            // 操作按钮区域
            actionButtonsSection

            Spacer(minLength: adaptiveManager.spacing(20))
        }
    }
    
    @ViewBuilder
    private var geometryReaderBackground: some View {
        GeometryReader { geo in
            Color.clear.onAppear {
                headerOffset = geo.frame(in: .global).minY
            }
            .onChange(of: geo.frame(in: .global).minY) { _, newValue in
                withAnimation(.easeOut(duration: 0.3)) {
                    headerOffset = newValue
                }
            }
        }
    }
    
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItemGroup(placement: .navigationBarTrailing) {
            shareButton
            editButton
            deleteButton
        }
    }
    
    @ViewBuilder
    private var shareButton: some View {
        Button(action: { showShareSheet = true }) {
            Image(systemName: "square.and.arrow.up")
                .font(.system(size: adaptiveManager.fontSize(16)))
        }
    }
    
    @ViewBuilder
    private var editButton: some View {
        Button("编辑") {
            onEdit()
        }
        .font(.system(size: adaptiveManager.fontSize(16), weight: .medium))
    }
    
    @ViewBuilder
    private var deleteButton: some View {
        Button("删除") {
            showDeleteAlert = true
        }
        .font(.system(size: adaptiveManager.fontSize(16), weight: .medium))
        .foregroundColor(.red)
    }
    
    @ViewBuilder
    private var deleteAlertButtons: some View {
        Button("取消", role: .cancel) {}
        Button("删除", role: .destructive) {
            onDelete?(event)
            dismiss()
        }
    }
    
    @ViewBuilder
    private var deleteAlertMessage: some View {
        Text("确定要删除 \(event.name) 的生日提醒吗？此操作无法撤销。")
    }
    
    private var handleAppearAnimation: Void {
        if isToday {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                celebrationTrigger = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    celebrationTrigger = false
                }
            }
        }
    }
}

// MARK: - View Components

private extension BirthdayDetailView {
    @ViewBuilder
    var headerSection: some View {
        VStack(spacing: adaptiveManager.spacing(20)) {
            // 大头像 - 增强视觉效果
            ZStack {

                Circle()
                    .fill(
                        LinearGradient(
                            colors: [event.color.opacity(0.3), event.color.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: adaptiveManager.width(80), height: adaptiveManager.width(80))
                    .overlay(
                        Circle()
                            .stroke(event.color.opacity(0.5), lineWidth: 2)
                    )

                Text(String(event.name.prefix(1)).uppercased())
                    .font(.system(size: adaptiveManager.fontSize(32), weight: .bold, design: .rounded))
                    .foregroundStyle(event.color)
                    .shadow(color: event.color.opacity(0.3), radius: 2, x: 1, y: 1)
            }
            .scaleEffect(isToday ? 1.1 : 1.0)
            .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: isToday)

            // 姓名、生日标志、生日月份和日期
            VStack(spacing: adaptiveManager.spacing(12)) {
                HStack(spacing: adaptiveManager.spacing(8)) {
                    Text(event.name)
                        .font(.system(size: adaptiveManager.fontSize(24), weight: .bold))
                        .foregroundStyle(.primary)

                    if isToday {
                        Image(systemName: "party.popper.fill")
                            .font(.system(size: adaptiveManager.fontSize(22)))
                            .foregroundStyle(event.color)
                            .symbolEffect(.bounce.up.byLayer, options: .repeating)
                    }
                }

                Label {
                    Text(formattedBirthdayDate)
                        .font(.system(size: adaptiveManager.fontSize(18), weight: .medium))
                        .foregroundStyle(.primary)
                } icon: {
                    Image(systemName: "calendar")
                        .font(.system(size: adaptiveManager.fontSize(18)))
                        .foregroundColor(event.color)
                        .symbolEffect(.pulse, options: .repeating)
                }
                .padding(.horizontal, adaptiveManager.spacing(16))
                .padding(.vertical, adaptiveManager.spacing(8))
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
            }
        }
    }

    @ViewBuilder
    var ageAndDaysCard: some View {
        VStack(alignment: .leading, spacing: adaptiveManager.spacing(20)) {
            HStack {
                Image(systemName: "hourglass")
                    .font(.system(size: adaptiveManager.fontSize(18)))
                    .foregroundStyle(event.color)
                    .symbolEffect(.variableColor, options: .repeating)

                Text(isToday ? "今日寿星" : "即将到来")
                    .font(.system(size: adaptiveManager.fontSize(20), weight: .bold))
                    .foregroundStyle(.primary)

                Spacer()

                if isToday {
                    Image(systemName: "crown.fill")
                        .font(.system(size: adaptiveManager.fontSize(18)))
                        .foregroundStyle(.yellow)
                        .symbolEffect(.bounce, options: .repeating)
                }
            }

            HStack(spacing: adaptiveManager.spacing(16)) {
                // 年龄信息 - 增强样式
                VStack(spacing: adaptiveManager.spacing(12)) {
                    if let age = calculatedAge {
                        Text("\(age)")
                            .font(.system(size: adaptiveManager.fontSize(36), weight: .heavy, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [event.color, event.color.opacity(0.7)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .monospacedDigit()
                            .contentTransition(.numericText())
                    } else {
                        Image(systemName: "questionmark")
                            .font(.system(size: adaptiveManager.fontSize(36), weight: .bold))
                            .foregroundStyle(event.color.opacity(0.7))
                    }

                    Text("岁")
                        .font(.system(size: adaptiveManager.fontSize(16), weight: .semibold))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, adaptiveManager.spacing(20))
                .background(
                    RoundedRectangle(cornerRadius: adaptiveManager.cornerRadius(16))
                        .fill(event.color.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: adaptiveManager.cornerRadius(16))
                                .stroke(event.color.opacity(0.3), lineWidth: 1)
                        )
                )

                // 天数信息 - 增强样式
                VStack(spacing: adaptiveManager.spacing(12)) {
                    Text(daysText)
                        .font(.system(size: adaptiveManager.fontSize(36), weight: .heavy, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [daysColor, daysColor.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .monospacedDigit()
                        .contentTransition(.numericText())

                    Text(daysSubtitle)
                        .font(.system(size: adaptiveManager.fontSize(16), weight: .semibold))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, adaptiveManager.spacing(20))
                .background(
                    RoundedRectangle(cornerRadius: adaptiveManager.cornerRadius(16))
                        .fill(daysColor.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: adaptiveManager.cornerRadius(16))
                                .stroke(daysColor.opacity(0.3), lineWidth: 1)
                        )
                )
            }
        }
        .padding(adaptiveManager.spacing(24))
        .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: adaptiveManager.cornerRadius(16)))
    }

    @ViewBuilder
    var specialReminderCard: some View {
        VStack(alignment: .leading, spacing: adaptiveManager.spacing(16)) {
            HStack {
                Image(systemName: isToday ? "sparkles" : "bell.fill")
                    .font(.system(size: adaptiveManager.fontSize(16)))
                    .foregroundStyle(isToday ? .yellow : .orange)
                    .symbolEffect(.bounce, options: .repeating)

                Text(isToday ? "🎉 生日快乐！" : "⏰ 即将到来")
                    .font(.system(size: adaptiveManager.fontSize(18), weight: .bold))
                    .foregroundStyle(.primary)

                Spacer()
            }

            Text(specialReminderText)
                .font(.system(size: adaptiveManager.fontSize(16)))
                .foregroundStyle(.secondary)
                .lineLimit(nil)
        }
        .padding(adaptiveManager.spacing(20))
        .background(
            RoundedRectangle(cornerRadius: adaptiveManager.cornerRadius(16))
                .fill(isToday ? Color.yellow : Color.orange)
                .overlay(
                    RoundedRectangle(cornerRadius: adaptiveManager.cornerRadius(16))
                        .stroke(isToday ? Color.yellow : Color.orange, lineWidth: 1)
                )
        )
        

    }

    @ViewBuilder
    var birthdayStatsCard: some View {
        VStack(alignment: .leading, spacing: adaptiveManager.spacing(20)) {
            HStack {
                Image(systemName: "chart.bar.fill")
                    .font(.system(size: adaptiveManager.fontSize(16)))
                    .foregroundStyle(event.color)

                Text("生日统计")
                    .font(.system(size: adaptiveManager.fontSize(18), weight: .bold))
                    .foregroundStyle(.primary)

                Spacer()
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: adaptiveManager.spacing(16)) {
                StatItemView(
                    icon: "calendar.circle",
                    title: "星座",
                    value: zodiacSign,
                    color: event.color
                )

                StatItemView(
                    icon: "sun.max.fill",
                    title: "已度过",
                    value: "\(daysSinceBirth) 天",
                    color: .blue
                )

                StatItemView(
                    icon: "gift.fill",
                    title: "庆祝次数",
                    value: "\(calculatedAge ?? 0) 次",
                    color: .green
                )

                StatItemView(
                    icon: "clock.fill",
                    title: "下次生日",
                    value: nextBirthdayDate,
                    color: .purple
                )
            }
        }
        .padding(adaptiveManager.spacing(24))
        .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: adaptiveManager.cornerRadius(16)))
    }

    @ViewBuilder
    var noteCard: some View {
        VStack(alignment: .leading, spacing: adaptiveManager.spacing(8)) {
            HStack {
                Image(systemName: "note.text")
                    .font(.system(size: adaptiveManager.fontSize(16)))
                    .foregroundStyle(event.color)

                Text("备注")
                    .font(.system(size: adaptiveManager.fontSize(18), weight: .bold))
                    .foregroundStyle(.primary)

                Spacer()
            }

            Text(event.note)
                .font(.system(size: adaptiveManager.fontSize(16), weight: .regular))
                .foregroundStyle(.primary)
                .lineLimit(3...6)
                .multilineTextAlignment(.leading)
                .padding(adaptiveManager.spacing(16))
                // .background(Color.white.opacity(0.8))
                .clipShape(RoundedRectangle(cornerRadius: adaptiveManager.cornerRadius(12)))
        }
        .padding(adaptiveManager.spacing(20))
        // .background(
        //     RoundedRectangle(cornerRadius: adaptiveManager.cornerRadius(16))
        //         .fill(.ultraThinMaterial)
        //         .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
        // )
        .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: adaptiveManager.cornerRadius(16)))
    }

    @ViewBuilder
    var actionButtonsSection: some View {
        VStack(spacing: adaptiveManager.spacing(16)) {
            // 添加到日历按钮
            Button(action: addToCalendar) {
                HStack(spacing: adaptiveManager.spacing(12)) {
                    Image(systemName: "calendar.badge.plus")
                        .font(.system(size: adaptiveManager.fontSize(18)))

                    Text("添加到系统日历")
                        .font(.system(size: adaptiveManager.fontSize(18), weight: .semibold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, adaptiveManager.spacing(16))
                .background(
                    RoundedRectangle(cornerRadius: adaptiveManager.cornerRadius(12))
                        .fill(
                            LinearGradient(
                                colors: [event.color, event.color.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                )
            }
            .buttonStyle(.plain)
            .shadow(color: event.color.opacity(0.3), radius: 5, x: 0, y: 2)

            // 发送祝福按钮
            Button(action: sendWishes) {
                HStack(spacing: adaptiveManager.spacing(12)) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: adaptiveManager.fontSize(18)))

                    Text("发送生日祝福")
                        .font(.system(size: adaptiveManager.fontSize(18), weight: .semibold))
                }
                .foregroundStyle(.pink) // 改为粉红色
                .frame(maxWidth: .infinity)
                .padding(.vertical, adaptiveManager.spacing(16))
                .background(
                    RoundedRectangle(cornerRadius: adaptiveManager.cornerRadius(12))
                        .fill(Color.pink.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: adaptiveManager.cornerRadius(12))
                                .stroke(Color.pink.opacity(0.5), lineWidth: 1)
                        )
                )
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - 统计项视图

struct StatItemView: View {
    let icon: String
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundStyle(color)

            Text(value)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)
                .lineLimit(1)

            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - 庆祝动画覆盖层

struct CelebrationOverlayView: View {
    @State private var animationTrigger = false

    var body: some View {
        ZStack {
            ForEach(0 ..< 30, id: \.self) { _ in
                ConfettiPiece()
                    .offset(
                        x: CGFloat.random(in: -200 ... 200),
                        y: animationTrigger ? 800 : -100
                    )
                    .opacity(animationTrigger ? 0 : 1)
                    .animation(
                        .easeIn(duration: Double.random(in: 2 ... 4))
                            .delay(Double.random(in: 0 ... 1)),
                        value: animationTrigger
                    )
            }
        }
        .onAppear {
            animationTrigger = true
        }
    }
}

struct ConfettiPiece: View {
    private let colors: [Color] = [.red, .blue, .green, .yellow, .purple, .orange, .pink]
    private let size = CGFloat.random(in: 8 ... 16)

    var body: some View {
        RoundedRectangle(cornerRadius: 2)
            .fill(colors.randomElement() ?? .blue)
            .frame(width: size, height: size)
            .rotationEffect(.degrees(Double.random(in: 0 ... 360)))
    }
}

// MARK: - 分享视图

struct ShareView: UIViewControllerRepresentable {
    let event: BirthdayEventModel

    func makeUIViewController(context _: Context) -> UIActivityViewController {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.locale = Locale(identifier: "zh_CN")

        let shareText = """
        🎂 \(event.name) 的生日信息
        📅 生日日期：\(formatter.string(from: event.birthdayDate))
        🎉 即将到来！
        """

        let activityController = UIActivityViewController(
            activityItems: [shareText],
            applicationActivities: nil
        )

        return activityController
    }

    func updateUIViewController(_: UIActivityViewController, context _: Context) {}
}

// MARK: - Computed Properties

private extension BirthdayDetailView {

    private var daysUntilBirthday: Int {
        BirthdayCalculator.daysUntilBirthday(event.birthdayDate, currentDate: currentDate)
    }


    var isToday: Bool {
        daysUntilBirthday == 0
    }

    var isUpcoming: Bool {
        daysUntilBirthday <= 7 && daysUntilBirthday > 0
    }

    var formattedBirthdayDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日"
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: event.birthdayDate)
    }

    var calculatedAge: Int? {
        let calendar = Self.calendar
        let today = currentDate
        let birthday = event.birthdayDate

        guard let birthYear = calendar.dateComponents([.year], from: birthday).year else {
            return nil
        }

        let currentYear = calendar.component(.year, from: today)
        guard birthYear > 1900, birthYear <= currentYear else { return nil }

        let ageComponents = calendar.dateComponents([.year], from: birthday, to: today)

        if let age = ageComponents.year, age >= 0 {
            // 如果今年生日还没过，年龄要加1（即将到达的年龄）
            if daysUntilBirthday > 0 {
                return age + 1
            }
            return age
        }

        return nil
    }

    var daysText: String {
        if isToday {
            return "0"
        } else {
            return "\(daysUntilBirthday)"
        }
    }

    var daysSubtitle: String {
        if isToday {
            return "今天！"
        } else if daysUntilBirthday == 1 {
            return "明天"
        } else {
            return "天后"
        }
    }

    var daysColor: Color {
        switch daysUntilBirthday {
        case 0:
            return .yellow
        case 1 ... 3:
            return .red
        case 4 ... 7:
            return .orange
        default:
            return .blue
        }
    }

    var specialReminderText: String {
        if isToday {
            return "今天是 \(event.name) 的生日！别忘了送上你的祝福哦～"
        } else if daysUntilBirthday <= 3 {
            return "\(event.name) 的生日就在 \(daysUntilBirthday) 天后，准备好惊喜了吗？"
        } else {
            return "\(event.name) 的生日还有 \(daysUntilBirthday) 天，提前准备礼物吧！"
        }
    }

    var zodiacSign: String {
        let month = Calendar.current.component(.month, from: event.birthdayDate)
        let day = Calendar.current.component(.day, from: event.birthdayDate)

        switch (month, day) {
        case (3, 21 ... 31), (4, 1 ... 19): return "白羊座"
        case (4, 20 ... 30), (5, 1 ... 20): return "金牛座"
        case (5, 21 ... 31), (6, 1 ... 20): return "双子座"
        case (6, 21 ... 30), (7, 1 ... 22): return "巨蟹座"
        case (7, 23 ... 31), (8, 1 ... 22): return "狮子座"
        case (8, 23 ... 31), (9, 1 ... 22): return "处女座"
        case (9, 23 ... 30), (10, 1 ... 22): return "天秤座"
        case (10, 23 ... 31), (11, 1 ... 21): return "天蝎座"
        case (11, 22 ... 30), (12, 1 ... 21): return "射手座"
        case (12, 22 ... 31), (1, 1 ... 19): return "摩羯座"
        case (1, 20 ... 31), (2, 1 ... 18): return "水瓶座"
        case (2, 19 ... 29), (3, 1 ... 20): return "双鱼座"
        default: return "未知"
        }
    }

    var daysSinceBirth: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: event.birthdayDate, to: currentDate)
        return components.day ?? 0
    }

    var nextBirthdayDate: String {
        let calendar = Calendar.current
        let today = currentDate
        var components = calendar.dateComponents([.month, .day], from: event.birthdayDate)
        components.year = calendar.component(.year, from: today)

        guard let birthdayThisYear = calendar.date(from: components) else { return "未知" }

        if birthdayThisYear >= today {
            let formatter = DateFormatter()
            formatter.dateFormat = "M月d日"
            return formatter.string(from: birthdayThisYear)
        } else {
            components.year! += 1
            guard let birthdayNextYear = calendar.date(from: components) else { return "未知" }
            let formatter = DateFormatter()
            formatter.dateFormat = "M月d日"
            return formatter.string(from: birthdayNextYear)
        }
    }
}

// MARK: - Actions

private extension BirthdayDetailView {
    func addToCalendar() {
        let eventStore = EKEventStore()
        let status = EKEventStore.authorizationStatus(for: .event)

        switch status {
        case .authorized:
            // 权限已授予，直接添加事件
            addEvent(to: eventStore)
        case .notDetermined:
            // 尚未请求权限，现在请求
            eventStore.requestFullAccessToEvents { granted, error in
                DispatchQueue.main.async {
                    if granted, error == nil {
                        self.addEvent(to: eventStore)
                    } else {
                        self.calendarMessage = "无法访问日历，请在系统“设置”中允许本应用访问日历权限"
                        self.showCalendarResult = true
                    }
                }
            }
        case .denied, .restricted:
            // 权限被拒绝或受限，提示用户去设置
            calendarMessage = "无法访问日历，请在系统“设置”中允许本应用访问日历权限"
            showCalendarResult = true
        case .fullAccess:
            addEvent(to: eventStore)
        case .writeOnly:
            addEvent(to: eventStore)
        @unknown default:
            // 处理未来可能出现的未知状态
            calendarMessage = "未知的日历访问状态"
            showCalendarResult = true
        }
    }

    private func addEvent(to eventStore: EKEventStore) {
        let calendarEvent = EKEvent(eventStore: eventStore)
        calendarEvent.title = "\(event.name) 的生日"
        calendarEvent.notes = event.note.isEmpty ? "生日提醒" : event.note

        // 设置为全天事件
        calendarEvent.isAllDay = true
        calendarEvent.startDate = event.birthdayDate
        calendarEvent.endDate = event.birthdayDate

        // 设置每年重复
        let recurrenceRule = EKRecurrenceRule(
            recurrenceWith: .yearly,
            interval: 1,
            end: nil
        )
        calendarEvent.recurrenceRules = [recurrenceRule]

        // 添加提醒（生日当天和前一天）
        calendarEvent.addAlarm(EKAlarm(relativeOffset: 0)) // 当天
        calendarEvent.addAlarm(EKAlarm(relativeOffset: -86400)) // 前一天 (24 * 60 * 60)

        // 使用默认日历
        calendarEvent.calendar = eventStore.defaultCalendarForNewEvents

        do {
            try eventStore.save(calendarEvent, span: .futureEvents)
            calendarMessage = "已成功添加到系统日历！"
        } catch {
            calendarMessage = "添加到日历失败：\(error.localizedDescription)"
        }
        showCalendarResult = true
    }

    func sendWishes() {
        // 这里可以集成短信、微信等分享功能
        let wishesText = "🎂 祝 \(event.name) 生日快乐！🎉"

        if let url = URL(string: "sms:&body=\(wishesText.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")") {
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
            }
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationView {
        BirthdayDetailView(
            event: testBirthdayEventModel,
            store: EventStore(),
            onEdit: {},
            onDelete: { _ in }
        )
        .environmentObject(AdaptiveLayoutManager.shared)
    }
}

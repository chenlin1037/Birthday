import EventKit
import Foundation
import SwiftUI

struct BirthdayDetailView: View {
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager
    let event: BirthdayEventModel
    let store: EventStore
    let onDelete: ((BirthdayEventModel) -> Void)?
    let onSave: ((BirthdayEventModel) -> Void)?

    private static let calendar = Calendar.current
    @Environment(\.dismiss) private var dismiss

    @State private var navigateToEditView = false
    @State private var showDeleteAlert = false
    @State private var showCalendarResult = false
    @State private var calendarMessage = ""
    @State private var showShareSheet = false
    @State private var currentDate = Date()

    let timer = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationStack {
            ZStack {
                ScrollView {
                    VStack(spacing: adaptiveManager.spacing(20)) {
                        // 头像和姓名
                        headerSection

                        // 生日信息卡片
                        birthdayInfoCard


                        // 添加底部间距，为悬浮按钮留出空间
                        Spacer(minLength: adaptiveManager.spacing(100))
                    }
                    .padding(.horizontal, adaptiveManager.spacing(16))
                    .padding(.top, adaptiveManager.spacing(20))
                }
                .background(Color(.systemGroupedBackground))

                // 悬浮的操作按钮
                VStack {
                    Spacer()
                    actionButtons
                        .padding(.horizontal, adaptiveManager.spacing(16))
                        .padding(.bottom, adaptiveManager.spacing(20))
                }
            }
            .navigationTitle("生日详情")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button(action: { showShareSheet = true }) {
                            Label("分享", systemImage: "square.and.arrow.up")
                        }

                        Button(action: { navigateToEditView = true }) {
                            Label("编辑", systemImage: "pencil")
                        }

                        Button(role: .destructive, action: { showDeleteAlert = true }) {
                            Label("删除", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.system(size: adaptiveManager.fontSize(18)))
                    }
                }
            }
            .toolbar(.hidden, for: .tabBar)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        dismiss()
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .medium))
                        }
                        .foregroundColor(.blue) // 自定义颜色，可以改为你想要的颜色
                    }
                }
            }
            .alert("确认删除", isPresented: $showDeleteAlert) {
                Button("取消", role: .cancel) {}
                Button("删除", role: .destructive) {
                    onDelete?(event)
                    dismiss()
                }
            } message: {
                Text("确定要删除 \(event.name) 的生日提醒吗？")
            }
            .alert("提示", isPresented: $showCalendarResult) {
                Button("好的") {}
            } message: {
                Text(calendarMessage)
            }
            .sheet(isPresented: $showShareSheet) {
                ShareView(event: event)
            }
            .onAppear {
                currentDate = Date()
            }
            .onReceive(timer) { _ in
                currentDate = Date()
            }
        }
        .navigationDestination(isPresented: $navigateToEditView) {
            if let onSave = onSave {
                BirthdayEditView(event: event, onSave: onSave)
            }
        }
    }
}

// MARK: - View Components

private extension BirthdayDetailView {
    @ViewBuilder
    var headerSection: some View {
        VStack(spacing: adaptiveManager.spacing(16)) {
            // 头像
            ZStack {
                Circle()
                    .fill(Color.blue.gradient)
                    .frame(width: adaptiveManager.width(80), height: adaptiveManager.width(80))

                Text(String(event.name.prefix(1)).uppercased())
                    .font(.system(size: adaptiveManager.fontSize(32), weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }

            // 姓名
            HStack(spacing: adaptiveManager.spacing(8)) {
                Text(event.name)
                    .font(.system(size: adaptiveManager.fontSize(28), weight: .bold))
                    .foregroundStyle(.primary)

                if isToday {
                    Image(systemName: "party.popper.fill")
                        .font(.system(size: adaptiveManager.fontSize(22)))
                        .foregroundStyle(event.color)
                }
            }
        }
    }

    @ViewBuilder
    var birthdayInfoCard: some View {
        VStack(spacing: 0) {
            HStack(spacing: adaptiveManager.spacing(12)) {
                Image(systemName: "calendar")
                    .font(.system(size: adaptiveManager.fontSize(16)))
                    .foregroundStyle(event.color)
                    .frame(width: adaptiveManager.spacing(24))

                Text("生日")
                    .font(.system(size: adaptiveManager.fontSize(15)))
                    .foregroundStyle(.secondary)
                    .frame(width: adaptiveManager.spacing(50), alignment: .leading)

                Text(formattedBirthdayDate)
                    .font(.system(size: adaptiveManager.fontSize(16)))
                    .foregroundStyle(.primary)

                Spacer()
            }
            .padding(.horizontal, adaptiveManager.spacing(16))
            .padding(.vertical, adaptiveManager.spacing(14))

            Divider()
                .padding(.leading, adaptiveManager.spacing(16))

            HStack(spacing: adaptiveManager.spacing(12)) {
                Image(systemName: "sparkles")
                    .font(.system(size: adaptiveManager.fontSize(16)))
                    .foregroundStyle(event.color)
                    .frame(width: adaptiveManager.spacing(24))

                Text("星座")
                    .font(.system(size: adaptiveManager.fontSize(15)))
                    .foregroundStyle(.secondary)
                    .frame(width: adaptiveManager.spacing(50), alignment: .leading)

                Text(zodiacSign)
                    .font(.system(size: adaptiveManager.fontSize(16)))
                    .foregroundStyle(.primary)

                Spacer()
            }
            .padding(.horizontal, adaptiveManager.spacing(16))
            .padding(.vertical, adaptiveManager.spacing(14))

            Divider()
                .padding(.leading, adaptiveManager.spacing(16))

            // 备注（如果有）
            if !event.note.isEmpty {
                noteCard
            }
        }
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 2)
    }

    @ViewBuilder
    var ageCountdownCard: some View {
        HStack(spacing: adaptiveManager.spacing(12)) {
            // 年龄
            VStack(spacing: adaptiveManager.spacing(8)) {
                if let age = calculatedAge {
                    Text("\(age)")
                        .font(.system(size: adaptiveManager.fontSize(40), weight: .bold, design: .rounded))
                        .foregroundStyle(event.color)
                        .monospacedDigit()
                } else {
                    Image(systemName: "questionmark")
                        .font(.system(size: adaptiveManager.fontSize(32)))
                        .foregroundStyle(event.color.opacity(0.6))
                }

                Text("岁")
                    .font(.system(size: adaptiveManager.fontSize(14)))
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, adaptiveManager.spacing(24))
            .background(event.color.opacity(0.1))
            .cornerRadius(12)

            // 倒计时
            VStack(spacing: adaptiveManager.spacing(8)) {
                Text(daysText)
                    .font(.system(size: adaptiveManager.fontSize(40), weight: .bold, design: .rounded))
                    .foregroundStyle(daysColor)
                    .monospacedDigit()

                Text(daysSubtitle)
                    .font(.system(size: adaptiveManager.fontSize(14)))
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, adaptiveManager.spacing(24))
            .background(daysColor.opacity(0.1))
            .cornerRadius(12)
        }
    }

    @ViewBuilder
    var noteCard: some View {
        VStack(alignment: .leading, spacing: adaptiveManager.spacing(12)) {
            HStack(spacing: adaptiveManager.spacing(8)) {
                Image(systemName: "note.text")
                    .font(.system(size: adaptiveManager.fontSize(16)))
                    .foregroundStyle(event.color)

                Text("备注")
                    .font(.system(size: adaptiveManager.fontSize(15)))
                    .foregroundStyle(.secondary)
            }

            Text(event.note)
                .font(.system(size: adaptiveManager.fontSize(15)))
                .foregroundStyle(.primary)
                .lineLimit(nil)
                .multilineTextAlignment(.leading)
        }
        .padding(adaptiveManager.spacing(16))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 2)
    }

    @ViewBuilder
    var actionButtons: some View {
        VStack(spacing: 0) {
            // Tab 选择器样式的操作按钮
            HStack(spacing: 0) {
                // 添加到日历 Tab
                Button(action: addToCalendar) {
                    VStack(spacing: adaptiveManager.spacing(8)) {
                        Image(systemName: "calendar.badge.plus")
                            .font(.system(size: adaptiveManager.fontSize(20)))
                            .foregroundStyle(Color.primary)

                        Text("添加到日历")
                            .font(.system(size: adaptiveManager.fontSize(12), weight: .medium))
                            .foregroundStyle(Color.primary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, adaptiveManager.spacing(16))
                    // .background(Color(.systemBackground))
                }
                .buttonStyle(.plain)

                // 分割线
                Rectangle()
                    .fill(Color(.systemGray4))
                    .frame(width: 1)
                    .padding(.vertical, adaptiveManager.spacing(8))

                // 时间胶囊
                Button(action: ToTimeCapsule) {
                    VStack(spacing: adaptiveManager.spacing(8)) {
                        Image(systemName: "capsule")
                            .font(.system(size: adaptiveManager.fontSize(20)))
                            .foregroundStyle(Color.primary)

                        Text("时间胶囊")
                            .font(.system(size: adaptiveManager.fontSize(12), weight: .medium))
                            .foregroundStyle(Color.primary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, adaptiveManager.spacing(16))
                    // .background(Color(.systemBackground))
                }
                .buttonStyle(.plain)

                Rectangle()
                    .fill(Color(.systemGray4))
                    .frame(width: 1)
                    .padding(.vertical, adaptiveManager.spacing(8))

                // 发送祝福 Tab
                Button(action: sendWishes) {
                    VStack(spacing: adaptiveManager.spacing(8)) {
                        Image(systemName: "heart.fill")
                            .font(.system(size: adaptiveManager.fontSize(20)))
                            .foregroundStyle(Color.primary)

                        Text("发送祝福")
                            .font(.system(size: adaptiveManager.fontSize(12), weight: .medium))
                            .foregroundStyle(Color.primary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, adaptiveManager.spacing(16))
                    // .background(Color(.systemBackground))
                }
                .buttonStyle(.plain)
            }
            // 最大高度
            .frame(maxHeight: adaptiveManager.spacing(80))
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 2)
        }
    }
}

// MARK: - Share View

struct ShareView: UIViewControllerRepresentable {
    let event: BirthdayEventModel

    func makeUIViewController(context _: Context) -> UIActivityViewController {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.locale = Locale(identifier: "zh_CN")

        let shareText = """
        🎂 \(event.name) 的生日
        📅 \(formatter.string(from: event.birthdayDate))
        """

        return UIActivityViewController(
            activityItems: [shareText],
            applicationActivities: nil
        )
    }

    func updateUIViewController(_: UIActivityViewController, context _: Context) {}
}

// MARK: - Computed Properties

private extension BirthdayDetailView {
    var daysUntilBirthday: Int {
        BirthdayCalculator.daysUntilBirthday(event.birthdayDate, currentDate: currentDate)
    }

    var isToday: Bool {
        daysUntilBirthday == 0
    }

    var formattedBirthdayDate: String {
        let calendar = Self.calendar
        let year = calendar.component(.year, from: event.birthdayDate)
        let month = calendar.component(.month, from: event.birthdayDate)
        let day = calendar.component(.day, from: event.birthdayDate)
        return "\(year)年\(month)月\(day)日"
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
            if daysUntilBirthday > 0 {
                return age + 1
            }
            return age
        }

        return nil
    }

    var daysText: String {
        isToday ? "今天" : "\(daysUntilBirthday)"
    }

    var daysSubtitle: String {
        if isToday {
            return "生日快乐"
        } else if daysUntilBirthday == 1 {
            return "明天"
        } else {
            return "天后"
        }
    }

    var daysColor: Color {
        switch daysUntilBirthday {
        case 0:
            return .orange
        case 1 ... 7:
            return .red
        default:
            return .blue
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
}

// MARK: - Actions

private extension BirthdayDetailView {
    func addToCalendar() {
        let eventStore = EKEventStore()
        let status = EKEventStore.authorizationStatus(for: .event)

        switch status {
        case .authorized, .fullAccess, .writeOnly:
            addEvent(to: eventStore)
        case .notDetermined:
            eventStore.requestFullAccessToEvents { granted, error in
                DispatchQueue.main.async {
                    if granted, error == nil {
                        self.addEvent(to: eventStore)
                    } else {
                        self.calendarMessage = "无法访问日历，请在系统设置中允许访问权限"
                        self.showCalendarResult = true
                    }
                }
            }
        case .denied, .restricted:
            calendarMessage = "无法访问日历，请在系统设置中允许访问权限"
            showCalendarResult = true
        @unknown default:
            calendarMessage = "未知的日历访问状态"
            showCalendarResult = true
        }
    }

    private func addEvent(to eventStore: EKEventStore) {
        let calendarEvent = EKEvent(eventStore: eventStore)
        calendarEvent.title = "\(event.name) 的生日"
        calendarEvent.notes = event.note.isEmpty ? "生日提醒" : event.note
        calendarEvent.isAllDay = true
        calendarEvent.startDate = event.birthdayDate
        calendarEvent.endDate = event.birthdayDate

        let recurrenceRule = EKRecurrenceRule(
            recurrenceWith: .yearly,
            interval: 1,
            end: nil
        )
        calendarEvent.recurrenceRules = [recurrenceRule]
        calendarEvent.addAlarm(EKAlarm(relativeOffset: 0))
        calendarEvent.addAlarm(EKAlarm(relativeOffset: -86400))
        calendarEvent.calendar = eventStore.defaultCalendarForNewEvents

        do {
            try eventStore.save(calendarEvent, span: .futureEvents)
            calendarMessage = "已成功添加到系统日历"
        } catch {
            calendarMessage = "添加失败：\(error.localizedDescription)"
        }
        showCalendarResult = true
    }

    func sendWishes() {
        let wishesText = "🎂 祝 \(event.name) 生日快乐！🎉"
        if let url = URL(string: "sms:&body=\(wishesText.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")") {
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
            }
        }
    }

    func ToTimeCapsule() {
        ///
    }
}

// MARK: - Preview

#Preview {
    NavigationView {
        BirthdayDetailView(
            event: testBirthdayEventModel,
            store: EventStore(),
            onDelete: { _ in },
            onSave: { _ in }
        )
        .environmentObject(AdaptiveLayoutManager.shared)
    }
}

import Foundation
import SwiftUI
import UserNotifications

struct BirthdayEditView: View {
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager
    @Environment(\.dismiss) private var dismiss

    let event: BirthdayEventModel
    let onSave: (BirthdayEventModel) -> Void

    // Edit mode states
    @State private var editedName: String = ""
    @State private var editedBirthdayDate: Date = .init()
    @State private var editedNote: String = ""
    @State private var showingSaveError = false
    @State private var saveErrorMessage = ""

    @State private var pickerYear: Int = 2000
    @State private var pickerMonth: Int = 1
    @State private var pickerDay: Int = 1
    @State private var showingDatePicker = false

    // 通知设置相关状态
    @State private var enableNotification: Bool = true
    @State private var notificationTime: Date = {
        let calendar = Calendar.current
        return calendar.date(from: DateComponents(hour: 9, minute: 0)) ?? Date()
    }()
    @State private var enableAdvanceNotification: Bool = false
    @State private var advanceNotificationDays: Int = 1
    @State private var enableSound: Bool = true
    @State private var showingNotificationTimePicker = false
    @State private var showingAdvanceDaysPicker = false

    // 通知管理器将在需要时直接使用 NotificationManager.shared

    let advanceDaysOptions = [1, 3, 7, 14, 30]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: adaptiveManager.spacing(24)) {
                    // 头像预览区域
                    headerPreviewSection

                    // 编辑表单
                    editingForm
                }
                .padding(.horizontal)
                .padding(.top, 0)
            }
            .background(Color(.systemGroupedBackground))
            .onAppear {
                // 设置初始值
                editedName = event.name
                editedBirthdayDate = event.birthdayDate
                editedNote = event.note

                // 设置日期选择器的初始值
                let calendar = Calendar.current
                pickerYear = calendar.component(.year, from: event.birthdayDate)
                pickerMonth = calendar.component(.month, from: event.birthdayDate)
                pickerDay = calendar.component(.day, from: event.birthdayDate)
                
                // 设置通知设置的初始值
                enableNotification = event.hasCustomNotification ? event.customNotificationEnabled : true
                if let customTime = event.customNotificationTime {
                    notificationTime = customTime
                }
                enableAdvanceNotification = event.customAdvanceNotification
                if let customDays = event.customAdvanceNotificationDays {
                    advanceNotificationDays = customDays
                }
                enableSound = event.customEnableSound
            }
            .alert("error.save_failed", isPresented: $showingSaveError) {
                Button("common.ok", role: .cancel) {}
            } message: {
                Text(saveErrorMessage)
            }
            .navigationTitle("编辑生日")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("common.cancel") {
                        cancelEditing()
                    }
                    .font(.system(size: adaptiveManager.fontSize(16), weight: .medium))
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("common.save") {
                        saveChanges()
                    }
                    .font(.system(size: adaptiveManager.fontSize(16), weight: .semibold))
                    .disabled(!isValidInput)
                }
            }
        }
        .toolbar(.hidden, for: .tabBar)
        .sheet(isPresented: $showingDatePicker) {
            DatePickerView(
                selectedDate: $editedBirthdayDate,
                pickerYear: $pickerYear,
                pickerMonth: $pickerMonth,
                pickerDay: $pickerDay,
                showingDatePicker: $showingDatePicker
            )
            .presentationDetents([.fraction(0.5)])
        }
        .sheet(isPresented: $showingNotificationTimePicker) {
            notificationTimePickerSheet
        }
        .sheet(isPresented: $showingAdvanceDaysPicker) {
            advanceDaysPickerSheet
        }
    }
}

// MARK: - View Components

private extension BirthdayEditView {
    @ViewBuilder
    var headerPreviewSection: some View {
        VStack(spacing: adaptiveManager.spacing(16)) {
            // 预览头像
            ZStack {
                Circle()
                    .fill(Color.blue.gradient)
                    .frame(width: adaptiveManager.width(80), height: adaptiveManager.height(80))

                Text(String(editedName.isEmpty ? "?" : editedName.prefix(1)).uppercased())
                    .font(.system(size: adaptiveManager.fontSize(32), weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
        }
    }

    @ViewBuilder
    var editnameRow: some View {
        HStack(spacing: adaptiveManager.spacing(12)) {
            Text("姓名")
                .font(.system(size: adaptiveManager.fontSize(16)))
                .foregroundColor(.primary)
                .frame(width: adaptiveManager.spacing(50), alignment: .leading)

            TextField("请输入", text: $editedName)
                .font(.system(size: adaptiveManager.fontSize(16)))
                .autocapitalization(.words)
                .disableAutocorrection(true)
        }
        .padding(.horizontal, adaptiveManager.spacing(16))
        .padding(.vertical, adaptiveManager.spacing(14))
    }

    @ViewBuilder
    var editbirthdayRow: some View {
        Button(action: {
            let calendar = Calendar.current
            pickerYear = calendar.component(.year, from: editedBirthdayDate)
            pickerMonth = calendar.component(.month, from: editedBirthdayDate)
            pickerDay = calendar.component(.day, from: editedBirthdayDate)
            showingDatePicker = true
        }) {
            HStack(spacing: adaptiveManager.spacing(12)) {
                Text("生日")
                    .font(.system(size: adaptiveManager.fontSize(16)))
                    .foregroundColor(.primary)
                    .frame(width: adaptiveManager.spacing(50), alignment: .leading)

                Text(formatDate(editedBirthdayDate))
                    .font(.system(size: adaptiveManager.fontSize(16)))
                    .foregroundColor(.primary)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: adaptiveManager.fontSize(13), weight: .semibold))
                    .foregroundColor(.secondary.opacity(0.5))
            }
            .padding(.horizontal, adaptiveManager.spacing(16))
            .padding(.vertical, adaptiveManager.spacing(14))
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }

    @ViewBuilder
    var editnoteRow: some View {
        VStack(alignment: .leading, spacing: adaptiveManager.spacing(8)) {
            Text("备注")
                .font(.system(size: adaptiveManager.fontSize(16)))
                .foregroundColor(.primary)
            TextField("修改备注", text: $editedNote, axis: .vertical)
                .font(.system(size: adaptiveManager.fontSize(16)))
                .lineLimit(3 ... 8)
                .autocapitalization(.sentences)
                .padding(.top, adaptiveManager.spacing(4))
        }
        .padding(adaptiveManager.spacing(16))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 2)
    }

    // MARK: - 通知设置组件
    
    @ViewBuilder
    var birthdayReminderSetting: some View {
        VStack(spacing: 0) {
            // 标题行
            HStack {
                Image(systemName: "bell.fill")
                    .foregroundColor(.blue)
                    .font(.system(size: adaptiveManager.fontSize(17)))

                Text("生日提醒")
                    .font(.system(size: adaptiveManager.fontSize(16), weight: .semibold))

                Spacer()
            }
            .padding(.horizontal, adaptiveManager.spacing(16))
            .padding(.top, adaptiveManager.spacing(16))
            .padding(.bottom, adaptiveManager.spacing(12))

            // 启用通知开关
            VStack(spacing: 0) {
                HStack {
                    Image(systemName: "bell.badge")
                        .foregroundColor(.blue)
                        .font(.system(size: adaptiveManager.fontSize(16)))

                    VStack(alignment: .leading, spacing: adaptiveManager.spacing(4)) {
                        Text("启用提醒")
                            .font(.system(size: adaptiveManager.fontSize(16)))

                        Text("接收此生日的提醒通知")
                            .font(.system(size: adaptiveManager.fontSize(12)))
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    Toggle("", isOn: $enableNotification)
                }
                .padding(.horizontal, adaptiveManager.spacing(16))
                .padding(.vertical, adaptiveManager.spacing(12))

                if enableNotification {
                    Divider().padding(.leading, adaptiveManager.spacing(16))

                    // 通知时间设置
                    Button {
                        showingNotificationTimePicker = true
                    } label: {
                        HStack {
                            Image(systemName: "clock")
                                .foregroundColor(.green)
                                .font(.system(size: adaptiveManager.fontSize(16)))

                            VStack(alignment: .leading, spacing: adaptiveManager.spacing(4)) {
                                Text("通知时间")
                                    .font(.system(size: adaptiveManager.fontSize(16)))
                                    .foregroundColor(.primary)

                                Text(timeFormatter.string(from: notificationTime))
                                    .font(.system(size: adaptiveManager.fontSize(12)))
                                    .foregroundColor(.secondary)
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                                .font(.system(size: adaptiveManager.fontSize(12)))
                        }
                        .padding(.horizontal, adaptiveManager.spacing(16))
                        .padding(.vertical, adaptiveManager.spacing(12))
                    }
                    .buttonStyle(PlainButtonStyle())

                    Divider().padding(.leading, adaptiveManager.spacing(16))

                    // 提前提醒开关
                    HStack {
                        Image(systemName: "calendar.badge.clock")
                            .foregroundColor(.orange)
                            .font(.system(size: adaptiveManager.fontSize(16)))

                        VStack(alignment: .leading, spacing: adaptiveManager.spacing(4)) {
                            Text("提前提醒")
                                .font(.system(size: adaptiveManager.fontSize(16)))

                            Text("在生日前几天提醒")
                                .font(.system(size: adaptiveManager.fontSize(12)))
                                .foregroundColor(.secondary)
                        }

                        Spacer()

                        Toggle("", isOn: $enableAdvanceNotification)
                    }
                    .padding(.horizontal, adaptiveManager.spacing(16))
                    .padding(.vertical, adaptiveManager.spacing(12))

                    if enableAdvanceNotification {
                        Divider().padding(.leading, adaptiveManager.spacing(16))

                        // 提前天数设置
                        Button {
                            showingAdvanceDaysPicker = true
                        } label: {
                            HStack {
                                Image(systemName: "calendar.badge.clock")
                                    .foregroundColor(.purple)
                                    .font(.system(size: adaptiveManager.fontSize(16)))

                                VStack(alignment: .leading, spacing: adaptiveManager.spacing(4)) {
                                    Text("提前天数")
                                        .font(.system(size: adaptiveManager.fontSize(16)))
                                        .foregroundColor(.primary)

                                    Text("\(advanceNotificationDays) 天")
                                        .font(.system(size: adaptiveManager.fontSize(12)))
                                        .foregroundColor(.secondary)
                                }

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .foregroundColor(.secondary)
                                    .font(.system(size: adaptiveManager.fontSize(12)))
                            }
                            .padding(.horizontal, adaptiveManager.spacing(16))
                            .padding(.vertical, adaptiveManager.spacing(12))
                        }
                        .buttonStyle(PlainButtonStyle())
                    }

                    Divider().padding(.leading, adaptiveManager.spacing(16))

                    // 声音开关
                    HStack {
                        Image(systemName: "speaker.wave.2.fill")
                            .foregroundColor(.red)
                            .font(.system(size: adaptiveManager.fontSize(16)))

                        VStack(alignment: .leading, spacing: adaptiveManager.spacing(4)) {
                            Text("通知声音")
                                .font(.system(size: adaptiveManager.fontSize(16)))

                            Text("播放通知提示音")
                                .font(.system(size: adaptiveManager.fontSize(12)))
                                .foregroundColor(.secondary)
                        }

                        Spacer()

                        Toggle("", isOn: $enableSound)
                    }
                    .padding(.horizontal, adaptiveManager.spacing(16))
                    .padding(.vertical, adaptiveManager.spacing(12))
                }
            }
        }
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 2)
    }

    // MARK: - 通知时间选择器
    
    @ViewBuilder
    var notificationTimePickerSheet: some View {
        NavigationStack {
            VStack(spacing: adaptiveManager.spacing(20)) {
                DatePicker("", selection: $notificationTime, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                
                Spacer()
            }
            .padding(adaptiveManager.spacing(24))
            .navigationTitle("通知时间")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        showingNotificationTimePicker = false
                    }
                    .font(.system(size: adaptiveManager.fontSize(16)))
                    .fontWeight(.semibold)
                }
            }
        }
        .presentationDetents([.medium])
    }

    // MARK: - 提前天数选择器

    @ViewBuilder
    var advanceDaysPickerSheet: some View {
        NavigationStack {
            List {
                ForEach(advanceDaysOptions, id: \.self) { days in
                    Button {
                        advanceNotificationDays = days
                        showingAdvanceDaysPicker = false
                    } label: {
                        HStack {
                            Text("\(days) 天")
                                .font(.system(size: adaptiveManager.fontSize(16)))
                                .foregroundColor(.primary)

                            Spacer()

                            if advanceNotificationDays == days {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue)
                                    .font(.system(size: adaptiveManager.fontSize(16)))
                                    .fontWeight(.semibold)
                            }
                        }
                    }
                }
            }
            .navigationTitle("提前天数")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("取消") {
                        showingAdvanceDaysPicker = false
                    }
                    .font(.system(size: adaptiveManager.fontSize(16)))
                }
            }
        }
        .presentationDetents([.medium])
    }

    @ViewBuilder
    var editingForm: some View {
        VStack(spacing: adaptiveManager.spacing(20)) {
            VStack(spacing: 0) {
                // 姓名编辑
                editnameRow
                Divider().padding(.leading, adaptiveManager.spacing(16))
                // 生日编辑
                editbirthdayRow
            }
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 2)

            // 通知设置
            birthdayReminderSetting

            // 备注编辑
            editnoteRow
        }
    }
}

// MARK: - Computed Properties

private extension BirthdayEditView {
    var isValidInput: Bool {
        let trimmedName = editedName.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmedName.isEmpty && trimmedName.count <= 50
    }

    var hasChanges: Bool {
        return editedName != event.name ||
            editedBirthdayDate != event.birthdayDate ||
            editedNote != event.note ||
            enableNotification != (event.hasCustomNotification ? event.customNotificationEnabled : true) ||
            notificationTime != (event.customNotificationTime ?? Calendar.current.date(from: DateComponents(hour: 9, minute: 0)) ?? Date()) ||
            enableAdvanceNotification != event.customAdvanceNotification ||
            advanceNotificationDays != (event.customAdvanceNotificationDays ?? 1) ||
            enableSound != event.customEnableSound
    }
    
    var timeFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter
    }
}

// MARK: - Actions

private extension BirthdayEditView {
    func cancelEditing() {
        dismiss()
    }

    func saveChanges() {
        // 验证输入
        guard isValidInput else {
            saveErrorMessage = "姓名不能为空且不能超过50个字符"
            showingSaveError = true
            return
        }

        // 检查是否有更改
        guard hasChanges else {
            // 没有更改，直接关闭
            dismiss()
            return
        }

        // 创建更新后的事件模型
        let updatedEvent = BirthdayEventModel(
            id: event.id,
            name: editedName.trimmingCharacters(in: .whitespacesAndNewlines),
            birthdayDate: editedBirthdayDate,
            note: editedNote.trimmingCharacters(in: .whitespacesAndNewlines),
            color: event.color,
            hasCustomNotification: enableNotification,
            customNotificationEnabled: enableNotification,
            customNotificationTime: enableNotification ? notificationTime : nil,
            customAdvanceNotification: enableNotification ? enableAdvanceNotification : false,
            customAdvanceNotificationDays: enableNotification && enableAdvanceNotification ? advanceNotificationDays : nil,
            customEnableSound: enableNotification ? enableSound : true
        )

        // 调用保存回调
        onSave(updatedEvent)
        
        // 更新通知设置
        if enableNotification {
            NotificationManager.shared.scheduleNotificationWithCustomSettings(
                for: updatedEvent,
                customTime: notificationTime,
                enableAdvance: enableAdvanceNotification,
                advanceDays: advanceNotificationDays,
                enableSound: enableSound
            )
        } else {
            // 如果禁用了通知，取消现有通知
            NotificationManager.shared.cancelNotification(for: updatedEvent.id)
        }

        // 成功保存后关闭视图
        dismiss()
    }

    func formatDate(_ date: Date) -> String {
        let calendar = Calendar.current
        let year = calendar.component(.year, from: date)
        let month = calendar.component(.month, from: date)
        let day = calendar.component(.day, from: date)
        return "\(year)年\(month)月\(day)日"
    }
}

// MARK: - Preview

#Preview {
    BirthdayEditView(
        event: testBirthdayEventModel,
        onSave: { _ in }
    )
    .environmentObject(AdaptiveLayoutManager.shared)
}

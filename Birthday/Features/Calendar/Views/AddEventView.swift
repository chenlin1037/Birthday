//
//  AddEventView.swift
//  Birthday
//
//  Created by luckly on 2025/9/6.
//

import SwiftUI
import UserNotifications

struct AddEventView: View {
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager
    let store: EventStore
    @Binding var showAddEventView: Bool
    @Binding var selectedDate: Date
    
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var note = ""
    @State private var showingDatePicker = false
    @State private var localBirthdayDate: Date = .init()

    @State private var pickerYear: Int = Calendar.current.component(.year, from: Date())
    @State private var pickerMonth: Int = Calendar.current.component(.month, from: Date())
    @State private var pickerDay: Int = Calendar.current.component(.day, from: Date())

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

    @ObservedObject var notificationManager = NotificationManager.shared

    let advanceDaysOptions = [1, 3, 7, 14, 30]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: adaptiveManager.spacing(20)) {
                    // 输入卡片
                    VStack(spacing: 0) {
                        nameInputRow
                        Divider().padding(.leading, adaptiveManager.spacing(16))
                        birthdayInputRow
                    }
                    .background(Color(.systemBackground))
                    .cornerRadius(12)
                    .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 2)

                    // 通知设置卡片
                    birthdayReminderSetting

                    // 备注卡片
                    noteInputCard
                }
                .padding(.horizontal, adaptiveManager.spacing(16))
                .padding(.top, adaptiveManager.spacing(16))
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Add Birthday")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
           
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        showAddEventView = false
                    }
                    .font(.system(size: adaptiveManager.fontSize(16)))
                    .foregroundColor(.secondary)
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        if !name.isEmpty {
                            let event = BirthdayEventModel(
                                name: name,
                                birthdayDate: localBirthdayDate,
                                note: note,
                                hasCustomNotification: enableNotification,
                                customNotificationEnabled: enableNotification,
                                customNotificationTime: enableNotification ? notificationTime : nil,
                                customAdvanceNotification: enableNotification ? enableAdvanceNotification : false,
                                customAdvanceNotificationDays: enableNotification && enableAdvanceNotification ? advanceNotificationDays : nil,
                                customEnableSound: enableNotification ? enableSound : true
                            )

                            store.events.append(event)
                            store.saveToDisk()

                            // 如果启用了个性化通知设置，使用自定义设置调度通知
                            if enableNotification {
                                notificationManager.scheduleNotificationWithCustomSettings(
                                    for: event,
                                    customTime: notificationTime,
                                    enableAdvance: enableAdvanceNotification,
                                    advanceDays: advanceNotificationDays,
                                    enableSound: enableSound
                                )
                            } else {
                                // 使用全局设置调度通知
                                notificationManager.scheduleNotification(for: event)
                            }

                            showAddEventView = false
                        }
                    }
                    .font(.system(size: adaptiveManager.fontSize(16), weight: .semibold))
                    .foregroundColor(name.isEmpty ? .secondary : .accentColor)
                    .disabled(name.isEmpty)
                }
            }
            .sheet(isPresented: $showingDatePicker) {
                DatePickerView(
                    selectedDate: $localBirthdayDate,
                    pickerYear: $pickerYear,
                    pickerMonth: $pickerMonth,
                    pickerDay: $pickerDay,
                    showingDatePicker: $showingDatePicker
                )
                .presentationDetents([.fraction(0.5)])
            }
            .onAppear {
                localBirthdayDate = selectedDate
                let calendar = Calendar.current
                pickerYear = calendar.component(.year, from: selectedDate)
                pickerMonth = calendar.component(.month, from: selectedDate)
                pickerDay = calendar.component(.day, from: selectedDate)
            }
        }
        .toolbar(.hidden, for: .tabBar)
    }
}

// MARK: - 子视图

private extension AddEventView {
    var nameInputRow: some View {
        HStack(spacing: adaptiveManager.spacing(12)) {
            Text("name")
                .font(.system(size: adaptiveManager.fontSize(16)))
                .foregroundColor(.primary)
                .frame(width: adaptiveManager.spacing(50), alignment: .leading)

            TextField("please input name", text: $name)
                .font(.system(size: adaptiveManager.fontSize(16)))
                .autocapitalization(.words)
                .disableAutocorrection(true)
        }
        .padding(.horizontal, adaptiveManager.spacing(16))
        .padding(.vertical, adaptiveManager.spacing(14))
    }

    var birthdayInputRow: some View {
        Button(action: {
            let calendar = Calendar.current
            pickerYear = calendar.component(.year, from: localBirthdayDate)
            pickerMonth = calendar.component(.month, from: localBirthdayDate)
            pickerDay = calendar.component(.day, from: localBirthdayDate)
            showingDatePicker = true
        }) {
            HStack(spacing: adaptiveManager.spacing(12)) {
                Text("birthday")
                    .font(.system(size: adaptiveManager.fontSize(16)))
                    .foregroundColor(.primary)
                    .frame(width: adaptiveManager.spacing(50), alignment: .leading)

                Text(formatDate(localBirthdayDate))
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

    // 生日提醒设置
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
                                Image(systemName: "calendar")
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
                        Image(systemName: "speaker.wave.2")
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
        .sheet(isPresented: $showingNotificationTimePicker) {
            notificationTimePickerSheet
        }
        .sheet(isPresented: $showingAdvanceDaysPicker) {
            advanceDaysPickerSheet
        }
    }

    var noteInputCard: some View {
        VStack(alignment: .leading, spacing: adaptiveManager.spacing(8)) {
            Text("note")
                .font(.system(size: adaptiveManager.fontSize(16)))
                .foregroundColor(.primary)

            TextField("add note (optional)", text: $note, axis: .vertical)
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

    // MARK: - 通知时间选择器

    private var notificationTimePickerSheet: some View {
        NavigationStack {
            VStack(spacing: adaptiveManager.spacing(20)) {
                Text("选择通知时间")
                    .font(.system(size: adaptiveManager.fontSize(20), weight: .semibold))
                    .padding(.top, adaptiveManager.spacing(24))

                DatePicker(
                    "通知时间",
                    selection: $notificationTime,
                    displayedComponents: .hourAndMinute
                )
                .datePickerStyle(.wheel)
                .labelsHidden()

                Spacer()
            }
            .padding(adaptiveManager.spacing(24))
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

    private var advanceDaysPickerSheet: some View {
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

    // MARK: - 时间格式化器

    private var timeFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter
    }

    func formatDate(_ date: Date) -> String {
        let calendar = Calendar.current
        let year = calendar.component(.year, from: date)
        let month = calendar.component(.month, from: date)
        let day = calendar.component(.day, from: date)
        return "\(year)年\(month)月\(day)日"
    }
}

import SwiftUI
import UserNotifications

struct NotificationSettingsView: View {
    @ObservedObject var notificationManager = NotificationManager.shared
    @EnvironmentObject var eventStore: EventStore
    @Environment(\.adaptiveManager) var adaptiveManager
    
    @State private var authorizationStatus: UNAuthorizationStatus = .notDetermined
    @State private var showingTimePicker = false
    @State private var showingAdvanceDaysPicker = false
    
    let advanceDaysOptions = [1, 3, 7, 14, 30]
    
    var body: some View {
        NavigationStack {
            List {
                // Permission Status Section
                Section {
                    permissionStatusCard
                } header: {
                    Text("通知权限")
                        .font(.system(size: adaptiveManager.fontSize(17), weight: .semibold))
                }
                
                // Notification Settings Section
                if authorizationStatus == .authorized {
                    Section {
                        notificationToggle
                        
                        if notificationManager.isNotificationEnabled {
                            notificationTimeRow
                            advanceNotificationToggle
                            
                            if notificationManager.enableAdvanceNotification {
                                advanceNotificationDaysRow
                            }
                            
                            soundToggle
                        }
                    } header: {
                        Text("通知设置")
                            .font(.system(size: adaptiveManager.fontSize(17), weight: .semibold))
                    }
                    
                    // Hierarchy Management Info Section
                    Section {
                        hierarchyInfoCard
                    } header: {
                        Text("通知优先级说明")
                            .font(.system(size: adaptiveManager.fontSize(17), weight: .semibold))
                    }
                }
            }
            .navigationTitle("通知设置")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                checkNotificationPermission()
            }
            .sheet(isPresented: $showingTimePicker) {
                timePickerSheet
            }
            .sheet(isPresented: $showingAdvanceDaysPicker) {
                advanceDaysPickerSheet
            }
        }
    }
    
    // MARK: - Permission Status Card
    private var permissionStatusCard: some View {
        VStack(alignment: .leading, spacing: adaptiveManager.spacing(12)) {
            HStack {
                Image(systemName: authorizationStatus == .authorized ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                    .foregroundColor(authorizationStatus == .authorized ? .green : .orange)
                    .font(.system(size: adaptiveManager.fontSize(20), weight: .medium))
                
                VStack(alignment: .leading, spacing: adaptiveManager.spacing(6)) {
                    Text(authorizationStatus == .authorized ? "通知已启用" : "需要通知权限")
                        .font(.system(size: adaptiveManager.fontSize(17), weight: .semibold))
                    
                    Text(authorizationStatus == .authorized ? 
                         "您将收到生日提醒通知" : 
                         "请在设置中允许通知权限")
                        .font(.system(size: adaptiveManager.fontSize(12)))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            
            if authorizationStatus != .authorized {
                Button("打开设置") {
                    openAppSettings()
                }
                .font(.system(size: adaptiveManager.fontSize(16)))
                .foregroundColor(.blue)
            }
        }
        .padding(adaptiveManager.spacing(16))
        // .background(
        //     RoundedRectangle(cornerRadius: adaptiveManager.cornerRadius(12))
        //         .fill(Color(.systemGray6))
        // )
    }
    
    // MARK: - Hierarchy Info Card
    private var hierarchyInfoCard: some View {
        VStack(alignment: .leading, spacing: adaptiveManager.spacing(16)) {
            HStack {
                Image(systemName: "list.number")
                    .foregroundColor(.blue)
                    .font(.system(size: adaptiveManager.fontSize(20), weight: .medium))
                
                Text("通知优先级规则")
                    .font(.system(size: adaptiveManager.fontSize(17), weight: .semibold))
                
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: adaptiveManager.spacing(12)) {
                hierarchyRuleRow(
                    number: "1",
                    title: "个性化设置优先",
                    description: "如果生日事件设置了个性化通知，将使用个性化设置",
                    color: .green
                )
                
                hierarchyRuleRow(
                    number: "2", 
                    title: "全局开关控制",
                    description: "如果全局通知关闭，所有通知都不会发送",
                    color: .orange
                )
                
                hierarchyRuleRow(
                    number: "3",
                    title: "全局设置兜底",
                    description: "没有个性化设置的生日将使用这里的全局设置",
                    color: .blue
                )
            }
            
            HStack {
                Image(systemName: "info.circle.fill")
                    .foregroundColor(.secondary)
                    .font(.system(size: adaptiveManager.fontSize(14)))
                
                Text("在添加生日时可以为每个生日设置个性化提醒")
                    .font(.system(size: adaptiveManager.fontSize(12)))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.leading)
            }
        }
        .padding(adaptiveManager.spacing(16))
        // .background(
        //     RoundedRectangle(cornerRadius: adaptiveManager.cornerRadius(12))
        //         .fill(Color(.systemGray6))
        // )
    }
    
    private func hierarchyRuleRow(number: String, title: String, description: String, color: Color) -> some View {
        HStack(alignment: .top, spacing: adaptiveManager.spacing(12)) {
            ZStack {
                Circle()
                    .fill(color)
                    .frame(width: adaptiveManager.spacing(24), height: adaptiveManager.spacing(24))
                
                Text(number)
                    .font(.system(size: adaptiveManager.fontSize(12), weight: .bold))
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: adaptiveManager.spacing(4)) {
                Text(title)
                    .font(.system(size: adaptiveManager.fontSize(14), weight: .semibold))
                    .foregroundColor(.primary)
                
                Text(description)
                    .font(.system(size: adaptiveManager.fontSize(12)))
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            Spacer()
        }
    }
    
    // MARK: - Settings Rows
    private var notificationToggle: some View {
        HStack {
            Image(systemName: "bell.fill")
                .foregroundColor(.blue)
                .font(.system(size: adaptiveManager.fontSize(18)))
            
            VStack(alignment: .leading, spacing: adaptiveManager.spacing(6)) {
                Text("启用通知")
                    .font(.system(size: adaptiveManager.fontSize(16)))
                
                Text("接收生日提醒通知")
                    .font(.system(size: adaptiveManager.fontSize(12)))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Toggle("", isOn: $notificationManager.isNotificationEnabled)
                .onChange(of: notificationManager.isNotificationEnabled) {
                    if notificationManager.isNotificationEnabled {
                        notificationManager.rescheduleAllNotifications(for: eventStore.events)
                    }
                }
        }
    }
    
    private var notificationTimeRow: some View {
        Button {
            showingTimePicker = true
        } label: {
            HStack {
                Image(systemName: "clock.fill")
                    .foregroundColor(.green)
                    .font(.system(size: adaptiveManager.fontSize(18)))
                
                VStack(alignment: .leading, spacing: adaptiveManager.spacing(6)) {
                    Text("通知时间")
                        .font(.system(size: adaptiveManager.fontSize(16)))
                        .foregroundColor(.primary)
                    
                    Text(timeFormatter.string(from: notificationManager.notificationTime))
                        .font(.system(size: adaptiveManager.fontSize(12)))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
                    .font(.system(size: adaptiveManager.fontSize(12)))
            }
        }
    }
    
    private var advanceNotificationToggle: some View {
        HStack {
            Image(systemName: "calendar.badge.clock")
                .foregroundColor(.orange)
                .font(.system(size: adaptiveManager.fontSize(18)))
            
            VStack(alignment: .leading, spacing: adaptiveManager.spacing(6)) {
                Text("提前提醒")
                    .font(.system(size: adaptiveManager.fontSize(16)))
                
                Text("在生日前几天提醒")
                    .font(.system(size: adaptiveManager.fontSize(12)))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Toggle("", isOn: $notificationManager.enableAdvanceNotification)
                .onChange(of: notificationManager.enableAdvanceNotification) {
                    notificationManager.rescheduleAllNotifications(for: eventStore.events)
                }
        }
    }
    
    private var advanceNotificationDaysRow: some View {
        Button {
            showingAdvanceDaysPicker = true
        } label: {
            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(.purple)
                    .font(.system(size: adaptiveManager.fontSize(18)))
                
                VStack(alignment: .leading, spacing: adaptiveManager.spacing(6)) {
                    Text("提前天数")
                        .font(.system(size: adaptiveManager.fontSize(16)))
                        .foregroundColor(.primary)
                    
                    Text("\(notificationManager.advanceNotificationDays) 天")
                        .font(.system(size: adaptiveManager.fontSize(12)))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
                    .font(.system(size: adaptiveManager.fontSize(12)))
            }
        }
    }
    
    private var soundToggle: some View {
        HStack {
            Image(systemName: "speaker.wave.2.fill")
                .foregroundColor(.red)
                .font(.system(size: adaptiveManager.fontSize(18)))
            
            VStack(alignment: .leading, spacing: adaptiveManager.spacing(6)) {
                Text("通知声音")
                    .font(.system(size: adaptiveManager.fontSize(16)))
                
                Text("播放通知提示音")
                    .font(.system(size: adaptiveManager.fontSize(12)))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Toggle("", isOn: $notificationManager.enableSound)
                .onChange(of: notificationManager.enableSound) {
                    notificationManager.rescheduleAllNotifications(for: eventStore.events)
                }
        }
    }
    
    // MARK: - Time Picker Sheet
    private var timePickerSheet: some View {
        NavigationStack {
            VStack(spacing: adaptiveManager.spacing(20)) {
                Text("选择通知时间")
                    .font(.system(size: adaptiveManager.fontSize(20), weight: .semibold))
                    .padding(.top, adaptiveManager.spacing(24))
                
                DatePicker(
                    "通知时间",
                    selection: $notificationManager.notificationTime,
                    displayedComponents: .hourAndMinute
                )
                .datePickerStyle(.wheel)
                .labelsHidden()
                .onChange(of: notificationManager.notificationTime) {
                        notificationManager.rescheduleAllNotifications(for: eventStore.events)
                    }
                
                Spacer()
            }
            .padding(adaptiveManager.spacing(24))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        showingTimePicker = false
                    }
                    .font(.system(size: adaptiveManager.fontSize(16)))
                    .fontWeight(.semibold)
                }
            }
        }
        .presentationDetents([.medium])
    }
    
    // MARK: - Advance Days Picker Sheet
    private var advanceDaysPickerSheet: some View {
        NavigationStack {
            List {
                ForEach(advanceDaysOptions, id: \.self) { days in
                    Button {
                        notificationManager.advanceNotificationDays = days
                        notificationManager.rescheduleAllNotifications(for: eventStore.events)
                        showingAdvanceDaysPicker = false
                    } label: {
                        HStack {
                            Text("\(days) 天")
                                .font(.system(size: adaptiveManager.fontSize(16)))
                                .foregroundColor(.primary)
                            
                            Spacer()
                            
                            if notificationManager.advanceNotificationDays == days {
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
    
    // MARK: - Helper Methods
    private func checkNotificationPermission() {
        notificationManager.checkAuthorizationStatus { status in
            authorizationStatus = status
        }
    }
    
    private func openAppSettings() {
        if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(settingsUrl)
        }
    }
    
    private var timeFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter
    }
}

#Preview {
    NotificationSettingsView()
        .environmentObject(EventStore())
}
import UserNotifications
import Foundation
import SwiftUI

class NotificationManager: ObservableObject {
    static let shared = NotificationManager()
    private init() {
        loadSettings()
    }
    
    // MARK: - Notification Settings
    @Published var isNotificationEnabled: Bool = false {
        didSet {
            UserDefaults.standard.set(isNotificationEnabled, forKey: "isNotificationEnabled")
        }
    }
    
    @Published var notificationTime: Date = Date() {
        didSet {
            UserDefaults.standard.set(notificationTime, forKey: "notificationTime")
        }
    }
    
    @Published var advanceNotificationDays: Int = 1 {
        didSet {
            UserDefaults.standard.set(advanceNotificationDays, forKey: "advanceNotificationDays")
        }
    }
    
    @Published var enableAdvanceNotification: Bool = false {
        didSet {
            UserDefaults.standard.set(enableAdvanceNotification, forKey: "enableAdvanceNotification")
        }
    }
    
    @Published var enableSound: Bool = true {
        didSet {
            UserDefaults.standard.set(enableSound, forKey: "enableSound")
        }
    }
    
    // MARK: - Initialization
    private func loadSettings() {
        isNotificationEnabled = UserDefaults.standard.bool(forKey: "isNotificationEnabled")
        
        if let savedTime = UserDefaults.standard.object(forKey: "notificationTime") as? Date {
            notificationTime = savedTime
        } else {
            // Default to 9:00 AM
            let calendar = Calendar.current
            notificationTime = calendar.date(from: DateComponents(hour: 9, minute: 0)) ?? Date()
        }
        
        let savedDays = UserDefaults.standard.integer(forKey: "advanceNotificationDays")
        advanceNotificationDays = savedDays > 0 ? savedDays : 1 // Default to 1 day
        
        enableAdvanceNotification = UserDefaults.standard.bool(forKey: "enableAdvanceNotification")
        enableSound = UserDefaults.standard.object(forKey: "enableSound") == nil ? true : UserDefaults.standard.bool(forKey: "enableSound")
    }

    func requestAuthorization() {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                print("Notification permission granted.")
            } else if let error = error {
                print("Error requesting notification permission: \(error.localizedDescription)")
            } else {
                print("Notification permission denied.")
            }
        }
    }

    func scheduleNotification(for event: BirthdayEventModel) {
        guard isNotificationEnabled else { return }
        
        let center = UNUserNotificationCenter.current()
        
        // Schedule birthday day notification
        scheduleBirthdayNotification(for: event, center: center)
        
        // Schedule advance notification if enabled
        if enableAdvanceNotification {
            scheduleAdvanceNotification(for: event, center: center)
        }
    }
    
    private func scheduleBirthdayNotification(for event: BirthdayEventModel, center: UNUserNotificationCenter) {
        let content = UNMutableNotificationContent()
        content.title = "🎉 生日提醒"
        content.body = "今天是 \(event.name) 的生日！"
        content.sound = enableSound ? .default : nil
        content.userInfo = ["eventId": event.id.uuidString, "type": "birthday"]

        let nextBirthdayComponents = self.nextBirthdayComponents(for: event.birthdayDate, isAdvance: false)
        
        guard let dateComponents = nextBirthdayComponents else {
            print("Could not calculate next birthday for \(event.name)")
            return
        }

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
        let request = UNNotificationRequest(identifier: event.id.uuidString, content: content, trigger: trigger)

        center.add(request) { error in
            if let error = error {
                print("Error scheduling birthday notification for \(event.name): \(error.localizedDescription)")
            } else {
                print("Successfully scheduled birthday notification for \(event.name)")
            }
        }
    }
    
    private func scheduleAdvanceNotification(for event: BirthdayEventModel, center: UNUserNotificationCenter) {
        let content = UNMutableNotificationContent()
        content.title = "📅 生日提醒"
        content.body = "\(event.name) 的生日还有 \(advanceNotificationDays) 天"
        content.sound = enableSound ? .default : nil
        content.userInfo = ["eventId": event.id.uuidString, "type": "advance"]

        let advanceComponents = self.nextBirthdayComponents(for: event.birthdayDate, isAdvance: true)
        
        guard let dateComponents = advanceComponents else {
            print("Could not calculate advance notification for \(event.name)")
            return
        }

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
        let advanceId = "\(event.id.uuidString)_advance"
        let request = UNNotificationRequest(identifier: advanceId, content: content, trigger: trigger)

        center.add(request) { error in
            if let error = error {
                print("Error scheduling advance notification for \(event.name): \(error.localizedDescription)")
            } else {
                print("Successfully scheduled advance notification for \(event.name)")
            }
        }
    }

    func scheduleAllNotifications(for events: [BirthdayEventModel]) {
        for event in events {
            scheduleNotification(for: event)
            print("已经为\(event.name)设置了通知")
        }
    }

    func cancelNotification(for eventId: UUID) {
        let center = UNUserNotificationCenter.current()
        let identifiers = [eventId.uuidString, "\(eventId.uuidString)_advance"]
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
        print("Cancelled notifications for event ID: \(eventId.uuidString)")
    }
    
    func rescheduleNotification(for event: BirthdayEventModel) {
        cancelNotification(for: event.id)
        scheduleNotification(for: event)
    }
    
    // MARK: - Settings Update Methods
    func rescheduleAllNotifications(for events: [BirthdayEventModel]) {
        // Cancel all existing notifications
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        
        // Reschedule all notifications with new settings
        scheduleAllNotifications(for: events)
    }
    
    func checkAuthorizationStatus(completion: @escaping (UNAuthorizationStatus) -> Void) {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            DispatchQueue.main.async {
                completion(settings.authorizationStatus)
            }
        }
    }

    private func nextBirthdayComponents(for birthdayDate: Date, isAdvance: Bool = false) -> DateComponents? {
        let calendar = Calendar.current
        let today = Date()

        let birthdayComponents = calendar.dateComponents([.month, .day], from: birthdayDate)
        
        var nextBirthdayYear: Int
        
        let thisYearComponents = calendar.dateComponents([.year, .month, .day], from: today)
        
        // Get custom notification time
        let timeComponents = calendar.dateComponents([.hour, .minute], from: notificationTime)
        
        // Create a date for this year's birthday
        var componentsForThisYearBirthday = DateComponents()
        componentsForThisYearBirthday.year = thisYearComponents.year
        componentsForThisYearBirthday.month = birthdayComponents.month
        componentsForThisYearBirthday.day = birthdayComponents.day
        componentsForThisYearBirthday.hour = timeComponents.hour ?? 9
        componentsForThisYearBirthday.minute = timeComponents.minute ?? 0
        
        if let thisYearBirthday = calendar.date(from: componentsForThisYearBirthday) {
            if thisYearBirthday > today {
                // Birthday is later this year
                nextBirthdayYear = thisYearComponents.year!
            } else {
                // Birthday has already passed this year, schedule for next year
                nextBirthdayYear = thisYearComponents.year! + 1
            }
        } else {
            // Fallback to next year if date creation fails
            nextBirthdayYear = thisYearComponents.year! + 1
        }

        var finalComponents = DateComponents()
        finalComponents.year = nextBirthdayYear
        finalComponents.month = birthdayComponents.month
        finalComponents.day = birthdayComponents.day
        finalComponents.hour = timeComponents.hour ?? 9
        finalComponents.minute = timeComponents.minute ?? 0
        
        // If this is an advance notification, subtract the advance days
        if isAdvance {
            if let birthdayDate = calendar.date(from: finalComponents),
               let advanceDate = calendar.date(byAdding: .day, value: -advanceNotificationDays, to: birthdayDate) {
                finalComponents = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: advanceDate)
            }
        }
        
        return finalComponents
    }

    // MARK: - Custom Time Feature Implementation
    // 用户自定义提醒日期的日、小时、分，提前3天？一天？早上9点？
    // 功能已实现：
    // 1. 自定义通知时间（小时、分钟）
    // 2. 提前提醒功能（1-30天可选）
    // 3. 声音开关
    // 4. 通知权限管理
    // 5. 设置持久化存储
    
    // MARK: - Test Method
    func testCustomTimeFeature() {
        print("=== 自定义时间功能测试 ===")
        print("通知已启用: \(isNotificationEnabled)")
        print("通知时间: \(timeFormatter.string(from: notificationTime))")
        print("提前提醒: \(enableAdvanceNotification ? "开启" : "关闭")")
        print("提前天数: \(advanceNotificationDays)天")
        print("声音: \(enableSound ? "开启" : "关闭")")
        print("========================")
    }
    
    private var timeFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter
    }
}





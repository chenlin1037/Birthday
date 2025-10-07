//
// BirthdayModel.swift
//
// 2025/08/23 by luckly
//

import Foundation
import SwiftUI

struct BirthdayEventModel: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var birthdayDate: Date
    var note: String
    var color: Color
    
    // MARK: - Custom Notification Settings
    var hasCustomNotification: Bool
    var customNotificationEnabled: Bool
    var customNotificationTime: Date?
    var customAdvanceNotification: Bool
    var customAdvanceNotificationDays: Int?
    var customEnableSound: Bool

    init(name: String, birthdayDate: Date, note: String, color: Color = .blue, 
         hasCustomNotification: Bool = false, customNotificationEnabled: Bool = false,
         customNotificationTime: Date? = nil, customAdvanceNotification: Bool = false,
         customAdvanceNotificationDays: Int? = nil, customEnableSound: Bool = true) {
        id = UUID()
        self.name = name
        self.birthdayDate = birthdayDate
        self.note = note
        self.color = color
        self.hasCustomNotification = hasCustomNotification
        self.customNotificationEnabled = customNotificationEnabled
        self.customNotificationTime = customNotificationTime
        self.customAdvanceNotification = customAdvanceNotification
        self.customAdvanceNotificationDays = customAdvanceNotificationDays
        self.customEnableSound = customEnableSound
    }

    init(id: UUID, name: String, birthdayDate: Date, note: String, color: Color = .blue,
         hasCustomNotification: Bool = false, customNotificationEnabled: Bool = false,
         customNotificationTime: Date? = nil, customAdvanceNotification: Bool = false,
         customAdvanceNotificationDays: Int? = nil, customEnableSound: Bool = true) {
        self.id = id
        self.name = name
        self.birthdayDate = birthdayDate
        self.note = note
        self.color = color
        self.hasCustomNotification = hasCustomNotification
        self.customNotificationEnabled = customNotificationEnabled
        self.customNotificationTime = customNotificationTime
        self.customAdvanceNotification = customAdvanceNotification
        self.customAdvanceNotificationDays = customAdvanceNotificationDays
        self.customEnableSound = customEnableSound
    }

    // MARK: - Codable Implementation

    enum CodingKeys: String, CodingKey {
        case id, name, birthdayDate, note, colorName
        case hasCustomNotification, customNotificationEnabled, customNotificationTime
        case customAdvanceNotification, customAdvanceNotificationDays, customEnableSound
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        birthdayDate = try container.decode(Date.self, forKey: .birthdayDate)
        note = try container.decode(String.self, forKey: .note)

        // Handle color decoding with fallback
        if let colorName = try container.decodeIfPresent(String.self, forKey: .colorName) {
            color = Self.colorFromName(colorName)
        } else {
            color = .blue // Default fallback
        }
        
        // Handle custom notification settings with fallbacks for backward compatibility
        hasCustomNotification = try container.decodeIfPresent(Bool.self, forKey: .hasCustomNotification) ?? false
        customNotificationEnabled = try container.decodeIfPresent(Bool.self, forKey: .customNotificationEnabled) ?? false
        customNotificationTime = try container.decodeIfPresent(Date.self, forKey: .customNotificationTime)
        customAdvanceNotification = try container.decodeIfPresent(Bool.self, forKey: .customAdvanceNotification) ?? false
        customAdvanceNotificationDays = try container.decodeIfPresent(Int.self, forKey: .customAdvanceNotificationDays)
        customEnableSound = try container.decodeIfPresent(Bool.self, forKey: .customEnableSound) ?? true
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(birthdayDate, forKey: .birthdayDate)
        try container.encode(note, forKey: .note)

        // Encode color as string name
        try container.encode(Self.nameFromColor(color), forKey: .colorName)
        
        // Encode custom notification settings
        try container.encode(hasCustomNotification, forKey: .hasCustomNotification)
        try container.encode(customNotificationEnabled, forKey: .customNotificationEnabled)
        try container.encodeIfPresent(customNotificationTime, forKey: .customNotificationTime)
        try container.encode(customAdvanceNotification, forKey: .customAdvanceNotification)
        try container.encodeIfPresent(customAdvanceNotificationDays, forKey: .customAdvanceNotificationDays)
        try container.encode(customEnableSound, forKey: .customEnableSound)
    }

    // MARK: - Color Helpers

    private static func colorFromName(_ name: String) -> Color {
        switch name {
        case "red": return .red
        case "blue": return .blue
        case "green": return .green
        case "orange": return .orange
        case "purple": return .purple
        case "pink": return .pink
        case "yellow": return .yellow
        case "cyan": return .cyan
        case "mint": return .mint
        case "indigo": return .indigo
        default: return .blue
        }
    }

    private static func nameFromColor(_ color: Color) -> String {
        // This is a simplified approach - in a real app you might want more sophisticated color matching
        if color == .red { return "red" }
        else if color == .blue { return "blue" }
        else if color == .green { return "green" }
        else if color == .orange { return "orange" }
        else if color == .purple { return "purple" }
        else if color == .pink { return "pink" }
        else if color == .yellow { return "yellow" }
        else if color == .cyan { return "cyan" }
        else if color == .mint { return "mint" }
        else if color == .indigo { return "indigo" }
        else { return "blue" }
    }
}

class EventStore: ObservableObject {
    @Published var events: [BirthdayEventModel] = []

    private let fileName = "BirthdayEvents.json"

    init() {
        loadFromDisk()
    }

    private var fileURL: URL {
        guard let containerURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.luckly.Birthday") else {
            fatalError("无法获取 App Group 容器 URL。请检查 App Group ID 是否正确并已在项目中配置。")
        }
        return containerURL.appendingPathComponent(fileName)
    }

    // MARK: - Create

    func addEvent(name: String, birthdayDate: Date, note: String, color: Color = .blue) {
        let newEvent = BirthdayEventModel(name: name, birthdayDate: birthdayDate, note: note, color: color)
        events.append(newEvent)
        saveToDisk()
    }

    // 批量添加事件
    func addEvents(events: [BirthdayEventModel]) {
        self.events.append(contentsOf: events)
        saveToDisk()
    }

    // MARK: - Read

    func getAllEvents() -> [BirthdayEventModel] {
        return events
    }

    func getEvent(by id: UUID) -> BirthdayEventModel? {
        return events.first { $0.id == id }
    }

    func getEvents(by name: String) -> [BirthdayEventModel] {
        return events.filter { $0.name.localizedCaseInsensitiveContains(name) }
    }

    func getEventsInDateRange(from startDate: Date, to endDate: Date) -> [BirthdayEventModel] {
        return events.filter { event in
            event.birthdayDate >= startDate && event.birthdayDate <= endDate
        }
    }

    func getUpcomingEvents(within days: Int = 30) -> [BirthdayEventModel] {
        let calendar = Calendar.current
        let today = Date()
        let futureDate = calendar.date(byAdding: .day, value: days, to: today) ?? today

        return events.filter { event in
            let thisYearBirthday = calendar.dateInterval(of: .year, for: today)?.start ?? today
            let adjustedBirthday = calendar.date(byAdding: .day,
                                                 value: calendar.ordinality(of: .day, in: .year, for: event.birthdayDate) ?? 1 - 1,
                                                 to: thisYearBirthday) ?? event.birthdayDate
            return adjustedBirthday >= today && adjustedBirthday <= futureDate
        }.sorted { $0.birthdayDate < $1.birthdayDate }
    }

    // MARK: - Update

    func updateEvent(id: UUID, name: String? = nil, birthdayDate: Date? = nil, note: String? = nil, color: Color? = nil) {
        guard let index = events.firstIndex(where: { $0.id == id }) else { return }

        if let name = name { events[index].name = name }
        if let birthdayDate = birthdayDate { events[index].birthdayDate = birthdayDate }
        if let note = note { events[index].note = note }
        if let color = color { events[index].color = color }

        saveToDisk()
    }

    func updateEvent(_ event: BirthdayEventModel) {
        guard let index = events.firstIndex(where: { $0.id == event.id }) else { return }
        events[index] = event
        saveToDisk()
    }

    // MARK: - Delete

    func deleteEvent(by id: UUID) -> Bool {
        guard let index = events.firstIndex(where: { $0.id == id }) else {
            return false
        }
        events.remove(at: index)
        saveToDisk()
        return true
    }

    func deleteEvents(by name: String) -> Int {
        let initialCount = events.count
        events.removeAll { $0.name.localizedCaseInsensitiveContains(name) }
        return initialCount - events.count
    }

    func deleteAllEvents() {
        events.removeAll()
        saveToDisk()
    }

    // MARK: - Utility

    func getEventCount() -> Int {
        return events.count
    }

    func isEmpty() -> Bool {
        return events.isEmpty
    }

    // MARK: - Data Persistence

    func saveToDisk() {
        do {
            let encoder = JSONEncoder()
            let encoded = try encoder.encode(events)
            try encoded.write(to: fileURL)
        } catch {
            print("Failed to save events: \(error)")
        }
    }

    func loadFromDisk() {
        do {
            let data = try Data(contentsOf: fileURL)
            let decoder = JSONDecoder()
            events = try decoder.decode([BirthdayEventModel].self, from: data)
        } catch {
            events = []
        }
    }
}

// 测试数据,4条
// 2025/09/23
let date_1 = Calendar.current.date(from: DateComponents(year: 2001, month: 9, day: 5))!
// 2025/09/24
let date_2 = Calendar.current.date(from: DateComponents(year: 2015, month: 9, day: 24))!
// 2025/09/25
let date_3 = Calendar.current.date(from: DateComponents(year: 2025, month: 9, day: 25))!
// 2025/09/26
let date_4 = Calendar.current.date(from: DateComponents(year: 2005, month: 9, day: 26))!
let testBirthdayEventModel = BirthdayEventModel(name: "John", birthdayDate: date_1, note: "This is a test event.")
let testBirthdayEventModel2 = BirthdayEventModel(name: "Alice", birthdayDate: date_2, note: "This is a test event.")
let testBirthdayEventModel3 = BirthdayEventModel(name: "Bob", birthdayDate: date_3, note: "This is a test event.")
let testBirthdayEventModel4 = BirthdayEventModel(name: "Carol", birthdayDate: date_4, note: "This is a test event.")

let test = [testBirthdayEventModel, testBirthdayEventModel2, testBirthdayEventModel3, testBirthdayEventModel4]

// MARK: - Equatable Implementation

extension BirthdayEventModel {
    static func == (lhs: BirthdayEventModel, rhs: BirthdayEventModel) -> Bool {
        return lhs.id == rhs.id &&
               lhs.name == rhs.name &&
               lhs.birthdayDate == rhs.birthdayDate &&
               lhs.note == rhs.note &&
               lhs.color == rhs.color &&
               lhs.hasCustomNotification == rhs.hasCustomNotification &&
               lhs.customNotificationEnabled == rhs.customNotificationEnabled &&
               lhs.customNotificationTime == rhs.customNotificationTime &&
               lhs.customAdvanceNotification == rhs.customAdvanceNotification &&
               lhs.customAdvanceNotificationDays == rhs.customAdvanceNotificationDays &&
               lhs.customEnableSound == rhs.customEnableSound
    }
}

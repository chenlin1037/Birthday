//
//  EventDataManager.swift
//  Birthday
//
//  Created by Assistant on 2025/9/25.
//

import Foundation
import SwiftUI

/// 事件数据管理器，优化事件数据的查询和缓存
@MainActor
final class EventDataManager: ObservableObject {
    
    // MARK: - Singleton
    
    static let shared = EventDataManager()
    
    // MARK: - Properties
    
    @Published private var events: [BirthdayEventModel] = []
    private var eventMap: [String: [BirthdayEventModel]] = [:]
    private var lastUpdateTime: Date = Date.distantPast
    private let cacheValidityDuration: TimeInterval = 300 // 5分钟缓存
    
    private let calendar = Calendar(identifier: .gregorian)
    
    // MARK: - Initialization
    
    private init() {
        // 私有初始化，确保单例
    }
    
    // MARK: - Public Methods
    
    /// 更新事件数据
    func updateEvents(_ newEvents: [BirthdayEventModel]) {
        guard events != newEvents else { return }
        
        events = newEvents
        invalidateCache()
        rebuildEventMap()
    }
    
    /// 获取指定日期的事件
    func eventsForDate(_ date: Date) -> [BirthdayEventModel] {
        ensureCacheValid()
        
        let components = calendar.dateComponents([.month, .day], from: date)
        guard let month = components.month, let day = components.day else {
            return []
        }
        
        let key = "\(month)-\(day)"
        return eventMap[key] ?? []
    }
    
    /// 获取指定月份的所有事件
    func eventsForMonth(_ date: Date) -> [BirthdayEventModel] {
        ensureCacheValid()
        
        let monthComponent = calendar.component(.month, from: date)
        
        return events.filter { event in
            let eventMonth = calendar.component(.month, from: event.birthdayDate)
            return eventMonth == monthComponent
        }
    }
    
    /// 获取即将到来的事件（未来N天内）
    func upcomingEvents(within days: Int, from currentDate: Date = Date()) -> [BirthdayEventModel] {
        ensureCacheValid()
        
        return events.filter { event in
            let daysUntil = BirthdayCalculator.daysUntilBirthday(event.birthdayDate, currentDate: currentDate)
            return daysUntil >= 0 && daysUntil <= days
        }.sorted { event1, event2 in
            let days1 = BirthdayCalculator.daysUntilBirthday(event1.birthdayDate, currentDate: currentDate)
            let days2 = BirthdayCalculator.daysUntilBirthday(event2.birthdayDate, currentDate: currentDate)
            return days1 < days2
        }
    }
    
    /// 获取今天的生日事件
    func todaysBirthdays(currentDate: Date = Date()) -> [BirthdayEventModel] {
        return eventsForDate(currentDate)
    }
    
    /// 批量获取多个日期的事件
    func eventsForDates(_ dates: [Date]) -> [Date: [BirthdayEventModel]] {
        ensureCacheValid()
        
        var result: [Date: [BirthdayEventModel]] = [:]
        
        for date in dates {
            let events = eventsForDate(date)
            if !events.isEmpty {
                result[date] = events
            }
        }
        
        return result
    }
    
    /// 获取事件统计信息
    func getEventStatistics() -> EventStatistics {
        ensureCacheValid()
        
        let totalEvents = events.count
        let currentMonth = calendar.component(.month, from: Date())
        let thisMonthEvents = events.filter { event in
            calendar.component(.month, from: event.birthdayDate) == currentMonth
        }.count
        
        let upcomingCount = upcomingEvents(within: 30).count
        
        return EventStatistics(
            totalEvents: totalEvents,
            thisMonthEvents: thisMonthEvents,
            upcomingEvents: upcomingCount
        )
    }
    
    // MARK: - Private Methods
    
    private func ensureCacheValid() {
        let now = Date()
        if now.timeIntervalSince(lastUpdateTime) > cacheValidityDuration {
            rebuildEventMap()
        }
    }
    
    private func rebuildEventMap() {
        var newMap: [String: [BirthdayEventModel]] = [:]
        
        for event in events {
            let components = calendar.dateComponents([.month, .day], from: event.birthdayDate)
            if let month = components.month, let day = components.day {
                let key = "\(month)-\(day)"
                newMap[key, default: []].append(event)
            }
        }
        
        eventMap = newMap
        lastUpdateTime = Date()
    }
    
    private func invalidateCache() {
        lastUpdateTime = Date.distantPast
    }
}

// MARK: - Supporting Types

struct EventStatistics {
    let totalEvents: Int
    let thisMonthEvents: Int
    let upcomingEvents: Int
}

// MARK: - Performance Extensions

extension EventDataManager {
    
    /// 预加载指定月份范围的事件数据
    func preloadEventsForMonthRange(startMonth: Date, monthCount: Int) {
        ensureCacheValid()
        
        // 预加载逻辑，可以在后台线程执行
        Task.detached(priority: .background) {
            var currentMonth = startMonth
            
            for _ in 0..<monthCount {
                let _ = await self.eventsForMonth(currentMonth)
                
                if let nextMonth = self.calendar.date(byAdding: .month, value: 1, to: currentMonth) {
                    currentMonth = nextMonth
                } else {
                    break
                }
            }
        }
    }
    
    /// 清理缓存
    func clearCache() {
        eventMap.removeAll()
        invalidateCache()
    }
    
    /// 获取缓存状态
    func getCacheInfo() -> CacheInfo {
        let isValid = Date().timeIntervalSince(lastUpdateTime) <= cacheValidityDuration
        return CacheInfo(
            isValid: isValid,
            lastUpdateTime: lastUpdateTime,
            cachedEventCount: eventMap.values.flatMap { $0 }.count
        )
    }
}

struct CacheInfo {
    let isValid: Bool
    let lastUpdateTime: Date
    let cachedEventCount: Int
}

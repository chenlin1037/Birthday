//
// SearchManager.swift
// Birthday
//
// Created by luckly on 2025/09/23.
//

import Foundation
import SwiftUI

// 需要导入BirthdayEventModel - 这个类型在BirthdayModel.swift中定义
// 由于Swift的模块系统，我们需要确保这个文件能访问到BirthdayEventModel

class SearchManager: ObservableObject {
    static let shared = SearchManager()
    
    // MARK: - Published Properties
    @Published var searchQuery: String = ""
    @Published var searchHistory: [String] = []
    @Published var selectedFilter: SearchFilter = .all
    @Published var isSearching: Bool = false
    
    // MARK: - Search Filters
    enum SearchFilter: String, CaseIterable {
        case all = "全部"
        case thisMonth = "本月生日"
        case upcoming = "即将到来"
        case passed = "已过生日"
        
        var icon: String {
            switch self {
            case .all: return "list.bullet"
            case .thisMonth: return "calendar"
            case .upcoming: return "clock"
            case .passed: return "checkmark.circle"
            }
        }
    }
    
    private init() {
        loadSearchHistory()
    }
    
    // MARK: - Search History Management
    private func loadSearchHistory() {
        if let data = UserDefaults.standard.data(forKey: "searchHistory"),
           let history = try? JSONDecoder().decode([String].self, from: data) {
            searchHistory = history
        }
    }
    
    private func saveSearchHistory() {
        if let data = try? JSONEncoder().encode(searchHistory) {
            UserDefaults.standard.set(data, forKey: "searchHistory")
        }
    }
    
    func addToHistory(_ query: String) {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedQuery.isEmpty, !searchHistory.contains(trimmedQuery) else { return }
        
        searchHistory.insert(trimmedQuery, at: 0)
        // 限制历史记录数量
        if searchHistory.count > 10 {
            searchHistory = Array(searchHistory.prefix(10))
        }
        saveSearchHistory()
    }
    
    func clearHistory() {
        searchHistory.removeAll()
        saveSearchHistory()
    }
    
    func removeFromHistory(_ query: String) {
        searchHistory.removeAll { $0 == query }
        saveSearchHistory()
    }
    
    // MARK: - Advanced Search Functions
    
    /// 模糊搜索和拼音搜索
    func searchEvents(_ events: [BirthdayEventModel], query: String) -> [BirthdayEventModel] {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedQuery.isEmpty else { return filterEventsByType(events) }
        
        let filteredByQuery = events.filter { event in
            // 1. 精确匹配
            if event.name.localizedCaseInsensitiveContains(trimmedQuery) {
                return true
            }
            
            // 2. 拼音搜索
            if matchesPinyin(event.name, query: trimmedQuery) {
                return true
            }
            
            // 3. 模糊搜索（容错）
            if fuzzyMatch(event.name, query: trimmedQuery) {
                return true
            }
            
            // 4. 备注搜索
            if event.note.localizedCaseInsensitiveContains(trimmedQuery) {
                return true
            }
            
            return false
        }
        
        return filterEventsByType(filteredByQuery)
    }
    
    /// 拼音匹配
    private func matchesPinyin(_ text: String, query: String) -> Bool {
        let pinyinText = text.applyingTransform(.mandarinToLatin, reverse: false)?
            .applyingTransform(.stripDiacritics, reverse: false)?
            .replacingOccurrences(of: " ", with: "") ?? ""
        
        return pinyinText.localizedCaseInsensitiveContains(query)
    }
    
    /// 模糊匹配（简单的编辑距离算法）
    private func fuzzyMatch(_ text: String, query: String) -> Bool {
        let threshold = max(1, query.count / 3) // 允许的错误字符数
        return levenshteinDistance(text.lowercased(), query.lowercased()) <= threshold
    }
    
    /// 计算编辑距离
    private func levenshteinDistance(_ s1: String, _ s2: String) -> Int {
        let a = Array(s1)
        let b = Array(s2)
        let m = a.count
        let n = b.count
        
        var dp = Array(repeating: Array(repeating: 0, count: n + 1), count: m + 1)
        
        for i in 0...m {
            dp[i][0] = i
        }
        for j in 0...n {
            dp[0][j] = j
        }
        
        for i in 1...m {
            for j in 1...n {
                if a[i-1] == b[j-1] {
                    dp[i][j] = dp[i-1][j-1]
                } else {
                    dp[i][j] = min(dp[i-1][j], dp[i][j-1], dp[i-1][j-1]) + 1
                }
            }
        }
        
        return dp[m][n]
    }
    
    // MARK: - Filter Functions
    
    /// 根据筛选类型过滤事件
    private func filterEventsByType(_ events: [BirthdayEventModel]) -> [BirthdayEventModel] {
        switch selectedFilter {
        case .all:
            return events
        case .thisMonth:
            return getThisMonthEvents(events)
        case .upcoming:
            return getUpcomingEvents(events)
        case .passed:
            return getPassedEvents(events)
        }
    }
    
    /// 获取本月生日
    private func getThisMonthEvents(_ events: [BirthdayEventModel]) -> [BirthdayEventModel] {
        let calendar = Calendar.current
        let currentMonth = calendar.component(.month, from: Date())
        
        return events.filter { event in
            calendar.component(.month, from: event.birthdayDate) == currentMonth
        }
    }
    
    /// 获取即将到来的生日（7天内）
    private func getUpcomingEvents(_ events: [BirthdayEventModel]) -> [BirthdayEventModel] {
        let calendar = Calendar.current
        let today = Date()
        let sevenDaysLater = calendar.date(byAdding: .day, value: 7, to: today) ?? today
        
        return events.filter { event in
            let thisYearBirthday = getThisYearBirthday(for: event.birthdayDate)
            return thisYearBirthday >= today && thisYearBirthday <= sevenDaysLater
        }
    }
    
    /// 获取已过生日
    private func getPassedEvents(_ events: [BirthdayEventModel]) -> [BirthdayEventModel] {
        _ = Calendar.current
        let today = Date()
        
        return events.filter { event in
            let thisYearBirthday = getThisYearBirthday(for: event.birthdayDate)
            return thisYearBirthday < today
        }
    }
    
    /// 获取今年的生日日期
    private func getThisYearBirthday(for birthdayDate: Date) -> Date {
        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: Date())
        let birthdayComponents = calendar.dateComponents([.month, .day], from: birthdayDate)
        
        var thisYearComponents = DateComponents()
        thisYearComponents.year = currentYear
        thisYearComponents.month = birthdayComponents.month
        thisYearComponents.day = birthdayComponents.day
        
        return calendar.date(from: thisYearComponents) ?? birthdayDate
    }
    
    // MARK: - Search Suggestions
    
    /// 获取搜索建议
    func getSearchSuggestions(for query: String, from events: [BirthdayEventModel]) -> [String] {
        guard !query.isEmpty else { return Array(searchHistory.prefix(5)) }
        
        var suggestions: [String] = []
        
        // 从历史记录中匹配
        let historyMatches = searchHistory.filter { $0.localizedCaseInsensitiveContains(query) }
        suggestions.append(contentsOf: historyMatches)
        
        // 从事件名称中匹配
        let nameMatches = events.compactMap { event in
            event.name.localizedCaseInsensitiveContains(query) ? event.name : nil
        }
        suggestions.append(contentsOf: nameMatches)
        
        // 去重并限制数量
        return Array(Set(suggestions)).prefix(8).map { $0 }
    }
    
    // MARK: - Utility Functions
    
    func performSearch(with query: String) {
        isSearching = true
        searchQuery = query
        
        // 添加到历史记录
        if !query.isEmpty {
            addToHistory(query)
        }
        
        // 模拟搜索延迟（实际项目中可能需要）
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.isSearching = false
        }
    }
    
    func clearSearch() {
        searchQuery = ""
        selectedFilter = .all
    }
}

// MARK: - Search Result Highlighting

extension SearchManager {
    /// 高亮搜索结果
    func highlightedText(for text: String, query: String) -> AttributedString {
        var attributedString = AttributedString(text)
        
        guard !query.isEmpty else { return attributedString }
        
        let ranges = text.ranges(of: query, options: .caseInsensitive)
        for range in ranges {
            let attributedRange = Range(range, in: attributedString)
            if let attributedRange = attributedRange {
                attributedString[attributedRange].backgroundColor = .yellow.opacity(0.3)
                attributedString[attributedRange].foregroundColor = .primary
            }
        }
        
        return attributedString
    }
}

// MARK: - String Extension for Range Finding

private extension String {
    func ranges(of searchString: String, options: String.CompareOptions = []) -> [Range<String.Index>] {
        var ranges: [Range<String.Index>] = []
        var searchRange = startIndex..<endIndex
        
        while let range = range(of: searchString, options: options, range: searchRange) {
            ranges.append(range)
            searchRange = range.upperBound..<endIndex
        }
        
        return ranges
    }
}

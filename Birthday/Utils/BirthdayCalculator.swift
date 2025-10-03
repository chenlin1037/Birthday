//
//  BirthdayCalculator.swift
//  Birthday
//
//  Created by Assistant on 2025/9/24.
//

import Foundation

/// 生日计算工具类
/// 提供生日相关的计算功能，包括倒计时、年龄计算等
struct BirthdayCalculator {
    
    // MARK: - 倒计时计算
    
    /// 计算距离生日的天数
    /// - Parameters:
    ///   - birthdayDate: 生日日期
    ///   - currentDate: 当前日期，默认为当前时间
    /// - Returns: 距离生日的天数，0表示今天是生日
    static func daysUntilBirthday(_ birthdayDate: Date, currentDate: Date = Date()) -> Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: currentDate)
        let currentYear = calendar.component(.year, from: today)
        let birthMonthAndDay = calendar.dateComponents([.month, .day], from: birthdayDate)

        // 创建今年的生日日期
        var birthdayThisYear = DateComponents()
        birthdayThisYear.year = currentYear
        birthdayThisYear.month = birthMonthAndDay.month
        birthdayThisYear.day = birthMonthAndDay.day

        guard let birthdayDate = calendar.date(from: birthdayThisYear) else { return 0 }

        // 如果今年的生日已经过了，计算到明年生日的天数
        if birthdayDate < today {
            var birthdayNextYear = birthdayThisYear
            birthdayNextYear.year = currentYear + 1
            guard let nextBirthdayDate = calendar.date(from: birthdayNextYear) else { return 0 }
            let components = calendar.dateComponents([.day], from: today, to: nextBirthdayDate)
            return components.day ?? 0
        } else {
            // 今年的生日还没到，计算剩余天数
            let components = calendar.dateComponents([.day], from: today, to: birthdayDate)
            return components.day ?? 0
        }
    }
    
    /// 获取生日状态信息（文本和颜色）
    /// - Parameters:
    ///   - birthdayDate: 生日日期
    ///   - currentDate: 当前日期，默认为当前时间
    /// - Returns: 包含状态文本和颜色的元组
    static func birthdayStatus(for birthdayDate: Date, currentDate: Date = Date()) -> (text: String, color: String) {
        let days = daysUntilBirthday(birthdayDate, currentDate: currentDate)
        
        switch days {
        case 0:
            return ("今天生日！", "red")
        case 1:
            return ("明天生日", "orange")
        case 2...7:
            return ("还有\(days)天", "blue")
        default:
            return ("还有\(days)天", "secondary")
        }
    }
    
    // MARK: - 年龄计算
    
    /// 计算当前年龄
    /// - Parameters:
    ///   - birthdayDate: 生日日期
    ///   - currentDate: 当前日期，默认为当前时间
    /// - Returns: 当前年龄
    static func currentAge(from birthdayDate: Date, currentDate: Date = Date()) -> Int {
        let calendar = Calendar.current
        let ageComponents = calendar.dateComponents([.year], from: birthdayDate, to: currentDate)
        return ageComponents.year ?? 0
    }
    
    /// 计算下次生日时的年龄
    /// - Parameters:
    ///   - birthdayDate: 生日日期
    ///   - currentDate: 当前日期，默认为当前时间
    /// - Returns: 下次生日时的年龄
    static func nextBirthdayAge(from birthdayDate: Date, currentDate: Date = Date()) -> Int {
        let currentAge = currentAge(from: birthdayDate, currentDate: currentDate)
        let daysUntil = daysUntilBirthday(birthdayDate, currentDate: currentDate)
        
        // 如果今天是生日，返回当前年龄；否则返回下一年的年龄
        return daysUntil == 0 ? currentAge : currentAge + 1
    }
    
    // MARK: - 日期格式化
    
    /// 格式化生日日期显示
    /// - Parameter birthdayDate: 生日日期
    /// - Returns: 格式化后的日期字符串 (MM月dd日)
    static func formatBirthdayDate(_ birthdayDate: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM月dd日"
        return formatter.string(from: birthdayDate)
    }
    
    /// 获取下次生日的完整日期
    /// - Parameters:
    ///   - birthdayDate: 生日日期
    ///   - currentDate: 当前日期，默认为当前时间
    /// - Returns: 下次生日的完整日期
    static func nextBirthdayDate(from birthdayDate: Date, currentDate: Date = Date()) -> Date? {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: currentDate)
        let currentYear = calendar.component(.year, from: today)
        let birthMonthAndDay = calendar.dateComponents([.month, .day], from: birthdayDate)

        // 创建今年的生日日期
        var birthdayThisYear = DateComponents()
        birthdayThisYear.year = currentYear
        birthdayThisYear.month = birthMonthAndDay.month
        birthdayThisYear.day = birthMonthAndDay.day

        guard let birthdayDate = calendar.date(from: birthdayThisYear) else { return nil }

        // 如果今年的生日已经过了，返回明年的生日日期
        if birthdayDate < today {
            var birthdayNextYear = birthdayThisYear
            birthdayNextYear.year = currentYear + 1
            return calendar.date(from: birthdayNextYear)
        } else {
            // 今年的生日还没到，返回今年的生日日期
            return birthdayDate
        }
    }
    
    // MARK: - 便利方法
    
    /// 检查是否为生日当天
    /// - Parameters:
    ///   - birthdayDate: 生日日期
    ///   - currentDate: 当前日期，默认为当前时间
    /// - Returns: 是否为生日当天
    static func isBirthdayToday(_ birthdayDate: Date, currentDate: Date = Date()) -> Bool {
        return daysUntilBirthday(birthdayDate, currentDate: currentDate) == 0
    }
    
    /// 检查生日是否在指定天数内
    /// - Parameters:
    ///   - birthdayDate: 生日日期
    ///   - days: 指定天数
    ///   - currentDate: 当前日期，默认为当前时间
    /// - Returns: 生日是否在指定天数内
    static func isBirthdayWithin(_ days: Int, of birthdayDate: Date, currentDate: Date = Date()) -> Bool {
        let daysUntil = daysUntilBirthday(birthdayDate, currentDate: currentDate)
        return daysUntil <= days
    }
}


//
// calendarTabView.swift
// Birthday
//
// 2025/08/23 by luckly

import SwiftUI
import UIKit

struct calendarTabView: View {
    static let calendar = Calendar(identifier: .gregorian)
    @State private var months: [Date] = []
    @State private var currentMonthForTabView: Date
    @Binding var selectedDate: Date
    @AppStorage("showLunarCalendar") private var showLunar = false
    @AppStorage("startWithMonday") private var startWithMonday = false

    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager
    @EnvironmentObject var store: EventStore

    init(selectedDate: Binding<Date>) {
        _selectedDate = selectedDate
        _currentMonthForTabView = State(initialValue: Self.calendar.startOfMonth(for: Date()))
    }

    var body: some View {
        TabView(selection: $currentMonthForTabView) {
            ForEach(months, id: \.self) { month in
                MonthlyView( month: month, events: store.events, selectedDate: $selectedDate)
                    .tag(month)
            }
        }
        .frame(height: adaptiveManager.height(358))
        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
        .onChange(of: currentMonthForTabView) { _, newMonth in
            let impactFeedback = UIImpactFeedbackGenerator(style: .light)
            impactFeedback.impactOccurred()
            updateSelectedDate(to: newMonth)
            updateMonths(for: newMonth)
        }
        .onChange(of: selectedDate) { _, newDate in
            let newMonth = Self.calendar.startOfMonth(for: newDate)
            if currentMonthForTabView != newMonth {
                currentMonthForTabView = newMonth
            }
        }
        .onAppear {
            let initialMonth = Self.calendar.startOfMonth(for: selectedDate)
            months = generateMonths(for: initialMonth)
            currentMonthForTabView = initialMonth
        }
    }
}

// MARK: - Helper Methods

private extension calendarTabView {
    //生成月份
    func generateMonths(for month: Date) -> [Date] {
        let calendar = Self.calendar
        guard let previousMonth = calendar.date(byAdding: .month, value: -1, to: month),
              let nextMonth = calendar.date(byAdding: .month, value: 1, to: month) else
        {
            return []
        }
        return [previousMonth, month, nextMonth]
    }

    //更新月份
    func updateMonths(for currentMonth: Date) {
        if months.count < 2 || months[1] != currentMonth {
            months = generateMonths(for: currentMonth)
        }
    }

    //更新选中的日期
    func updateSelectedDate(to newMonth: Date) {
        let calendar = Self.calendar
        let selectedDay = calendar.component(.day, from: selectedDate)
        let newMonthComponents = calendar.dateComponents([.year, .month], from: newMonth)

        guard let year = newMonthComponents.year, let month = newMonthComponents.month else { return }

        if let range = calendar.range(of: .day, in: .month, for: newMonth) {
            let maxDay = range.count
            let day = min(selectedDay, maxDay)

            if let newDate = calendar.date(from: DateComponents(year: year, month: month, day: day)) {
                selectedDate = newDate
            }
        }
    }
}

extension Calendar {
    // 获取某个月份的开始日期
    func startOfMonth(for date: Date) -> Date {
        let components = dateComponents([.year, .month], from: date)
        return self.date(from: components)!
    }
}

#Preview {
    calendarTabView(selectedDate: .constant(Date()))
}

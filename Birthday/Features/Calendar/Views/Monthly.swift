import SwiftUI

struct MonthlyView: View {
    let month: Date
    let events: [BirthdayEventModel]
    @AppStorage("showLunarCalendar") private var showLunar = false
    @AppStorage("startWithMonday") private var startWithMonday = false

    @Binding var selectedDate: Date
    @StateObject private var eventDataManager = EventDataManager.shared

    init( month: Date, events: [BirthdayEventModel], selectedDate: Binding<Date>) {
        self.month = month
        self.events = events
        self._selectedDate = selectedDate
    }

    // 静态Calendar实例，优化性能
    private static let calendar = Calendar(identifier: .gregorian)
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager

    var body: some View {
        VStack(spacing: 0) {
            // 日历网格
            GridView
        }
        .frame(height: adaptiveManager.height(500))
        .onAppear {
            // 更新事件数据管理器
            eventDataManager.updateEvents(events)
            // 预加载相邻月份的数据
            eventDataManager.preloadEventsForMonthRange(startMonth: month, monthCount: 3)
        }
        .onChange(of: events) { _, newEvents in
            eventDataManager.updateEvents(newEvents)
        }
    }
}

// MARK: - View Components

private extension MonthlyView {
    @ViewBuilder
    var GridView: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: adaptiveManager.spacing(2)), count: 7),
            spacing: adaptiveManager.spacing(2)
        ) {
            ForEach(datesInGrid, id: \.self) { date in
                DailyView(
                    date: date,
                    isInCurrentMonth: Self.calendar.isDate(date, equalTo: month, toGranularity: .month),
                    isToday: Self.calendar.isDateInToday(date),
                    isSelected: Self.calendar.isDate(date, inSameDayAs: selectedDate),
                    events: eventDataManager.eventsForDate(date),
                    onTapAction: {
                        selectedDate = date
                    }
                )
            }
        }
        .padding(.horizontal, adaptiveManager.spacing(10)) // 稍微减少网格的水平内边距
        .animation(.easeInOut(duration: 0.3), value: selectedDate)
    }
}

// MARK: - Computed Properties

private extension MonthlyView {
    // 优化的日期网格生成
    var datesInGrid: [Date] {
        guard let monthInterval = Self.calendar.dateInterval(of: .month, for: month) else {
            return []
        }

        let monthStart = monthInterval.start
        let firstWeekday = Self.calendar.component(.weekday, from: monthStart)

        // 计算网格开始位置的偏移量
        let offset = calculateGridOffset(firstWeekday: firstWeekday)

        guard let gridStart = Self.calendar.date(byAdding: .day, value: -offset, to: monthStart) else {
            return []
        }

        // 生成6周共42天的日期数组
        return (0 ..< 42).compactMap { dayOffset in
            Self.calendar.date(byAdding: .day, value: dayOffset, to: gridStart)
        }
    }

    // 计算网格偏移量
    func calculateGridOffset(firstWeekday: Int) -> Int {
        if startWithMonday {
            // 周一开始：周日=1需要偏移6天，周一=2偏移0天，周二=3偏移1天...
            return firstWeekday == 1 ? 6 : firstWeekday - 2
        } else {
            // 周日开始：周日=1偏移0天，周一=2偏移1天...
            return firstWeekday - 1
        }
    }
}

private extension MonthlyView {
    // 优化的事件查找方法
    func eventsForDate(_ date: Date) -> [BirthdayEventModel] {
        let components = Self.calendar.dateComponents([.month, .day], from: date)
        guard let month = components.month, let day = components.day else {
            return []
        }

        let key = "\(month)-\(day)"
        return eventMap[key] ?? []
    }

    // 预计算的事件映射，避免重复计算
    private var eventMap: [String: [BirthdayEventModel]] {
        let allEvents = events
        var map: [String: [BirthdayEventModel]] = [:]

        for event in allEvents {
            let components = Self.calendar.dateComponents([.month, .day], from: event.birthdayDate)
            if let month = components.month, let day = components.day {
                let key = "\(month)-\(day)"
                map[key, default: []].append(event)
            }
        }

        return map
    }
}



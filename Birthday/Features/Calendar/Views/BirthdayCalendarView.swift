//
//  BirthdayCalendarView.swift
//  MinCalendar
//
//  Created by luckly on 2025/8/11.
//
import SwiftUI

struct BirthdayCalendarView: View {
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager
    @EnvironmentObject var eventStore: EventStore
    @ObservedObject private var themeManager = ThemeManager.shared
    @State private var selectedDate = Date()
    @AppStorage("showLunarCalendar") private var showLunar = false
    @AppStorage("startWithMonday") private var startWithMonday = false
    @State private var navigateToSettings = false
    @State private var navigateToAddEventView = false
    @State private var showingSettings = false
    @State private var showingDatePicker = false
    @State private var pickerYear = 0
    @State private var pickerMonth = 0
    @State private var pickerDay = 0
    @State private var showAddEventView = false

    private let calendar = Calendar(identifier: .gregorian)

    // MARK: - Helper Functions

    private func isToday(_ date: Date) -> Bool {
        calendar.isDate(date, inSameDayAs: Date())
    }

    // MARK: - 悬浮的添加按钮

    // MARK: - Floating Today Button

    var body: some View {
        NavigationStack {
            ZStack {
                ScrollView {
                    VStack {
                        WeekDayView()

                        calendarTabView(
                            selectedDate: $selectedDate,
                        )

                        Divider()
                            .padding(.horizontal)

                        BirthdayEvent(
                            selectedDate: $selectedDate)
                    }
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(isPresented: $navigateToSettings) {
                SettingsView()
            }
            .navigationDestination(isPresented: $navigateToAddEventView) {
                AddEventView(
                    store: eventStore,
                    showAddEventView: $navigateToAddEventView,
                    selectedDate: $selectedDate
                )
            }

            .toolbar {
                ToolbarItem(placement: .principal) {
                    dateNavigationControls
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add Birthday", systemImage: "plus", action: {
                        // showAddEventView = true
                        navigateToAddEventView = true
                    })
                }

                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Settings", systemImage: "slider.horizontal.3", action: {
                        navigateToSettings = true
                    })
                }
            }
            .onAppear {
                updatePickerValues()
            }
            .onChange(of: selectedDate) { _, _ in
                updatePickerValues()
            }

            .sheet(isPresented: $showingDatePicker) {
                DatePickerView(
                    selectedDate: $selectedDate,
                    pickerYear: $pickerYear,
                    pickerMonth: $pickerMonth,
                    pickerDay: $pickerDay,
                    showingDatePicker: $showingDatePicker
                )
                .presentationDetents([.fraction(0.5)])
            }
            .sheet(isPresented: $showAddEventView) {
                AddEventView(
                    store: eventStore,
                    showAddEventView: $showAddEventView,
                    selectedDate: $selectedDate
                )
                .presentationDetents([.fraction(0.5)])
            }
        }
    }
}

extension Calendar {
    func daysUntilBirthday(_ date: Date) -> Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let currentYear = calendar.component(.year, from: today)
        let birthMonthAndDay = calendar.dateComponents([.month, .day], from: date)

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
}

// 将pickerSection作为可被任何视图使用的组件
struct DateselectView: View {
    @Binding var selectedDate: Date
    @Binding var pickerYear: Int
    @Binding var pickerMonth: Int
    @Binding var pickerDay: Int
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager
    @ObservedObject private var themeManager = ThemeManager.shared

    private let calendar = Calendar(identifier: .gregorian)

    private static var currentYear: Int {
        Calendar.current.component(.year, from: Date())
    }

    @State private var yearRange: ClosedRange<Int> = {
        let current = Calendar.current.component(.year, from: Date())
        return (current - 50) ... (current + 50)
    }()

    var body: some View {
        VStack(spacing: adaptiveManager.spacing(16)) {
            HStack(spacing: adaptiveManager.spacing(24)) {
                yearPicker
                monthPicker
                dayPicker
            }
            .padding(.horizontal, adaptiveManager.spacing(20))
            .padding(.vertical, adaptiveManager.spacing(16))
            .background(
                RoundedRectangle(cornerRadius: adaptiveManager.spacing(12))
                    .fill(pickerBackgroundColor)
            )
            .padding(.horizontal, adaptiveManager.spacing(16))
            .onChange(of: pickerMonth) { _, _ in
                validateAndAdjustDay()
            }
            .onChange(of: pickerYear) { _, _ in
                validateAndAdjustDay()
            }
        }
    }

    private var yearPicker: some View {
        VStack(spacing: adaptiveManager.spacing(8)) {
            Text("年份")
                .font(.system(size: adaptiveManager.fontSize(16), weight: .semibold))
                .foregroundStyle(labelColor)

            Picker("year", selection: $pickerYear) {
                ForEach(yearRange, id: \.self) { year in
                    Text("\(year, format: .number.grouping(.never))")
                        .tag(year)
                        .font(.system(size: adaptiveManager.fontSize(18)))
                        .foregroundStyle(textColor)
                }
            }
            .pickerStyle(.wheel)
        }
        .frame(maxWidth: .infinity)
    }

    private var monthPicker: some View {
        VStack(spacing: adaptiveManager.spacing(8)) {
            Text("月份")
                .font(.system(size: adaptiveManager.fontSize(16), weight: .semibold))
                .foregroundStyle(labelColor)

            Picker("month", selection: $pickerMonth) {
                ForEach(1 ... 12, id: \.self) { month in
                    Text("\(month)")
                        .tag(month)
                        .font(.system(size: adaptiveManager.fontSize(18)))
                        .foregroundStyle(textColor)
                }
            }
            .pickerStyle(.wheel)
        }
        .frame(maxWidth: .infinity)
    }

    private var dayPicker: some View {
        VStack(spacing: adaptiveManager.spacing(8)) {
            Text("日期")
                .font(.system(size: adaptiveManager.fontSize(16), weight: .semibold))
                .foregroundStyle(labelColor)

            Picker("day", selection: $pickerDay) {
                ForEach(1 ... daysInCurrentMonth, id: \.self) { day in
                    Text("\(day)")
                        .tag(day)
                        .font(.system(size: adaptiveManager.fontSize(18)))
                        .foregroundStyle(textColor)
                }
            }
            .pickerStyle(.wheel)
        }
        .frame(maxWidth: .infinity)
    }

    private var daysInCurrentMonth: Int {
        let dateComponents = DateComponents(year: pickerYear, month: pickerMonth)
        guard let date = calendar.date(from: dateComponents),
              let range = calendar.range(of: .day, in: .month, for: date)
        else {
            return 30 // 默认返回30天
        }
        return range.count
    }

    private func validateAndAdjustDay() {
        let maxDays = daysInCurrentMonth
        if pickerDay > maxDays {
            pickerDay = maxDays
        }
    }

    // MARK: - Theme Colors

    private var pickerBackgroundColor: Color {
        switch themeManager.currentTheme {
        case .system:
            return Color(.secondarySystemBackground)
        case .light:
            return Color(.systemGray6)
        case .dark:
            return Color(.systemGray5)
        }
    }

    private var labelColor: Color {
        switch themeManager.currentTheme {
        case .system:
            return .primary
        case .light:
            return .black
        case .dark:
            return .white
        }
    }

    private var textColor: Color {
        switch themeManager.currentTheme {
        case .system:
            return .primary
        case .light:
            return .black
        case .dark:
            return .white
        }
    }
}

// MARK: - BirthdayCalendarView Extensions

private extension BirthdayCalendarView {
    var settingsButton: some View {
        Button(action: { showingSettings = true }) {
            Image(systemName: "ellipsis")
                // .foregroundStyle(iconColor)
                .fontWeight(.semibold)
        }
    }

    var dateNavigationControls: some View {
        Button(action: {
            prepareAndShowDatePicker()
        }) {
            HStack(spacing: adaptiveManager.spacing(2)) {
                Text(formatSelectedDate())
                    .font(.system(size: adaptiveManager.fontSize(18), weight: .bold))
                    .foregroundStyle(textColor)
                // 添加下拉箭头
                Image(systemName: "arrowtriangle.down")
                    .foregroundStyle(iconColor)
                    .fontWeight(.semibold)
            }
        }
        .accessibilityLabel("选择日期")
    }

    func updatePickerValues() {
        let components = calendar.dateComponents([.year, .month, .day], from: selectedDate)
        pickerYear = components.year ?? calendar.component(.year, from: Date())
        pickerMonth = components.month ?? calendar.component(.month, from: Date())
        pickerDay = components.day ?? calendar.component(.day, from: Date())
    }

    func prepareAndShowDatePicker() {
        updatePickerValues()
        showingDatePicker = true
    }

    func formatSelectedDate() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月"
        return formatter.string(from: selectedDate)
    }

    // MARK: - Theme Colors

    var iconColor: Color {
        switch themeManager.currentTheme {
        case .system:
            return .primary
        case .light:
            return .black
        case .dark:
            return .white
        }
    }

    var textColor: Color {
        switch themeManager.currentTheme {
        case .system:
            return .primary
        case .light:
            return .black
        case .dark:
            return .white
        }
    }
}

// MARK: - DatePickerView

struct DatePickerView: View {
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager
    @ObservedObject private var themeManager = ThemeManager.shared
    @Binding var selectedDate: Date
    @Binding var pickerYear: Int
    @Binding var pickerMonth: Int
    @Binding var pickerDay: Int
    @Binding var showingDatePicker: Bool

    private let calendar = Calendar(identifier: .gregorian)

    private static var currentYear: Int {
        Calendar.current.component(.year, from: Date())
    }

    @State private var yearRange: ClosedRange<Int> = {
        let current = Calendar.current.component(.year, from: Date())
        return (current - 50) ... (current + 50)
    }()

    var body: some View {
        NavigationView {
            VStack(spacing: adaptiveManager.spacing(20)) {
                DateselectView(selectedDate: $selectedDate, pickerYear: $pickerYear, pickerMonth: $pickerMonth, pickerDay: $pickerDay)
                Spacer()
            }
            .padding(.top, adaptiveManager.spacing(16))
            .background(backgroundColor)
            .navigationTitle("选择日期")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") {
                        showingDatePicker = false
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") {
                        updateSelectedDate()
                        showingDatePicker = false
                    }
                    .font(.system(size: adaptiveManager.fontSize(16), weight: .medium))
                }
            }
            .onChange(of: pickerMonth) { _, _ in
                validateAndAdjustDay()
            }
            .onChange(of: pickerYear) { _, newYear in
                checkAndExpandYearRange(selectedYear: newYear)
                validateAndAdjustDay()
            }
        }
    }

    // MARK: - Computed Properties

    private var daysInCurrentMonth: Int {
        let dateComponents = DateComponents(year: pickerYear, month: pickerMonth)
        guard let date = calendar.date(from: dateComponents),
              let range = calendar.range(of: .day, in: .month, for: date)
        else {
            return 30 // 默认返回30天
        }
        return range.count
    }

    // MARK: - Private Methods

    private func checkAndExpandYearRange(selectedYear: Int) {
        if selectedYear < yearRange.lowerBound + 5 {
            yearRange = (selectedYear - 10) ... (yearRange.upperBound)
        } else if selectedYear > yearRange.upperBound - 5 {
            yearRange = yearRange.lowerBound ... (selectedYear + 10)
        }
    }

    private func validateAndAdjustDay() {
        let maxDays = daysInCurrentMonth
        if pickerDay > maxDays {
            pickerDay = maxDays
        }
    }

    private func updateSelectedDate() {
        var components = DateComponents()
        components.year = pickerYear
        components.month = pickerMonth
        components.day = pickerDay

        if let newDate = calendar.date(from: components) {
            selectedDate = newDate
        }
    }

    // MARK: - Theme Colors

    private var backgroundColor: Color {
        switch themeManager.currentTheme {
        case .system:
            return Color(.systemGroupedBackground)
        case .light:
            return Color(.systemGroupedBackground)
        case .dark:
            return Color(.systemGroupedBackground)
        }
    }
}

#Preview("Light Mode") {
    BirthdayCalendarView()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    BirthdayCalendarView()
        .preferredColorScheme(.dark)
}

#Preview("DatePicker Light") {
    DatePickerView(
        selectedDate: .constant(Date()),
        pickerYear: .constant(2025),
        pickerMonth: .constant(10),
        pickerDay: .constant(5),
        showingDatePicker: .constant(true)
    )
    .preferredColorScheme(.light)
}

#Preview("DatePicker Dark") {
    DatePickerView(
        selectedDate: .constant(Date()),
        pickerYear: .constant(2025),
        pickerMonth: .constant(10),
        pickerDay: .constant(5),
        showingDatePicker: .constant(true)
    )
    .preferredColorScheme(.dark)
}

#Preview("Navigation Controls Light") {
    NavigationStack {
        VStack {
            Text("导航控件测试")
                .font(.title)
            Spacer()
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                BirthdayCalendarView().dateNavigationControls
            }

            ToolbarItem(placement: .navigationBarTrailing) {
                BirthdayCalendarView().settingsButton
            }
        }
    }
    .preferredColorScheme(.light)
}

#Preview("Navigation Controls Dark") {
    NavigationStack {
        VStack {
            Text("导航控件测试")
                .font(.title)
            Spacer()
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                BirthdayCalendarView().dateNavigationControls
            }

            ToolbarItem(placement: .navigationBarTrailing) {
                BirthdayCalendarView().settingsButton
            }
        }
    }
    .preferredColorScheme(.dark)
}

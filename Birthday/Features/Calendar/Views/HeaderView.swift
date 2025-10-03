//
//  HeaderView.swift
//  Birthday
//
//  Created by luckly on 2025/8/23.
//

import SwiftUI

// MARK: - HeaderView

struct HeaderView: View {
    @ObservedObject private var themeManager = ThemeManager.shared
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager
    private let calendar = Calendar.current
    @Binding var selectedDate: Date
    @AppStorage("showLunarCalendar") private var showLunar = false
    @AppStorage("startWithMonday") private var startWithMonday = false
    @State private var pickerYear = 0
    @State private var pickerMonth = 0
    @State private var pickerDay = 0
    @State private var showingSettings = false
    @State private var showingDatePicker = false

    var body: some View {
        HStack {
            settingsButton
                .padding(.horizontal, adaptiveManager.spacing(8))
            Spacer()
            dateNavigationControls
            Spacer()
        }
        .padding(.horizontal, adaptiveManager.spacing(16))
        .onAppear {
            updatePickerValues()
        }
        .onChange(of: selectedDate) { _, _ in
            updatePickerValues()
        }
        .sheet(isPresented: $showingSettings) {
            CalendarSettingsView(
                showingSettings: $showingSettings,
                showLunar: $showLunar,
                startWithMonday: $startWithMonday
            )
            .presentationDetents([.medium])
        }
        .sheet(isPresented: $showingDatePicker) {
            DatePickerView(
                selectedDate: $selectedDate,
                pickerYear: $pickerYear,
                pickerMonth: $pickerMonth,
                pickerDay: $pickerDay,
                showingDatePicker: $showingDatePicker
            )
            .presentationDetents([.medium])
        }
    }

    private var titleColor: Color {
        // 根据当前主题返回对应颜色，跟随系统、浅色、深色
        switch themeManager.currentTheme {
        case .system:
            return .primary
        case .light:
            return .black
        case .dark:
            return .white
        }
    }

    // MARK: - Subviews

    private var settingsButton: some View {
        Button(action: { showingSettings = true }) {
            Image(systemName: "gear")
                .foregroundStyle(.primary)
                .fontWeight(.semibold)
        }
        .accessibilityLabel("设置")
    }
    

    private var dateNavigationControls: some View {
        HStack(spacing: adaptiveManager.spacing(6)) {
            Button(action: { changeMonth(by: -1) }) {
                Image(systemName: "chevron.left")
                    .foregroundStyle(titleColor)
                    .fontWeight(.semibold)
            }
            .accessibilityLabel("上个月")

            Button(action: {
                prepareAndShowDatePicker()
            }) {
                Text(formatSelectedDate())
                    // .foregroundStyle(.primary)
                    // .font(.headline)
                    // .fontWeight(.medium)
                    .font(.system(size: adaptiveManager.fontSize(20), weight: .bold))
                    .foregroundStyle(titleColor)
            }
            .accessibilityLabel("选择日期")

            Button(action: { changeMonth(by: 1) }) {
                Image(systemName: "chevron.right")
                    .foregroundStyle(titleColor)
                    .fontWeight(.semibold)
            }
            .accessibilityLabel("下个月")
        }
    }

    // MARK: - Private Methods

    private func changeMonth(by months: Int) {
        withAnimation(.easeInOut(duration: 0.3)) {
            if let newDate = calendar.date(byAdding: .month, value: months, to: selectedDate) {
                selectedDate = newDate
            }
        }
    }

    private func updatePickerValues() {
        let components = calendar.dateComponents([.year, .month, .day], from: selectedDate)
        pickerYear = components.year ?? calendar.component(.year, from: Date())
        pickerMonth = components.month ?? calendar.component(.month, from: Date())
        pickerDay = components.day ?? calendar.component(.day, from: Date())
    }

    private func prepareAndShowDatePicker() {
        updatePickerValues()
        showingDatePicker = true
    }

    private func formatSelectedDate() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月"
        return formatter.string(from: selectedDate)
    }
}

// MARK: - CalendarSettingsView

struct CalendarSettingsView: View {
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager
    @Binding var showingSettings: Bool
    @Binding var showLunar: Bool
    @Binding var startWithMonday: Bool
    @AppStorage("startWithMonday") private var startWithMondayStorage = false
    @AppStorage("showLunarCalendar") private var showLunarCalendarStorage = false

    var body: some View {
        NavigationView {
            Form {
                Section("显示设置") {
                    Toggle("显示农历", isOn: $showLunar)
                        .onChange(of: showLunar) { _, newValue in
                            showLunarCalendarStorage = newValue
                        }
                }

                Section("日历设置") {
                    Toggle("星期一开始", isOn: $startWithMonday)
                        .onChange(of: startWithMonday) { _, newValue in
                            startWithMondayStorage = newValue
                        }
                }

                Section {
                    HStack {
                        Image(systemName: "info.circle")
                            .foregroundColor(.blue)
                        Text("设置将自动保存")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("日历设置")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                showLunar = showLunarCalendarStorage
                startWithMonday = startWithMondayStorage
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") {
                        showingSettings = false
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") {
                        showingSettings = false
                    }
                    .font(.system(size: adaptiveManager.fontSize(16), weight: .medium))
                }
            }
        }
    }
}

// MARK: - DatePickerView

struct DatePickerView: View {
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager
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
                // Picker 容器
                // pickerSection
                DateselectView(selectedDate: $selectedDate, pickerYear: $pickerYear, pickerMonth: $pickerMonth, pickerDay: $pickerDay)

                // 快速选择按钮
                quickSelectionButtons

                Spacer()
            }
            .padding(.top, adaptiveManager.spacing(16))
            .background(Color(.systemGroupedBackground)) // 添加主背景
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

    // MARK: - Subviews

    private var quickSelectionButtons: some View {
        VStack(spacing: adaptiveManager.spacing(16)) {
            Text("快速选择")
                .font(.system(size: adaptiveManager.fontSize(14), weight: .medium))
                .foregroundColor(.secondary)

            HStack(spacing: adaptiveManager.spacing(12)) {
                Button("今天") {
                    setToToday()
                }
                .buttonStyle(.bordered)
                .font(.system(size: adaptiveManager.fontSize(15), weight: .medium))

                Button("明天") {
                    setToTomorrow()
                }
                .buttonStyle(.bordered)
                .font(.system(size: adaptiveManager.fontSize(15), weight: .medium))

                Button("下周") {
                    setToNextWeek()
                }
                .buttonStyle(.bordered)
                .font(.system(size: adaptiveManager.fontSize(15), weight: .medium))
            }
        }
        .padding(.horizontal, adaptiveManager.spacing(20))
        .padding(.vertical, adaptiveManager.spacing(16))
        .background(
            RoundedRectangle(cornerRadius: adaptiveManager.spacing(12))
                .fill(Color(.systemGroupedBackground))
        )
        .padding(.horizontal, adaptiveManager.spacing(16))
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

    private func setToToday() {
        let today = Date()
        let components = calendar.dateComponents([.year, .month, .day], from: today)
        pickerYear = components.year ?? Self.currentYear
        pickerMonth = components.month ?? 1
        pickerDay = components.day ?? 1
    }

    private func setToTomorrow() {
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        let components = calendar.dateComponents([.year, .month, .day], from: tomorrow)
        pickerYear = components.year ?? Self.currentYear
        pickerMonth = components.month ?? 1
        pickerDay = components.day ?? 1
    }

    private func setToNextWeek() {
        let nextWeek = calendar.date(byAdding: .weekOfYear, value: 1, to: Date()) ?? Date()
        let components = calendar.dateComponents([.year, .month, .day], from: nextWeek)
        pickerYear = components.year ?? Self.currentYear
        pickerMonth = components.month ?? 1
        pickerDay = components.day ?? 1
    }
}

#Preview("Light") {
    HeaderView(
        selectedDate: .constant(Date()),
    )
}

#Preview("Dark") {
    HeaderView(
        selectedDate: .constant(Date()),
    )
    .preferredColorScheme(.dark)
}

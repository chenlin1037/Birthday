//
//  BirthdayCalendarView.swift
//  MinCalendar
//
//  Created by luckly on 2025/8/11.
//
import SwiftUI

struct BirthdayCalendarView: View {
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager
    @State private var selectedDate = Date()
    @AppStorage("showLunarCalendar") private var showLunar = false
    @AppStorage("startWithMonday") private var startWithMonday = false

    private let calendar = Calendar(identifier: .gregorian)

    // MARK: - Helper Functions

    private func isToday(_ date: Date) -> Bool {
        calendar.isDate(date, inSameDayAs: Date())
    }

    // MARK: - Floating Today Button

    private var floatingTodayButton: some View {
        Button(action: {
            // 添加触觉反馈
            let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
            impactFeedback.impactOccurred()
            
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                selectedDate = Date()
            }
        }) {
            HStack(spacing: adaptiveManager.spacing(4)) {
                Image(systemName: "calendar.circle.fill")
                    .font(.system(size: adaptiveManager.fontSize(14), weight: .semibold))
                Text("今天")
                    .font(.system(size: adaptiveManager.fontSize(12), weight: .bold))
            }
            .foregroundStyle(.white)
            .adaptivePadding(.horizontal, 12)
            .adaptivePadding(.vertical, 8)
            .background(
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [.blue, .blue.opacity(0.8), .blue.opacity(0.9)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: .blue.opacity(0.4), radius: 8, x: 0, y: 4)
                    .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
            )
        }
        .scaleEffect(1.0)
        .animation(.spring(response: 0.4, dampingFraction: 0.6), value: selectedDate)
        .transition(.asymmetric(
            insertion: .scale.combined(with: .opacity).combined(with: .move(edge: .trailing)),
            removal: .scale.combined(with: .opacity).combined(with: .move(edge: .trailing))
        ))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ScrollView {
                    VStack {
                        Spacer()
                            .frame(height: 10)

                        HeaderView(
                            selectedDate: $selectedDate,
                        )
                        // Divider()
                        WeekDayView()

                        calendarTabView(
                            selectedDate: $selectedDate,
                        )

                        Divider()
                            .padding(.horizontal)

                        // Spacer()

                        BirthdayEvent(
                            selectedDate: $selectedDate)
                    }
                }

                // 悬浮的今天按钮
                if !isToday(selectedDate) {
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            floatingTodayButton
                                .padding(.trailing, adaptiveManager.spacing(20))
                                .padding(.bottom, adaptiveManager.spacing(20))
                        }
                    }
                    .animation(.spring(response: 0.5, dampingFraction: 0.8), value: isToday(selectedDate))
                }
            }
            .background(Color(.systemGroupedBackground))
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

//将pickerSection作为可被任何视图使用的组件
struct DateselectView: View {
    @Binding var selectedDate: Date
    @Binding var pickerYear: Int
    @Binding var pickerMonth: Int
    @Binding var pickerDay: Int
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager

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
                    .fill(Color(.secondarySystemBackground))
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
                .foregroundColor(.primary)

            Picker("year", selection: $pickerYear) {
                ForEach(yearRange, id: \.self) { year in
                    Text("\(year, format: .number.grouping(.never))")
                        .tag(year)
                        .font(.system(size: adaptiveManager.fontSize(18)))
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
                .foregroundColor(.primary)

            Picker("month", selection: $pickerMonth) {
                ForEach(1 ... 12, id: \.self) { month in
                    Text("\(month)")
                        .tag(month)
                        .font(.system(size: adaptiveManager.fontSize(18)))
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
                .foregroundColor(.primary)

            Picker("day", selection: $pickerDay) {
                ForEach(1 ... daysInCurrentMonth, id: \.self) { day in
                    Text("\(day)")
                        .tag(day)
                        .font(.system(size: adaptiveManager.fontSize(18)))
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
}

#Preview {
    BirthdayCalendarView()
}

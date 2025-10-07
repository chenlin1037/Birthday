//
//  HomeView.swift
//  MinCalendar
//
//  Created by luckly on 2025/8/12.
//

import SwiftUI

struct HomeView: View {
    @AppStorage("profileName") private var profileName: String = ""
    @State private var navigateToSettings = false
    @State private var navigateToAddEventView = false
    @State private var selectedDate = Date()
    @EnvironmentObject var store: EventStore
    @EnvironmentObject var eventStore: EventStore
    var body: some View {
        NavigationStack {
            VStack {
                SearchView()
            }
            // .sheet(isPresented: $showAddEventView) {
            //     AddEventView(store: store, showAddEventView: $showAddEventView, selectedDate: $selectedDate)
            //         .presentationDetents([.fraction(0.5)])
            // }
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
            .navigationTitle("iBirthday")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // Button("Add Section", systemImage: "plus", action: {
                //     showAddEventView = true
                // })
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add Birthday", systemImage: "plus", action: {
                        navigateToAddEventView = true
                    })
                }

                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Settings", systemImage: "slider.horizontal.3", action: {
                        navigateToSettings = true
                    })
                }
            }
        }
    }
}

// private extension HomeView {
//     /// 根据当前时间返回相应的问候语
//     var greetingTime: String {
//         let hour = Calendar.current.component(.hour, from: Date())

//         switch hour {
//         case 5 ..< 12:
//             return "早上好"
//         case 12 ..< 18:
//             return "下午好"
//         case 18 ..< 22:
//             return "晚上好"
//         default:
//             return "夜深了"
//         }
//     }

//     //时间加名字
//     var greetingMessage: String {
//         return "\(greetingTime) \(profileName)"
//     }
// }

struct SearchView: View {
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager
    @EnvironmentObject var store: EventStore
    @EnvironmentObject var eventStore: EventStore
    @State private var searchQuery = ""
    @State private var showAddEventView = false
    @State private var selectedDate = Date()
    @State private var selectedFilter: SearchFilter = .all
    @State private var searchHistory: [String] = []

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

    private var filteredEvents: [BirthdayEventModel] {
        var events = store.events

        // 首先按筛选类型过滤
        switch selectedFilter {
        case .all:
            break
        case .thisMonth:
            let currentMonth = Calendar.current.component(.month, from: Date())
            events = events.filter { Calendar.current.component(.month, from: $0.birthdayDate) == currentMonth }
        case .upcoming:
            events = events.filter { event in
                BirthdayCalculator.isBirthdayWithin(7, of: event.birthdayDate)
            }
        case .passed:
            events = events.filter { event in
                let daysUntil = BirthdayCalculator.daysUntilBirthday(event.birthdayDate)
                // 如果距离生日的天数大于180天，说明今年的生日已经过了
                return daysUntil > 180
            }
        }

        // 然后按搜索查询过滤
        if searchQuery.isEmpty {
            return events
        } else {
            return events.filter { event in
                // 1. 精确匹配姓名
                if event.name.localizedCaseInsensitiveContains(searchQuery) {
                    return true
                }

                // 2. 拼音搜索
                let pinyinName = event.name.applyingTransform(.mandarinToLatin, reverse: false)?
                    .applyingTransform(.stripDiacritics, reverse: false)?
                    .replacingOccurrences(of: " ", with: "") ?? ""
                if pinyinName.localizedCaseInsensitiveContains(searchQuery) {
                    return true
                }

                // 3. 备注搜索
                if event.note.localizedCaseInsensitiveContains(searchQuery) {
                    return true
                }

                return false
            }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // 筛选标签区域
            if !store.events.isEmpty {
                searchSection
                filterTagsSection
            }

            if store.events.isEmpty {
                emptyStateView_home
            } else {
                // 结果列表
                if filteredEvents.isEmpty && (!searchQuery.isEmpty || selectedFilter != .all) {
                    noResultsView
                } else {
                    eventsList
                }
            }

            Spacer()
        }
        .background(Color(.systemGroupedBackground))
        .sheet(isPresented: $showAddEventView) {
            AddEventView(store: store, showAddEventView: $showAddEventView, selectedDate: $selectedDate)
                .presentationDetents([.medium])
        }
    }

    @ViewBuilder
    var emptyStateView_home: some View {
        VStack(spacing: adaptiveManager.spacing(16)) {
            Spacer()
            // 动画装饰
            HStack {
                // Circle()
                //     .fill(Color.gray.opacity(0.1))
                //     .frame(width: adaptiveManager.width(80), height: adaptiveManager.height(80))

                Image(systemName: "calendar.badge.exclamationmark")
                    .font(.system(size: adaptiveManager.fontSize(32)))
                    .foregroundStyle(.blue)
                    .symbolEffect(.bounce, value: filteredEvents.isEmpty)

                Text("home.empty.title")
                    .font(.system(size: adaptiveManager.fontSize(28), weight: .semibold))
                    .foregroundStyle(.primary)
            }

            VStack(spacing: adaptiveManager.spacing(8)) {
                // Text("home.empty.title")
                //     .font(.system(size: adaptiveManager.fontSize(18), weight: .semibold))
                //     .foregroundStyle(.secondary)

                Text("home.empty.subtitle")
                    .font(.system(size: adaptiveManager.fontSize(15), weight: .regular))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)

                // 空一行
                Text("")

                Text("home.empty.description")
                    .font(.system(size: adaptiveManager.fontSize(15), weight: .regular))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }

            // // 可选的添加按钮提示
            // Button(action: {
            //     showAddEventView = true
            // }) {
            //     HStack(spacing: adaptiveManager.spacing(6)) {
            //         Image(systemName: "plus.circle.fill")
            //             .font(.system(size: adaptiveManager.fontSize(12)))
            //         Text("添加生日")
            //             .font(.system(size: adaptiveManager.fontSize(12), weight: .medium))
            //     }
            //     .padding(.horizontal, adaptiveManager.spacing(12))
            //     .padding(.vertical, adaptiveManager.spacing(6))
            //     .background(Color.blue.opacity(0.1))
            //     .foregroundStyle(Color.blue)
            //     .cornerRadius(adaptiveManager.cornerRadius(12))
            // }
            // .buttonStyle(.plain)
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, adaptiveManager.spacing(40))
        // .padding(.vertical, adaptiveManager.spacing(32))
    }

    private var searchSection: some View {
        VStack(spacing: adaptiveManager.spacing(12)) {
            // 自定义搜索栏
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                    .font(.system(size: adaptiveManager.fontSize(16)))

                TextField("搜索姓名、拼音或备注", text: $searchQuery)
                    .font(.system(size: adaptiveManager.fontSize(16)))
                    .textFieldStyle(PlainTextFieldStyle())
                    .onSubmit {
                        // 添加到搜索历史
                        if !searchQuery.isEmpty && !searchHistory.contains(searchQuery) {
                            searchHistory.insert(searchQuery, at: 0)
                            if searchHistory.count > 10 {
                                searchHistory = Array(searchHistory.prefix(10))
                            }
                        }
                    }

                if !searchQuery.isEmpty {
                    Button(action: {
                        searchQuery = ""
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                            .font(.system(size: adaptiveManager.fontSize(16)))
                    }
                }
            }
            .padding(.horizontal, adaptiveManager.spacing(12))
            .padding(.vertical, adaptiveManager.spacing(10))
            .background(
                RoundedRectangle(cornerRadius: adaptiveManager.spacing(10))
                    .fill(Color(.secondarySystemGroupedBackground))
            )
            .padding(.horizontal, adaptiveManager.spacing(16))
            .padding(.top, adaptiveManager.spacing(8))

            // 搜索提示信息
            if !searchQuery.isEmpty || selectedFilter != .all {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.blue)
                        .font(.system(size: adaptiveManager.fontSize(14)))

                    Text("找到 \(filteredEvents.count) 个结果")
                        .font(.system(size: adaptiveManager.fontSize(14), weight: .medium))
                        .foregroundColor(.secondary)

                    Spacer()

                    // 筛选器指示器
                    if selectedFilter != .all {
                        Text(selectedFilter.rawValue)
                            .font(.system(size: adaptiveManager.fontSize(12)))
                            .padding(.horizontal, adaptiveManager.spacing(8))
                            .padding(.vertical, adaptiveManager.spacing(4))
                            .background(Color.blue.opacity(0.1))
                            .foregroundColor(.blue)
                            .cornerRadius(adaptiveManager.spacing(8))
                    }
                }
                .padding(.horizontal, adaptiveManager.spacing(16))
                .padding(.vertical, adaptiveManager.spacing(8))
            }
        }
    }

    // MARK: - 筛选标签区域

    private var filterTagsSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: adaptiveManager.spacing(12)) {
                ForEach(SearchFilter.allCases, id: \.self) { filter in
                    filterTag(filter)
                }
            }
            .padding(.horizontal, adaptiveManager.spacing(16))
        }
        .padding(.vertical, adaptiveManager.spacing(8))
        .padding(.horizontal)
    }

    private func filterTag(_ filter: SearchFilter) -> some View {
        let isSelected = selectedFilter == filter

        return Button(action: {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedFilter = filter
            }
        }) {
            HStack(spacing: adaptiveManager.spacing(6)) {
                Image(systemName: filter.icon)
                    .font(.system(size: adaptiveManager.fontSize(12)))

                Text(filter.rawValue)
                    .font(.system(size: adaptiveManager.fontSize(14), weight: isSelected ? .semibold : .medium))
            }
            .padding(.horizontal, adaptiveManager.spacing(12))
            .padding(.vertical, adaptiveManager.spacing(8))
            .background(
                RoundedRectangle(cornerRadius: adaptiveManager.spacing(20))
                    .fill(isSelected ? Color.blue : Color(.secondarySystemGroupedBackground))
            )
            .foregroundColor(isSelected ? .white : .primary)
        }
        .buttonStyle(.plain)
    }

    // MARK: - 事件列表

    private var eventsList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(filteredEvents) { event in
                    VStack(spacing: 0) {
                        EventRowView(
                            event: event,
                            onSave: { updatedEvent in
                                store.updateEvent(updatedEvent)
                            },
                            onDelete: { eventToDelete in
                                _ = store.deleteEvent(by: eventToDelete.id)
                            }
                        )
                        // .background(
                        //     RoundedRectangle(cornerRadius: adaptiveManager.spacing(12))
                        //         .fill(Color(.secondarySystemGroupedBackground)) // 修复：改为 secondarySystemGroupedBackground
                        //         .shadow(
                        //             color: Color.black.opacity(0.08),
                        //             radius: adaptiveManager.spacing(4),
                        //             x: 0,
                        //             y: 2
                        //         )
                        // )
                        Divider()
                            .padding(.horizontal, adaptiveManager.spacing(24))
                            .opacity(0.6)
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
                }
            }
            .padding(.horizontal, adaptiveManager.spacing(16))
            .padding(.vertical, adaptiveManager.spacing(16))
        }
        .background(Color(.systemGroupedBackground))
    }

    // MARK: - 无结果视图

    private var noResultsView: some View {
        VStack(spacing: adaptiveManager.spacing(20)) {
            Spacer()

            // 图标背景圆圈
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.1))
                    .frame(
                        width: adaptiveManager.spacing(80),
                        height: adaptiveManager.spacing(80)
                    )

                Image(systemName: "magnifyingglass")
                    .font(.system(size: adaptiveManager.fontSize(32), weight: .medium))
                    .foregroundColor(.blue)
            }

            VStack(spacing: adaptiveManager.spacing(8)) {
                Text("未找到匹配结果")
                    .font(.system(size: adaptiveManager.fontSize(18), weight: .semibold))
                    .foregroundColor(.primary)

                if !searchQuery.isEmpty {
                    Text("尝试使用不同的关键词搜索")
                        .font(.system(size: adaptiveManager.fontSize(14)))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                } else {
                    Text("当前筛选条件下没有生日")
                        .font(.system(size: adaptiveManager.fontSize(14)))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
            }

            // 建议操作
            VStack(spacing: adaptiveManager.spacing(8)) {
                if !searchQuery.isEmpty {
                    Button("清除搜索") {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            searchQuery = ""
                        }
                    }
                    .font(.system(size: adaptiveManager.fontSize(14), weight: .medium))
                    .foregroundColor(.blue)
                }

                if selectedFilter != .all {
                    Button("显示全部") {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedFilter = .all
                        }
                    }
                    .font(.system(size: adaptiveManager.fontSize(14), weight: .medium))
                    .foregroundColor(.blue)
                }
            }

            Spacer()
        }
        .padding(.horizontal, adaptiveManager.spacing(32))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }
}

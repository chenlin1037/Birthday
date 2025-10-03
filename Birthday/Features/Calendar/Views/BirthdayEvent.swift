import SwiftUI

struct BirthdayEvent: View {
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager
    @EnvironmentObject var store: EventStore
    @Binding var selectedDate: Date
    var events: [BirthdayEventModel] {
        store.events
    }

    @State private var showAddEventView: Bool = false
    @State private var currentDate = Date()
    

    // 使用静态实例避免重复创建
    private static let calendar = Calendar(identifier: .gregorian)
    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.setLocalizedDateFormatFromTemplate("MMMd")
        return formatter
    }()

    let timer = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    // 计算属性，优化性能
    private var filteredEvents: [BirthdayEventModel] {
        let targetComponents = Self.calendar.dateComponents([.month, .day], from: selectedDate)

        return events.filter { event in
            let eventComponents = Self.calendar.dateComponents([.month, .day], from: event.birthdayDate)
            return eventComponents.month == targetComponents.month &&
                eventComponents.day == targetComponents.day
        }
    }

    private var formattedDate: String {
        Self.dateFormatter.string(from: selectedDate)
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                // 日期标题区域
                dateHeaderView

                // 内容区域
                contentView
            }
            .padding(.bottom, adaptiveManager.spacing(20))
        }
//        .background(Color(.systemGroupedBackground))
        .animation(.easeInOut(duration: 0.3), value: filteredEvents.count)
        .sheet(isPresented: $showAddEventView) {
            AddEventView(store: store, showAddEventView: $showAddEventView,selectedDate:$selectedDate)
                .presentationDetents([.medium])
        }
        .onAppear {
            // 初始化当前时间
            currentDate = Date()
            
            NotificationManager.shared.requestAuthorization()
            NotificationManager.shared.scheduleAllNotifications(for: events)
        }
        .onReceive(timer) { _ in
            // 更新当前时间，刷新所有时间显示
            currentDate = Date()
            
            // 检查是否需要刷新通知调度
            // 当时间跨越到新的一天时，重新调度所有通知以确保准确性
            NotificationManager.shared.scheduleAllNotifications(for: events)
        }
    }
}

// MARK: - View Components

private extension BirthdayEvent {
    @ViewBuilder
    var dateHeaderView: some View {
        HStack {
            HStack {
                Text(formattedDate)
                    .font(.system(size: adaptiveManager.fontSize(20), weight: .bold))
                    .foregroundStyle(.primary)
                laterDays
            }
            // 添加生日数量提示
            // if !filteredEvents.isEmpty {
            //     Text("\(filteredEvents.count) 个生日")
            //         .font(.system(size: adaptiveManager.fontSize(12), weight: .regular))
            //         .foregroundStyle(.secondary)
            //         .padding(.horizontal, adaptiveManager.spacing(8))
            //         .padding(.vertical, adaptiveManager.spacing(2))
            //         .background(Color.blue.opacity(0.1))
            //         .cornerRadius(adaptiveManager.cornerRadius(8))
            // }

            Spacer()

            // 日期装饰图标
            Image(systemName: filteredEvents.isEmpty ? "calendar" : "gift.fill")
                .font(.system(size: adaptiveManager.fontSize(20)))
                .foregroundStyle(filteredEvents.isEmpty ? .secondary : Color.blue)
                .scaleEffect(filteredEvents.isEmpty ? 1.0 : 1.1)
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: filteredEvents.isEmpty)
        }
        .padding(.horizontal)
        .padding(.top)
        .padding(.bottom)
    }

    @ViewBuilder
    private var laterDays: some View {
        // 如果等于0不显示、小于0显示n天前，大于0显示n天后
        if daysFromSelectedDate == 0 {
            EmptyView()
        } else if daysFromSelectedDate < 0 {
            Text("\(abs(daysFromSelectedDate))天前")
                .font(.system(size: adaptiveManager.fontSize(14), weight: .medium))
                .foregroundStyle(.secondary)
                .padding(.horizontal, adaptiveManager.spacing(8))
                .padding(.vertical, adaptiveManager.spacing(4))
                .background(.secondary.opacity(0.1))
                .clipShape(Capsule())
        } else {
            Text("\(daysFromSelectedDate)天后")
                .font(.system(size: adaptiveManager.fontSize(14), weight: .medium))
                .foregroundStyle(.secondary)
                .padding(.horizontal, adaptiveManager.spacing(8))
                .padding(.vertical, adaptiveManager.spacing(4))
                .background(.secondary.opacity(0.1))
                .clipShape(Capsule())
        }
    }

    @ViewBuilder
    var contentView: some View {
        if filteredEvents.isEmpty {
            emptyStateView
                .transition(.asymmetric(
                    insertion: .scale(scale: 0.8).combined(with: .opacity),
                    removal: .scale(scale: 0.8).combined(with: .opacity)
                ))
        } else {
            eventsListView
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))
        }
    }

    @ViewBuilder
    var eventsListView: some View {
        LazyVStack(spacing: adaptiveManager.spacing(8)) {
            ForEach(filteredEvents, id: \.id) { event in
                let index = filteredEvents.firstIndex(where: { $0.id == event.id }) ?? 0
                
                EventRowView(
                    event: event,
                    onSave: { updatedEvent in
                        store.updateEvent(updatedEvent)
                    },
                    onDelete: { eventToDelete in
                        _ = store.deleteEvent(by: eventToDelete.id)
                    }
                )
                .padding(.horizontal,adaptiveManager.spacing(16))
                .background(
                    RoundedRectangle(cornerRadius: adaptiveManager.spacing(12))
                        .fill(Color(.secondarySystemGroupedBackground))
                        .shadow(
                            color: Color.black.opacity(0.08),
                            radius: adaptiveManager.spacing(4),
                            x: 0,
                            y: 2
                        )
                )
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))
                .animation(.easeInOut(duration: 0.3).delay(Double(index) * 0.1), value: filteredEvents.count)
                
                // 分隔线（最后一个事件除外）
                if index < filteredEvents.count - 1 {
                    Divider()
                        .padding(.horizontal, adaptiveManager.spacing(20))
                        .opacity(0.5)
                }
            }
        }
        .padding(.vertical, adaptiveManager.spacing(8))
    }

    @ViewBuilder
    var emptyStateView: some View {
        VStack(spacing: adaptiveManager.spacing(16)) {
            // 动画装饰
            ZStack {
                Circle()
                    .fill(Color.gray.opacity(0.1))
                    .frame(width: adaptiveManager.width(80), height: adaptiveManager.height(80))

                Image(systemName: "calendar.badge.exclamationmark")
                    .font(.system(size: adaptiveManager.fontSize(28)))
                    .foregroundStyle(.tertiary)
                    .symbolEffect(.bounce, value: filteredEvents.isEmpty)
            }

            VStack(spacing: adaptiveManager.spacing(8)) {
                Text("这一天没有生日")
                    .font(.system(size: adaptiveManager.fontSize(18), weight: .semibold))
                    .foregroundStyle(.secondary)

                Text("添加朋友和家人的生日，不错过任何重要时刻")
                    .font(.system(size: adaptiveManager.fontSize(12), weight: .regular))
                    .foregroundStyle(.tertiary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }

            // 可选的添加按钮提示
            Button(action: {
                showAddEventView = true
            }) {
                HStack(spacing: adaptiveManager.spacing(6)) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: adaptiveManager.fontSize(12)))
                    Text("添加生日")
                        .font(.system(size: adaptiveManager.fontSize(12), weight: .medium))
                }
                .padding(.horizontal, adaptiveManager.spacing(12))
                .padding(.vertical, adaptiveManager.spacing(6))
                .background(Color.blue.opacity(0.1))
                .foregroundStyle(Color.blue)
                .cornerRadius(adaptiveManager.cornerRadius(12))
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, adaptiveManager.spacing(40))
        .padding(.vertical, adaptiveManager.spacing(2))
    }
}

//MARK: - 计算属性
private extension BirthdayEvent {
    private var daysFromSelectedDate: Int {
        // 使用当前时区的日历，并且只比较日期部分，忽略时间
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: currentDate)
        let selected = calendar.startOfDay(for: selectedDate)
        
        let components = calendar.dateComponents([.day], from: today, to: selected)
        return components.day ?? 0
    }
}

// MARK: - Performance Helpers

private extension BirthdayEvent {
    /// 提供给外部使用的事件过滤方法，支持缓存
    static func eventsForDate(_ date: Date, from events: [BirthdayEventModel]) -> [BirthdayEventModel] {
        let targetComponents = calendar.dateComponents([.month, .day], from: date)

        return events.compactMap { event in
            let eventComponents = calendar.dateComponents([.month, .day], from: event.birthdayDate)

            guard eventComponents.month == targetComponents.month,
                  eventComponents.day == targetComponents.day
            else {
                return nil
            }

            return event
        }
    }
}

// 预览
#Preview("有生日") {
    BirthdayEvent(selectedDate: .constant(Date()))
}

#Preview("无生日") {
    BirthdayEvent(selectedDate: .constant(Date()))
}

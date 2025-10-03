//
//  SettingRow.swift
//  MinCalendar
//
//  Created by luckly on 2025/8/18.
//

import SwiftUI

// MARK: - 图标配置枚举

enum SettingIconType {
    case general, notifications, privacy, screen, battery, wifi, bluetooth, cellular
    case language, appearance, keyboard, accessibility, storage, camera, photos
    case appstore, safari, mail, messages, facetime, music
    case resetSettings, exportData, deviceInfo, cloud
    case profile, premium, share, rate, terms, feedback

    var icon: String {
        switch self {
        case .general: return "gear"
        case .notifications: return "bell.badge"
        case .privacy: return "hand.raised"
        case .screen: return "display"
        case .battery: return "battery.100"
        case .wifi: return "wifi"
        case .bluetooth: return "wave.3.right.circle"
        case .cellular: return "antenna.radiowaves.left.and.right"
        case .language: return "globe"
        case .appearance: return "paintbrush"
        case .keyboard: return "keyboard"
        case .accessibility: return "accessibility"
        case .storage: return "internaldrive"
        case .camera: return "camera"
        case .photos: return "photo"
        case .appstore: return "app.badge"
        case .safari: return "safari"
        case .mail: return "envelope"
        case .messages: return "message"
        case .facetime: return "video"
        case .music: return "music.note"
        case .resetSettings: return "arrow.clockwise"
        case .exportData: return "square.and.arrow.up"
        case .deviceInfo: return "info.circle"
        case .cloud: return "cloud"
        case .profile: return "person"
        case .premium: return "star.fill"
        case .share: return "square.and.arrow.up"
        case .rate: return "star.fill"
        case .terms: return "doc.text"
        case .feedback: return "message"
        }
    }

    var color: Color {
        switch self {
        case .general: return .gray
        case .notifications: return .red
        case .privacy: return .blue
        case .screen: return .blue
        case .battery: return .green
        case .wifi: return .blue
        case .bluetooth: return .blue
        case .cellular: return .green
        case .language: return .blue
        case .appearance: return .green
        case .keyboard: return .gray
        case .accessibility: return .blue
        case .storage: return .blue
        case .camera: return .gray
        case .photos: return .yellow
        case .appstore: return .blue
        case .safari: return .blue
        case .mail: return .blue
        case .messages: return .green
        case .facetime: return .green
        case .music: return .red
        case .resetSettings: return .red
        case .exportData: return .blue
        case .deviceInfo: return .gray
        case .cloud: return .blue
        case .profile: return .orange
        case .premium: return .yellow
        case .share: return .red
        case .rate: return .orange
        case .terms: return .blue
        case .feedback: return .blue
        }
    }
}

// MARK: - 设置行类型枚举

enum SettingRowType {
    case navigationLink(destination: AnyView)// 导航链接类型
    case navigationSheet(destination: AnyView)// 导航弹出类型
    case toggle(binding: Binding<Bool>)// 开关类型
    case detailLink(text: String, destination: AnyView)// 详情链接类型
    case stepper(value: Binding<Double>, range: ClosedRange<Double>, step: Double = 1.0) // 用于亮度调节
    case picker(selection: Binding<String>, options: [String], action: (() -> Void)? = nil) // 用于语言选择
    case textField(text: Binding<String>, placeholder: String = "") // 用于文本输入
    case display(text: String) // 用于显示文本
    case button(style: ButtonStyle = .normal, action: () -> Void) // 用于按钮，比如重置设置

    enum ButtonStyle {
        case normal, destructive, prominent

        var color: Color {
            switch self {
            case .normal: return Color(.label)
            case .destructive: return .red
            case .prominent: return .blue
            }
        }
    }
}

// MARK: - 主要设置行组件

struct SettingRow: View {
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager
    
    let iconType: SettingIconType
    let title: String
    let type: SettingRowType
    @State private var isSheetPresented = false

    init(iconType: SettingIconType, title: String, type: SettingRowType) {
        self.iconType = iconType
        self.title = title
        self.type = type
    }

    var body: some View {
        // 如果是导航链接类型，使用 NavigationLink 包装
        if case let .navigationLink(destination) = type {
            NavigationLink(destination: destination) {
                rowContent
            }
            .buttonStyle(PlainButtonStyle())
        } else if case let .navigationSheet(destination) = type {
            rowContent
                .contentShape(Rectangle())
                .onTapGesture {
                    handleTap()
                }
                .sheet(isPresented: $isSheetPresented) {
                    destination
                }
        } else if case let .detailLink(text, destination) = type {
            NavigationLink(destination: destination) {
                rowContentWithDetail(text)
            }
            .buttonStyle(PlainButtonStyle())
        } else {
            rowContent
                .contentShape(Rectangle())
                .onTapGesture {
                    handleTap()
                }
        }
    }
    private var titleColor: Color {
        switch type {
        case let .button(style, _):
            return style.color
        default:
            return Color(.label)
        }
    }

    @ViewBuilder
    private var rowContent: some View {
        HStack(spacing: adaptiveManager.spacing(12)) {
            // 图标
            Image(systemName: iconType.icon)
                .foregroundColor(iconType.color)
                .adaptiveFont(size: 18, weight: .medium)
                .adaptiveSize(width: 29, height: 29)
                .background(iconType.color.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: adaptiveManager.cornerRadius(6)))

            // 标题
            Text(title)
                .foregroundColor(titleColor)
                .adaptiveFont(size: 17, weight: .regular)

            Spacer()

            // 右侧内容
            rightContent
        }
        .contentShape(Rectangle())
        .adaptivePadding(.horizontal, 16)
        .adaptivePadding(.vertical, 12)
    }

    @ViewBuilder
    private func rowContentWithDetail(_ detailText: String) -> some View {
        HStack(spacing: adaptiveManager.spacing(12)) {
            // 图标
            Image(systemName: iconType.icon)
                .foregroundColor(iconType.color)
                .adaptiveFont(size: 18, weight: .medium)
                .adaptiveSize(width: 29, height: 29)
                .background(iconType.color.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: adaptiveManager.cornerRadius(6)))

            // 标题
            Text(title)
                .foregroundColor(titleColor)
                .adaptiveFont(size: 17, weight: .regular)

            Spacer()

            // 详情文本
            Text(detailText)
                .foregroundColor(Color(.secondaryLabel))
                .adaptiveFont(size: 17, weight: .regular)

            // 箭头
            Image(systemName: "chevron.right")
                .foregroundColor(Color(.tertiaryLabel))
                .adaptiveFont(size: 14, weight: .semibold)
        }
        .adaptivePadding(.horizontal, 16)
        .adaptivePadding(.vertical, 12)
    }

    @ViewBuilder
    private var rightContent: some View {
        switch type {
        case .navigationLink, .navigationSheet:
            Image(systemName: "chevron.right")
                .foregroundColor(Color(.tertiaryLabel))
                .adaptiveFont(size: 14, weight: .semibold)

        case let .toggle(binding):
            Toggle("", isOn: binding)
                .labelsHidden()

        case let .detailLink(text, _):
            HStack(spacing: adaptiveManager.spacing(8)) {
                Text(text)
                    .foregroundColor(Color(.secondaryLabel))
                    .adaptiveFont(size: 17, weight: .regular)
                Image(systemName: "chevron.right")
                    .foregroundColor(Color(.tertiaryLabel))
                    .adaptiveFont(size: 14, weight: .semibold)
            }

        case let .stepper(value, range, step):
            Stepper("", value: value, in: range, step: step)
                .labelsHidden()

        case let .picker(selection, _, _):
            HStack(spacing: adaptiveManager.spacing(8)) {
                Text(selection.wrappedValue)
                    .foregroundColor(Color(.secondaryLabel))
                    .adaptiveFont(size: 17, weight: .regular)
                Image(systemName: "chevron.right")
                    .foregroundColor(Color(.tertiaryLabel))
                    .adaptiveFont(size: 14, weight: .semibold)
            }

        case let .textField(text, placeholder):
            TextField(placeholder, text: text)
                .multilineTextAlignment(.trailing)
                .foregroundColor(Color(.label))
                .adaptiveFont(size: 17, weight: .regular)

        case let .display(text):
            Text(text)
                .foregroundColor(Color(.secondaryLabel))
                .adaptiveFont(size: 17, weight: .regular)

        case .button:
            EmptyView()
        }
    }

    private func handleTap() {
        switch type {
        case .navigationSheet:
            isSheetPresented = true
        case let .picker(_, _, action):
            action?()
        case let .button(_, action):
            action()
        default:
            break // Toggle, Stepper, TextField 有自己的交互逻辑
        }
    }
}

// MARK: - 设置分组组件

struct SettingsSection<Content: View>: View {
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager
    let header: String?
    let footer: String?
    @ViewBuilder var content: Content

    init(header: String? = nil, footer: String? = nil, @ViewBuilder content: () -> Content) {
        self.header = header
        self.footer = footer
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: adaptiveManager.spacing(6)) {
            // Header部分 - 使用适配字体
            if let header = header {
                Text(header)
                    .adaptiveFont(size: 13, weight: .regular) // 使用适配字体替代 .font(.footnote)
                    .foregroundColor(Color(.secondaryLabel))
                    .textCase(.uppercase)
                    .adaptivePadding(.horizontal, 16) // 使用适配内边距
            }

            // 主要内容区域
            VStack(spacing: adaptiveManager.spacing(0)) {
                content
            }
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: adaptiveManager.cornerRadius(10))) // 使用适配圆角
            .adaptivePadding(.horizontal, 16) // 使用适配内边距

            // Footer部分 - 使用适配字体
            if let footer = footer {
                Text(footer)
                    .adaptiveFont(size: 13, weight: .regular) // 使用适配字体
                    .foregroundColor(Color(.secondaryLabel))
                    .adaptivePadding(.horizontal, 16) // 使用适配内边距
            }
        }
    }
}

// MARK: - 便捷初始化扩展

extension SettingRow {
    // 导航类型
    static func navigationLink<Destination: View>(iconType: SettingIconType, title: String, destination: Destination) -> SettingRow {
        SettingRow(iconType: iconType, title: title, type: .navigationLink(destination: AnyView(destination)))
    }

    // 导航弹出类型
    static func navigationSheet<Destination: View>(iconType: SettingIconType, title: String, destination: Destination) -> SettingRow {
        SettingRow(iconType: iconType, title: title, type: .navigationSheet(destination: AnyView(destination)))
    }

    // 开关类型
    static func toggle(iconType: SettingIconType, title: String, isOn: Binding<Bool>) -> SettingRow {
        SettingRow(iconType: iconType, title: title, type: .toggle(binding: isOn))
    }

    // 详情链接类型
    static func detailLink<Destination: View>(iconType: SettingIconType, title: String, detail: String, destination: Destination) -> SettingRow {
        SettingRow(iconType: iconType, title: title, type: .detailLink(text: detail, destination: AnyView(destination)))
    }

    // 按钮类型
    static func button(iconType: SettingIconType, title: String, style: SettingRowType.ButtonStyle = .normal, action: @escaping () -> Void) -> SettingRow {
        SettingRow(iconType: iconType, title: title, type: .button(style: style, action: action))
    }

    // 显示类型
    static func display(iconType: SettingIconType, title: String, value: String) -> SettingRow {
        SettingRow(iconType: iconType, title: title, type: .display(text: value))
    }
}

// MARK: - 使用示例



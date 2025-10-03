//
//  SettingsView.swift
//  MinCalendar
//
//  Created by luckly on 2025/8/12.
//

import SwiftUI

struct SettingsView: View {
    @State private var wifiEnabled = true
    @State private var bluetoothEnabled = false
    @State private var notificationsEnabled = true
    @State private var cloudSyncEnabled = true
    @State private var brightness: Double = 50
    @State private var deviceName = "我的iPhone"
    @ObservedObject private var themeManager = ThemeManager.shared
    @ObservedObject private var languageManager = LanguageManager.shared
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager
    @State private var showingThemeSelection = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: adaptiveManager.spacing(20)) {
                    NavigationLink(destination: PremiumView()) {
                        PremiumRow()
                    }

                    // 通用
                    SettingsSection(header: String(localized: "general_settings")) {
                        SettingRow.navigationLink(iconType: .profile, title: String(localized: "profile"), destination: ProfileView())
                        Divider()

                        SettingRow.detailLink(
                            iconType: .language,
                            title: String(localized: "language_region"),
                            detail: languageManager.getLanguageDisplayName(),
                            destination: LanguageSelectionView()
                        )
                        Divider()

                        SettingRow.detailLink(
                            iconType: .appearance,
                            title: String(localized: "appearance"),
                            detail: themeManager.getThemeDisplayName(),
                            destination: ThemeSelectionView()
                        )
                    }

                    // 通知
                    SettingsSection(header: String(localized: "notifications")) {
                        SettingRow.navigationLink(iconType: .notifications, title: String(localized: "notifications"), destination: NotificationSettingsView())
                    }

                    // 数据与备份
                    SettingsSection(header: String(localized: "data_and_backup")) {
                        // 云同步
                        SettingRow.toggle(iconType: .cloud, title: String(localized: "cloud_sync"), isOn: $cloudSyncEnabled)
                        Divider()
                        // 导出
                        SettingRow.navigationLink(iconType: .exportData, title: String(localized: "export_data"), destination: ExportDataView())
                    }

                    // 关于应用
                    SettingsSection(header: String(localized: "about_app")) {
                        // 分享应用
                        SettingRow.navigationLink(iconType: .share, title: String(localized: "share"), destination: ShareAppView())
                        Divider()
                        // 评价
                        SettingRow.navigationLink(iconType: .rate, title: String(localized: "rate"), destination: RateAppView())
                        // 反馈
                        SettingRow.navigationLink(iconType: .feedback, title: String(localized: "feedback"), destination: FeedbackView())
                    }

                    SettingsSection {
                        SettingRow.navigationLink(iconType: .privacy, title: String(localized: "privacy"), destination: PrivacyView())
                        Divider()
                        SettingRow.navigationLink(iconType: .terms, title: String(localized: "terms"), destination: TermsView())
                    }
                    // .padding(.bottom, 20)
                    //版本信息
                    Text("Version 1.0")
                        .font(.system(size: adaptiveManager.fontSize(12)))
                        .foregroundColor(.gray)
                        .padding(.vertical, adaptiveManager.spacing(20))
                }
                .navigationTitle(String(localized: "title_settings"))
                .navigationBarTitleDisplayMode(.large)
            }
            .background(Color(.systemGroupedBackground))
        }
    }
}

//
//  SettingsView.swift
//  MinCalendar
//
//  Created by luckly on 2025/8/12.
//

import SwiftUI

struct SettingsView: View {
    @State private var notificationsEnabled = true
    @State private var cloudSyncEnabled = true
    @ObservedObject private var themeManager = ThemeManager.shared
    @ObservedObject private var languageManager = LanguageManager.shared
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager
    @Environment(\.dismiss) private var dismiss

    @AppStorage("showLunarCalendar") private var showLunar = false
    @AppStorage("startWithMonday") private var startWithMonday = false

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
                        
                        SettingRow.detailLink(
                            iconType: .language,
                            title: String(localized: "language_region"),
                            detail: languageManager.getLanguageDisplayName(),
                            destination: LanguageSelectionView()
                        )
                        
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

                    //日历设置
                    SettingsSection(header: String(localized: "calendar_settings")) {
                        SettingRow.toggle(iconType: .calendar, title: String(localized: "show_lunar_calendar"), isOn: $showLunar)
                        SettingRow.toggle(iconType: .calendar, title: String(localized: "start_with_monday"), isOn: $startWithMonday)
                    }

                    // 数据与备份
                    SettingsSection(header: String(localized: "data_and_backup")) {
                        // 云同步
                        SettingRow.toggle(iconType: .cloud, title: String(localized: "cloud_sync"), isOn: $cloudSyncEnabled)
                        // 导出
                        SettingRow.navigationLink(iconType: .exportData, title: String(localized: "export_data"), destination: ExportDataView())
                    }

                    // 关于应用
                    SettingsSection(header: String(localized: "about_app")) {
                        // 分享应用
                        SettingRow.navigationLink(iconType: .share, title: String(localized: "share"), destination: ShareAppView())
                        // 评价
                        SettingRow.navigationLink(iconType: .rate, title: String(localized: "rate"), destination: RateAppView())
                        // 反馈
                        SettingRow.navigationLink(iconType: .feedback, title: String(localized: "feedback"), destination: FeedbackView())
                    }

                    SettingsSection {
                        SettingRow.navigationLink(iconType: .privacy, title: String(localized: "privacy"), destination: PrivacyView())
                        SettingRow.navigationLink(iconType: .terms, title: String(localized: "terms"), destination: TermsView())
                    }
                    //版本信息
                    Text("Version 1.0")
                        .font(.system(size: adaptiveManager.fontSize(12)))
                        .foregroundColor(.gray)
                        .padding(.vertical, adaptiveManager.spacing(20))
                }
                .navigationTitle(String(localized: "title_settings"))
                .navigationBarTitleDisplayMode(.inline)
                .navigationBarBackButtonHidden(true)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button(action: {
                            dismiss()
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 16, weight: .medium))
                            }
                            .foregroundColor(.blue) // 自定义颜色，可以改为你想要的颜色
                        }
                    }
                }
            }
            .background(Color(.systemGroupedBackground))
        }
        .toolbar(.hidden, for: .tabBar)
    }
}

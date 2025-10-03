//
//  MainTabView.swift
//  MinCalendar
//
//  Created by luckly on 2025/8/11.
//
import SwiftUI
import UIKit

struct MainTabView: View {
    @EnvironmentObject private var languageManager: LanguageManager
    @State private var selectedTab = 1 // 1 表示第二个 tab

    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithTransparentBackground() // 保持透明背景

        // 使用系统背景色并保持半透明效果
        appearance.backgroundColor = UIColor.systemBackground.withAlphaComponent(0.95)

        // 使用系统默认的标签样式（自动适配深色/浅色）
        UITabBar.appearance().standardAppearance = appearance
        if #available(iOS 15.0, *) {
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label(languageManager.localized(key: "tab_home"), systemImage: "house.fill")
                }
                .tag(0)

            BirthdayCalendarView()
                .tabItem {
                    Label(languageManager.localized(key: "tab_calendar"), systemImage: "calendar.badge.clock")
                }
                .tag(1)

            SettingsView()
                .tabItem {
                    Label(languageManager.localized(key: "tab_settings"), systemImage: "gearshape")
                }
                .tag(2)
        }
        .onChange(of: selectedTab) { _, _ in
            let generator = UISelectionFeedbackGenerator()
            generator.selectionChanged()
        }
    }
}

// struct HapticOnTabChange: ViewModifier {
//     @Binding var selectedTab: Int
//     @State private var hasAppeared = false

//     func body(content: Content) -> some View {
//         content
//             .onChange(of: selectedTab) { _, _ in
//                 if hasAppeared {
//                     let generator = UISelectionFeedbackGenerator()
//                     generator.selectionChanged()
//                     // let impactFeedback = UIImpactFeedbackGenerator(style: .light)
//                     // impactFeedback.impactOccurred()
//                 } else {
//                     hasAppeared = true
//                 }
//             }
//     }
// }

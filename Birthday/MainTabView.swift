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
    @State private var selectedTab = 0 // 1 表示第一个 tab

    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithTransparentBackground() // 保持透明背景

        // 使用系统背景色并保持半透明效果
        appearance.backgroundColor = UIColor.systemBackground.withAlphaComponent(0.95)

        // 自定义选中状态的图标和文字颜色（浅色模式下黑色，深色模式下白色）
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor.label
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor.label]
        
        // 自定义未选中状态的图标和文字颜色（灰色）
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor.secondaryLabel
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor.secondaryLabel]

        UITabBar.appearance().standardAppearance = appearance
        if #available(iOS 15.0, *) {
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    // Label(languageManager.localized(key: "tab_home"), systemImage: "house.circle.fill")
                    Label("", systemImage: "house.circle.fill")
                    
                }
                .tag(0)

            BirthdayCalendarView()
                .tabItem {
                    Label("", systemImage: "calendar.circle.fill")
                }
                .tag(1)

            //一个倒数视图
            CountdownView()
                .tabItem {
                    Label("", systemImage: "hourglass.bottomhalf.filled")
                }
                .tag(2)
            //探索模块
//            ExploreView()
//                .tabItem {
//                    Label("", systemImage: "globe.americas.fill")
//                }
//                .tag(3)
            // SettingsView()
            //     .tabItem {
            //         Label(languageManager.localized(key: "tab_settings"), systemImage: "gearshape")
            //     }
            //     .tag(2)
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

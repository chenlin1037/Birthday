//
//  BirthdayApp.swift
//  MinCalendar
//
//  Created by luckly on 2025/8/9.
//

import SwiftUI
import Foundation

@main
struct BirthdayApp: App {
    let eventStore = EventStore()
    
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .applyTheme()
                .environment(\.themeManager, ThemeManager.shared)
                .applyLanguage()
//               .applyBaselineDevice()
                .environmentObject(AdaptiveLayoutManager.shared)
                .environmentObject(eventStore)
        }
    }
}

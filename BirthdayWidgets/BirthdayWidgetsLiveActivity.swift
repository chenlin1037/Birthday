//
//  BirthdayWidgetsLiveActivity.swift
//  BirthdayWidgets
//
//  Created by luckly on 2025/10/6.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct BirthdayWidgetsAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

struct BirthdayWidgetsLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: BirthdayWidgetsAttributes.self) { context in
            // Lock screen/banner UI goes here
            VStack {
                Text("Hello \(context.state.emoji)")
            }
            .activityBackgroundTint(Color.cyan)
            .activitySystemActionForegroundColor(Color.black)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here.  Compose the expanded UI through
                // various regions, like leading/trailing/center/bottom
                DynamicIslandExpandedRegion(.leading) {
                    Text("Leading")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("Trailing")
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("Bottom \(context.state.emoji)")
                    // more content
                }
            } compactLeading: {
                Text("L")
            } compactTrailing: {
                Text("T \(context.state.emoji)")
            } minimal: {
                Text(context.state.emoji)
            }
            .widgetURL(URL(string: "http://www.apple.com"))
            .keylineTint(Color.red)
        }
    }
}

extension BirthdayWidgetsAttributes {
    fileprivate static var preview: BirthdayWidgetsAttributes {
        BirthdayWidgetsAttributes(name: "World")
    }
}

extension BirthdayWidgetsAttributes.ContentState {
    fileprivate static var smiley: BirthdayWidgetsAttributes.ContentState {
        BirthdayWidgetsAttributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: BirthdayWidgetsAttributes.ContentState {
         BirthdayWidgetsAttributes.ContentState(emoji: "🤩")
     }
}

#Preview("Notification", as: .content, using: BirthdayWidgetsAttributes.preview) {
   BirthdayWidgetsLiveActivity()
} contentStates: {
    BirthdayWidgetsAttributes.ContentState.smiley
    BirthdayWidgetsAttributes.ContentState.starEyes
}

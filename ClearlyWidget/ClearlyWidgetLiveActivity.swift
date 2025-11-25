//
//  ClearlyWidgetLiveActivity.swift
//  ClearlyWidget
//
//  Created by seongho-noh on 11/25/25.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct ClearlyWidgetAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

struct ClearlyWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: ClearlyWidgetAttributes.self) { context in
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

extension ClearlyWidgetAttributes {
    fileprivate static var preview: ClearlyWidgetAttributes {
        ClearlyWidgetAttributes(name: "World")
    }
}

extension ClearlyWidgetAttributes.ContentState {
    fileprivate static var smiley: ClearlyWidgetAttributes.ContentState {
        ClearlyWidgetAttributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: ClearlyWidgetAttributes.ContentState {
         ClearlyWidgetAttributes.ContentState(emoji: "🤩")
     }
}

#Preview("Notification", as: .content, using: ClearlyWidgetAttributes.preview) {
   ClearlyWidgetLiveActivity()
} contentStates: {
    ClearlyWidgetAttributes.ContentState.smiley
    ClearlyWidgetAttributes.ContentState.starEyes
}

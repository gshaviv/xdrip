//
//  LiveActivityView.swift
//  xdrip
//
//  Created by Paul Plant on 30/7/25.
//  Copyright © 2025 Johan Degraeve. All rights reserved.
//

import SwiftUI
import WidgetKit

// conditionally show a view with the activity families added if available
struct LiveActivityView: View {
    @State var context: ActivityViewContext<XDripWidgetAttributes>
    
    var body: some View {
        if #available(iOS 18.0, *) {
            LiveActivityViewWithActivityFamily(context: context)
        } else {
            LiveActivityViewWithoutActivityFamily(context: context)
        }
    }
}

@available(iOS 18.0, *)
struct LiveActivityViewWithActivityFamily: View {
    @Environment(\.activityFamily) var activityFamily
    @State var context: ActivityViewContext<XDripWidgetAttributes>
    
    var body: some View {
        if #available(iOS 18.0, *) {
            switch activityFamily {
            case .small:
                // customized: own compact watch view with a self-ticking "time since last reading" timer
                if context.state.showsSensorWarmupStatus {
                    LiveActivityViewContentActivityFamilies(context: context)
                } else {
                    LiveActivityWatchSmallView(state: context.state)
                }
            case .medium:
                LiveActivityViewContent(context: context)
            @unknown default:
                LiveActivityViewContent(context: context)
            }
        }
    }
}

struct LiveActivityViewWithoutActivityFamily: View {
    @State var context: ActivityViewContext<XDripWidgetAttributes>
    
    var body: some View {
        LiveActivityViewContent(context: context)
    }
}

/// customized compact view for the Apple Watch Smart Stack: chart with the bg value and a `Text(_:style: .timer)`
/// showing the time since the last reading, which keeps ticking even when the live activity isn't refreshed
@available(iOS 18.0, *)
struct LiveActivityWatchSmallView: View {
    let state: XDripWidgetAttributes.ContentState

    var body: some View {
        ZStack {
            // the Smart Stack card is translucent, so draw an opaque background of our own
            Color.black

            GeometryReader { geometry in
                GlucoseChartView(glucoseChartType: .dynamicIsland, bgReadingValues: state.bgReadingValues, bgReadingDates: state.bgReadingDates, isMgDl: state.isMgDl, urgentLowLimitInMgDl: state.urgentLowLimitInMgDl, lowLimitInMgDl: state.lowLimitInMgDl, highLimitInMgDl: state.highLimitInMgDl, urgentHighLimitInMgDl: state.urgentHighLimitInMgDl, liveActivityType: nil, hoursToShowScalingHours: 1.75, glucoseCircleDiameterScalingHours: nil, overrideChartHeight: max(geometry.size.height, 0), overrideChartWidth: max(geometry.size.width, 0), highContrast: nil)
            }

            VStack(alignment: .leading) {
                HStack(alignment: .bottom) {
                    Text(state.bgValueStringInUserChosenUnit())
                        .contentTransition(.numericText(value: Double(state.bgValueStringInUserChosenUnit()) ?? 0))

                    Text(state.trendArrow())
                }
                .foregroundStyle(.white)
                .lineLimit(1)
                .font(.title3.weight(.heavy))
                .opacity(0.75)

                Spacer()

                if let lastDate = state.bgReadingDates.first {
                    Text(lastDate, style: .timer)
                        .foregroundStyle(.gray)
                        .contentTransition(.numericText())
                        .font(.callout.bold())
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(EdgeInsets(top: 4, leading: 8, bottom: 4, trailing: 0))
        }
        .activityBackgroundTint(.black)
    }
}

//
//  LiveActivityViewContent.swift
//  xdrip
//
//  Created by Paul Plant on 30/7/25.
//  Copyright © 2025 Johan Degraeve. All rights reserved.
//

import SwiftUI
import WidgetKit

// Standard Lock Screen Live Activity view.
struct LiveActivityViewContent: View {
    @State var context: ActivityViewContext<XDripWidgetAttributes>

    var body: some View {
        LiveActivityViewContentState(state: context.state)
    }
}

/// The production Live Activity layout, separated from `ActivityViewContext` so the main app can
/// show the exact selected presentation in Settings.
struct LiveActivityViewContentState: View {
    let state: XDripWidgetAttributes.ContentState

    var body: some View {
        if state.liveActivityType != .disabled, state.showsSensorWarmupStatus, let endDate = state.sensorWarmupEndDate {
            LiveActivitySensorWarmupView(endDate: endDate, waitingForReading: state.isWaitingForSensorReading)
                .padding(.vertical, 16)
                .activityBackgroundTint(.black)
        } else {
            normalContent
        }
    }

    @ViewBuilder
    private var normalContent: some View {
        switch state.liveActivityType {
        case .minimal:
            // Minimal presentation with no chart.
            ZStack {
                HStack(alignment: .center) {
                    Text("\(state.bgValueStringInUserChosenUnit()) \(state.trendArrow())")
                        .font(.largeTitle).bold()
                        .foregroundStyle(state.bgTextColor())
                        .lineLimit(1)
                        .minimumScaleFactor(0.2)

                    Spacer()

                    HStack(alignment: .center, spacing: 12) {
                        deltaAndUnitText(font: .title)
                            .lineLimit(1)
                            .minimumScaleFactor(0.2)

                        if let deviceStatusIconImage = state.deviceStatusIconImage(), let deviceStatusColor = state.deviceStatusColor() {
                            deviceStatusIconImage
                                .font(.title2).bold()
                                .foregroundStyle(deviceStatusColor)
                        }
                    }
                }

                if state.warnUserToOpenApp {
                    openAppWarning("Open app...")
                }
            }
            .activityBackgroundTint(.black)
            .padding([.leading, .trailing], 20)

        case .normal:
            // Normal presentation with compact chart.
            HStack(spacing: 12) {
                VStack(spacing: 0) {
                    Text("\(state.bgValueStringInUserChosenUnit())\(state.trendArrow())")
                        .font(.largeTitle).bold()
                        .foregroundStyle(state.bgTextColor())
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)

                    if let deviceStatusIconImage = state.deviceStatusIconImage(), let deviceStatusColor = state.deviceStatusColor() {
                        HStack(alignment: .center, spacing: 12) {
                            deltaText(font: .title2)
                                .lineLimit(1)
                                .minimumScaleFactor(0.2)

                            deviceStatusIconImage
                                .font(.body).bold()
                                .foregroundStyle(deviceStatusColor)
                        }
                    } else {
                        deltaAndUnitText(font: .title2)
                            .lineLimit(1)
                            .minimumScaleFactor(0.2)
                    }
                }
                .layoutPriority(1)

                GeometryReader { chartGeometry in
                    ZStack {
                        GlucoseChartView(glucoseChartType: .liveActivity, bgReadingValues: state.bgReadingValues, bgReadingDates: state.bgReadingDates, isMgDl: state.isMgDl, urgentLowLimitInMgDl: state.urgentLowLimitInMgDl, lowLimitInMgDl: state.lowLimitInMgDl, highLimitInMgDl: state.highLimitInMgDl, urgentHighLimitInMgDl: state.urgentHighLimitInMgDl, liveActivityType: .normal, hoursToShowScalingHours: nil, glucoseCircleDiameterScalingHours: nil, overrideChartHeight: nil, overrideChartWidth: max(chartGeometry.size.width, 0), highContrast: nil)

                        if state.warnUserToOpenApp {
                            VStack(alignment: .center) {
                                Spacer()
                                openAppWarning("Open \(ConstantsHomeView.applicationName)")
                                Spacer()
                            }
                            .padding(8)
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(.horizontal, 15)
            .frame(maxWidth: .infinity)
            .activityBackgroundTint(.black)
            .padding(.top, 10)
            .padding(.bottom, 10)

        case .large:
            // customized: large chart with an overlay header showing a self-ticking timer since the last reading,
            // the delta and the bg value. Text(_:style: .timer) keeps counting even when the live activity isn't refreshed
            ZStack {
                GeometryReader { chartGeometry in
                    GlucoseChartView(glucoseChartType: .liveActivity, bgReadingValues: state.bgReadingValues, bgReadingDates: state.bgReadingDates, isMgDl: state.isMgDl, urgentLowLimitInMgDl: state.urgentLowLimitInMgDl, lowLimitInMgDl: state.lowLimitInMgDl, highLimitInMgDl: state.highLimitInMgDl, urgentHighLimitInMgDl: state.urgentHighLimitInMgDl, liveActivityType: .large, hoursToShowScalingHours: 3, glucoseCircleDiameterScalingHours: nil, overrideChartHeight: nil, overrideChartWidth: max(chartGeometry.size.width, 0), highContrast: nil)
                }
                .frame(height: ConstantsGlucoseChartSwiftUI.viewHeightLiveActivityLarge)
                .overlay(alignment: .top) {
                    HStack(alignment: .bottom) {
                        if let lastDate = state.bgReadingDate {
                            Text(lastDate, style: .timer)
                                .font(.system(size: 24)).fontWeight(.bold)
                                .foregroundStyle(.primary)
                                .contentTransition(.numericText())
                        }

                        Spacer()

                        Text(state.deltaChangeStringInUserChosenUnit())
                            .font(.system(size: 28)).fontWeight(.semibold)
                            .foregroundStyle(state.deltaChangeTextColor())
                            .lineLimit(1)
                            .contentTransition(.numericText())

                        Group {
                            Text(state.bgValueStringInUserChosenUnit())
                                .contentTransition(.numericText())

                            Text(state.trendArrow())
                        }
                        .font(.system(size: 32)).fontWeight(.bold)
                        .foregroundStyle(state.bgTextColor())
                        .scaledToFill()
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                    }
                    .padding(EdgeInsets(top: 8, leading: 0, bottom: 2, trailing: 0))
                }

                if state.warnUserToOpenApp {
                    VStack(alignment: .center) {
                        openAppWarning("Please open \(ConstantsHomeView.applicationName)")
                    }
                }
            }
            .padding(.bottom, 8)
            .padding([.leading, .trailing], 15)
            .frame(maxWidth: .infinity, alignment: .leading)
            .activityBackgroundTint(.black)

        case .disabled:
            EmptyView()
        }
    }

    private func deltaText(font: Font) -> Text {
        Text(state.deltaChangeStringInUserChosenUnit())
            .font(font).fontWeight(.semibold)
            .foregroundColor(state.deltaChangeTextColor())
    }

    private func deltaAndUnitText(font: Font) -> Text {
        deltaText(font: font)
            + Text(" \(state.bgUnitString)")
            .font(font)
            .foregroundColor(Color("colorTertiary"))
    }

    private func aidMetrics() -> some View {
        // Match the delta size, with room to adapt on narrower screens.
        ViewThatFits(in: .horizontal) {
            aidMetricsRow(font: .title)
            aidMetricsRow(font: .system(size: 26))
            aidMetricsRow(font: .system(size: 24))
        }
    }

    private func aidMetricsRow(font: Font) -> some View {
        TimelineView(.periodic(from: .now, by: 60)) { context in
            let metrics = state.resolvedTherapyMetrics
            HStack(alignment: .center, spacing: 12) {
                if metrics.iob.isVisible(at: context.date) {
                    let iobValue = metrics.iob.value(at: context.date)?.formatted(.number.precision(.fractionLength(1))) ?? "-"
                    aidMetric(value: iobValue, unit: "U", font: font)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(metrics.iob.accessibilityName(isIOB: true))
                        .accessibilityValue("\(iobValue) U")
                }
                if metrics.cob.isVisible(at: context.date) {
                    aidMetric(value: metrics.cob.number(isIOB: false, at: context.date), unit: "g", font: font)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(metrics.cob.accessibilityName(isIOB: false))
                        .accessibilityValue(metrics.cob.formatted(isIOB: false, at: context.date))
                }
            }
            .fixedSize(horizontal: true, vertical: false)
            .lineLimit(1)
        }
    }

    private func aidMetric(value: String, unit: String, font: Font) -> some View {
        HStack(alignment: .center, spacing: 2) {
            Text(value)
                .fontWeight(.regular)

            Text(unit)
        }
        .font(font)
        .foregroundColor(Color("colorSecondary"))
    }

    private func openAppWarning(_ text: String) -> some View {
        Text(text)
            .font(.footnote).bold()
            .foregroundStyle(.black)
            .multilineTextAlignment(.center)
            .padding(EdgeInsets(top: 6, leading: 10, bottom: 6, trailing: 10))
            .background(.cyan).opacity(0.9)
            .cornerRadius(10)
    }
}

/// shared warm-up view for the Lock Screen, Dynamic Island, CarPlay and Smart Stack
struct LiveActivitySensorWarmupView: View {
    let endDate: Date
    var waitingForReading = false
    var compactWidth: CGFloat? = nil

    var body: some View {
        if let compactWidth {
            compactContent(width: compactWidth)
        } else {
            phoneContent
        }
    }

    private var phoneContent: some View {
        HStack(spacing: 40) {
            Image("AppIconPreview")
                .resizable()
                .scaledToFit()
                .frame(width: 48, height: 48)
                .clipShape(RoundedRectangle(cornerRadius: 11))
                .accessibilityLabel(ConstantsHomeView.applicationName)

            HStack(spacing: 8) {
                Image(systemName: "hourglass")
                    .font(.title2)
                    .foregroundStyle(.orange)
                    .fixedSize()
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 3) {
                    Text(waitingForReading ? Texts_Common.sensorWarmupComplete : Texts_Common.sensorWarmingUp)
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text(waitingForReading ? Texts_Common.sensorWaitingForReading : String(format: Texts_Common.sensorWarmupUntilFormat, endDate.formatted(date: .omitted, time: .shortened)))
                        .font(.subheadline)
                        .foregroundStyle(Color("colorSecondary"))
                }
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // keep the horizontal padding here to avoid adding it again in the containing view
        .padding(.leading, 24)
        .padding(.trailing, 8)
        .accessibilityElement(children: .combine)
    }

    private func compactContent(width: CGFloat) -> some View {
        let roomy = width >= 280
        let iconSize: CGFloat = roomy ? 40 : 32

        return HStack(spacing: roomy ? 20 : 12) {
            Image("AppIconPreview")
                .resizable()
                .scaledToFit()
                .frame(width: iconSize, height: iconSize)
                .clipShape(RoundedRectangle(cornerRadius: roomy ? 9 : 7))
                .accessibilityLabel(ConstantsHomeView.applicationName)

            HStack(spacing: roomy ? 8 : 6) {
                Image(systemName: "hourglass")
                    .font(.system(size: roomy ? 18 : 16))
                    .foregroundStyle(.orange)
                    .fixedSize()
                    .accessibilityHidden(true)

                // fit both lines together so "Until" doesn't become larger than the title
                ViewThatFits(in: .horizontal) {
                    compactText(titleSize: roomy ? 16 : 14, timeSize: roomy ? 14 : 12)
                    compactText(titleSize: 12, timeSize: 10)
                    compactText(titleSize: 10, timeSize: 9, scalesToFit: true)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, roomy ? 12 : 10)
        .accessibilityElement(children: .combine)
    }

    private func compactText(titleSize: CGFloat, timeSize: CGFloat, scalesToFit: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(waitingForReading ? Texts_Common.sensorWarmupComplete : Texts_Common.sensorWarmingUp)
                .font(.system(size: titleSize, weight: .semibold))
                .foregroundStyle(.white)
            Text(waitingForReading ? Texts_Common.sensorWaitingForReading : String(format: Texts_Common.sensorWarmupUntilFormat, endDate.formatted(date: .omitted, time: .shortened)))
                .font(.system(size: timeSize))
                .foregroundStyle(Color("colorSecondary"))
        }
        .lineLimit(1)
        .minimumScaleFactor(scalesToFit ? 0.5 : 1)
        .fixedSize(horizontal: !scalesToFit, vertical: false)
    }
}

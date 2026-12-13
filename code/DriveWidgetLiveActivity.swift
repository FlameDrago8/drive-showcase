//
//  DriveWidgetLiveActivity.swift
//  DriveWidget
//
//  A drive in progress on the Lock Screen and in the Dynamic Island — elapsed
//  time, distance, live score (APPLE_NATIVE_BRIEF.md, moment #3). System
//  background, SF Pro, tabular numerals; the score ramp is the only color.
//

import ActivityKit
import WidgetKit
import SwiftUI

// NOTE: DriveActivityAttributes is defined in Drive/Managers/DriveActivityAttributes.swift
// and shared into this target via the synchronized-folder membership exceptions.

/// App tint (#FF9F1C). Explicit because Live Activities render with the
/// system blue rather than the extension's AccentColor.
private let tint = Color(red: 1.0, green: 0.624, blue: 0.110)

struct DriveWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: DriveActivityAttributes.self) { context in
            LockScreenView(state: context.state)
                .padding(16)
        } dynamicIsland: { context in
            let state = context.state
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    VStack(alignment: .leading, spacing: 2) {
                        StatusLabel(state: state)
                            .font(.caption.weight(.semibold))
                        DriveTimer(state: state)
                            .font(.title.weight(.semibold))
                            .monospacedDigit()
                    }
                    .padding(.leading, 4)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(state.isRecording ? "Live Score" : "Score")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                        ScoreText(score: state.score)
                            .font(.title.weight(.bold))
                    }
                    .padding(.trailing, 4)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    if let distance = state.distanceText {
                        HStack {
                            Label(distance, systemImage: "point.topleft.down.to.point.bottomright.curvepath")
                                .monospacedDigit()
                            Spacer()
                        }
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 4)
                    }
                }
            } compactLeading: {
                Image(systemName: state.isRecording ? "car.fill" : "checkmark.circle.fill")
                    .foregroundStyle(state.isRecording ? tint : Color.green)
            } compactTrailing: {
                ScoreText(score: state.score)
                    .font(.body.weight(.semibold))
            } minimal: {
                ScoreText(score: state.score)
                    .font(.caption.weight(.bold))
            }
            .widgetURL(URL(string: "drive://open"))
            .keylineTint(tint)
        }
    }
}

// MARK: - Lock Screen / banner

private struct LockScreenView: View {
    let state: DriveActivityAttributes.ContentState

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                StatusLabel(state: state)
                Spacer()
                Text("Drive")
                    .foregroundStyle(.secondary)
            }
            .font(.subheadline.weight(.semibold))

            HStack(alignment: .lastTextBaseline, spacing: 12) {
                readout("Elapsed") {
                    DriveTimer(state: state)
                        .font(.system(.largeTitle, weight: .semibold))
                        .monospacedDigit()
                }
                if let distance = state.distanceText {
                    readout("Distance") {
                        Text(distance)
                            .font(.title2.weight(.semibold))
                            .monospacedDigit()
                    }
                }
                readout(state.isRecording ? "Live Score" : "Score", alignment: .trailing) {
                    ScoreText(score: state.score)
                        .font(.system(.largeTitle, weight: .bold))
                }
            }
        }
    }

    private func readout<V: View>(_ title: String, alignment: HorizontalAlignment = .leading,
                                  @ViewBuilder value: () -> V) -> some View {
        VStack(alignment: alignment, spacing: 0) {
            value()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: alignment == .trailing ? .trailing : .leading)
    }
}

// MARK: - Pieces

private struct StatusLabel: View {
    let state: DriveActivityAttributes.ContentState

    var body: some View {
        if state.isRecording {
            Label("Recording", systemImage: "record.circle")
                .foregroundStyle(.red)
        } else {
            Label("Drive Complete", systemImage: "checkmark.circle.fill")
                .foregroundStyle(.green)
        }
    }
}

/// Elapsed-time readout that stops when the drive does.
///
/// `Text(_:style: .timer)` is driven by the system clock, not by Live Activity
/// updates, so it counts up forever once started. Once `endDate` is set we
/// render a bounded interval with `pauseTime`, freezing it at the real duration.
private struct DriveTimer: View {
    let state: DriveActivityAttributes.ContentState

    var body: some View {
        if let end = state.endDate {
            Text(timerInterval: state.startDate...max(end, state.startDate.addingTimeInterval(1)),
                 pauseTime: end)
        } else {
            // timerInterval renders as a clock ("12:34"); `style: .timer` renders
            // as words ("12 minutes") on the iOS 26 Lock Screen.
            Text(timerInterval: state.startDate...Date.distantFuture, countsDown: false)
        }
    }
}

private struct ScoreText: View {
    let score: Int

    var body: some View {
        Text("\(score)")
            .monospacedDigit()
            .foregroundStyle(scoreColor(score))
            .contentTransition(.numericText(value: Double(score)))
    }
}

// MARK: - Helpers

/// Same ramp and thresholds as the app's `scoreColor(for:)`.
private func scoreColor(_ score: Int) -> Color {
    switch score {
    case 85...: return .green
    case 70..<85: return .orange
    default: return .red
    }
}

private extension DriveActivityAttributes.ContentState {
    /// Locale-aware road distance ("4.2 mi" / "6.8 km"); nil until there's some.
    var distanceText: String? {
        guard let m = distanceMeters, m >= 50 else { return nil }
        return Measurement(value: m, unit: UnitLength.meters)
            .formatted(.measurement(width: .abbreviated, usage: .road,
                                    numberFormatStyle: .number.precision(.fractionLength(0...1))))
    }
}

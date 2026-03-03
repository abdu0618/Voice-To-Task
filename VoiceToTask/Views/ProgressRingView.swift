//
//  ProgressRingView.swift
//  VoiceToTask
//
//  Daily completion ring for the Tasks screen.
//

import SwiftUI

struct ProgressRingView: View {
    let progress: Double   // 0...1
    let completed: Int
    let total: Int

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .stroke(AppTheme.cardBorder, lineWidth: 8)

                Circle()
                    .trim(from: 0, to: CGFloat(min(max(progress, 0), 1)))
                    .stroke(
                        AppTheme.accent,
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.35), value: progress)

                Text("\(Int(progress * 100))%")
                    .font(.system(.subheadline, design: .default).weight(.semibold))
                    .foregroundStyle(AppTheme.primaryText)
            }
            .frame(width: 72, height: 72)

            VStack(alignment: .leading, spacing: 4) {
                Text("Today")
                    .font(.system(.headline, design: .default).weight(.semibold))
                    .foregroundStyle(AppTheme.primaryText)

                if total == 0 {
                    Text("No tasks yet. Add one to get started.")
                        .font(.system(.subheadline, design: .default))
                        .foregroundStyle(AppTheme.secondaryText)
                } else {
                    Text("\(completed) of \(total) tasks completed")
                        .font(.system(.subheadline, design: .default))
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .appCardStyle(padding: 16)
    }
}


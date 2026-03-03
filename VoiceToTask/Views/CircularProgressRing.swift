import SwiftUI

struct CircularProgressRing: View {
    let progress: Double   // 0...1

    var body: some View {
        ZStack {
            Circle()
                .stroke(AppTheme.cardBorder, lineWidth: 10)

            Circle()
                .trim(from: 0, to: CGFloat(min(max(progress, 0), 1)))
                .stroke(
                    AppTheme.accent,
                    style: StrokeStyle(lineWidth: 10, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.35), value: progress)

            Text("\(Int(progress * 100))%")
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                .foregroundStyle(AppTheme.primaryText)
        }
        .frame(width: 84, height: 84)
    }
}


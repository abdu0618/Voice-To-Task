import SwiftUI

struct JourneyMapView: View {
    let milestones: Int
    let completionRatio: Double // 0...1

    private var completedMilestones: Int {
        guard milestones > 0 else { return 0 }
        return Int(round(completionRatio * Double(milestones)))
    }

    var body: some View {
        ZStack {
            // Decorative background path
            RoundedRectangle(cornerRadius: 40, style: .continuous)
                .fill(AppTheme.secondaryBackground.opacity(0.7))

            VStack(spacing: 28) {
                ForEach(0..<milestones, id: \.self) { index in
                    MilestoneNodeView(
                        index: index,
                        isCompleted: index < completedMilestones,
                        isCurrent: index == completedMilestones
                    )
                }
            }
            .padding(.vertical, 24)
            .padding(.horizontal, 18)
        }
        .appCardStyle(padding: 0)
    }
}

struct MilestoneNodeView: View {
    let index: Int
    let isCompleted: Bool
    let isCurrent: Bool

    @State private var animate = false

    var body: some View {
        HStack(spacing: 16) {
            VStack {
                Circle()
                    .fill(isCompleted ? AppTheme.accent : AppTheme.secondaryBackground)
                    .frame(width: 18, height: 18)
                    .overlay(
                        Circle()
                            .stroke(AppTheme.accent.opacity(0.4), lineWidth: 3)
                    )
                    .scaleEffect(animate && (isCurrent || isCompleted) ? 1.08 : 1.0)
                    .animation(.spring(response: 0.4, dampingFraction: 0.8), value: animate)

                if index < 4 {
                    Rectangle()
                        .fill(AppTheme.accent.opacity(0.25))
                        .frame(width: 3, height: 36)
                }
            }

            PastelCardView(index: index) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Milestone \(index + 1)")
                        .font(.system(.subheadline, design: .rounded).weight(.semibold))
                        .foregroundStyle(AppTheme.primaryText)
                    Text(isCompleted ? "Unlocked" : (isCurrent ? "In progress" : "Locked"))
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }
        }
        .onAppear {
            if isCurrent || isCompleted {
                animate = true
            }
        }
    }
}


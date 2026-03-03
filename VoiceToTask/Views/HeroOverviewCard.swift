import SwiftUI

struct HeroOverviewCard: View {
    let completedToday: Int
    let totalToday: Int
    let totalXP: Int

    private var progress: Double {
        guard totalToday > 0 else { return 0 }
        return Double(completedToday) / Double(totalToday)
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        default: return "Good evening"
        }
    }

    var body: some View {
        PastelCardView(index: 0) {
            ZStack {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(AppTheme.cardBackground.opacity(0.5))

                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .padding(10)

                HStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(greeting)
                            .font(.system(.title2, design: .rounded).weight(.semibold))
                            .foregroundStyle(AppTheme.primaryText)
                        Text(Date.now, format: .dateTime.weekday(.wide).month().day())
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundStyle(AppTheme.secondaryText)

                        Spacer(minLength: 0)

                        Text("\(completedToday) of \(totalToday == 0 ? 0 : totalToday) tasks done today")
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(AppTheme.secondaryText)

                        HStack(spacing: 10) {
                            Text("Focus score")
                                .font(.system(.caption, design: .rounded))
                                .foregroundStyle(AppTheme.secondaryText)

                            Text("\(max(min(completedToday * 10, 100), 0))")
                                .font(.system(.caption, design: .rounded).weight(.semibold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(AppTheme.accent.opacity(0.15))
                                .foregroundStyle(AppTheme.accent)
                                .clipShape(Capsule())
                        }
                    }

                    VStack(spacing: 10) {
                        CircularProgressRing(progress: progress)
                        Text("XP \(totalXP)")
                            .font(.system(.caption, design: .rounded).weight(.semibold))
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                }
                .padding(18)
            }
            .frame(minHeight: 220)
        }
    }
}


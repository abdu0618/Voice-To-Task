import SwiftUI

struct MascotHeaderView: View {
    let level: Int
    let xpProgress: Double   // 0...1
    let streak: Int
    let todayCompletion: Double // 0...1
    let reactTrigger: Int

    @State private var mascotBounce = false

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(AppTheme.secondaryBackground.opacity(0.5))

                HStack(spacing: 18) {
                    ZStack {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 84, height: 84)

                        // Simple kawaii mascot placeholder
                        VStack(spacing: 4) {
                            Text("🐻")
                                .font(.system(size: 40))
                            RoundedRectangle(cornerRadius: 999)
                                .fill(AppTheme.accent.opacity(0.2))
                                .frame(width: 40, height: 6)
                        }
                        .scaleEffect(mascotBounce ? 1.06 : 1.0)
                        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: mascotBounce)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8) {
                            Text("Level \(level)")
                                .font(.system(.headline, design: .rounded).weight(.semibold))
                                .foregroundStyle(AppTheme.primaryText)

                            Text("Streak: \(streak)d")
                                .font(.system(.subheadline, design: .rounded).weight(.medium))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(AppTheme.accent.opacity(0.15))
                                .foregroundStyle(AppTheme.accent)
                                .clipShape(Capsule())
                        }

                        XPProgressView(progress: xpProgress)

                        HStack(spacing: 6) {
                            Image(systemName: "sparkles")
                                .foregroundStyle(AppTheme.secondaryAccent)
                            Text(todayCompletion == 0 ? "No tasks yet today." : "\(Int(todayCompletion * 100))% of today's tasks done!")
                                .font(.system(.caption, design: .rounded))
                                .foregroundStyle(AppTheme.secondaryText)
                        }
                    }
                }
                .padding(16)
            }
        }
        .onChange(of: reactTrigger) { _, _ in
            mascotBounce = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                mascotBounce = false
            }
        }
        .appCardStyle(padding: 0)
    }
}


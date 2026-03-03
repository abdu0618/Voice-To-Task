import SwiftUI

struct XPBarView: View {
    let progress: Double // 0...1

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("XP Progress")
                    .font(.system(.caption, design: .rounded).weight(.semibold))
                    .foregroundStyle(AppTheme.secondaryText)
                Spacer()
            }

            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 999, style: .continuous)
                    .fill(AppTheme.secondaryBackground.opacity(0.9))
                    .frame(height: 10)

                GeometryReader { proxy in
                    let width = proxy.size.width * CGFloat(min(max(progress, 0), 1))
                    RoundedRectangle(cornerRadius: 999, style: .continuous)
                        .fill(AppTheme.accent)
                        .frame(width: width, height: 10)
                        .animation(.easeInOut(duration: 0.35), value: progress)
                }
            }
            .frame(height: 10)
        }
    }
}


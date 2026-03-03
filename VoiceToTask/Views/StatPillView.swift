import SwiftUI

struct StatPillView: View {
    let title: String
    let value: String
    let systemImage: String
    let index: Int

    var body: some View {
        PastelCardView(index: index) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.9))
                        .frame(width: 32, height: 32)
                    Image(systemName: systemImage)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(AppTheme.accent)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(AppTheme.secondaryText)
                    Text(value)
                        .font(.system(.headline, design: .rounded).weight(.semibold))
                        .foregroundStyle(AppTheme.primaryText)
                }
                Spacer()
            }
        }
    }
}


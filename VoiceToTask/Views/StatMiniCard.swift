import SwiftUI

struct StatMiniCard: View {
    let index: Int
    let title: String
    let value: String
    let systemImage: String

    @State private var isPressed = false

    var body: some View {
        PastelCardView(index: index) {
            HStack(spacing: 10) {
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
                Spacer(minLength: 0)
            }
            .scaleEffect(isPressed ? 0.96 : 1.0)
            .onTapGesture {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                    isPressed = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
                        isPressed = false
                    }
                }
            }
        }
    }
}


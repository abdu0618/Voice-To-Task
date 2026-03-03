import SwiftUI

struct FloatingAddButton: View {
    let action: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                isPressed = true
            }
            action()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                    isPressed = false
                }
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "mic.fill")
                Text("Add with voice")
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 13)
            .background(AppTheme.accent)
            .foregroundStyle(.white)
            .clipShape(Capsule())
            .shadow(color: AppTheme.cardShadow, radius: 14, x: 0, y: 10)
            .scaleEffect(isPressed ? 0.94 : 1.0)
        }
        .buttonStyle(.plain)
    }
}


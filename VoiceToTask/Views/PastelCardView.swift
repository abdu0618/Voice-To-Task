import SwiftUI

/// Generic pastel card container used throughout the app.
struct PastelCardView<Content: View>: View {
    let index: Int
    @ViewBuilder let content: () -> Content

    private let colors: [Color] = [
        Color(red: 0.89, green: 0.96, blue: 0.92), // mint
        Color(red: 1.00, green: 0.95, blue: 0.90), // peach
        Color(red: 0.94, green: 0.92, blue: 0.98), // lavender
        Color(red: 0.91, green: 0.96, blue: 0.99), // sky
        Color(red: 1.00, green: 0.97, blue: 0.86)  // soft yellow
    ]

    private var backgroundColor: Color {
        // Ensure we never index with a negative value
        let count = colors.count
        guard count > 0 else { return Color.white }
        let safeIndex = ((index % count) + count) % count
        return colors[safeIndex]
    }

    var body: some View {
        content()
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(backgroundColor)
            )
            .shadow(color: AppTheme.cardShadow, radius: 12, x: 0, y: 8)
    }
}


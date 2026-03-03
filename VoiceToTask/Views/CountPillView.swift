import SwiftUI

struct CountPillView: View {
    let count: Int

    var body: some View {
        Text("\(count)")
            .font(.system(.caption, design: .rounded).weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(AppTheme.secondaryBackground)
            .foregroundStyle(AppTheme.secondaryText)
            .clipShape(Capsule())
    }
}


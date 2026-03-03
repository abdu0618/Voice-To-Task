import SwiftUI
import CoreData

struct CompletedTaskCardView: View {
    let task: TaskEntity

    @State private var isPressed = false

    var body: some View {
        PastelCardView(index: task.title.hashValue &+ 1) {
            HStack(alignment: .center, spacing: 14) {
                ZStack {
                    Circle()
                        .fill(AppTheme.accent.opacity(0.3))
                        .frame(width: 28, height: 28)
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(AppTheme.accent)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(task.title)
                        .font(.system(.body, design: .rounded).weight(.medium))
                        .foregroundStyle(AppTheme.secondaryText)

                    if let date = task.completedAt {
                        Text(date, format: .dateTime.hour().minute())
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(AppTheme.secondaryText.opacity(0.8))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .opacity(0.9)
            .scaleEffect(isPressed ? 0.97 : 1.0)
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


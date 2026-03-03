import SwiftUI
import CoreData

struct TaskCardView: View {
    let task: TaskEntity
    let onCheckboxTap: () -> Void
    let onCameraTap: () -> Void
    let onDeleteTap: () -> Void

    @State private var isPressed = false
    @State private var swipeOffset: CGFloat = 0

    var body: some View {
        ZStack(alignment: .trailing) {
            // Background delete indicator
            HStack {
                Spacer()
                Image(systemName: "trash.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.white)
                    .padding(12)
                    .background(Color.red.opacity(0.8))
                    .clipShape(Circle())
                    .padding(.trailing, 24)
            }

            PastelCardView(index: task.title.hashValue) {
                HStack(alignment: .center, spacing: 14) {
                Button {
                    guard !task.isCompleted else { return }
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        onCheckboxTap()
                    }
                } label: {
                    ZStack {
                        Circle()
                            .strokeBorder(AppTheme.secondaryText.opacity(0.3), lineWidth: 2)
                            .frame(width: 28, height: 28)

                        if task.isCompleted {
                            Circle()
                                .fill(AppTheme.accent)
                                .frame(width: 28, height: 28)
                                .overlay(
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundStyle(.white)
                                )
                                .transition(.scale.combined(with: .opacity))
                        }
                    }
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 6) {
                    Text(task.title)
                        .font(.system(.body, design: .rounded).weight(.medium))
                        .foregroundStyle(task.isCompleted ? AppTheme.secondaryText : AppTheme.primaryText)

                    if let desc = task.taskDescription, !desc.isEmpty {
                        Text(desc)
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(AppTheme.secondaryText)
                            .lineLimit(2)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                HStack(spacing: 8) {
                    Button {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                            onCameraTap()
                        }
                    } label: {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 16, weight: .semibold))
                            .padding(8)
                            .background(AppTheme.secondaryBackground)
                            .foregroundStyle(AppTheme.secondaryText)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)

                    Button {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                            onDeleteTap()
                        }
                    } label: {
                        Image(systemName: "trash.fill")
                            .font(.system(size: 15, weight: .semibold))
                            .padding(8)
                            .background(Color.red.opacity(0.15))
                            .foregroundStyle(Color.red.opacity(0.9))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
                }
                .scaleEffect(isPressed ? 0.97 : 1.0)
                .onTapGesture {
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
                        isPressed = true
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                            isPressed = false
                        }
                    }
                }
                .offset(x: swipeOffset)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            if value.translation.width < 0 {
                                swipeOffset = max(value.translation.width, -80)
                            }
                        }
                        .onEnded { value in
                            if value.translation.width < -60 {
                                onDeleteTap()
                            }
                            withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
                                swipeOffset = 0
                            }
                        }
                )
            }
        }
    }
}


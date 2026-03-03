//
//  TaskRowView.swift
//  VoiceToTask
//
//  A single task row with checkbox (photo-required) and optional description.
//

import SwiftUI
import CoreData

struct TaskRowView: View {
    let task: TaskEntity
    let onTapToComplete: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Button {
                if task.isCompleted { return }
                withAnimation(.spring(response: 0.28, dampingFraction: 0.8)) {
                    onTapToComplete()
                }
            } label: {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(task.isCompleted ? AppTheme.accent : AppTheme.secondaryText)
                    .scaleEffect(task.isCompleted ? 1.0 : 0.96)
                    .animation(.spring(response: 0.28, dampingFraction: 0.8), value: task.isCompleted)
            }
            .buttonStyle(.plain)
            .disabled(task.isCompleted)

            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.system(.body, design: .default).weight(.medium))
                    .foregroundStyle(task.isCompleted ? AppTheme.secondaryText : AppTheme.primaryText)
                    .strikethrough(task.isCompleted, color: AppTheme.secondaryText)

                if let desc = task.taskDescription, !desc.isEmpty {
                    Text(desc)
                        .font(.system(.subheadline, design: .default).weight(.regular))
                        .foregroundStyle(AppTheme.secondaryText)
                        .lineLimit(2)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Spacer(minLength: 0)
        }
        .appCardStyle(padding: 12)
        .contentShape(Rectangle())
        .contextMenu {
            if !task.isCompleted {
                Button {
                    NotificationService.requestAuthorization { granted in
                        if granted {
                            NotificationService.scheduleReminder(taskTitle: task.title, taskId: task.id, in: 3600)
                        }
                    }
                } label: {
                    Label("Remind in 1 hour", systemImage: "bell")
                }
            }
        }
    }
}


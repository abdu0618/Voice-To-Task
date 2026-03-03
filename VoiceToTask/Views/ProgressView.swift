//
//  ProgressGalleryView.swift
//  VoiceToTask
//
//  Progress tab: gallery of completed task photos and daily summary.
//

import SwiftUI
import CoreData

struct ProgressGalleryView: View {
    @Bindable var viewModel: TaskViewModel
    @State private var selectedTask: TaskEntity?
    @State private var taskPendingDelete: TaskEntity?
    @State private var showDeleteConfirm = false
    @State private var showAllToday = false
    @State private var showAllWeek = false
    @State private var showAllMonth = false
    @State private var showAllAllTime = false
    @Namespace private var animation

    private let columns = [
        GridItem(.adaptive(minimum: 140), spacing: 14)
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        streakHeader
                        todaySection
                        thisWeekSection
                        thisMonthSection
                        allCompletedSection
                    }
                    .padding(.horizontal)
                    .padding(.top, 18)
                    .padding(.bottom, 12)
                }
            }
            .navigationTitle("Progress")
            .toolbarTitleDisplayMode(.large)
            .onAppear {
                viewModel.fetchTasks()
                viewModel.refreshDailySummary()
            }
            .sheet(item: $selectedTask) { task in
                TaskDetailView(task: task)
            }
            .confirmationDialog("Delete task?", isPresented: $showDeleteConfirm, presenting: taskPendingDelete) { task in
                Button("Delete", role: .destructive) {
                    viewModel.deleteTask(task)
                }
                Button("Cancel", role: .cancel) { }
            } message: { task in
                Text("Are you sure you want to delete \"\(task.title)\"?")
            }
        }
    }

    // MARK: - Header / Streak

    private var streakHeader: some View {
        let streak = viewModel.completionStreakDays()
        let ratio = min(viewModel.completedTasks().count == 0 ? 0 : Double(streak) / 7.0, 1)

        return VStack(alignment: .leading, spacing: 8) {
            Text("Consistency")
                .font(.system(.headline, design: .default).weight(.semibold))
                .foregroundStyle(AppTheme.primaryText)

            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 999, style: .continuous)
                    .fill(AppTheme.secondaryBackground)
                    .frame(height: 8)

                RoundedRectangle(cornerRadius: 999, style: .continuous)
                    .fill(AppTheme.accent)
                    .frame(width: CGFloat(ratio) * UIScreen.main.bounds.width * 0.6, height: 8)
                    .matchedGeometryEffect(id: "streakBar", in: animation)
                    .animation(.easeInOut(duration: 0.35), value: ratio)
            }

            Text(streak == 0 ? "No streak yet. Complete a task today to start one." : "\(streak)-day streak of completed tasks.")
                .font(.system(.subheadline, design: .default))
                .foregroundStyle(AppTheme.secondaryText)
        }
        .appCardStyle(padding: 14)
    }

    // MARK: - Sections

    private var todaySection: some View {
        section(
            title: "Today",
            tasks: viewModel.tasksCompletedToday(),
            showAll: $showAllToday
        )
    }

    private var thisWeekSection: some View {
        section(
            title: "This Week",
            tasks: viewModel.tasksCompletedThisWeek(),
            showAll: $showAllWeek
        )
    }

    private var thisMonthSection: some View {
        section(
            title: "This Month",
            tasks: viewModel.tasksCompletedThisMonth(),
            showAll: $showAllMonth
        )
    }

    private var allCompletedSection: some View {
        section(
            title: "All Completed",
            tasks: viewModel.completedTasks(),
            showAll: $showAllAllTime
        )
    }

    private func section(title: String, tasks: [TaskEntity], showAll: Binding<Bool>) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(.headline, design: .default).weight(.semibold))

            if tasks.isEmpty {
                Text("No tasks in this period yet.")
                    .font(.system(.subheadline, design: .default))
                    .foregroundStyle(AppTheme.secondaryText)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 8)
            } else {
                let visibleTasks = showAll.wrappedValue ? tasks : Array(tasks.prefix(4))

                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(visibleTasks) { task in
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedTask = task
                            }
                        } label: {
                            CompletedTaskThumbnail(
                                task: task,
                                onDeleteRequested: {
                                    taskPendingDelete = task
                                    showDeleteConfirm = true
                                }
                            )
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .transition(.opacity.combined(with: .slide))

                if tasks.count > 4 {
                    Button {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            showAll.wrappedValue.toggle()
                        }
                    } label: {
                        Text(showAll.wrappedValue ? "Show less" : "Show all")
                            .font(.system(.caption, design: .rounded).weight(.semibold))
                            .padding(.vertical, 6)
                            .padding(.horizontal, 12)
                            .background(AppTheme.secondaryBackground)
                            .foregroundStyle(AppTheme.secondaryText)
                            .clipShape(Capsule())
                    }
                }
            }
        }
    }
}

struct CompletedTaskThumbnail: View {
    let task: TaskEntity
    let onDeleteRequested: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .bottomLeading) {
                Group {
                    if let image = task.completedPhotoImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                    } else {
                        ZStack {
                            Color.gray.opacity(0.12)
                            Image(systemName: "photo")
                                .font(.title2)
                                .foregroundStyle(AppTheme.secondaryText)
                        }
                    }
                }
                .frame(height: 120)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                // Title overlay
                LinearGradient(
                    colors: [Color.black.opacity(0.4), Color.clear],
                    startPoint: .bottom,
                    endPoint: .top
                )
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .frame(height: 60)
                .overlay(
                    VStack(alignment: .leading, spacing: 2) {
                        Text(task.title)
                            .font(.system(.caption, design: .default).weight(.semibold))
                            .foregroundStyle(.white)
                            .lineLimit(2)

                        if let date = task.completedAt {
                            Text(date, style: .date)
                                .font(.system(.caption2, design: .default))
                                .foregroundStyle(Color.white.opacity(0.8))
                        }
                    }
                    .padding(8),
                    alignment: .bottomLeading
                )
                HStack {
                    Spacer()
                    Button {
                        onDeleteRequested()
                    } label: {
                        Image(systemName: "trash.fill")
                            .font(.system(size: 13, weight: .semibold))
                            .padding(6)
                            .background(Color.red.opacity(0.9))
                            .foregroundStyle(.white)
                            .clipShape(Circle())
                            .padding(6)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .appCardStyle(padding: 6)
    }
}

// MARK: - Task detail

struct TaskDetailView: View {
    let task: TaskEntity

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let image = task.completedPhotoImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }

                    Text(task.title)
                        .font(.system(.title2, design: .default).weight(.semibold))
                        .foregroundStyle(AppTheme.primaryText)

                    if let desc = task.taskDescription, !desc.isEmpty {
                        Text(desc)
                            .font(.system(.body, design: .default))
                            .foregroundStyle(AppTheme.secondaryText)
                    }

                    if let completedAt = task.completedAt {
                        Text("Completed \(completedAt.formatted(date: .abbreviated, time: .shortened))")
                            .font(.system(.subheadline, design: .default))
                            .foregroundStyle(AppTheme.secondaryText)
                            .padding(.top, 4)
                    }
                }
                .padding()
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle("Task Details")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}


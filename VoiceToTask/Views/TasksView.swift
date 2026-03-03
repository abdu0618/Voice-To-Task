//
//  TasksView.swift
//  VoiceToTask
//
//  Tasks tab: list of tasks, voice input button, photo-required completion.
//

import SwiftUI
import CoreData

struct TasksView: View {
    @Bindable var viewModel: TaskViewModel
    @State private var editableVoiceTranscript = ""
    @State private var lastCompletedCount = 0
    @State private var showXPBanner = false
    @State private var showSparkles = false
    @State private var completedExpanded = true
    @State private var pendingDeleteTask: TaskEntity?
    @State private var showDeleteConfirm = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        headerSection

                        statsGrid

                        if viewModel.incompleteTasks().isEmpty && viewModel.completedTasks().isEmpty {
                            emptyState
                        } else {
                            taskList
                        }
                    }
                    .padding(.top, 8)
                }

                floatingVoiceButton

                if showSparkles {
                    SparkleAnimationView()
                        .frame(width: 120, height: 120)
                        .offset(y: -160)
                }

                if showXPBanner {
                    xpBanner
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .zIndex(2)
                }
            }
            .navigationTitle("Tasks")
            .toolbarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        editableVoiceTranscript = ""
                        viewModel.startVoiceInput()
                    } label: {
                        Image(systemName: "mic.fill")
                            .font(.headline)
                    }
                    .buttonStyle(.bordered)
                    .buttonBorderShape(.capsule)
                }
            }
            .overlay {
                if viewModel.isShowingVoiceInput {
                    voiceInputOverlay
                }
            }
            .sheet(isPresented: $viewModel.isShowingImagePicker) {
                ImagePicker(
                    source: viewModel.imagePickerSource,
                    onImagePicked: { viewModel.onPhotoPicked($0) },
                    onCancel: { viewModel.onPhotoPickerCancel() }
                )
            }
            .confirmationDialog("Add completion photo", isPresented: $viewModel.isShowingPhotoSourcePicker) {
                Button("Take Photo") { viewModel.requestCompleteWithCamera() }
                Button("Choose from Library") { viewModel.requestCompleteWithLibrary() }
                Button("Cancel", role: .cancel) { viewModel.onPhotoPickerCancel() }
            } message: {
                Text("A photo is required to mark this task complete.")
            }
            .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
                Button("OK") { viewModel.errorMessage = nil }
            } message: {
                if let msg = viewModel.errorMessage {
                    Text(msg)
                }
            }
            .onAppear {
                lastCompletedCount = viewModel.completedTasks().count
            }
            .onChange(of: viewModel.completedTasks().count) { oldValue, newValue in
                if newValue > oldValue {
                    withAnimation {
                        showSparkles = true
                        showXPBanner = true
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                        withAnimation {
                            showSparkles = false
                            showXPBanner = false
                        }
                    }
                }
                lastCompletedCount = newValue
            }
            .confirmationDialog("Delete task?", isPresented: $showDeleteConfirm, presenting: pendingDeleteTask) { task in
                Button("Delete", role: .destructive) {
                    viewModel.deleteTask(task)
                }
                Button("Cancel", role: .cancel) { }
            } message: { task in
                Text("Are you sure you want to delete \"\(task.title)\"?")
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        let todayAll = viewModel.todayTasks()
        let completedToday = todayAll.filter { $0.isCompleted }.count

        return HeroOverviewCard(
            completedToday: completedToday,
            totalToday: todayAll.count,
            totalXP: viewModel.totalXP
        )
        .padding(.horizontal)
        .padding(.bottom, 4)
    }

    // MARK: - Stats row

    private var statsGrid: some View {
        let todayAll = viewModel.todayTasks()
        let completedToday = todayAll.filter { $0.isCompleted }.count

        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                StatMiniCard(index: 0, title: "Streak", value: "\(viewModel.completionStreakDays())d", systemImage: "flame.fill")
                StatMiniCard(index: 1, title: "Tasks Today", value: "\(completedToday)", systemImage: "checkmark.circle")
                StatMiniCard(index: 2, title: "Weekly %", value: "\(Int((Double(viewModel.tasksCompletedThisWeek().count) / max(Double(viewModel.tasks.count), 1)) * 100))%", systemImage: "calendar")
                StatMiniCard(index: 3, title: "Total Done", value: "\(viewModel.completedTasks().count)", systemImage: "tray.full.fill")
            }
            .padding(.horizontal)
            .padding(.bottom, 4)
            .contentMargins(16, for: .scrollContent)
        }
    }
    private var emptyState: some View {
        VStack(spacing: 18) {
            Image(systemName: "checklist")
                .font(.system(size: 52, weight: .regular))
                .foregroundStyle(AppTheme.secondaryText)
            Text("No tasks yet")
                .font(.system(.title2, design: .default).weight(.semibold))
            Text("Tap the microphone to add a task with your voice.")
                .font(.system(.subheadline, design: .default))
                .foregroundStyle(AppTheme.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var taskList: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                Text("Active Tasks")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(AppTheme.primaryText)
                CountPillView(count: viewModel.incompleteTasks().count)
                Spacer()
            }
            .padding(.horizontal)

            VStack(spacing: 12) {
                ForEach(viewModel.incompleteTasks()) { task in
                    TaskCardView(
                        task: task,
                        onCheckboxTap: {
                            viewModel.requestCompleteTask(task)
                        },
                        onCameraTap: {
                            viewModel.requestCameraForTask(task)
                        },
                        onDeleteTap: {
                            pendingDeleteTask = task
                            showDeleteConfirm = true
                        }
                    )
                    .transition(.opacity.combined(with: .slide))
                }
            }
            .padding(.horizontal)

            // Completed today (collapsible)
            completedTodaySection
        }
        .padding(.bottom, 12)
        .animation(.easeInOut(duration: 0.25), value: viewModel.tasks)
    }

    // MARK: - Completed today (collapsible)

    private var completedTodaySection: some View {
        let completedToday = viewModel.tasksCompletedToday()

        return VStack(alignment: .leading, spacing: 10) {
            Button {
                withAnimation(.easeInOut(duration: 0.25)) {
                    completedExpanded.toggle()
                }
            } label: {
                HStack(spacing: 8) {
                    Text("Completed Today")
                        .font(.system(.headline, design: .rounded).weight(.semibold))
                        .foregroundStyle(AppTheme.primaryText)
                    CountPillView(count: completedToday.count)
                    Spacer()
                    Image(systemName: completedExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }
            .buttonStyle(.plain)
            .padding(.horizontal)

            if completedExpanded {
                VStack(spacing: 10) {
                    ForEach(completedToday) { task in
                        CompletedTaskCardView(task: task)
                    }
                }
                .padding(.horizontal)
                .transition(.opacity.combined(with: .slide))
            }
        }
    }

    // MARK: - Floating voice button

    private var floatingVoiceButton: some View {
        VStack {
            Spacer()
            HStack {
                Spacer()
                FloatingAddButton {
                    editableVoiceTranscript = ""
                    viewModel.startVoiceInput()
                }
                .padding(.trailing, 20)
                .padding(.bottom, 20)
            }
        }
        .allowsHitTesting(!viewModel.isShowingVoiceInput)
    }

    private var voiceInputOverlay: some View {
        Color.black.opacity(0.28)
            .ignoresSafeArea()
            .overlay {
                VStack(spacing: 18) {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(AppTheme.accent.opacity(0.2))
                            .frame(width: 28, height: 28)
                            .overlay {
                                Image(systemName: "mic.fill")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(AppTheme.accent)
                            }
                        Text("Listening")
                            .font(.system(.subheadline, design: .default).weight(.medium))
                            .foregroundStyle(AppTheme.secondaryText)
                    }

                    TextField("Your task", text: $editableVoiceTranscript, axis: .vertical)
                        .font(.system(.body, design: .default))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(AppTheme.secondaryBackground)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(AppTheme.cardBorder)
                        )
                        .lineLimit(3...6)
                        .onChange(of: viewModel.speechService.currentTranscript) { _, new in
                            editableVoiceTranscript = new
                        }

                    if viewModel.speechService.currentTranscript.isEmpty && editableVoiceTranscript.isEmpty {
                        ProgressView()
                            .scaleEffect(1.0)
                            .tint(AppTheme.accent)
                            .padding(.top, 4)
                    }

                    HStack(spacing: 12) {
                        Button("Cancel") {
                            viewModel.cancelVoiceInput()
                            editableVoiceTranscript = ""
                        }
                        .font(.system(.subheadline, design: .default))
                        .foregroundStyle(AppTheme.secondaryText)

                        Spacer()

                        Button("Done") {
                            viewModel.finishVoiceInput(with: editableVoiceTranscript)
                            editableVoiceTranscript = ""
                        }
                        .font(.system(.subheadline, design: .default).weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 8)
                        .background(AppTheme.accent, in: Capsule())
                    }
                    .padding(.top, 4)
                }
                .padding(22)
                .frame(maxWidth: 340)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(AppTheme.background)
                )
                .shadow(color: AppTheme.cardShadow, radius: 18, x: 0, y: 14)
            }
            .onAppear {
                editableVoiceTranscript = viewModel.speechService.currentTranscript
            }
    }

    // MARK: - XP Banner

    private var xpBanner: some View {
        HStack(spacing: 10) {
            Text("✨ +10 XP!")
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                .foregroundStyle(AppTheme.primaryText)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 999, style: .continuous)
                .fill(AppTheme.cardBackground)
                .shadow(color: AppTheme.cardShadow, radius: 10, x: 0, y: 6)
        )
        .padding(.horizontal, 24)
        .padding(.top, 12)
    }
}


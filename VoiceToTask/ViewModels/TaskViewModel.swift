//
//  TaskViewModel.swift
//  VoiceToTask
//
//  Manages task list, voice input, and photo verification for completion.
//

import Foundation
import SwiftUI
import CoreData
import UIKit

@Observable
final class TaskViewModel {
    private let viewContext: NSManagedObjectContext
    let speechService = SpeechRecognitionService()

    var tasks: [TaskEntity] = []
    var isShowingVoiceInput = false
    var isShowingImagePicker = false
    var isShowingPhotoSourcePicker = false
    var taskPendingPhoto: TaskEntity?
    var imagePickerSource: ImagePicker.Source = .camera
    var errorMessage: String?
    var dailySummaryTasks: [TaskEntity] = []

    init(context: NSManagedObjectContext = PersistenceController.shared.viewContext) {
        self.viewContext = context
        speechService.requestAuthorization()
        fetchTasks()
    }

    func fetchTasks() {
        let request: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \TaskEntity.createdAt, ascending: false)]
        do {
            tasks = try viewContext.fetch(request)
        } catch {
            errorMessage = "Failed to load tasks"
        }
    }

    func incompleteTasks() -> [TaskEntity] {
        tasks.filter { !$0.isCompleted }
    }

    func completedTasks() -> [TaskEntity] {
        tasks.filter { $0.isCompleted }
    }

    // MARK: - Lightweight gamification helpers (derived from existing data)

    /// Total XP based on completed tasks (10 XP per task).
    var totalXP: Int {
        completedTasks().count * 10
    }

    /// Simple level calculation from XP (100 XP per level, starting at 1).
    var level: Int {
        max(totalXP / 100 + 1, 1)
    }

    /// Progress between 0 and 1 toward the next level.
    var xpProgressToNextLevel: Double {
        guard totalXP > 0 else { return 0 }
        return Double(totalXP % 100) / 100.0
    }

    // MARK: - Grouped task helpers

    /// Incomplete tasks created today.
    func todayTasks() -> [TaskEntity] {
        let calendar = Calendar.current
        let startOfToday = calendar.startOfDay(for: Date())
        let startOfTomorrow = calendar.date(byAdding: .day, value: 1, to: startOfToday) ?? startOfToday
        return incompleteTasks().filter { task in
            (task.createdAt >= startOfToday) && (task.createdAt < startOfTomorrow)
        }
    }

    /// Incomplete tasks created recently (last 3 days) but not today.
    func upcomingTasks() -> [TaskEntity] {
        let calendar = Calendar.current
        let startOfToday = calendar.startOfDay(for: Date())
        guard let threeDaysAgo = calendar.date(byAdding: .day, value: -3, to: startOfToday) else {
            return []
        }
        return incompleteTasks().filter { task in
            task.createdAt < startOfToday && task.createdAt >= threeDaysAgo
        }
    }

    /// Incomplete tasks older than the recent window (3+ days ago).
    func overdueTasks() -> [TaskEntity] {
        let calendar = Calendar.current
        let startOfToday = calendar.startOfDay(for: Date())
        guard let threeDaysAgo = calendar.date(byAdding: .day, value: -3, to: startOfToday) else {
            return []
        }
        return incompleteTasks().filter { task in
            task.createdAt < threeDaysAgo
        }
    }

    func addTask(title: String, description: String? = nil) {
        let task = TaskEntity(context: viewContext)
        task.id = UUID()
        task.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        task.taskDescription = description?.trimmingCharacters(in: .whitespacesAndNewlines)
        task.isCompleted = false
        task.createdAt = Date()
        task.completedAt = nil
        task.photoData = nil
        saveContext()
        fetchTasks()
    }

    func completeTask(_ task: TaskEntity, withPhotoData photoData: Data) {
        task.isCompleted = true
        task.completedAt = Date()
        task.photoData = photoData
        saveContext()
        fetchTasks()
    }

    func requestCompleteTask(_ task: TaskEntity) {
        taskPendingPhoto = task
        isShowingPhotoSourcePicker = true
    }

    /// Directly start camera for a specific task, bypassing the source picker.
    func requestCameraForTask(_ task: TaskEntity) {
        taskPendingPhoto = task
        requestCompleteWithCamera()
    }

    func requestCompleteWithCamera() {
        imagePickerSource = .camera
        isShowingPhotoSourcePicker = false
        isShowingImagePicker = true
    }

    func requestCompleteWithLibrary() {
        imagePickerSource = .photoLibrary
        isShowingPhotoSourcePicker = false
        isShowingImagePicker = true
    }

    func onPhotoPicked(_ image: UIImage) {
        guard let task = taskPendingPhoto else { return }
        if let data = image.jpegData(compressionQuality: 0.8) {
            completeTask(task, withPhotoData: data)
        }
        taskPendingPhoto = nil
        isShowingImagePicker = false
    }

    func onPhotoPickerCancel() {
        taskPendingPhoto = nil
        isShowingImagePicker = false
        isShowingPhotoSourcePicker = false
    }

    func startVoiceInput() {
        isShowingVoiceInput = true
        errorMessage = nil
        speechService.startRecording { [weak self] transcript in
            self?.isShowingVoiceInput = false
            if let text = transcript, !text.isEmpty {
                self?.addTask(title: text)
            } else if self?.speechService.errorMessage != nil {
                self?.errorMessage = self?.speechService.errorMessage
            }
        }
    }

    /// User tapped Done: stop recording and submit the given text as the task (if not empty).
    func finishVoiceInput(with text: String) {
        speechService.stopAndSubmit(with: text)
        isShowingVoiceInput = false
    }

    func cancelVoiceInput() {
        speechService.stopRecording()
        isShowingVoiceInput = false
    }

    func tasksCompletedToday() -> [TaskEntity] {
        let calendar = Calendar.current
        let startOfToday = calendar.startOfDay(for: Date())
        return completedTasks().filter { task in
            guard let completedAt = task.completedAt else { return false }
            return completedAt >= startOfToday
        }
    }

    func tasksCompletedThisWeek() -> [TaskEntity] {
        let calendar = Calendar.current
        guard let weekInterval = calendar.dateInterval(of: .weekOfYear, for: Date()) else {
            return []
        }
        return completedTasks().filter { task in
            guard let completedAt = task.completedAt else { return false }
            return weekInterval.contains(completedAt)
        }
    }

    func tasksCompletedThisMonth() -> [TaskEntity] {
        let calendar = Calendar.current
        guard let monthInterval = calendar.dateInterval(of: .month, for: Date()) else {
            return []
        }
        return completedTasks().filter { task in
            guard let completedAt = task.completedAt else { return false }
            return monthInterval.contains(completedAt)
        }
    }

    /// Ratio of completed vs total tasks for today (0...1).
    func todayCompletionRatio() -> Double {
        let todayAll = todayTasks()
        guard !todayAll.isEmpty else { return 0 }
        let completedToday = todayAll.filter { $0.isCompleted }.count
        return Double(completedToday) / Double(todayAll.count)
    }

    /// Simple streak: number of consecutive days (up to 7) with at least one completed task, ending today if today has completions.
    func completionStreakDays() -> Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        var streak = 0
        for offset in 0..<7 {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { break }
            let startOfDay = day
            guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) else { break }

            let hasCompletion = completedTasks().contains { task in
                guard let completedAt = task.completedAt else { return false }
                return (completedAt >= startOfDay) && (completedAt < endOfDay)
            }

            if hasCompletion {
                streak += 1
            } else {
                // Break when we encounter the first day without completions
                if offset == 0 {
                    // If today has no completions we consider streak 0
                    return 0
                }
                break
            }
        }
        return streak
    }

    func refreshDailySummary() {
        dailySummaryTasks = tasksCompletedToday()
    }

    // MARK: - Delete

    func deleteTask(_ task: TaskEntity) {
        viewContext.delete(task)
        saveContext()
        fetchTasks()
    }

    private func saveContext() {
        guard viewContext.hasChanges else { return }
        do {
            try viewContext.save()
        } catch {
            errorMessage = "Failed to save"
        }
    }
}

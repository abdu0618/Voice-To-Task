
// local notifications for task reminders.
//

import UserNotifications

enum NotificationService {
    static func requestAuthorization(completion: ((Bool) -> Void)? = nil) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async {
                completion?(granted)
            }
        }
    }

    static func scheduleReminder(taskTitle: String, taskId: UUID, in timeInterval: TimeInterval = 3600) {
        let content = UNMutableNotificationContent()
        content.title = "Task reminder"
        content.body = taskTitle
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: timeInterval, repeats: false)
        let request = UNNotificationRequest(identifier: taskId.uuidString, content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request)
    }

    static func cancelReminder(taskId: UUID) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [taskId.uuidString])
    }
}

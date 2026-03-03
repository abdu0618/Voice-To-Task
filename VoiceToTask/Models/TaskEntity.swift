//
//  TaskEntity.swift
//  VoiceToTask
//
//  Core Data entity for a single task with optional description and photo.
//

import CoreData
import UIKit

@objc(TaskEntity)
public class TaskEntity: NSManagedObject {}

extension TaskEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<TaskEntity> {
        NSFetchRequest<TaskEntity>(entityName: "TaskEntity")
    }

    @NSManaged public var id: UUID
    @NSManaged public var title: String
    @NSManaged public var taskDescription: String?
    @NSManaged public var isCompleted: Bool
    @NSManaged public var createdAt: Date
    @NSManaged public var completedAt: Date?
    @NSManaged public var photoData: Data?
}

extension TaskEntity: Identifiable {
    var completedPhotoImage: UIImage? {
        guard let data = photoData else { return nil }
        return UIImage(data: data)
    }
}

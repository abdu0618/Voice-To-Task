//
//  PersistenceController.swift
//  VoiceToTask
//
//  Core Data stack with programmatic model for tasks and completion photos.
//

import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "VoiceToTaskModel", managedObjectModel: Self.model)

        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }

        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("Unresolved Core Data error \(error), \(error.userInfo)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    static var model: NSManagedObjectModel {
        let model = NSManagedObjectModel()

        let taskEntity = NSEntityDescription()
        taskEntity.name = "TaskEntity"
        taskEntity.managedObjectClassName = NSStringFromClass(TaskEntity.self)

        let idAttr = NSAttributeDescription()
        idAttr.name = "id"
        idAttr.attributeType = .UUIDAttributeType
        idAttr.isOptional = false

        let titleAttr = NSAttributeDescription()
        titleAttr.name = "title"
        titleAttr.attributeType = .stringAttributeType
        titleAttr.isOptional = false

        let taskDescriptionAttr = NSAttributeDescription()
        taskDescriptionAttr.name = "taskDescription"
        taskDescriptionAttr.attributeType = .stringAttributeType
        taskDescriptionAttr.isOptional = true

        let isCompletedAttr = NSAttributeDescription()
        isCompletedAttr.name = "isCompleted"
        isCompletedAttr.attributeType = .booleanAttributeType
        isCompletedAttr.defaultValue = false

        let createdAtAttr = NSAttributeDescription()
        createdAtAttr.name = "createdAt"
        createdAtAttr.attributeType = .dateAttributeType
        createdAtAttr.isOptional = false

        let completedAtAttr = NSAttributeDescription()
        completedAtAttr.name = "completedAt"
        completedAtAttr.attributeType = .dateAttributeType
        completedAtAttr.isOptional = true

        let photoDataAttr = NSAttributeDescription()
        photoDataAttr.name = "photoData"
        photoDataAttr.attributeType = .binaryDataAttributeType
        photoDataAttr.isOptional = true

        taskEntity.properties = [idAttr, titleAttr, taskDescriptionAttr, isCompletedAttr, createdAtAttr, completedAtAttr, photoDataAttr]

        model.entities = [taskEntity]
        return model
    }

    var viewContext: NSManagedObjectContext { container.viewContext }

    func save() {
        let context = viewContext
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            let nsError = error as NSError
            print("Core Data save error: \(nsError), \(nsError.userInfo)")
        }
    }
}

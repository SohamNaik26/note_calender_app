//
//  Persistence.swift
//  Note_Calender_App
//
//  Created by Soham Mahesh Naik on 06/10/25.
//

import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    @MainActor
    static let preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext
        
        // Create sample calendar events
        let event1 = CalendarEvent(context: viewContext)
        event1.id = UUID().uuidString
        event1.title = "Team Meeting"
        event1.startDate = Date()
        event1.endDate = Calendar.current.date(byAdding: .hour, value: 1, to: Date())
        event1.location = "Conference Room A"
        event1.category = "Work"
        event1.colorCode = "#007AFF"
        event1.createdDate = Date()
        event1.modifiedDate = Date()
        event1.isRecurring = false
        
        let event2 = CalendarEvent(context: viewContext)
        event2.id = UUID().uuidString
        event2.title = "Lunch with Sarah"
        event2.startDate = Calendar.current.date(byAdding: .day, value: 1, to: Date())
        event2.endDate = Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.date(byAdding: .hour, value: 1, to: Date())!)
        event2.location = "Downtown Cafe"
        event2.category = "Personal"
        event2.colorCode = "#FF9500"
        event2.createdDate = Date()
        event2.modifiedDate = Date()
        event2.isRecurring = false
        
        let event3 = CalendarEvent(context: viewContext)
        event3.id = UUID().uuidString
        event3.title = "Gym Session"
        event3.startDate = Calendar.current.date(byAdding: .day, value: 2, to: Date())
        event3.endDate = Calendar.current.date(byAdding: .day, value: 2, to: Calendar.current.date(byAdding: .hour, value: 1, to: Date())!)
        event3.category = "Health"
        event3.colorCode = "#34C759"
        event3.createdDate = Date()
        event3.modifiedDate = Date()
        event3.isRecurring = true
        event3.recurrencePattern = "weekly"
        
        // Create sample notes
        let note1 = Note(context: viewContext)
        note1.id = UUID().uuidString
        note1.title = "Project Ideas"
        note1.content = "1. Build a calendar app\n2. Create a task manager\n3. Develop a note-taking system"
        note1.createdDate = Date()
        note1.modifiedDate = Date()
        note1.isPinned = true
        note1.tags = "projects, ideas"
        
        let note2 = Note(context: viewContext)
        note2.id = UUID().uuidString
        note2.title = "Shopping List"
        note2.content = "Milk, Eggs, Bread, Coffee, Fruits"
        note2.createdDate = Calendar.current.date(byAdding: .day, value: -1, to: Date())
        note2.modifiedDate = Calendar.current.date(byAdding: .day, value: -1, to: Date())
        note2.isPinned = false
        note2.tags = "shopping"
        
        // Create sample tasks
        let task1 = TodoItem(context: viewContext)
        task1.id = UUID().uuidString
        task1.title = "Complete project proposal"
        task1.dueDate = Date()
        task1.priority = 3 // High
        task1.category = "Work"
        task1.isCompleted = false
        task1.isRecurring = false
        task1.createdDate = Date()
        
        let task2 = TodoItem(context: viewContext)
        task2.id = UUID().uuidString
        task2.title = "Review pull requests"
        task2.dueDate = Calendar.current.date(byAdding: .day, value: 1, to: Date())
        task2.priority = 2 // Medium
        task2.category = "Work"
        task2.isCompleted = false
        task2.isRecurring = false
        task2.createdDate = Date()
        
        let task3 = TodoItem(context: viewContext)
        task3.id = UUID().uuidString
        task3.title = "Buy groceries"
        task3.dueDate = Calendar.current.date(byAdding: .day, value: 2, to: Date())
        task3.priority = 1 // Low
        task3.category = "Personal"
        task3.isCompleted = true
        task3.completedDate = Date()
        task3.isRecurring = false
        task3.createdDate = Calendar.current.date(byAdding: .day, value: -2, to: Date())
        
        do {
            try viewContext.save()
        } catch {
            // Replace this implementation with code to handle the error appropriately.
            // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        return result
    }()

    let container: NSPersistentCloudKitContainer

    init(inMemory: Bool = false) {
        container = NSPersistentCloudKitContainer(name: "Note_Calender_App")
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.

                /*
                 Typical reasons for an error here include:
                 * The parent directory does not exist, cannot be created, or disallows writing.
                 * The persistent store is not accessible, due to permissions or data protection when the device is locked.
                 * The device is out of space.
                 * The store could not be migrated to the current model version.
                 Check the error message to determine what the actual problem was.
                 */
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
}

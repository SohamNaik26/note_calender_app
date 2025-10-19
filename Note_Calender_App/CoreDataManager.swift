//
//  CoreDataManager.swift
//  Note_Calender_App
//
//  Created by Soham Mahesh Naik on 06/10/25.
//

import CoreData
import Foundation
import Combine

/// Singleton class responsible for managing all Core Data operations
/// Provides a centralized interface for CRUD operations on CalendarEvent, Note, and TodoItem entities
class CoreDataManager: ObservableObject {
    var objectWillChange = PassthroughSubject<Void, Never>()
    
    // MARK: - Singleton
    static let shared = CoreDataManager()
    
    // MARK: - Properties
    private let persistenceController = PersistenceController.shared
    var viewContext: NSManagedObjectContext {
        return persistenceController.container.viewContext
    }
    
    @Published var lastError: ErrorAlertItem?
    
    private init() {}
    
    // MARK: - Core Data Operations
    
    /// Saves the current context and handles errors appropriately
    func saveContext() {
        if viewContext.hasChanges {
            do {
                try viewContext.save()
                objectWillChange.send()
            } catch {
                let appError = AppError.saveFailure(error.localizedDescription)
                lastError = ErrorAlertItem(error: appError)
                print("❌ Error saving context: \(error.localizedDescription)")
            }
        }
    }
    
    /// Deletes an object from Core Data
    /// - Parameter object: The NSManagedObject to delete
    func deleteObject(_ object: NSManagedObject) {
        // Cancel notifications before deleting
        if let event = object as? CalendarEvent, let eventId = event.id {
            NotificationManager.shared.cancelNotification(for: eventId)
        } else if let todo = object as? TodoItem, let todoId = todo.id {
            NotificationManager.shared.cancelTodoNotification(for: todoId)
        }
        
        viewContext.delete(object)
        saveContext()
    }
    
    // MARK: - CalendarEvent Operations
    
    /// Creates a new calendar event
    /// - Parameters:
    ///   - title: Event title
    ///   - startDate: Event start date
    ///   - endDate: Event end date
    ///   - location: Optional location
    ///   - category: Optional category
    ///   - colorCode: Optional color code
    ///   - notes: Optional notes
    ///   - isRecurring: Whether the event is recurring
    ///   - recurrencePattern: Optional recurrence pattern
    ///   - recurrenceEndDate: Optional recurrence end date
    /// - Returns: The created CalendarEvent object
    func createCalendarEvent(
        title: String,
        startDate: Date,
        endDate: Date,
        location: String? = nil,
        category: String? = nil,
        colorCode: String? = nil,
        notes: String? = nil,
        isRecurring: Bool = false,
        recurrencePattern: String? = nil,
        recurrenceEndDate: Date? = nil
    ) -> CalendarEvent {
        
        let event = CalendarEvent(context: viewContext)
        event.id = UUID().uuidString
        event.title = title
        event.startDate = startDate
        event.endDate = endDate
        event.location = location
        event.category = category
        event.colorCode = colorCode
        event.notes = notes
        event.createdDate = Date()
        event.modifiedDate = Date()
        event.isRecurring = isRecurring
        event.recurrencePattern = recurrencePattern
        event.recurrenceEndDate = recurrenceEndDate
        
        saveContext()
        
        // Schedule notification for the event
        NotificationManager.shared.scheduleNotification(for: event, minutesBefore: 15)
        
        return event
    }
    
    /// Fetches all calendar events
    /// - Returns: Array of CalendarEvent objects
    func fetchAllCalendarEvents() -> [CalendarEvent] {
        let request: NSFetchRequest<CalendarEvent> = CalendarEvent.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \CalendarEvent.startDate, ascending: true)]
        request.fetchBatchSize = 20
        
        do {
            return try viewContext.fetch(request)
        } catch {
            let appError = AppError.fetchFailure("calendar events - \(error.localizedDescription)")
            lastError = ErrorAlertItem(error: appError)
            print("❌ Error fetching calendar events: \(error.localizedDescription)")
            return []
        }
    }
    
    /// Fetches calendar events for a specific date range
    /// - Parameters:
    ///   - startDate: Start of date range
    ///   - endDate: End of date range
    /// - Returns: Array of CalendarEvent objects within the date range
    func fetchCalendarEvents(from startDate: Date, to endDate: Date) -> [CalendarEvent] {
        let request: NSFetchRequest<CalendarEvent> = CalendarEvent.fetchRequest()
        request.predicate = NSPredicate(format: "startDate >= %@ AND startDate <= %@", startDate as NSDate, endDate as NSDate)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \CalendarEvent.startDate, ascending: true)]
        request.fetchBatchSize = 20
        
        do {
            return try viewContext.fetch(request)
        } catch {
            let appError = AppError.fetchFailure("calendar events for date range - \(error.localizedDescription)")
            lastError = ErrorAlertItem(error: appError)
            print("❌ Error fetching calendar events for date range: \(error.localizedDescription)")
            return []
        }
    }
    
    /// Fetches calendar events for a specific date
    /// - Parameter date: The date to fetch events for
    /// - Returns: Array of CalendarEvent objects for the specified date
    func fetchCalendarEvents(for date: Date) -> [CalendarEvent] {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
        
        return fetchCalendarEvents(from: startOfDay, to: endOfDay)
    }
    
    /// Updates an existing calendar event
    /// - Parameters:
    ///   - event: The event to update
    ///   - title: New title
    ///   - startDate: New start date
    ///   - endDate: New end date
    ///   - location: New location
    ///   - category: New category
    ///   - colorCode: New color code
    ///   - notes: New notes
    func updateCalendarEvent(
        _ event: CalendarEvent,
        title: String,
        startDate: Date,
        endDate: Date,
        location: String? = nil,
        category: String? = nil,
        colorCode: String? = nil,
        notes: String? = nil
    ) {
        event.title = title
        event.startDate = startDate
        event.endDate = endDate
        event.location = location
        event.category = category
        event.colorCode = colorCode
        event.notes = notes
        event.modifiedDate = Date()
        
        saveContext()
    }
    
    // MARK: - Note Operations
    
    /// Creates a new note
    /// - Parameters:
    ///   - title: Note title
    ///   - content: Note content
    ///   - associatedDate: Optional associated date
    ///   - isPinned: Whether the note is pinned
    ///   - tags: Optional tags
    /// - Returns: The created Note object
    func createNote(
        title: String? = nil,
        content: String,
        associatedDate: Date? = nil,
        isPinned: Bool = false,
        tags: String? = nil
    ) -> Note {
        
        let note = Note(context: viewContext)
        note.id = UUID().uuidString
        note.title = title
        note.content = content
        note.associatedDate = associatedDate
        note.isPinned = isPinned
        note.tags = tags
        note.createdDate = Date()
        note.modifiedDate = Date()
        
        saveContext()
        return note
    }
    
    /// Fetches all notes
    /// - Returns: Array of Note objects
    func fetchAllNotes() -> [Note] {
        let request: NSFetchRequest<Note> = Note.fetchRequest()
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \Note.isPinned, ascending: false),
            NSSortDescriptor(keyPath: \Note.modifiedDate, ascending: false)
        ]
        request.fetchBatchSize = 20
        
        do {
            return try viewContext.fetch(request)
        } catch {
            let appError = AppError.fetchFailure("notes - \(error.localizedDescription)")
            lastError = ErrorAlertItem(error: appError)
            print("❌ Error fetching notes: \(error.localizedDescription)")
            return []
        }
    }
    
    /// Updates an existing note
    /// - Parameters:
    ///   - note: The note to update
    ///   - title: New title
    ///   - content: New content
    ///   - associatedDate: New associated date
    ///   - isPinned: New pinned status
    ///   - tags: New tags
    func updateNote(
        _ note: Note,
        title: String? = nil,
        content: String,
        associatedDate: Date? = nil,
        isPinned: Bool? = nil,
        tags: String? = nil
    ) {
        if let title = title { note.title = title }
        note.content = content
        note.associatedDate = associatedDate
        if let isPinned = isPinned { note.isPinned = isPinned }
        if let tags = tags { note.tags = tags }
        note.modifiedDate = Date()
        
        saveContext()
    }
    
    // MARK: - TodoItem Operations
    
    /// Creates a new todo item
    /// - Parameters:
    ///   - title: Todo title
    ///   - dueDate: Optional due date
    ///   - priority: Priority level (1=Low, 2=Medium, 3=High)
    ///   - category: Optional category
    ///   - notes: Optional notes
    ///   - isRecurring: Whether the todo is recurring
    ///   - recurrencePattern: Optional recurrence pattern
    /// - Returns: The created TodoItem object
    func createTodoItem(
        title: String,
        dueDate: Date? = nil,
        priority: Int16 = 1,
        category: String? = nil,
        notes: String? = nil,
        isRecurring: Bool = false,
        recurrencePattern: String? = nil
    ) -> TodoItem {
        
        let todo = TodoItem(context: viewContext)
        todo.id = UUID().uuidString
        todo.title = title
        todo.dueDate = dueDate
        todo.priority = priority
        todo.category = category
        todo.notes = notes
        todo.isCompleted = false
        todo.isRecurring = isRecurring
        todo.recurrencePattern = recurrencePattern
        todo.createdDate = Date()
        
        saveContext()
        
        // Schedule notification for the todo if it has a due date
        if dueDate != nil {
            NotificationManager.shared.scheduleNotification(for: todo, minutesBefore: 30)
        }
        
        return todo
    }
    
    /// Fetches all todo items
    /// - Returns: Array of TodoItem objects
    func fetchAllTodoItems() -> [TodoItem] {
        let request: NSFetchRequest<TodoItem> = TodoItem.fetchRequest()
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \TodoItem.isCompleted, ascending: true),
            NSSortDescriptor(keyPath: \TodoItem.priority, ascending: false),
            NSSortDescriptor(keyPath: \TodoItem.dueDate, ascending: true)
        ]
        request.fetchBatchSize = 20
        
        do {
            return try viewContext.fetch(request)
        } catch {
            let appError = AppError.fetchFailure("todo items - \(error.localizedDescription)")
            lastError = ErrorAlertItem(error: appError)
            print("❌ Error fetching todo items: \(error.localizedDescription)")
            return []
        }
    }
    
    /// Fetches todo items for a specific date
    /// - Parameter date: The date to fetch todos for
    /// - Returns: Array of TodoItem objects for the specified date
    func fetchTodoItems(for date: Date) -> [TodoItem] {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
        
        let request: NSFetchRequest<TodoItem> = TodoItem.fetchRequest()
        request.predicate = NSPredicate(format: "dueDate >= %@ AND dueDate < %@", startOfDay as NSDate, endOfDay as NSDate)
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \TodoItem.priority, ascending: false),
            NSSortDescriptor(keyPath: \TodoItem.createdDate, ascending: true)
        ]
        request.fetchBatchSize = 20
        
        do {
            return try viewContext.fetch(request)
        } catch {
            let appError = AppError.fetchFailure("todo items for date - \(error.localizedDescription)")
            lastError = ErrorAlertItem(error: appError)
            print("❌ Error fetching todo items for date: \(error.localizedDescription)")
            return []
        }
    }
    
    /// Fetches todo items for a specific date range
    /// - Parameters:
    ///   - startDate: Start of date range
    ///   - endDate: End of date range
    /// - Returns: Array of TodoItem objects within the date range
    func fetchTodoItems(from startDate: Date, to endDate: Date) -> [TodoItem] {
        let request: NSFetchRequest<TodoItem> = TodoItem.fetchRequest()
        request.predicate = NSPredicate(format: "dueDate >= %@ AND dueDate <= %@", startDate as NSDate, endDate as NSDate)
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \TodoItem.isCompleted, ascending: true),
            NSSortDescriptor(keyPath: \TodoItem.priority, ascending: false),
            NSSortDescriptor(keyPath: \TodoItem.dueDate, ascending: true)
        ]
        request.fetchBatchSize = 20
        
        do {
            return try viewContext.fetch(request)
        } catch {
            let appError = AppError.fetchFailure("todo items for date range - \(error.localizedDescription)")
            lastError = ErrorAlertItem(error: appError)
            print("❌ Error fetching todo items for date range: \(error.localizedDescription)")
            return []
        }
    }
    
    /// Updates todo completion status
    /// - Parameters:
    ///   - todo: The todo item to update
    ///   - isCompleted: New completion status
    func updateTodoCompletion(_ todo: TodoItem, isCompleted: Bool) {
        todo.isCompleted = isCompleted
        if isCompleted {
            todo.completedDate = Date()
        } else {
            todo.completedDate = nil
        }
        
        saveContext()
    }
    
    /// Updates an existing todo item
    /// - Parameters:
    ///   - todo: The todo to update
    ///   - title: New title
    ///   - dueDate: New due date
    ///   - priority: New priority
    ///   - category: New category
    ///   - notes: New notes
    func updateTodoItem(
        _ todo: TodoItem,
        title: String,
        dueDate: Date? = nil,
        priority: Int16,
        category: String? = nil,
        notes: String? = nil
    ) {
        todo.title = title
        todo.dueDate = dueDate
        todo.priority = priority
        todo.category = category
        todo.notes = notes
        
        saveContext()
    }
    
    // MARK: - Search Operations
    
    /// Searches across all entities for a given query
    /// - Parameter query: Search query string
    /// - Returns: Dictionary containing search results for each entity type
    func searchAll(query: String) -> (events: [CalendarEvent], notes: [Note], todos: [TodoItem]) {
        let events = searchCalendarEvents(query: query)
        let notes = searchNotes(query: query)
        let todos = searchTodoItems(query: query)
        
        return (events: events, notes: notes, todos: todos)
    }
    
    /// Searches calendar events by title, location, or notes
    /// - Parameter query: Search query string
    /// - Returns: Array of matching CalendarEvent objects
    func searchCalendarEvents(query: String) -> [CalendarEvent] {
        let request: NSFetchRequest<CalendarEvent> = CalendarEvent.fetchRequest()
        request.predicate = NSPredicate(format: "title CONTAINS[cd] %@ OR location CONTAINS[cd] %@ OR notes CONTAINS[cd] %@", query, query, query)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \CalendarEvent.startDate, ascending: true)]
        request.fetchBatchSize = 20
        
        do {
            return try viewContext.fetch(request)
        } catch {
            let appError = AppError.fetchFailure("search calendar events - \(error.localizedDescription)")
            lastError = ErrorAlertItem(error: appError)
            print("❌ Error searching calendar events: \(error.localizedDescription)")
            return []
        }
    }
    
    /// Searches notes by title or content
    /// - Parameter query: Search query string
    /// - Returns: Array of matching Note objects
    func searchNotes(query: String) -> [Note] {
        let request: NSFetchRequest<Note> = Note.fetchRequest()
        request.predicate = NSPredicate(format: "title CONTAINS[cd] %@ OR content CONTAINS[cd] %@", query, query)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Note.modifiedDate, ascending: false)]
        request.fetchBatchSize = 20
        
        do {
            return try viewContext.fetch(request)
        } catch {
            let appError = AppError.fetchFailure("search notes - \(error.localizedDescription)")
            lastError = ErrorAlertItem(error: appError)
            print("❌ Error searching notes: \(error.localizedDescription)")
            return []
        }
    }
    
    /// Searches todo items by title or notes
    /// - Parameter query: Search query string
    /// - Returns: Array of matching TodoItem objects
    func searchTodoItems(query: String) -> [TodoItem] {
        let request: NSFetchRequest<TodoItem> = TodoItem.fetchRequest()
        request.predicate = NSPredicate(format: "title CONTAINS[cd] %@ OR notes CONTAINS[cd] %@", query, query)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \TodoItem.createdDate, ascending: false)]
        request.fetchBatchSize = 20
        
        do {
            return try viewContext.fetch(request)
        } catch {
            let appError = AppError.fetchFailure("search todo items - \(error.localizedDescription)")
            lastError = ErrorAlertItem(error: appError)
            print("❌ Error searching todo items: \(error.localizedDescription)")
            return []
        }
    }
}

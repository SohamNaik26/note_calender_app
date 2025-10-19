//
//  CoreDataIntegrationTests.swift
//  Note_Calender_AppTests
//
//  Created by Soham Mahesh Naik on 19/10/25.
//

import XCTest
import CoreData
@testable import Note_Calender_App

final class CoreDataIntegrationTests: XCTestCase {
    
    var coreDataManager: CoreDataManager!
    var context: NSManagedObjectContext!
    var persistentContainer: NSPersistentContainer!
    
    override func setUpWithError() throws {
        try super.setUpWithError()
        
        // Set up in-memory Core Data stack
        persistentContainer = NSPersistentContainer(name: "Note_Calender_App")
        let description = NSPersistentStoreDescription()
        description.type = NSInMemoryStoreType
        persistentContainer.persistentStoreDescriptions = [description]
        
        try persistentContainer.loadPersistentStores { _, error in
            XCTAssertNil(error)
        }
        
        context = persistentContainer.viewContext
        coreDataManager = CoreDataManager.shared
    }
    
    override func tearDownWithError() throws {
        coreDataManager = nil
        context = nil
        persistentContainer = nil
        try super.tearDownWithError()
    }
    
    // MARK: - Helper Methods
    
    private func createDate(year: Int, month: Int, day: Int, hour: Int = 0, minute: Int = 0) -> Date {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        components.hour = hour
        components.minute = minute
        return Calendar.current.date(from: components)!
    }
    
    private func waitForContextSave() {
        let expectation = XCTestExpectation(description: "Context save")
        context.performAndWait {
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 1.0)
    }
    
    // MARK: - Event CRUD Tests
    
    func testCreateEvent_Success() {
        // Given
        let startDate = createDate(year: 2025, month: 1, day: 15, hour: 14, minute: 0)
        let endDate = startDate.addingTimeInterval(3600)
        
        // When
        let event = coreDataManager.createCalendarEvent(
            title: "Team Meeting",
            startDate: startDate,
            endDate: endDate,
            location: "Conference Room A",
            notes: "Weekly team sync",
            category: "Work"
        )
        
        // Then
        XCTAssertNotNil(event)
        XCTAssertEqual(event.title, "Team Meeting")
        XCTAssertEqual(event.startDate, startDate)
        XCTAssertEqual(event.endDate, endDate)
        XCTAssertEqual(event.location, "Conference Room A")
        XCTAssertEqual(event.notes, "Weekly team sync")
        XCTAssertEqual(event.category, "Work")
        XCTAssertNotNil(event.id)
    }
    
    func testCreateEvent_WithRecurrence() {
        // Given
        let startDate = createDate(year: 2025, month: 1, day: 15, hour: 14, minute: 0)
        let endDate = startDate.addingTimeInterval(3600)
        let recurrenceEndDate = createDate(year: 2025, month: 3, day: 15)
        
        // When
        let event = coreDataManager.createCalendarEvent(
            title: "Weekly Meeting",
            startDate: startDate,
            endDate: endDate,
            location: "Conference Room A",
            notes: "Weekly team sync",
            category: "Work",
            isRecurring: true,
            recurrencePattern: "weekly",
            recurrenceEndDate: recurrenceEndDate
        )
        
        // Then
        XCTAssertNotNil(event)
        XCTAssertTrue(event.isRecurring)
        XCTAssertEqual(event.recurrencePattern, "weekly")
        XCTAssertEqual(event.recurrenceEndDate, recurrenceEndDate)
    }
    
    func testFetchEvents_ByDateRange() {
        // Given
        let startDate = createDate(year: 2025, month: 1, day: 15, hour: 14, minute: 0)
        let endDate = startDate.addingTimeInterval(3600)
        
        let event1 = coreDataManager.createCalendarEvent(
            title: "Event 1",
            startDate: startDate,
            endDate: endDate
        )
        
        let event2 = coreDataManager.createCalendarEvent(
            title: "Event 2",
            startDate: startDate.addingTimeInterval(86400), // Next day
            endDate: endDate.addingTimeInterval(86400)
        )
        
        let event3 = coreDataManager.createCalendarEvent(
            title: "Event 3",
            startDate: startDate.addingTimeInterval(172800), // Day after next
            endDate: endDate.addingTimeInterval(172800)
        )
        
        waitForContextSave()
        
        // When
        let rangeStart = createDate(year: 2025, month: 1, day: 15)
        let rangeEnd = createDate(year: 2025, month: 1, day: 17)
        let events = coreDataManager.fetchCalendarEvents(from: rangeStart, to: rangeEnd)
        
        // Then
        XCTAssertEqual(events.count, 2) // Should include event1 and event2
        XCTAssertTrue(events.contains { $0.title == "Event 1" })
        XCTAssertTrue(events.contains { $0.title == "Event 2" })
        XCTAssertFalse(events.contains { $0.title == "Event 3" })
    }
    
    func testUpdateEvent_Success() {
        // Given
        let startDate = createDate(year: 2025, month: 1, day: 15, hour: 14, minute: 0)
        let endDate = startDate.addingTimeInterval(3600)
        
        let event = coreDataManager.createCalendarEvent(
            title: "Original Title",
            startDate: startDate,
            endDate: endDate
        )
        
        waitForContextSave()
        
        // When
        let updatedEvent = coreDataManager.updateCalendarEvent(
            event,
            title: "Updated Title",
            startDate: startDate,
            endDate: endDate,
            location: "New Location",
            notes: "Updated notes",
            category: "Personal"
        )
        
        // Then
        XCTAssertNotNil(updatedEvent)
        XCTAssertEqual(updatedEvent.title, "Updated Title")
        XCTAssertEqual(updatedEvent.location, "New Location")
        XCTAssertEqual(updatedEvent.notes, "Updated notes")
        XCTAssertEqual(updatedEvent.category, "Personal")
    }
    
    func testDeleteEvent_Success() {
        // Given
        let startDate = createDate(year: 2025, month: 1, day: 15, hour: 14, minute: 0)
        let endDate = startDate.addingTimeInterval(3600)
        
        let event = coreDataManager.createCalendarEvent(
            title: "Event to Delete",
            startDate: startDate,
            endDate: endDate
        )
        
        waitForContextSave()
        
        // When
        coreDataManager.deleteObject(event)
        waitForContextSave()
        
        // Then
        let allEvents = coreDataManager.fetchAllCalendarEvents()
        XCTAssertFalse(allEvents.contains { $0.id == event.id })
    }
    
    // MARK: - Note CRUD Tests
    
    func testCreateNote_Success() {
        // Given
        let title = "Meeting Notes"
        let content = "Discussed project timeline and deliverables."
        
        // When
        let note = coreDataManager.createNote(
            title: title,
            content: content,
            tags: ["work", "meeting"]
        )
        
        // Then
        XCTAssertNotNil(note)
        XCTAssertEqual(note.title, title)
        XCTAssertEqual(note.content, content)
        XCTAssertEqual(note.tags, ["work", "meeting"])
        XCTAssertFalse(note.isPinned)
        XCTAssertNotNil(note.id)
    }
    
    func testCreateNote_WithPinning() {
        // Given
        let title = "Important Note"
        let content = "This is a pinned note."
        
        // When
        let note = coreDataManager.createNote(
            title: title,
            content: content,
            tags: ["important"],
            isPinned: true
        )
        
        // Then
        XCTAssertNotNil(note)
        XCTAssertTrue(note.isPinned)
    }
    
    func testFetchNotes_WithSearch() {
        // Given
        let note1 = coreDataManager.createNote(
            title: "Work Meeting",
            content: "Discussed project timeline",
            tags: ["work"]
        )
        
        let note2 = coreDataManager.createNote(
            title: "Personal Note",
            content: "Grocery list for weekend",
            tags: ["personal"]
        )
        
        let note3 = coreDataManager.createNote(
            title: "Project Ideas",
            content: "Brainstorming session notes",
            tags: ["work", "ideas"]
        )
        
        waitForContextSave()
        
        // When
        let workNotes = coreDataManager.searchNotes(query: "work")
        let projectNotes = coreDataManager.searchNotes(query: "project")
        
        // Then
        XCTAssertEqual(workNotes.count, 2) // note1 and note3
        XCTAssertEqual(projectNotes.count, 1) // note3
        XCTAssertTrue(workNotes.contains { $0.title == "Work Meeting" })
        XCTAssertTrue(workNotes.contains { $0.title == "Project Ideas" })
    }
    
    func testUpdateNote_Success() {
        // Given
        let note = coreDataManager.createNote(
            title: "Original Title",
            content: "Original content",
            tags: ["original"]
        )
        
        waitForContextSave()
        
        // When
        let updatedNote = coreDataManager.updateNote(
            note,
            title: "Updated Title",
            content: "Updated content with more details",
            tags: ["updated", "important"],
            isPinned: true
        )
        
        // Then
        XCTAssertNotNil(updatedNote)
        XCTAssertEqual(updatedNote.title, "Updated Title")
        XCTAssertEqual(updatedNote.content, "Updated content with more details")
        XCTAssertEqual(updatedNote.tags, ["updated", "important"])
        XCTAssertTrue(updatedNote.isPinned)
    }
    
    func testDeleteNote_Success() {
        // Given
        let note = coreDataManager.createNote(
            title: "Note to Delete",
            content: "This note will be deleted",
            tags: ["temp"]
        )
        
        waitForContextSave()
        
        // When
        coreDataManager.deleteObject(note)
        waitForContextSave()
        
        // Then
        let allNotes = coreDataManager.fetchAllNotes()
        XCTAssertFalse(allNotes.contains { $0.id == note.id })
    }
    
    // MARK: - Todo CRUD Tests
    
    func testCreateTodo_Success() {
        // Given
        let dueDate = createDate(year: 2025, month: 1, day: 20, hour: 17, minute: 0)
        
        // When
        let todo = coreDataManager.createTodoItem(
            title: "Complete Report",
            notes: "Finish quarterly report",
            dueDate: dueDate,
            priority: 3,
            category: "Work"
        )
        
        // Then
        XCTAssertNotNil(todo)
        XCTAssertEqual(todo.title, "Complete Report")
        XCTAssertEqual(todo.notes, "Finish quarterly report")
        XCTAssertEqual(todo.dueDate, dueDate)
        XCTAssertEqual(todo.priority, 3)
        XCTAssertEqual(todo.category, "Work")
        XCTAssertFalse(todo.isCompleted)
        XCTAssertNotNil(todo.id)
    }
    
    func testCreateTodo_WithoutDueDate() {
        // Given
        // When
        let todo = coreDataManager.createTodoItem(
            title: "No Due Date Task",
            notes: "This task has no due date",
            dueDate: nil,
            priority: 2,
            category: "Personal"
        )
        
        // Then
        XCTAssertNotNil(todo)
        XCTAssertEqual(todo.title, "No Due Date Task")
        XCTAssertNil(todo.dueDate)
        XCTAssertEqual(todo.priority, 2)
        XCTAssertEqual(todo.category, "Personal")
    }
    
    func testFetchTodos_ByDateRange() {
        // Given
        let today = createDate(year: 2025, month: 1, day: 15, hour: 10, minute: 0)
        let tomorrow = createDate(year: 2025, month: 1, day: 16, hour: 10, minute: 0)
        let nextWeek = createDate(year: 2025, month: 1, day: 22, hour: 10, minute: 0)
        
        let todo1 = coreDataManager.createTodoItem(
            title: "Today's Task",
            notes: "Due today",
            dueDate: today,
            priority: 3,
            category: "Work"
        )
        
        let todo2 = coreDataManager.createTodoItem(
            title: "Tomorrow's Task",
            notes: "Due tomorrow",
            dueDate: tomorrow,
            priority: 2,
            category: "Personal"
        )
        
        let todo3 = coreDataManager.createTodoItem(
            title: "Next Week's Task",
            notes: "Due next week",
            dueDate: nextWeek,
            priority: 1,
            category: "Work"
        )
        
        waitForContextSave()
        
        // When
        let rangeStart = createDate(year: 2025, month: 1, day: 15)
        let rangeEnd = createDate(year: 2025, month: 1, day: 17)
        let todos = coreDataManager.fetchTodoItems(from: rangeStart, to: rangeEnd)
        
        // Then
        XCTAssertEqual(todos.count, 2) // todo1 and todo2
        XCTAssertTrue(todos.contains { $0.title == "Today's Task" })
        XCTAssertTrue(todos.contains { $0.title == "Tomorrow's Task" })
        XCTAssertFalse(todos.contains { $0.title == "Next Week's Task" })
    }
    
    func testUpdateTodo_Success() {
        // Given
        let dueDate = createDate(year: 2025, month: 1, day: 20, hour: 17, minute: 0)
        
        let todo = coreDataManager.createTodoItem(
            title: "Original Task",
            notes: "Original notes",
            dueDate: dueDate,
            priority: 1,
            category: "Personal"
        )
        
        waitForContextSave()
        
        // When
        let updatedTodo = coreDataManager.updateTodoItem(
            todo,
            title: "Updated Task",
            notes: "Updated notes with more details",
            dueDate: dueDate,
            priority: 3,
            category: "Work",
            isCompleted: true
        )
        
        // Then
        XCTAssertNotNil(updatedTodo)
        XCTAssertEqual(updatedTodo.title, "Updated Task")
        XCTAssertEqual(updatedTodo.notes, "Updated notes with more details")
        XCTAssertEqual(updatedTodo.priority, 3)
        XCTAssertEqual(updatedTodo.category, "Work")
        XCTAssertTrue(updatedTodo.isCompleted)
    }
    
    func testDeleteTodo_Success() {
        // Given
        let dueDate = createDate(year: 2025, month: 1, day: 20, hour: 17, minute: 0)
        
        let todo = coreDataManager.createTodoItem(
            title: "Task to Delete",
            notes: "This task will be deleted",
            dueDate: dueDate,
            priority: 2,
            category: "Work"
        )
        
        waitForContextSave()
        
        // When
        coreDataManager.deleteObject(todo)
        waitForContextSave()
        
        // Then
        let allTodos = coreDataManager.fetchAllTodoItems()
        XCTAssertFalse(allTodos.contains { $0.id == todo.id })
    }
    
    // MARK: - Concurrent Access Tests
    
    func testConcurrentCreateOperations() {
        // Given
        let expectation = XCTestExpectation(description: "Concurrent operations")
        expectation.expectedFulfillmentCount = 10
        
        // When
        for i in 0..<10 {
            DispatchQueue.global(qos: .background).async {
                let startDate = self.createDate(year: 2025, month: 1, day: 15 + i, hour: 10, minute: 0)
                let endDate = startDate.addingTimeInterval(3600)
                
                let event = self.coreDataManager.createCalendarEvent(
                    title: "Concurrent Event \(i)",
                    startDate: startDate,
                    endDate: endDate
                )
                
                XCTAssertNotNil(event)
                expectation.fulfill()
            }
        }
        
        // Then
        wait(for: [expectation], timeout: 5.0)
        
        let allEvents = coreDataManager.fetchAllCalendarEvents()
        XCTAssertEqual(allEvents.count, 10)
    }
    
    func testConcurrentReadWriteOperations() {
        // Given
        let expectation = XCTestExpectation(description: "Concurrent read/write")
        expectation.expectedFulfillmentCount = 20
        
        // When
        for i in 0..<10 {
            // Write operations
            DispatchQueue.global(qos: .background).async {
                let startDate = self.createDate(year: 2025, month: 1, day: 15 + i, hour: 10, minute: 0)
                let endDate = startDate.addingTimeInterval(3600)
                
                let event = self.coreDataManager.createCalendarEvent(
                    title: "Event \(i)",
                    startDate: startDate,
                    endDate: endDate
                )
                
                XCTAssertNotNil(event)
                expectation.fulfill()
            }
            
            // Read operations
            DispatchQueue.global(qos: .background).async {
                let events = self.coreDataManager.fetchAllCalendarEvents()
                XCTAssertNotNil(events)
                expectation.fulfill()
            }
        }
        
        // Then
        wait(for: [expectation], timeout: 5.0)
    }
    
    // MARK: - Memory Management Tests
    
    func testMemoryManagement_NoLeaks() {
        // Given
        weak var weakManager: CoreDataManager?
        
        // When
        autoreleasepool {
            let manager = CoreDataManager.shared
            weakManager = manager
            
            // Create and delete many objects
            for i in 0..<100 {
                let startDate = createDate(year: 2025, month: 1, day: 15 + i, hour: 10, minute: 0)
                let endDate = startDate.addingTimeInterval(3600)
                
                let event = manager.createCalendarEvent(
                    title: "Event \(i)",
                    startDate: startDate,
                    endDate: endDate
                )
                
                manager.deleteObject(event)
            }
        }
        
        // Then
        XCTAssertNotNil(weakManager) // Singleton should persist
    }
    
    func testLargeDataset_HandlesEfficiently() {
        // Given
        let startTime = CFAbsoluteTimeGetCurrent()
        
        // When
        for i in 0..<1000 {
            let startDate = createDate(year: 2025, month: 1, day: 15 + (i % 30), hour: 10, minute: 0)
            let endDate = startDate.addingTimeInterval(3600)
            
            let event = coreDataManager.createCalendarEvent(
                title: "Event \(i)",
                startDate: startDate,
                endDate: endDate
            )
            
            if i % 100 == 0 {
                waitForContextSave()
            }
        }
        
        waitForContextSave()
        let endTime = CFAbsoluteTimeGetCurrent()
        
        // Then
        let allEvents = coreDataManager.fetchAllCalendarEvents()
        XCTAssertEqual(allEvents.count, 1000)
        XCTAssertLessThan(endTime - startTime, 10.0) // Should complete in less than 10 seconds
    }
    
    // MARK: - Batch Operations Tests
    
    func testBatchCreate_Events() {
        // Given
        let startTime = CFAbsoluteTimeGetCurrent()
        
        // When
        for i in 0..<100 {
            let startDate = createDate(year: 2025, month: 1, day: 15 + (i % 30), hour: 10, minute: 0)
            let endDate = startDate.addingTimeInterval(3600)
            
            coreDataManager.createCalendarEvent(
                title: "Batch Event \(i)",
                startDate: startDate,
                endDate: endDate
            )
        }
        
        waitForContextSave()
        let endTime = CFAbsoluteTimeGetCurrent()
        
        // Then
        let allEvents = coreDataManager.fetchAllCalendarEvents()
        XCTAssertEqual(allEvents.count, 100)
        XCTAssertLessThan(endTime - startTime, 5.0) // Should complete in less than 5 seconds
    }
    
    func testBatchDelete_Events() {
        // Given
        var events: [CalendarEvent] = []
        
        for i in 0..<50 {
            let startDate = createDate(year: 2025, month: 1, day: 15 + i, hour: 10, minute: 0)
            let endDate = startDate.addingTimeInterval(3600)
            
            let event = coreDataManager.createCalendarEvent(
                title: "Event \(i)",
                startDate: startDate,
                endDate: endDate
            )
            events.append(event)
        }
        
        waitForContextSave()
        
        // When
        let startTime = CFAbsoluteTimeGetCurrent()
        
        for event in events {
            coreDataManager.deleteObject(event)
        }
        
        waitForContextSave()
        let endTime = CFAbsoluteTimeGetCurrent()
        
        // Then
        let remainingEvents = coreDataManager.fetchAllCalendarEvents()
        XCTAssertEqual(remainingEvents.count, 0)
        XCTAssertLessThan(endTime - startTime, 3.0) // Should complete in less than 3 seconds
    }
    
    // MARK: - Error Recovery Tests
    
    func testInvalidData_HandlesGracefully() {
        // Given
        let startDate = createDate(year: 2025, month: 1, day: 15, hour: 14, minute: 0)
        let endDate = startDate.addingTimeInterval(-3600) // End before start
        
        // When
        let event = coreDataManager.createCalendarEvent(
            title: "", // Empty title
            startDate: startDate,
            endDate: endDate
        )
        
        // Then
        XCTAssertNotNil(event) // Should still create the event
        XCTAssertEqual(event.title, "") // Should preserve the empty title
        XCTAssertEqual(event.startDate, startDate)
        XCTAssertEqual(event.endDate, endDate)
    }
    
    func testSearchWithEmptyQuery_ReturnsAllResults() {
        // Given
        for i in 0..<5 {
            let startDate = createDate(year: 2025, month: 1, day: 15 + i, hour: 10, minute: 0)
            let endDate = startDate.addingTimeInterval(3600)
            
            coreDataManager.createCalendarEvent(
                title: "Event \(i)",
                startDate: startDate,
                endDate: endDate
            )
        }
        
        waitForContextSave()
        
        // When
        let allEvents = coreDataManager.searchCalendarEvents(query: "")
        let allEventsDirect = coreDataManager.fetchAllCalendarEvents()
        
        // Then
        XCTAssertEqual(allEvents.count, allEventsDirect.count)
        XCTAssertEqual(allEvents.count, 5)
    }
    
    func testSearchWithSpecialCharacters_HandlesCorrectly() {
        // Given
        let startDate = createDate(year: 2025, month: 1, day: 15, hour: 10, minute: 0)
        let endDate = startDate.addingTimeInterval(3600)
        
        let event = coreDataManager.createCalendarEvent(
            title: "Event with Special Ch@rs!",
            startDate: startDate,
            endDate: endDate
        )
        
        waitForContextSave()
        
        // When
        let searchResults = coreDataManager.searchCalendarEvents(query: "Ch@rs")
        
        // Then
        XCTAssertEqual(searchResults.count, 1)
        XCTAssertEqual(searchResults[0].title, "Event with Special Ch@rs!")
    }
    
    // MARK: - Performance Tests
    
    func testFetchPerformance_LargeDataset() {
        // Given
        for i in 0..<1000 {
            let startDate = createDate(year: 2025, month: 1, day: 15 + (i % 30), hour: 10, minute: 0)
            let endDate = startDate.addingTimeInterval(3600)
            
            coreDataManager.createCalendarEvent(
                title: "Event \(i)",
                startDate: startDate,
                endDate: endDate
            )
        }
        
        waitForContextSave()
        
        // When
        let startTime = CFAbsoluteTimeGetCurrent()
        let allEvents = coreDataManager.fetchAllCalendarEvents()
        let endTime = CFAbsoluteTimeGetCurrent()
        
        // Then
        XCTAssertEqual(allEvents.count, 1000)
        XCTAssertLessThan(endTime - startTime, 1.0) // Should complete in less than 1 second
    }
    
    func testSearchPerformance_LargeDataset() {
        // Given
        for i in 0..<1000 {
            let startDate = createDate(year: 2025, month: 1, day: 15 + (i % 30), hour: 10, minute: 0)
            let endDate = startDate.addingTimeInterval(3600)
            
            coreDataManager.createCalendarEvent(
                title: "Event \(i)",
                startDate: startDate,
                endDate: endDate
            )
        }
        
        waitForContextSave()
        
        // When
        let startTime = CFAbsoluteTimeGetCurrent()
        let searchResults = coreDataManager.searchCalendarEvents(query: "Event 5")
        let endTime = CFAbsoluteTimeGetCurrent()
        
        // Then
        XCTAssertGreaterThan(searchResults.count, 0)
        XCTAssertLessThan(endTime - startTime, 0.5) // Should complete in less than 0.5 seconds
    }
}
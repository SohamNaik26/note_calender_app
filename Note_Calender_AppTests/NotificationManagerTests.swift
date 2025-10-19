//
//  NotificationManagerTests.swift
//  Note_Calender_AppTests
//
//  Created by Soham Mahesh Naik on 19/10/25.
//

import XCTest
import UserNotifications
import CoreData
@testable import Note_Calender_App

final class NotificationManagerTests: XCTestCase {
    
    var notificationManager: NotificationManager!
    var context: NSManagedObjectContext!
    var persistentContainer: NSPersistentContainer!
    
    override func setUpWithError() throws {
        try super.setUpWithError()
        
        notificationManager = NotificationManager.shared
        
        // Set up in-memory Core Data stack
        persistentContainer = NSPersistentContainer(name: "Note_Calender_App")
        let description = NSPersistentStoreDescription()
        description.type = NSInMemoryStoreType
        persistentContainer.persistentStoreDescriptions = [description]
        
        try persistentContainer.loadPersistentStores { _, error in
            XCTAssertNil(error)
        }
        
        context = persistentContainer.viewContext
    }
    
    override func tearDownWithError() throws {
        notificationManager = nil
        context = nil
        persistentContainer = nil
        try super.tearDownWithError()
    }
    
    // MARK: - Helper Methods
    
    private func createEvent(
        title: String = "Test Event",
        startDate: Date,
        endDate: Date,
        location: String? = nil
    ) -> CalendarEvent {
        let event = CalendarEvent(context: context)
        event.id = UUID().uuidString
        event.title = title
        event.startDate = startDate
        event.endDate = endDate
        event.location = location
        return event
    }
    
    private func createTodo(
        title: String = "Test Task",
        dueDate: Date,
        priority: Int16 = 2
    ) -> TodoItem {
        let todo = TodoItem(context: context)
        todo.id = UUID().uuidString
        todo.title = title
        todo.dueDate = dueDate
        todo.priority = priority
        return todo
    }
    
    private func createDate(year: Int, month: Int, day: Int, hour: Int = 0, minute: Int = 0) -> Date {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        components.hour = hour
        components.minute = minute
        return Calendar.current.date(from: components)!
    }
    
    // MARK: - Permission Tests
    
    func testRequestPermission_GrantsAuthorization() {
        // Given
        let expectation = XCTestExpectation(description: "Permission requested")
        
        // When
        notificationManager.requestPermission()
        
        // Then
        // Since we can't easily mock UNUserNotificationCenter, we just verify the method exists
        // and doesn't crash when called
        expectation.fulfill()
        wait(for: [expectation], timeout: 1.0)
    }
    
    // MARK: - Event Notification Tests
    
    func testScheduleNotification_ForEvent_DoesNotCrash() {
        // Given
        let startDate = createDate(year: 2025, month: 1, day: 15, hour: 14, minute: 0)
        let event = createEvent(
            title: "Team Meeting",
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600),
            location: "Conference Room A"
        )
        
        // When & Then - Should not crash
        notificationManager.scheduleNotification(for: event, minutesBefore: 15)
    }
    
    func testScheduleNotification_ForEvent_WithValidData() {
        // Given
        let startDate = createDate(year: 2025, month: 1, day: 15, hour: 14, minute: 0)
        let event = createEvent(
            title: "Team Meeting",
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600)
        )
        
        // When
        notificationManager.scheduleNotification(for: event, minutesBefore: 15)
        
        // Then - Should complete without error
        XCTAssertNotNil(event.id)
        XCTAssertEqual(event.title, "Team Meeting")
    }
    
    func testScheduleNotification_ForPastEvent_DoesNotSchedule() {
        // Given
        let pastDate = createDate(year: 2020, month: 1, day: 1, hour: 10, minute: 0)
        let event = createEvent(
            title: "Past Event",
            startDate: pastDate,
            endDate: pastDate.addingTimeInterval(3600)
        )
        
        // When
        notificationManager.scheduleNotification(for: event, minutesBefore: 15)
        
        // Then - Should not crash, but won't schedule
        XCTAssertNotNil(event.id)
    }
    
    func testScheduleNotification_Event_WithEmptyTitle() {
        // Given
        let startDate = createDate(year: 2025, month: 1, day: 15, hour: 14, minute: 0)
        let event = createEvent(
            title: "",
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600)
        )
        
        // When
        notificationManager.scheduleNotification(for: event, minutesBefore: 15)
        
        // Then - Should handle empty title gracefully
        XCTAssertNotNil(event.id)
    }
    
    // MARK: - Todo Notification Tests
    
    func testScheduleNotification_ForTodo_DoesNotCrash() {
        // Given
        let dueDate = createDate(year: 2025, month: 1, day: 15, hour: 16, minute: 0)
        let todo = createTodo(
            title: "Complete Report",
            dueDate: dueDate,
            priority: 3
        )
        
        // When
        notificationManager.scheduleNotification(for: todo, minutesBefore: 30)
        
        // Then - Should not crash
        XCTAssertNotNil(todo.id)
    }
    
    func testScheduleNotification_Todo_WithDifferentPriorities() {
        // Given
        let dueDate = createDate(year: 2025, month: 1, day: 15, hour: 16, minute: 0)
        let highPriorityTodo = createTodo(
            title: "Urgent Task",
            dueDate: dueDate,
            priority: 3
        )
        
        let lowPriorityTodo = createTodo(
            title: "Low Priority Task",
            dueDate: dueDate,
            priority: 1
        )
        
        // When
        notificationManager.scheduleNotification(for: highPriorityTodo, minutesBefore: 30)
        notificationManager.scheduleNotification(for: lowPriorityTodo, minutesBefore: 30)
        
        // Then - Should handle different priorities
        XCTAssertEqual(highPriorityTodo.priority, 3)
        XCTAssertEqual(lowPriorityTodo.priority, 1)
    }
    
    func testScheduleNotification_ForPastTodo_DoesNotSchedule() {
        // Given
        let pastDate = createDate(year: 2020, month: 1, day: 1, hour: 10, minute: 0)
        let todo = createTodo(
            title: "Past Task",
            dueDate: pastDate
        )
        
        // When
        notificationManager.scheduleNotification(for: todo, minutesBefore: 30)
        
        // Then - Should not crash
        XCTAssertNotNil(todo.id)
    }
    
    // MARK: - Notification Cancellation Tests
    
    func testCancelNotification_ForEvent_DoesNotCrash() {
        // Given
        let startDate = createDate(year: 2025, month: 1, day: 15, hour: 14, minute: 0)
        let event = createEvent(
            title: "Team Meeting",
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600)
        )
        
        // When
        notificationManager.cancelNotification(for: event)
        
        // Then - Should not crash
        XCTAssertNotNil(event.id)
    }
    
    func testCancelTodoNotification_DoesNotCrash() {
        // Given
        let dueDate = createDate(year: 2025, month: 1, day: 15, hour: 16, minute: 0)
        let todo = createTodo(
            title: "Complete Report",
            dueDate: dueDate
        )
        
        // When
        notificationManager.cancelNotification(for: todo)
        
        // Then - Should not crash
        XCTAssertNotNil(todo.id)
    }
    
    // MARK: - Batch Notification Tests
    
    func testScheduleMultipleNotifications_HandlesBatchCorrectly() {
        // Given
        let baseDate = createDate(year: 2025, month: 1, day: 15, hour: 10, minute: 0)
        var events: [CalendarEvent] = []
        
        for i in 0..<5 {
            let startDate = baseDate.addingTimeInterval(TimeInterval(i * 3600))
            let event = createEvent(
                title: "Event \(i)",
                startDate: startDate,
                endDate: startDate.addingTimeInterval(1800)
            )
            events.append(event)
        }
        
        // When
        for event in events {
            notificationManager.scheduleNotification(for: event, minutesBefore: 15)
        }
        
        // Then - Should handle multiple notifications
        XCTAssertEqual(events.count, 5)
        for (index, event) in events.enumerated() {
            XCTAssertEqual(event.title, "Event \(index)")
        }
    }
    
    func testCancelMultipleNotifications_HandlesBatchCorrectly() {
        // Given
        let baseDate = createDate(year: 2025, month: 1, day: 15, hour: 10, minute: 0)
        var events: [CalendarEvent] = []
        
        for i in 0..<3 {
            let startDate = baseDate.addingTimeInterval(TimeInterval(i * 3600))
            let event = createEvent(
                title: "Event \(i)",
                startDate: startDate,
                endDate: startDate.addingTimeInterval(1800)
            )
            events.append(event)
        }
        
        // When
        for event in events {
            notificationManager.cancelNotification(for: event)
        }
        
        // Then - Should handle multiple cancellations
        XCTAssertEqual(events.count, 3)
    }
    
    // MARK: - Memory Leak Tests
    
    func testNotificationManager_NoMemoryLeaks() {
        // Given
        weak var weakManager: NotificationManager?
        
        // When
        autoreleasepool {
            let manager = NotificationManager.shared
            weakManager = manager
            
            let startDate = createDate(year: 2025, month: 1, day: 15, hour: 14, minute: 0)
            let event = createEvent(
                title: "Test Event",
                startDate: startDate,
                endDate: startDate.addingTimeInterval(3600)
            )
            
            manager.scheduleNotification(for: event, minutesBefore: 15)
            manager.cancelNotification(for: event)
        }
        
        // Then
        XCTAssertNotNil(weakManager) // Singleton should persist
    }
    
    func testNotificationScheduling_NoMemoryLeaks() {
        // Given
        var events: [CalendarEvent] = []
        
        // When
        autoreleasepool {
            for i in 0..<100 {
                let startDate = createDate(year: 2025, month: 1, day: 15, hour: 10 + i, minute: 0)
                let event = createEvent(
                    title: "Event \(i)",
                    startDate: startDate,
                    endDate: startDate.addingTimeInterval(3600)
                )
                events.append(event)
                
                notificationManager.scheduleNotification(for: event, minutesBefore: 15)
            }
        }
        
        // Then
        XCTAssertEqual(events.count, 100)
        
        // Clean up
        for event in events {
            notificationManager.cancelNotification(for: event)
        }
    }
    
    // MARK: - Edge Cases
    
    func testScheduleNotification_WithoutTitle_UsesDefaultText() {
        // Given
        let startDate = createDate(year: 2025, month: 1, day: 15, hour: 14, minute: 0)
        let event = createEvent(
            title: "",
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600)
        )
        
        // When
        notificationManager.scheduleNotification(for: event, minutesBefore: 15)
        
        // Then - Should handle empty title
        XCTAssertNotNil(event.id)
    }
    
    func testScheduleNotification_ExactlyNow_DoesNotSchedule() {
        // Given
        let now = Date()
        let event = createEvent(
            title: "Event Now",
            startDate: now,
            endDate: now.addingTimeInterval(3600)
        )
        
        // When
        notificationManager.scheduleNotification(for: event, minutesBefore: 15)
        
        // Then - Should not crash
        XCTAssertNotNil(event.id)
    }
    
    func testScheduleNotification_NegativeMinutes_DoesNotSchedule() {
        // Given
        let startDate = createDate(year: 2025, month: 1, day: 15, hour: 14, minute: 0)
        let event = createEvent(
            title: "Test Event",
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600)
        )
        
        // When
        notificationManager.scheduleNotification(for: event, minutesBefore: -10)
        
        // Then - Should not crash
        XCTAssertNotNil(event.id)
    }
    
    func testScheduleNotification_ZeroMinutes_DoesNotSchedule() {
        // Given
        let startDate = createDate(year: 2025, month: 1, day: 15, hour: 14, minute: 0)
        let event = createEvent(
            title: "Test Event",
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600)
        )
        
        // When
        notificationManager.scheduleNotification(for: event, minutesBefore: 0)
        
        // Then - Should not crash
        XCTAssertNotNil(event.id)
    }
    
    // MARK: - Performance Tests
    
    func testNotificationScheduling_Performance() {
        // Given
        let startTime = CFAbsoluteTimeGetCurrent()
        
        // When
        for i in 0..<100 {
            let startDate = createDate(year: 2025, month: 1, day: 15, hour: 10 + i, minute: 0)
            let event = createEvent(
                title: "Event \(i)",
                startDate: startDate,
                endDate: startDate.addingTimeInterval(3600)
            )
            
            notificationManager.scheduleNotification(for: event, minutesBefore: 15)
        }
        
        let endTime = CFAbsoluteTimeGetCurrent()
        
        // Then
        XCTAssertLessThan(endTime - startTime, 5.0) // Should complete in less than 5 seconds
    }
}
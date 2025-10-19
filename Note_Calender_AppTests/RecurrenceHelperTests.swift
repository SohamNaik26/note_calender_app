//
//  RecurrenceHelperTests.swift
//  Note_Calender_AppTests
//
//  Created by Soham Mahesh Naik on 19/10/25.
//

import XCTest
import CoreData
@testable import Note_Calender_App

final class RecurrenceHelperTests: XCTestCase {
    
    var recurrenceHelper: RecurrenceHelper!
    var context: NSManagedObjectContext!
    var persistentContainer: NSPersistentContainer!
    
    override func setUpWithError() throws {
        try super.setUpWithError()
        
        recurrenceHelper = RecurrenceHelper.shared
        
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
        recurrenceHelper = nil
        context = nil
        persistentContainer = nil
        try super.tearDownWithError()
    }
    
    // MARK: - Helper Methods
    
    private func createEvent(
        title: String = "Test Event",
        startDate: Date,
        endDate: Date,
        isRecurring: Bool = false,
        recurrencePattern: String? = nil,
        recurrenceEndDate: Date? = nil
    ) -> CalendarEvent {
        let event = CalendarEvent(context: context)
        event.id = UUID().uuidString
        event.title = title
        event.startDate = startDate
        event.endDate = endDate
        event.isRecurring = isRecurring
        event.recurrencePattern = recurrencePattern
        event.recurrenceEndDate = recurrenceEndDate
        return event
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
    
    // MARK: - Daily Recurrence Tests
    
    func testDailyRecurrence_GeneratesCorrectOccurrences() {
        // Given
        let startDate = createDate(year: 2025, month: 1, day: 1, hour: 10, minute: 0)
        let endDate = createDate(year: 2025, month: 1, day: 5, hour: 10, minute: 0)
        let event = createEvent(
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600), // 1 hour duration
            isRecurring: true,
            recurrencePattern: "daily"
        )
        
        // When
        let occurrences = recurrenceHelper.generateOccurrences(
            for: event,
            from: startDate,
            to: endDate
        )
        
        // Then
        XCTAssertEqual(occurrences.count, 5)
        XCTAssertEqual(occurrences[0], startDate)
        XCTAssertEqual(occurrences[1], startDate.addingTimeInterval(86400)) // +1 day
        XCTAssertEqual(occurrences[2], startDate.addingTimeInterval(172800)) // +2 days
        XCTAssertEqual(occurrences[3], startDate.addingTimeInterval(259200)) // +3 days
        XCTAssertEqual(occurrences[4], startDate.addingTimeInterval(345600)) // +4 days
    }
    
    func testDailyRecurrence_WithEndDate() {
        // Given
        let startDate = createDate(year: 2025, month: 1, day: 1)
        let recurrenceEndDate = createDate(year: 2025, month: 1, day: 3)
        let event = createEvent(
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600),
            isRecurring: true,
            recurrencePattern: "daily",
            recurrenceEndDate: recurrenceEndDate
        )
        
        // When
        let occurrences = recurrenceHelper.generateOccurrences(
            for: event,
            from: startDate,
            to: createDate(year: 2025, month: 1, day: 10)
        )
        
        // Then
        XCTAssertEqual(occurrences.count, 3)
        XCTAssertEqual(occurrences.last, recurrenceEndDate)
    }
    
    func testDailyRecurrence_AcrossMonthBoundaries() {
        // Given
        let startDate = createDate(year: 2025, month: 1, day: 30)
        let event = createEvent(
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600),
            isRecurring: true,
            recurrencePattern: "daily"
        )
        
        // When
        let occurrences = recurrenceHelper.generateOccurrences(
            for: event,
            from: startDate,
            to: createDate(year: 2025, month: 2, day: 3)
        )
        
        // Then
        XCTAssertEqual(occurrences.count, 5)
        XCTAssertEqual(occurrences[0], startDate) // Jan 30
        XCTAssertEqual(occurrences[1], createDate(year: 2025, month: 1, day: 31)) // Jan 31
        XCTAssertEqual(occurrences[2], createDate(year: 2025, month: 2, day: 1)) // Feb 1
        XCTAssertEqual(occurrences[3], createDate(year: 2025, month: 2, day: 2)) // Feb 2
        XCTAssertEqual(occurrences[4], createDate(year: 2025, month: 2, day: 3)) // Feb 3
    }
    
    // MARK: - Weekly Recurrence Tests
    
    func testWeeklyRecurrence_GeneratesCorrectOccurrences() {
        // Given
        let startDate = createDate(year: 2025, month: 1, day: 6) // Monday
        let event = createEvent(
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600),
            isRecurring: true,
            recurrencePattern: "weekly"
        )
        
        // When
        let occurrences = recurrenceHelper.generateOccurrences(
            for: event,
            from: startDate,
            to: createDate(year: 2025, month: 1, day: 27) // 3 weeks later
        )
        
        // Then
        XCTAssertEqual(occurrences.count, 4)
        XCTAssertEqual(occurrences[0], startDate) // Jan 6 (Monday)
        XCTAssertEqual(occurrences[1], createDate(year: 2025, month: 1, day: 13)) // Jan 13 (Monday)
        XCTAssertEqual(occurrences[2], createDate(year: 2025, month: 1, day: 20)) // Jan 20 (Monday)
        XCTAssertEqual(occurrences[3], createDate(year: 2025, month: 1, day: 27)) // Jan 27 (Monday)
    }
    
    func testWeeklyRecurrence_AcrossMonthBoundaries() {
        // Given
        let startDate = createDate(year: 2025, month: 1, day: 27) // Monday
        let event = createEvent(
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600),
            isRecurring: true,
            recurrencePattern: "weekly"
        )
        
        // When
        let occurrences = recurrenceHelper.generateOccurrences(
            for: event,
            from: startDate,
            to: createDate(year: 2025, month: 2, day: 10)
        )
        
        // Then
        XCTAssertEqual(occurrences.count, 3)
        XCTAssertEqual(occurrences[0], startDate) // Jan 27
        XCTAssertEqual(occurrences[1], createDate(year: 2025, month: 2, day: 3)) // Feb 3
        XCTAssertEqual(occurrences[2], createDate(year: 2025, month: 2, day: 10)) // Feb 10
    }
    
    // MARK: - Monthly Recurrence Tests
    
    func testMonthlyRecurrence_ByDayOfMonth() {
        // Given
        let startDate = createDate(year: 2025, month: 1, day: 15)
        let event = createEvent(
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600),
            isRecurring: true,
            recurrencePattern: "monthly"
        )
        
        // When
        let occurrences = recurrenceHelper.generateOccurrences(
            for: event,
            from: startDate,
            to: createDate(year: 2025, month: 4, day: 15)
        )
        
        // Then
        XCTAssertEqual(occurrences.count, 4)
        XCTAssertEqual(occurrences[0], startDate) // Jan 15
        XCTAssertEqual(occurrences[1], createDate(year: 2025, month: 2, day: 15)) // Feb 15
        XCTAssertEqual(occurrences[2], createDate(year: 2025, month: 3, day: 15)) // Mar 15
        XCTAssertEqual(occurrences[3], createDate(year: 2025, month: 4, day: 15)) // Apr 15
    }
    
    func testMonthlyRecurrence_LeapYearFeb29() {
        // Given - Start on Feb 29, 2024 (leap year)
        let startDate = createDate(year: 2024, month: 2, day: 29)
        let event = createEvent(
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600),
            isRecurring: true,
            recurrencePattern: "monthly"
        )
        
        // When
        let occurrences = recurrenceHelper.generateOccurrences(
            for: event,
            from: startDate,
            to: createDate(year: 2024, month: 6, day: 29)
        )
        
        // Then
        XCTAssertEqual(occurrences.count, 5)
        XCTAssertEqual(occurrences[0], startDate) // Feb 29, 2024
        XCTAssertEqual(occurrences[1], createDate(year: 2024, month: 3, day: 29)) // Mar 29
        XCTAssertEqual(occurrences[2], createDate(year: 2024, month: 4, day: 29)) // Apr 29
        XCTAssertEqual(occurrences[3], createDate(year: 2024, month: 5, day: 29)) // May 29
        XCTAssertEqual(occurrences[4], createDate(year: 2024, month: 6, day: 29)) // Jun 29
    }
    
    func testMonthlyRecurrence_NonLeapYearFeb29() {
        // Given - Start on Feb 29, 2024, but 2025 is not a leap year
        let startDate = createDate(year: 2024, month: 2, day: 29)
        let event = createEvent(
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600),
            isRecurring: true,
            recurrencePattern: "monthly"
        )
        
        // When - Generate occurrences in 2025 (non-leap year)
        let occurrences = recurrenceHelper.generateOccurrences(
            for: event,
            from: createDate(year: 2025, month: 1, day: 1),
            to: createDate(year: 2025, month: 3, day: 31)
        )
        
        // Then - Should not generate Feb 29, 2025 (doesn't exist)
        // Should generate Feb 28, 2025 instead
        let febOccurrence = occurrences.first { date in
            Calendar.current.component(.month, from: date) == 2
        }
        XCTAssertNotNil(febOccurrence)
        XCTAssertEqual(Calendar.current.component(.day, from: febOccurrence!), 28)
    }
    
    // MARK: - Yearly Recurrence Tests
    
    func testYearlyRecurrence_GeneratesCorrectOccurrences() {
        // Given
        let startDate = createDate(year: 2025, month: 6, day: 15)
        let event = createEvent(
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600),
            isRecurring: true,
            recurrencePattern: "yearly"
        )
        
        // When
        let occurrences = recurrenceHelper.generateOccurrences(
            for: event,
            from: startDate,
            to: createDate(year: 2028, month: 6, day: 15)
        )
        
        // Then
        XCTAssertEqual(occurrences.count, 4)
        XCTAssertEqual(occurrences[0], startDate) // 2025
        XCTAssertEqual(occurrences[1], createDate(year: 2026, month: 6, day: 15)) // 2026
        XCTAssertEqual(occurrences[2], createDate(year: 2027, month: 6, day: 15)) // 2027
        XCTAssertEqual(occurrences[3], createDate(year: 2028, month: 6, day: 15)) // 2028
    }
    
    func testYearlyRecurrence_LeapYearHandling() {
        // Given - Start on Feb 29, 2024 (leap year)
        let startDate = createDate(year: 2024, month: 2, day: 29)
        let event = createEvent(
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600),
            isRecurring: true,
            recurrencePattern: "yearly"
        )
        
        // When
        let occurrences = recurrenceHelper.generateOccurrences(
            for: event,
            from: startDate,
            to: createDate(year: 2027, month: 2, day: 28)
        )
        
        // Then
        XCTAssertEqual(occurrences.count, 4)
        XCTAssertEqual(occurrences[0], startDate) // Feb 29, 2024
        XCTAssertEqual(occurrences[1], createDate(year: 2025, month: 2, day: 28)) // Feb 28, 2025 (no Feb 29)
        XCTAssertEqual(occurrences[2], createDate(year: 2026, month: 2, day: 28)) // Feb 28, 2026 (no Feb 29)
        XCTAssertEqual(occurrences[3], createDate(year: 2027, month: 2, day: 28)) // Feb 28, 2027 (no Feb 29)
    }
    
    // MARK: - DST Transition Tests
    
    func testRecurrence_DSTSpringForward() {
        // Given - Start before DST transition (March 9, 2025 is DST start)
        let startDate = createDate(year: 2025, month: 3, day: 8, hour: 10, minute: 0) // Before DST
        let event = createEvent(
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600),
            isRecurring: true,
            recurrencePattern: "daily"
        )
        
        // When
        let occurrences = recurrenceHelper.generateOccurrences(
            for: event,
            from: startDate,
            to: createDate(year: 2025, month: 3, day: 12)
        )
        
        // Then - Should handle DST transition correctly
        XCTAssertEqual(occurrences.count, 5)
        XCTAssertEqual(occurrences[0], startDate) // March 8
        XCTAssertEqual(occurrences[1], createDate(year: 2025, month: 3, day: 9, hour: 10, minute: 0)) // March 9 (DST)
        XCTAssertEqual(occurrences[2], createDate(year: 2025, month: 3, day: 10, hour: 10, minute: 0)) // March 10
        XCTAssertEqual(occurrences[1].timeIntervalSince(occurrences[0]), 86400) // Still 24 hours apart
    }
    
    func testRecurrence_DSTFallBack() {
        // Given - Start before DST fall back (November 2, 2025 is DST end)
        let startDate = createDate(year: 2025, month: 11, day: 1, hour: 10, minute: 0) // Before DST end
        let event = createEvent(
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600),
            isRecurring: true,
            recurrencePattern: "daily"
        )
        
        // When
        let occurrences = recurrenceHelper.generateOccurrences(
            for: event,
            from: startDate,
            to: createDate(year: 2025, month: 11, day: 5)
        )
        
        // Then - Should handle DST fall back correctly
        XCTAssertEqual(occurrences.count, 5)
        XCTAssertEqual(occurrences[0], startDate) // Nov 1
        XCTAssertEqual(occurrences[1], createDate(year: 2025, month: 11, day: 2, hour: 10, minute: 0)) // Nov 2 (DST ends)
        XCTAssertEqual(occurrences[2], createDate(year: 2025, month: 11, day: 3, hour: 10, minute: 0)) // Nov 3
    }
    
    // MARK: - Performance Tests
    
    func testRecurrence_PerformanceWith100Instances() {
        // Given
        let startDate = createDate(year: 2025, month: 1, day: 1)
        let event = createEvent(
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600),
            isRecurring: true,
            recurrencePattern: "daily"
        )
        
        // When
        let startTime = CFAbsoluteTimeGetCurrent()
        let occurrences = recurrenceHelper.generateOccurrences(
            for: event,
            from: startDate,
            to: createDate(year: 2025, month: 4, day: 10) // ~100 days
        )
        let endTime = CFAbsoluteTimeGetCurrent()
        
        // Then
        XCTAssertGreaterThan(occurrences.count, 90) // Should generate ~100 occurrences
        XCTAssertLessThan(endTime - startTime, 1.0) // Should complete in less than 1 second
    }
    
    func testRecurrence_PerformanceWith1000Instances() {
        // Given
        let startDate = createDate(year: 2025, month: 1, day: 1)
        let event = createEvent(
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600),
            isRecurring: true,
            recurrencePattern: "daily"
        )
        
        // When
        let startTime = CFAbsoluteTimeGetCurrent()
        let occurrences = recurrenceHelper.generateOccurrences(
            for: event,
            from: startDate,
            to: createDate(year: 2027, month: 9, day: 28) // ~1000 days
        )
        let endTime = CFAbsoluteTimeGetCurrent()
        
        // Then
        XCTAssertGreaterThan(occurrences.count, 900) // Should generate ~1000 occurrences
        XCTAssertLessThan(endTime - startTime, 2.0) // Should complete in less than 2 seconds
    }
    
    // MARK: - Edge Cases
    
    func testRecurrence_NoRecurrencePattern() {
        // Given
        let startDate = createDate(year: 2025, month: 1, day: 1)
        let event = createEvent(
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600),
            isRecurring: false,
            recurrencePattern: nil
        )
        
        // When
        let occurrences = recurrenceHelper.generateOccurrences(
            for: event,
            from: startDate,
            to: createDate(year: 2025, month: 1, day: 10)
        )
        
        // Then
        XCTAssertEqual(occurrences.count, 0) // Should return empty array
    }
    
    func testRecurrence_InvalidPattern() {
        // Given
        let startDate = createDate(year: 2025, month: 1, day: 1)
        let event = createEvent(
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600),
            isRecurring: true,
            recurrencePattern: "invalid"
        )
        
        // When
        let occurrences = recurrenceHelper.generateOccurrences(
            for: event,
            from: startDate,
            to: createDate(year: 2025, month: 1, day: 10)
        )
        
        // Then
        XCTAssertEqual(occurrences.count, 0) // Should return empty array
    }
    
    func testRecurrence_StartDateInPast() {
        // Given
        let pastDate = createDate(year: 2020, month: 1, day: 1)
        let event = createEvent(
            startDate: pastDate,
            endDate: pastDate.addingTimeInterval(3600),
            isRecurring: true,
            recurrencePattern: "daily"
        )
        
        // When
        let occurrences = recurrenceHelper.generateOccurrences(
            for: event,
            from: createDate(year: 2025, month: 1, day: 1),
            to: createDate(year: 2025, month: 1, day: 10)
        )
        
        // Then
        XCTAssertEqual(occurrences.count, 0) // Should not generate past occurrences
    }
    
    func testRecurrence_EndDateBeforeStartDate() {
        // Given
        let startDate = createDate(year: 2025, month: 1, day: 10)
        let endDate = createDate(year: 2025, month: 1, day: 5) // Before start date
        let event = createEvent(
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600),
            isRecurring: true,
            recurrencePattern: "daily",
            recurrenceEndDate: endDate
        )
        
        // When
        let occurrences = recurrenceHelper.generateOccurrences(
            for: event,
            from: startDate,
            to: createDate(year: 2025, month: 1, day: 20)
        )
        
        // Then
        XCTAssertEqual(occurrences.count, 0) // Should not generate occurrences
    }
    
    func testRecurrence_SafetyLimit() {
        // Given - Create a very long range to test safety limit
        let startDate = createDate(year: 2025, month: 1, day: 1)
        let event = createEvent(
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600),
            isRecurring: true,
            recurrencePattern: "daily"
        )
        
        // When
        let occurrences = recurrenceHelper.generateOccurrences(
            for: event,
            from: startDate,
            to: createDate(year: 2030, month: 1, day: 1) // 5 years = ~1825 days
        )
        
        // Then - Should be limited by safety limit (1000 occurrences)
        XCTAssertLessThanOrEqual(occurrences.count, 1000)
    }
    
    // MARK: - Weekend/Holiday Tests (Future Enhancement)
    
    func testRecurrence_WeekendHandling() {
        // Given - Start on Friday, daily recurrence
        let startDate = createDate(year: 2025, month: 1, day: 3) // Friday
        let event = createEvent(
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600),
            isRecurring: true,
            recurrencePattern: "daily"
        )
        
        // When
        let occurrences = recurrenceHelper.generateOccurrences(
            for: event,
            from: startDate,
            to: createDate(year: 2025, month: 1, day: 8) // Through Tuesday
        )
        
        // Then - Should include weekends (current implementation doesn't skip)
        XCTAssertEqual(occurrences.count, 6) // Fri, Sat, Sun, Mon, Tue, Wed
        XCTAssertEqual(Calendar.current.component(.weekday, from: occurrences[0]), 6) // Friday
        XCTAssertEqual(Calendar.current.component(.weekday, from: occurrences[1]), 7) // Saturday
        XCTAssertEqual(Calendar.current.component(.weekday, from: occurrences[2]), 1) // Sunday
    }
    
    // MARK: - Validation Tests
    
    func testRecurrence_ValidatesEndDate() {
        // Given
        let startDate = createDate(year: 2025, month: 1, day: 1)
        let recurrenceEndDate = createDate(year: 2025, month: 1, day: 5)
        let event = createEvent(
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600),
            isRecurring: true,
            recurrencePattern: "daily",
            recurrenceEndDate: recurrenceEndDate
        )
        
        // When
        let occurrences = recurrenceHelper.generateOccurrences(
            for: event,
            from: startDate,
            to: createDate(year: 2025, month: 1, day: 10)
        )
        
        // Then
        XCTAssertEqual(occurrences.count, 5) // Should stop at recurrence end date
        XCTAssertEqual(occurrences.last, recurrenceEndDate)
    }
    
    func testRecurrence_NoEndDate() {
        // Given
        let startDate = createDate(year: 2025, month: 1, day: 1)
        let event = createEvent(
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3600),
            isRecurring: true,
            recurrencePattern: "daily",
            recurrenceEndDate: nil
        )
        
        // When
        let occurrences = recurrenceHelper.generateOccurrences(
            for: event,
            from: startDate,
            to: createDate(year: 2025, month: 1, day: 10)
        )
        
        // Then
        XCTAssertEqual(occurrences.count, 10) // Should generate all occurrences in range
    }
}
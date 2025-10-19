//
//  RecurrenceHelper.swift
//  Note_Calender_App
//
//  Created by Soham Mahesh Naik on 19/10/25.
//

import Foundation
import CoreData

/// Recurrence pattern types
enum RecurrencePattern: String, CaseIterable {
    case daily = "Daily"
    case weekly = "Weekly"
    case monthly = "Monthly"
    case yearly = "Yearly"
    
    var displayName: String {
        return self.rawValue
    }
}

/// Helper class for generating recurring event instances
class RecurrenceHelper {
    static let shared = RecurrenceHelper()
    
    private init() {}
    
    // MARK: - Recurrence Generation
    
    /// Generates all occurrences for a recurring event within a date range
    /// - Parameters:
    ///   - event: The recurring CalendarEvent
    ///   - startDate: Start of the date range to generate occurrences
    ///   - endDate: End of the date range to generate occurrences
    /// - Returns: Array of dates representing each occurrence
    func generateOccurrences(for event: CalendarEvent, from startDate: Date, to endDate: Date) -> [Date] {
        guard event.isRecurring,
              let pattern = event.recurrencePattern,
              let eventStart = event.startDate else {
            return [event.startDate].compactMap { $0 }
        }
        
        let recurrencePattern = RecurrencePattern(rawValue: pattern) ?? .daily
        let recurrenceEnd = event.recurrenceEndDate ?? endDate
        
        var occurrences: [Date] = []
        var currentDate = eventStart
        
        // Generate occurrences based on pattern
        while currentDate <= min(recurrenceEnd, endDate) {
            // Only include if within requested range
            if currentDate >= startDate && currentDate <= endDate {
                occurrences.append(currentDate)
            }
            
            // Move to next occurrence
            currentDate = nextOccurrence(after: currentDate, pattern: recurrencePattern) ?? currentDate
            
            // Safety check to prevent infinite loops
            if occurrences.count > 1000 {
                print("⚠️ Warning: Recurrence generation exceeded 1000 occurrences")
                break
            }
        }
        
        return occurrences
    }
    
    /// Calculates the next occurrence after a given date
    /// - Parameters:
    ///   - date: Current occurrence date
    ///   - pattern: Recurrence pattern
    /// - Returns: Next occurrence date, or nil if no next occurrence
    func nextOccurrence(after date: Date, pattern: RecurrencePattern) -> Date? {
        let calendar = Calendar.current
        
        switch pattern {
        case .daily:
            return calendar.date(byAdding: .day, value: 1, to: date)
            
        case .weekly:
            return calendar.date(byAdding: .weekOfYear, value: 1, to: date)
            
        case .monthly:
            return calendar.date(byAdding: .month, value: 1, to: date)
            
        case .yearly:
            return calendar.date(byAdding: .year, value: 1, to: date)
        }
    }
    
    /// Finds the next single occurrence after a specific date
    /// - Parameters:
    ///   - date: Date to find next occurrence after
    ///   - event: The recurring event
    /// - Returns: Next occurrence date
    func nextOccurrence(after date: Date, for event: CalendarEvent) -> Date? {
        guard event.isRecurring,
              let pattern = event.recurrencePattern,
              let eventStart = event.startDate else {
            return nil
        }
        
        let recurrencePattern = RecurrencePattern(rawValue: pattern) ?? .daily
        var currentDate = eventStart
        
        // If the event hasn't started yet, return the start date
        if eventStart > date {
            return eventStart
        }
        
        // Find the next occurrence after the given date
        while currentDate <= date {
            guard let next = nextOccurrence(after: currentDate, pattern: recurrencePattern) else {
                return nil
            }
            currentDate = next
        }
        
        // Check if within recurrence end date
        if let recurrenceEnd = event.recurrenceEndDate, currentDate > recurrenceEnd {
            return nil
        }
        
        return currentDate
    }
    
    // MARK: - Event Instance Creation
    
    /// Creates a virtual event instance for a specific occurrence date
    /// - Parameters:
    ///   - event: The recurring template event
    ///   - occurrenceDate: The date of this occurrence
    /// - Returns: Dictionary containing event details for the occurrence
    func createEventInstance(from event: CalendarEvent, for occurrenceDate: Date) -> [String: Any] {
        guard let originalStart = event.startDate,
              let originalEnd = event.endDate else {
            return [:]
        }
        
        let calendar = Calendar.current
        let duration = originalEnd.timeIntervalSince(originalStart)
        
        // Calculate start and end times for this occurrence
        let startComponents = calendar.dateComponents([.hour, .minute, .second], from: originalStart)
        var newStart = calendar.startOfDay(for: occurrenceDate)
        newStart = calendar.date(byAdding: startComponents, to: newStart) ?? occurrenceDate
        let newEnd = newStart.addingTimeInterval(duration)
        
        return [
            "id": "\(event.id ?? UUID().uuidString)_\(occurrenceDate.timeIntervalSince1970)",
            "title": event.title ?? "",
            "startDate": newStart,
            "endDate": newEnd,
            "location": event.location ?? "",
            "category": event.category ?? "",
            "colorCode": event.colorCode ?? "#007AFF",
            "notes": event.notes ?? "",
            "isRecurring": true,
            "parentEventId": event.id ?? ""
        ]
    }
    
    // MARK: - Recurrence Description
    
    /// Generates a human-readable description of the recurrence pattern
    /// - Parameters:
    ///   - pattern: Recurrence pattern
    ///   - endDate: Optional end date for recurrence
    /// - Returns: Formatted description string
    func recurrenceDescription(pattern: RecurrencePattern, endDate: Date? = nil) -> String {
        var description = "Repeats \(pattern.rawValue.lowercased())"
        
        if let end = endDate {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            description += " until \(formatter.string(from: end))"
        }
        
        return description
    }
    
    /// Checks if a date is an occurrence of a recurring event
    /// - Parameters:
    ///   - date: Date to check
    ///   - event: Recurring event
    /// - Returns: True if the date matches an occurrence
    func isOccurrence(date: Date, of event: CalendarEvent) -> Bool {
        guard event.isRecurring,
              let pattern = event.recurrencePattern,
              let eventStart = event.startDate else {
            return false
        }
        
        let calendar = Calendar.current
        let recurrencePattern = RecurrencePattern(rawValue: pattern) ?? .daily
        
        // Check if date is before event starts
        if date < eventStart {
            return false
        }
        
        // Check if date is after recurrence ends
        if let recurrenceEnd = event.recurrenceEndDate, date > recurrenceEnd {
            return false
        }
        
        // Calculate if date aligns with recurrence pattern
        switch recurrencePattern {
        case .daily:
            return true // Every day is a match
            
        case .weekly:
            let eventWeekday = calendar.component(.weekday, from: eventStart)
            let dateWeekday = calendar.component(.weekday, from: date)
            return eventWeekday == dateWeekday
            
        case .monthly:
            let eventDay = calendar.component(.day, from: eventStart)
            let dateDay = calendar.component(.day, from: date)
            return eventDay == dateDay
            
        case .yearly:
            let eventMonth = calendar.component(.month, from: eventStart)
            let eventDay = calendar.component(.day, from: eventStart)
            let dateMonth = calendar.component(.month, from: date)
            let dateDay = calendar.component(.day, from: date)
            return eventMonth == dateMonth && eventDay == dateDay
        }
    }
}


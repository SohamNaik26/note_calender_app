//
//  CalendarHelper.swift
//  Note_Calender_App
//
//  Created by Soham Mahesh Naik on 06/10/25.
//

import Foundation
import Combine

/// Utility class for calendar-related calculations and date operations
/// Provides helper functions for working with dates, months, and calendar grids
class CalendarHelper: ObservableObject {
    var objectWillChange = PassthroughSubject<Void, Never>()
    
    // MARK: - Singleton
    static let shared = CalendarHelper()
    
    private let calendar = Calendar.current
    private let dateFormatter = DateFormatter()
    
    private init() {}
    
    // MARK: - Date Calculations
    
    /// Gets the number of days in a specific month
    /// - Parameter date: Any date within the target month
    /// - Returns: Number of days in the month
    func numberOfDaysInMonth(for date: Date) -> Int {
        return calendar.range(of: .day, in: .month, for: date)?.count ?? 0
    }
    
    /// Gets the first day of the month and returns its weekday (1=Sunday, 7=Saturday)
    /// - Parameter date: Any date within the target month
    /// - Returns: Weekday number of the first day (1-7)
    func firstDayOfMonthWeekday(for date: Date) -> Int {
        guard let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: date)) else {
            return 1
        }
        return calendar.component(.weekday, from: firstDay)
    }
    
    /// Calculates the date for a specific position in a calendar grid
    /// - Parameters:
    ///   - gridPosition: Position in the grid (0-based)
    ///   - firstDayWeekday: Weekday of the first day of the month (1-7)
    ///   - monthDate: Any date within the target month
    /// - Returns: Date for the grid position, or nil if position is outside the month
    func dateForGridPosition(_ gridPosition: Int, firstDayWeekday: Int, in monthDate: Date) -> Date? {
        let dayOfMonth = gridPosition - (firstDayWeekday - 1) + 1
        
        // Check if this position is within the current month
        let numberOfDays = numberOfDaysInMonth(for: monthDate)
        if dayOfMonth < 1 || dayOfMonth > numberOfDays {
            return nil
        }
        
        return calendar.date(byAdding: .day, value: dayOfMonth - 1, to: calendar.date(from: calendar.dateComponents([.year, .month], from: monthDate))!)
    }
    
    /// Gets the previous month for a given date
    /// - Parameter date: Current date
    /// - Returns: Date representing the first day of the previous month
    func previousMonth(for date: Date) -> Date {
        return calendar.date(byAdding: .month, value: -1, to: date) ?? date
    }
    
    /// Gets the next month for a given date
    /// - Parameter date: Current date
    /// - Returns: Date representing the first day of the next month
    func nextMonth(for date: Date) -> Date {
        return calendar.date(byAdding: .month, value: 1, to: date) ?? date
    }
    
    /// Gets the previous week for a given date
    /// - Parameter date: Current date
    /// - Returns: Date representing the first day of the previous week
    func previousWeek(for date: Date) -> Date {
        return calendar.date(byAdding: .weekOfYear, value: -1, to: date) ?? date
    }
    
    /// Gets the next week for a given date
    /// - Parameter date: Current date
    /// - Returns: Date representing the first day of the next week
    func nextWeek(for date: Date) -> Date {
        return calendar.date(byAdding: .weekOfYear, value: 1, to: date) ?? date
    }
    
    /// Gets the previous day for a given date
    /// - Parameter date: Current date
    /// - Returns: Date representing the previous day
    func previousDay(for date: Date) -> Date {
        return calendar.date(byAdding: .day, value: -1, to: date) ?? date
    }
    
    /// Gets the next day for a given date
    /// - Parameter date: Current date
    /// - Returns: Date representing the next day
    func nextDay(for date: Date) -> Date {
        return calendar.date(byAdding: .day, value: 1, to: date) ?? date
    }
    
    // MARK: - Date Comparison
    
    /// Checks if a date is today
    /// - Parameter date: Date to check
    /// - Returns: True if the date is today
    func isToday(_ date: Date) -> Bool {
        return calendar.isDateInToday(date)
    }
    
    /// Checks if a date is yesterday
    /// - Parameter date: Date to check
    /// - Returns: True if the date is yesterday
    func isYesterday(_ date: Date) -> Bool {
        return calendar.isDateInYesterday(date)
    }
    
    /// Checks if a date is tomorrow
    /// - Parameter date: Date to check
    /// - Returns: True if the date is tomorrow
    func isTomorrow(_ date: Date) -> Bool {
        return calendar.isDateInTomorrow(date)
    }
    
    /// Checks if two dates are on the same day
    /// - Parameters:
    ///   - date1: First date
    ///   - date2: Second date
    /// - Returns: True if both dates are on the same day
    func isSameDay(_ date1: Date, _ date2: Date) -> Bool {
        return calendar.isDate(date1, inSameDayAs: date2)
    }
    
    /// Checks if two dates are in the same month
    /// - Parameters:
    ///   - date1: First date
    ///   - date2: Second date
    /// - Returns: True if both dates are in the same month
    func isSameMonth(_ date1: Date, _ date2: Date) -> Bool {
        let components1 = calendar.dateComponents([.year, .month], from: date1)
        let components2 = calendar.dateComponents([.year, .month], from: date2)
        return components1.year == components2.year && components1.month == components2.month
    }
    
    // MARK: - Date Components
    
    /// Gets the day component of a date
    /// - Parameter date: Input date
    /// - Returns: Day number (1-31)
    func day(from date: Date) -> Int {
        return calendar.component(.day, from: date)
    }
    
    /// Gets the month component of a date
    /// - Parameter date: Input date
    /// - Returns: Month number (1-12)
    func month(from date: Date) -> Int {
        return calendar.component(.month, from: date)
    }
    
    /// Gets the year component of a date
    /// - Parameter date: Input date
    /// - Returns: Year number
    func year(from date: Date) -> Int {
        return calendar.component(.year, from: date)
    }
    
    /// Gets the weekday component of a date
    /// - Parameter date: Input date
    /// - Returns: Weekday number (1=Sunday, 7=Saturday)
    func weekday(from date: Date) -> Int {
        return calendar.component(.weekday, from: date)
    }
    
    /// Gets the week of year component of a date
    /// - Parameter date: Input date
    /// - Returns: Week of year (1-53)
    func weekOfYear(from date: Date) -> Int {
        return calendar.component(.weekOfYear, from: date)
    }
    
    // MARK: - Date Formatting
    
    /// Formats a date for month/year display
    /// - Parameter date: Date to format
    /// - Returns: Formatted string (e.g., "January 2024")
    func monthYearString(for date: Date) -> String {
        dateFormatter.dateFormat = "MMMM yyyy"
        return dateFormatter.string(from: date)
    }
    
    /// Formats a date for day display
    /// - Parameter date: Date to format
    /// - Returns: Formatted string (e.g., "15")
    func dayString(for date: Date) -> String {
        dateFormatter.dateFormat = "d"
        return dateFormatter.string(from: date)
    }
    
    /// Formats a date for weekday display
    /// - Parameter date: Date to format
    /// - Returns: Formatted string (e.g., "Mon", "Tue")
    func weekdayString(for date: Date) -> String {
        dateFormatter.dateFormat = "E"
        return dateFormatter.string(from: date)
    }
    
    /// Formats a date for full weekday display
    /// - Parameter date: Date to format
    /// - Returns: Formatted string (e.g., "Monday", "Tuesday")
    func fullWeekdayString(for date: Date) -> String {
        dateFormatter.dateFormat = "EEEE"
        return dateFormatter.string(from: date)
    }
    
    /// Formats a date for time display
    /// - Parameter date: Date to format
    /// - Returns: Formatted string (e.g., "2:30 PM")
    func timeString(for date: Date) -> String {
        dateFormatter.dateFormat = "h:mm a"
        return dateFormatter.string(from: date)
    }
    
    /// Formats a date for date and time display
    /// - Parameter date: Date to format
    /// - Returns: Formatted string (e.g., "Jan 15, 2024 at 2:30 PM")
    func dateTimeString(for date: Date) -> String {
        dateFormatter.dateFormat = "MMM d, yyyy 'at' h:mm a"
        return dateFormatter.string(from: date)
    }
    
    /// Formats a date for date display
    /// - Parameter date: Date to format
    /// - Returns: Formatted string (e.g., "Jan 15, 2024")
    func dateString(for date: Date) -> String {
        dateFormatter.dateFormat = "MMM d, yyyy"
        return dateFormatter.string(from: date)
    }
    
    // MARK: - Week Calculations
    
    /// Gets all dates in a week containing the given date
    /// - Parameter date: Any date in the target week
    /// - Returns: Array of dates representing the week (Sunday to Saturday)
    func datesInWeek(containing date: Date) -> [Date] {
        guard let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: date)?.start else {
            return []
        }
        
        var weekDates: [Date] = []
        for i in 0..<7 {
            if let weekDate = calendar.date(byAdding: .day, value: i, to: startOfWeek) {
                weekDates.append(weekDate)
            }
        }
        
        return weekDates
    }
    
    /// Gets all dates in a month containing the given date
    /// - Parameter date: Any date in the target month
    /// - Returns: Array of dates representing all days in the month
    func datesInMonth(containing date: Date) -> [Date] {
        guard let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: date)),
              let range = calendar.range(of: .day, in: .month, for: date) else {
            return []
        }
        
        var monthDates: [Date] = []
        for day in range {
            if let monthDate = calendar.date(byAdding: .day, value: day - 1, to: startOfMonth) {
                monthDates.append(monthDate)
            }
        }
        
        return monthDates
    }
    
    // MARK: - Time Calculations
    
    /// Gets the start of day for a given date
    /// - Parameter date: Input date
    /// - Returns: Date representing the start of the day (00:00:00)
    func startOfDay(for date: Date) -> Date {
        return calendar.startOfDay(for: date)
    }
    
    /// Gets the end of day for a given date
    /// - Parameter date: Input date
    /// - Returns: Date representing the end of the day (23:59:59)
    func endOfDay(for date: Date) -> Date {
        let startOfNextDay = calendar.date(byAdding: .day, value: 1, to: startOfDay(for: date))!
        return calendar.date(byAdding: .second, value: -1, to: startOfNextDay)!
    }
    
    /// Calculates the duration between two dates in minutes
    /// - Parameters:
    ///   - startDate: Start date
    ///   - endDate: End date
    /// - Returns: Duration in minutes
    func durationInMinutes(from startDate: Date, to endDate: Date) -> Int {
        let components = calendar.dateComponents([.minute], from: startDate, to: endDate)
        return components.minute ?? 0
    }
    
    /// Calculates the duration between two dates in hours
    /// - Parameters:
    ///   - startDate: Start date
    ///   - endDate: End date
    /// - Returns: Duration in hours (as Double)
    func durationInHours(from startDate: Date, to endDate: Date) -> Double {
        let duration = endDate.timeIntervalSince(startDate)
        return duration / 3600.0 // Convert seconds to hours
    }
}

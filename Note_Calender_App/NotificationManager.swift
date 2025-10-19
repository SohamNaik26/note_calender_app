//
//  NotificationManager.swift
//  Note_Calender_App
//
//  Created by Soham Mahesh Naik on 19/10/25.
//

import Foundation
import UserNotifications
import Combine

/// Manager for handling local notifications for events and tasks
class NotificationManager: ObservableObject {
    static let shared = NotificationManager()
    
    @Published var isAuthorized = false
    @Published var authorizationStatus: UNAuthorizationStatus = .notDetermined
    
    private let notificationCenter = UNUserNotificationCenter.current()
    
    private init() {
        checkAuthorizationStatus()
    }
    
    // MARK: - Authorization
    
    /// Checks the current notification authorization status
    func checkAuthorizationStatus() {
        notificationCenter.getNotificationSettings { [weak self] settings in
            DispatchQueue.main.async {
                self?.authorizationStatus = settings.authorizationStatus
                self?.isAuthorized = settings.authorizationStatus == .authorized
            }
        }
    }
    
    /// Requests permission to send notifications
    /// - Parameter completion: Callback with authorization result
    func requestPermission(completion: ((Bool) -> Void)? = nil) {
        notificationCenter.requestAuthorization(options: [.alert, .badge, .sound]) { [weak self] granted, error in
            DispatchQueue.main.async {
                self?.isAuthorized = granted
                self?.checkAuthorizationStatus()
                
                if let error = error {
                    print("❌ Error requesting notification permission: \(error.localizedDescription)")
                }
                
                completion?(granted)
            }
        }
    }
    
    // MARK: - Schedule Notifications
    
    /// Schedules a notification for a calendar event
    /// - Parameters:
    ///   - event: The calendar event to schedule notification for
    ///   - minutesBefore: Minutes before event to trigger notification (default: 15)
    func scheduleNotification(for event: CalendarEvent, minutesBefore: Int = 15) {
        guard isAuthorized,
              let eventId = event.id,
              let eventTitle = event.title,
              let eventDate = event.startDate else {
            return
        }
        
        // Calculate notification date
        let notificationDate = eventDate.addingTimeInterval(TimeInterval(-minutesBefore * 60))
        
        // Don't schedule if notification time is in the past
        guard notificationDate > Date() else {
            print("⚠️ Skipping notification for past event: \(eventTitle)")
            return
        }
        
        // Create notification content
        let content = UNMutableNotificationContent()
        content.title = "Upcoming Event"
        content.body = eventTitle
        content.sound = .default
        content.badge = 1
        
        // Add event details to user info
        var userInfo: [String: Any] = [
            "eventId": eventId,
            "type": "event"
        ]
        
        if let location = event.location, !location.isEmpty {
            content.subtitle = location
            userInfo["location"] = location
        }
        
        if let category = event.category {
            userInfo["category"] = category
        }
        
        content.userInfo = userInfo
        
        // Set category identifier for actions
        content.categoryIdentifier = "EVENT_NOTIFICATION"
        
        // Create date components for trigger
        let triggerDate = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: notificationDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)
        
        // Create request
        let identifier = "event_\(eventId)"
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        // Schedule notification
        notificationCenter.add(request) { error in
            if let error = error {
                print("❌ Error scheduling notification for event \(eventTitle): \(error.localizedDescription)")
            } else {
                print("✅ Scheduled notification for event: \(eventTitle) at \(notificationDate)")
            }
        }
    }
    
    /// Schedules a notification for a todo item
    /// - Parameters:
    ///   - todo: The todo item to schedule notification for
    ///   - minutesBefore: Minutes before due date to trigger notification (default: 30)
    func scheduleNotification(for todo: TodoItem, minutesBefore: Int = 30) {
        guard isAuthorized,
              let todoId = todo.id,
              let todoTitle = todo.title,
              let dueDate = todo.dueDate else {
            return
        }
        
        // Calculate notification date
        let notificationDate = dueDate.addingTimeInterval(TimeInterval(-minutesBefore * 60))
        
        // Don't schedule if notification time is in the past
        guard notificationDate > Date() else {
            print("⚠️ Skipping notification for past todo: \(todoTitle)")
            return
        }
        
        // Create notification content
        let content = UNMutableNotificationContent()
        content.title = "Task Due Soon"
        content.body = todoTitle
        content.sound = .default
        content.badge = 1
        
        // Add priority badge
        let priorityText: String
        switch todo.priority {
        case 3: priorityText = "High Priority"
        case 2: priorityText = "Medium Priority"
        default: priorityText = "Low Priority"
        }
        content.subtitle = priorityText
        
        // Add todo details to user info
        content.userInfo = [
            "todoId": todoId,
            "type": "todo",
            "priority": todo.priority
        ]
        
        // Set category identifier for actions
        content.categoryIdentifier = "TODO_NOTIFICATION"
        
        // Create date components for trigger
        let triggerDate = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: notificationDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)
        
        // Create request
        let identifier = "todo_\(todoId)"
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        // Schedule notification
        notificationCenter.add(request) { error in
            if let error = error {
                print("❌ Error scheduling notification for todo \(todoTitle): \(error.localizedDescription)")
            } else {
                print("✅ Scheduled notification for todo: \(todoTitle) at \(notificationDate)")
            }
        }
    }
    
    // MARK: - Cancel Notifications
    
    /// Cancels notification for a specific event
    /// - Parameter eventId: ID of the event
    func cancelNotification(for eventId: String) {
        let identifier = "event_\(eventId)"
        notificationCenter.removePendingNotificationRequests(withIdentifiers: [identifier])
        print("🗑️ Cancelled notification for event: \(eventId)")
    }
    
    /// Cancels notification for a specific todo
    /// - Parameter todoId: ID of the todo
    func cancelTodoNotification(for todoId: String) {
        let identifier = "todo_\(todoId)"
        notificationCenter.removePendingNotificationRequests(withIdentifiers: [identifier])
        print("🗑️ Cancelled notification for todo: \(todoId)")
    }
    
    /// Cancels all pending notifications
    func cancelAllNotifications() {
        notificationCenter.removeAllPendingNotificationRequests()
        print("🗑️ Cancelled all pending notifications")
    }
    
    // MARK: - Query Notifications
    
    /// Gets all pending notification requests
    /// - Parameter completion: Callback with array of pending requests
    func getPendingNotifications(completion: @escaping ([UNNotificationRequest]) -> Void) {
        notificationCenter.getPendingNotificationRequests { requests in
            DispatchQueue.main.async {
                completion(requests)
            }
        }
    }
    
    /// Gets count of pending notifications
    /// - Parameter completion: Callback with count
    func getPendingNotificationCount(completion: @escaping (Int) -> Void) {
        getPendingNotifications { requests in
            completion(requests.count)
        }
    }
    
    // MARK: - Notification Actions
    
    /// Sets up notification categories with actions
    func setupNotificationCategories() {
        // Event notification actions
        let viewEventAction = UNNotificationAction(
            identifier: "VIEW_EVENT",
            title: "View Event",
            options: [.foreground]
        )
        
        let snoozeEventAction = UNNotificationAction(
            identifier: "SNOOZE_EVENT",
            title: "Snooze (10 min)",
            options: []
        )
        
        let eventCategory = UNNotificationCategory(
            identifier: "EVENT_NOTIFICATION",
            actions: [viewEventAction, snoozeEventAction],
            intentIdentifiers: [],
            options: []
        )
        
        // Todo notification actions
        let completeAction = UNNotificationAction(
            identifier: "COMPLETE_TODO",
            title: "Mark Complete",
            options: []
        )
        
        let snoozeTodoAction = UNNotificationAction(
            identifier: "SNOOZE_TODO",
            title: "Snooze (30 min)",
            options: []
        )
        
        let todoCategory = UNNotificationCategory(
            identifier: "TODO_NOTIFICATION",
            actions: [completeAction, snoozeTodoAction],
            intentIdentifiers: [],
            options: []
        )
        
        // Register categories
        notificationCenter.setNotificationCategories([eventCategory, todoCategory])
    }
    
    // MARK: - Debug
    
    /// Prints all pending notifications for debugging
    func debugPrintPendingNotifications() {
        getPendingNotifications { requests in
            print("📋 Pending Notifications (\(requests.count)):")
            for request in requests {
                print("  - \(request.identifier): \(request.content.title)")
                if let trigger = request.trigger as? UNCalendarNotificationTrigger,
                   let nextTriggerDate = trigger.nextTriggerDate() {
                    print("    Scheduled for: \(nextTriggerDate)")
                }
            }
        }
    }
}


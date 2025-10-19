//
//  CalendarView.swift
//  Note_Calender_App
//
//  Created by Soham Mahesh Naik on 06/10/25.
//

import SwiftUI
import CoreData

/// Main calendar view displaying a month grid with events and tasks
struct CalendarView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var coreDataManager = CoreDataManager.shared
    @StateObject private var calendarHelper = CalendarHelper.shared
    
    @State private var currentDate = Date()
    @State private var selectedDate: Date? = nil
    @State private var showingEventCreation = false
    @State private var showingDayView = false
    @State private var showingTaskCreation = false
    @State private var showingDateActionSheet = false
    @State private var monthEvents: [CalendarEvent] = []
    @State private var monthTodos: [TodoItem] = []
    @State private var isLoading = false
    
    // Grid layout
    private let columns = Array(repeating: GridItem(.flexible()), count: 7)
    private let weekdayHeaders = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    
    var body: some View {
        platformWrappedContent
            .onAppear { loadMonthData() }
            .onChange(of: currentDate) { _, _ in loadMonthData() }
    }

    // Wrap content per-platform and return a concrete instance we can modify
    private var platformWrappedContent: some View {
        #if os(iOS)
        NavigationView { content }
        #else
        content
        #endif
    }

    // MARK: - Shared Content
    private var content: some View {
        VStack(spacing: 0) {
            // Month/Year Header with Navigation
            monthHeaderView
            
            // Weekday Headers
            weekdayHeaderView
            
            // Calendar Grid
            if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: 300)
            } else {
                calendarGridView
            }
            
            Spacer()
        }
        #if os(iOS)
        .navigationTitle("Calendar")
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
            #if os(iOS)
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showingEventCreation = true }) { Image(systemName: "plus") }
            }
            #else
            ToolbarItem(placement: .primaryAction) {
                Button(action: { showingEventCreation = true }) { Image(systemName: "plus") }
            }
            #endif
        }
        .sheet(isPresented: $showingEventCreation) {
            EventCreationView(selectedDate: selectedDate ?? currentDate)
        }
        .sheet(isPresented: $showingTaskCreation) {
            TaskCreationView()
        }
        .sheet(isPresented: $showingDayView) {
            if let selectedDate = selectedDate { DayView(date: selectedDate) }
        }
        .confirmationDialog("Select Action", isPresented: $showingDateActionSheet, presenting: selectedDate) { date in
            Button("Add Event") {
                showingEventCreation = true
            }
            
            Button("Add Task") {
                showingTaskCreation = true
            }
            
            Button("Select") {
                showingDayView = true
            }
            
            Button("Done", role: .cancel) { }
        } message: { date in
            Text(calendarHelper.dateString(for: date))
        }
        .errorAlert(errorItem: $coreDataManager.lastError)
    }
    
    // MARK: - Month Header View
    
    private var monthHeaderView: some View {
        HStack {
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    currentDate = calendarHelper.previousMonth(for: currentDate)
                }
            }) {
                Image(systemName: "chevron.left")
                    .font(.title2)
                    .foregroundColor(.blue)
            }
            
            Spacer()
            
            Text(calendarHelper.monthYearString(for: currentDate))
                .font(.title2)
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
            
            Spacer()
            
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    currentDate = calendarHelper.nextMonth(for: currentDate)
                }
            }) {
                Image(systemName: "chevron.right")
                    .font(.title2)
                    .foregroundColor(.blue)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.thinMaterial)
    }
    
    // MARK: - Weekday Header View
    
    private var weekdayHeaderView: some View {
        HStack {
            ForEach(weekdayHeaders, id: \.self) { weekday in
                Text(weekday)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.thinMaterial)
    }
    
    // MARK: - Calendar Grid View
    
    private var calendarGridView: some View {
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(0..<42, id: \.self) { index in
                calendarDayView(for: index)
            }
        }
        .padding(.horizontal)
    }
    
    // MARK: - Calendar Day View
    
    @ViewBuilder
    private func calendarDayView(for index: Int) -> some View {
        let firstDayWeekday = calendarHelper.firstDayOfMonthWeekday(for: currentDate)
        let dayOfMonth = index - (firstDayWeekday - 1) + 1
        let numberOfDays = calendarHelper.numberOfDaysInMonth(for: currentDate)
        
        if let date = calendarHelper.dateForGridPosition(index, firstDayWeekday: firstDayWeekday, in: currentDate) {
            let events = eventsForDate(date)
            let todos = todosForDate(date)
            let isToday = calendarHelper.isToday(date)
            let isSelected = selectedDate != nil && calendarHelper.isSameDay(date, selectedDate!)
            
            CalendarDayCell(
                day: calendarHelper.day(from: date),
                events: events,
                todos: todos,
                isToday: isToday,
                isSelected: isSelected,
                isCurrentMonth: dayOfMonth >= 1 && dayOfMonth <= numberOfDays
            ) {
                selectedDate = date
                showingDateActionSheet = true
            }
        } else {
            // Empty cell for dates outside the current month
            Rectangle()
                .fill(Color.clear)
                .frame(height: 60)
        }
    }
    
    // MARK: - Helper Methods
    
    private func loadMonthData() {
        isLoading = true
        
        // Get start and end of current month
        let calendar = Calendar.current
        guard let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: currentDate)),
              let endOfMonth = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: startOfMonth) else {
            isLoading = false
            return
        }
        
        // Extend range to include visible days from adjacent months
        let firstDayWeekday = calendarHelper.firstDayOfMonthWeekday(for: currentDate)
        let daysInMonth = calendarHelper.numberOfDaysInMonth(for: currentDate)
        let totalCells = 42
        
        // Calculate actual range needed for the calendar grid
        let daysBefore = firstDayWeekday - 1
        let daysAfter = totalCells - daysBefore - daysInMonth
        
        let rangeStart = calendar.date(byAdding: .day, value: -daysBefore, to: startOfMonth) ?? startOfMonth
        let rangeEnd = calendar.date(byAdding: .day, value: daysAfter, to: endOfMonth) ?? endOfMonth
        
        // Batch fetch all events and todos for the visible range
        monthEvents = coreDataManager.fetchCalendarEvents(from: rangeStart, to: rangeEnd)
        monthTodos = coreDataManager.fetchTodoItems(from: rangeStart, to: rangeEnd)
        isLoading = false
    }
    
    private func eventsForDate(_ date: Date) -> [CalendarEvent] {
        let calendar = Calendar.current
        return monthEvents.filter { event in
            guard let eventDate = event.startDate else { return false }
            return calendar.isDate(eventDate, inSameDayAs: date)
        }
    }
    
    private func todosForDate(_ date: Date) -> [TodoItem] {
        let calendar = Calendar.current
        return monthTodos.filter { todo in
            guard let dueDate = todo.dueDate else { return false }
            return calendar.isDate(dueDate, inSameDayAs: date)
        }
    }
    
}

// MARK: - Calendar Day Cell

struct CalendarDayCell: View {
    let day: Int
    let events: [CalendarEvent]
    let todos: [TodoItem]
    let isToday: Bool
    let isSelected: Bool
    let isCurrentMonth: Bool
    let onTap: () -> Void
    
    var body: some View {
        VStack(spacing: 2) {
            // Day Number
            Text("\(day)")
                .font(.system(size: 16, weight: isToday ? .bold : .medium))
                .foregroundColor(textColor)
            
            // Event and Todo Indicators
            HStack(spacing: 2) {
                // Event indicators (circles)
                ForEach(Array(events.prefix(3).enumerated()), id: \.offset) { index, event in
                    Circle()
                        .fill(Color(hex: event.colorCode ?? "#007AFF"))
                        .frame(width: 6, height: 6)
                }
                
                // Todo indicators (squares)
                ForEach(Array(todos.prefix(3 - events.count).enumerated()), id: \.offset) { index, todo in
                    RoundedRectangle(cornerRadius: 1)
                        .fill(todo.isCompleted ? .gray : .orange)
                        .frame(width: 6, height: 6)
                }
                
                // More indicator if there are more than 3 items
                if (events.count + todos.count) > 3 {
                    Text("+")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundColor(.secondary)
                }
            }
        }
        .frame(height: 68)
        .frame(maxWidth: .infinity)
        .background(backgroundView)
        .cornerRadius(8)
        .onTapGesture {
            onTap()
        }
    }
    
    private var backgroundView: some View {
        Group {
            if isSelected {
                Color.blue.opacity(0.3)
            } else if isToday {
                Color.blue.opacity(0.1)
            } else {
                Color.clear
            }
        }
    }
    
    private var textColor: Color {
        if !isCurrentMonth {
            return .secondary
        } else if isToday {
            return .blue
        } else if isSelected {
            return .blue
        } else {
            return .primary
        }
    }
}

#Preview {
    CalendarView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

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
        ZStack {
            // Modern gradient background
            LinearGradient(
                gradient: Gradient(colors: [Color(hex: "#1a1a1a"), Color(hex: "#252525")]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 16) {
                // Month/Year Header with Navigation
                monthHeaderView
                
                // Weekday Headers
                weekdayHeaderView
                
                // Calendar Grid
                if isLoading {
                    ProgressView()
                        .controlSize(.large)
                        .tint(.modernBlue)
                        .frame(maxWidth: .infinity, maxHeight: 300)
                } else {
                    calendarGridView
                        .transition(.opacity.combined(with: .scale(scale: 0.95)))
                }
                
                Spacer()
            }
            .padding(.top, 8)
        }
        #if os(iOS)
        .navigationTitle("Calendar")
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
            #if os(iOS)
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { 
                    withAnimation(DesignConstants.springAnimation) {
                        showingEventCreation = true
                    }
                }) { 
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundColor(.modernBlue)
                }
                .buttonStyle(ScaleButtonStyle())
            }
            #else
            ToolbarItem(placement: .primaryAction) {
                Button(action: { 
                    withAnimation(DesignConstants.springAnimation) {
                        showingEventCreation = true
                    }
                }) { 
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundColor(.modernBlue)
                }
                .buttonStyle(ScaleButtonStyle())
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
            Button {
                showingEventCreation = true
            } label: {
                Label("Add Event", systemImage: "calendar.badge.plus")
            }
            
            Button {
                showingTaskCreation = true
            } label: {
                Label("Add Task", systemImage: "checkmark.circle")
            }
            
            Button {
                showingDayView = true
            } label: {
                Label("View Day", systemImage: "eye")
            }
            
            Button("Done", role: .cancel) { }
        } message: { date in
            Text(calendarHelper.dateString(for: date))
        }
        .errorAlert(errorItem: $coreDataManager.lastError)
    }
    
    // MARK: - Month Header View
    
    private var monthHeaderView: some View {
        HStack(spacing: 20) {
            Button(action: {
                withAnimation(DesignConstants.springAnimation) {
                    currentDate = calendarHelper.previousMonth(for: currentDate)
                }
            }) {
                Image(systemName: "chevron.left.circle.fill")
                    .font(.title2)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.modernBlue, .modernBlue.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            .buttonStyle(ScaleButtonStyle())
            .hoverScale()
            
            Spacer()
            
            Text(calendarHelper.monthYearString(for: currentDate))
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
            
            Spacer()
            
            Button(action: {
                withAnimation(DesignConstants.springAnimation) {
                    currentDate = calendarHelper.nextMonth(for: currentDate)
                }
            }) {
                Image(systemName: "chevron.right.circle.fill")
                    .font(.title2)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.modernBlue, .modernBlue.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            .buttonStyle(ScaleButtonStyle())
            .hoverScale()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.08), Color.white.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.15), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 2)
        )
        .padding(.horizontal, 16)
    }
    
    // MARK: - Weekday Header View
    
    private var weekdayHeaderView: some View {
        HStack(spacing: 8) {
            ForEach(weekdayHeaders, id: \.self) { weekday in
                Text(weekday)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.white.opacity(0.6))
                    .frame(maxWidth: .infinity, alignment: .center)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
    
    // MARK: - Calendar Grid View
    
    private var calendarGridView: some View {
        LazyVGrid(columns: columns, spacing: 10) {
            ForEach(0..<42, id: \.self) { index in
                calendarDayView(for: index)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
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
    
    @State private var isHovered = false
    @State private var isPressed = false
    
    var body: some View {
        VStack(spacing: 4) {
            // Day Number
            Text("\(day)")
                .font(.system(size: 16, weight: isToday ? .bold : .medium))
                .foregroundColor(textColor)
            
            // Event and Todo Indicators
            HStack(spacing: 3) {
                // Event indicators (circles)
                ForEach(Array(events.prefix(3).enumerated()), id: \.offset) { index, event in
                    Circle()
                        .fill(Color(hex: event.colorCode ?? "#4A9EFF"))
                        .frame(width: 6, height: 6)
                }
                
                // Todo indicators (squares)
                ForEach(Array(todos.prefix(3 - events.count).enumerated()), id: \.offset) { index, todo in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(todo.isCompleted ? Color.gray.opacity(0.5) : .modernOrange)
                        .frame(width: 6, height: 6)
                }
                
                // More indicator if there are more than 3 items
                if (events.count + todos.count) > 3 {
                    Text("+\(events.count + todos.count - 3)")
                        .font(.system(size: 7, weight: .bold))
                        .foregroundColor(.white.opacity(0.5))
                }
            }
            .padding(.bottom, 2)
        }
        .frame(height: 72)
        .frame(maxWidth: .infinity)
        .background(backgroundView)
        .cornerRadius(12)
        .scaleEffect(isPressed ? 0.92 : (isHovered ? 1.05 : 1.0))
        .animation(DesignConstants.springAnimation, value: isHovered)
        .animation(.easeInOut(duration: 0.15), value: isPressed)
        .onHover { hovering in
            isHovered = hovering
        }
        .onTapGesture {
            isPressed = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                isPressed = false
                onTap()
            }
        }
    }
    
    private var backgroundView: some View {
        Group {
            if isSelected {
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(
                            colors: [.modernBlue.opacity(0.3), .modernBlue.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.modernBlue.opacity(0.5), lineWidth: 1.5)
                    )
                    .shadow(color: Color.modernBlue.opacity(0.3), radius: 8, x: 0, y: 0)
            } else if isToday {
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.12), Color.white.opacity(0.08)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.modernBlue.opacity(0.6), lineWidth: 2)
                    )
                    .glowEffect(color: Color.modernBlue, radius: 12)
            } else if isHovered {
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.1), Color.white.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                    )
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.03))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.08), lineWidth: 0.5)
                    )
            }
        }
    }
    
    private var textColor: Color {
        if !isCurrentMonth {
            return .white.opacity(0.3)
        } else if isToday {
            return .modernBlue
        } else if isSelected {
            return .modernBlue
        } else {
            return .white.opacity(0.9)
        }
    }
}

#Preview {
    CalendarView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

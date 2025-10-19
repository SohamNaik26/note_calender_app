//
//  DayView.swift
//  Note_Calender_App
//
//  Created by Soham Mahesh Naik on 06/10/25.
//

import SwiftUI
import CoreData

/// Detailed day view showing events and tasks for a specific date
struct DayView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var coreDataManager = CoreDataManager.shared
    @StateObject private var calendarHelper = CalendarHelper.shared
    
    let date: Date
    
    @State private var events: [CalendarEvent] = []
    @State private var tasks: [TodoItem] = []
    @State private var showingEventCreation = false
    @State private var showingTaskCreation = false
    @State private var eventToEdit: CalendarEvent?
    @State private var showingEventEdit = false
    @State private var isLoading = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Modern gradient background
                LinearGradient(
                    gradient: Gradient(colors: [Color(hex: "#1a1a1a"), Color(hex: "#252525")]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                if isLoading {
                    ProgressView()
                        .controlSize(.large)
                        .tint(.modernBlue)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 24) {
                            // Date Header
                            dateHeaderView
                            
                            // Events Section
                            if !events.isEmpty {
                                eventsSection
                            }
                            
                            // Tasks Section
                            if !tasks.isEmpty {
                                tasksSection
                            }
                            
                            // Empty State
                            if events.isEmpty && tasks.isEmpty {
                                emptyStateView
                            }
                        }
                        .padding(16)
                    }
                }
            }
            .navigationTitle(calendarHelper.dateString(for: date))
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                #if os(iOS)
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button("Add Event") {
                            showingEventCreation = true
                        }
                        
                        Button("Add Task") {
                            showingTaskCreation = true
                        }
                    } label: {
                        Image(systemName: "plus")
                    }
                }
                #else
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button("Add Event") {
                            showingEventCreation = true
                        }
                        
                        Button("Add Task") {
                            showingTaskCreation = true
                        }
                    } label: {
                        Image(systemName: "plus")
                    }
                }
                #endif
            }
            .sheet(isPresented: $showingEventCreation) {
                EventCreationView(selectedDate: date)
            }
            .sheet(isPresented: $showingTaskCreation) {
                TaskCreationView()
            }
            .sheet(isPresented: $showingEventEdit) {
                if let event = eventToEdit {
                    EventCreationView(selectedDate: date, eventToEdit: event)
                }
            }
        }
        .onAppear {
            loadData()
        }
        .onChange(of: showingEventEdit) { _, newValue in
            if !newValue {
                loadData()
            }
        }
        .onChange(of: showingEventCreation) { _, newValue in
            if !newValue {
                loadData()
            }
        }
        .onChange(of: showingTaskCreation) { _, newValue in
            if !newValue {
                loadData()
            }
        }
        .errorAlert(errorItem: $coreDataManager.lastError)
    }
    
    private var dateHeaderView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(calendarHelper.fullWeekdayString(for: date))
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text(calendarHelper.dateString(for: date))
                .font(.title3)
                .foregroundColor(.white.opacity(0.7))
        }
        .padding(.bottom, 8)
    }
    
    private var eventsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: "calendar.circle.fill")
                    .font(.title3)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.modernPurple, .modernPurple.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                Text("Events")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            
            ForEach(events, id: \.id) { event in
                ModernEventCard(event: event)
                    .onTapGesture {
                        eventToEdit = event
                        showingEventEdit = true
                    }
            }
        }
    }
    
    private var tasksSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title3)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.modernGreen, .modernGreen.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                Text("Tasks")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            
            ForEach(tasks, id: \.id) { task in
                TaskRowView(task: task) {
                    coreDataManager.updateTodoCompletion(task, isCompleted: !task.isCompleted)
                    loadData()
                }
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 32) {
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 70))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.modernBlue, .modernBlue.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            VStack(spacing: 12) {
                Text("No Events or Tasks")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("Add events and tasks for this day")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
            }
            
            HStack(spacing: 16) {
                Button {
                    withAnimation(DesignConstants.springAnimation) {
                        showingEventCreation = true
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "calendar.badge.plus")
                        Text("Add Event")
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(
                        LinearGradient(
                            colors: [.modernPurple, .modernPurple.opacity(0.8)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(12)
                    .shadow(color: .modernPurple.opacity(0.3), radius: 8, x: 0, y: 4)
                }
                .buttonStyle(ScaleButtonStyle())
                
                Button {
                    withAnimation(DesignConstants.springAnimation) {
                        showingTaskCreation = true
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.circle")
                        Text("Add Task")
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(
                        LinearGradient(
                            colors: [Color.white.opacity(0.15), Color.white.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                    )
                }
                .buttonStyle(ScaleButtonStyle())
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }
    
    private func loadData() {
        isLoading = true
        DispatchQueue.main.async {
            events = coreDataManager.fetchCalendarEvents(for: date)
            tasks = coreDataManager.fetchTodoItems(for: date)
            isLoading = false
        }
    }
}

// MARK: - Modern Event Card

struct ModernEventCard: View {
    let event: CalendarEvent
    @StateObject private var calendarHelper = CalendarHelper.shared
    @State private var isHovered = false
    
    private var eventColor: Color {
        Color(hex: event.colorCode ?? "#8B5CF6")
    }
    
    var body: some View {
        HStack(spacing: 0) {
            // Color indicator stripe
            LinearGradient(
                colors: [eventColor, eventColor.opacity(0.7)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(width: 4)
            .cornerRadius(2)
            
            HStack(spacing: 14) {
                // Icon
                Image(systemName: "calendar")
                    .font(.title3)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [eventColor, eventColor.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 40, height: 40)
                    .background(eventColor.opacity(0.15))
                    .cornerRadius(10)
                
                VStack(alignment: .leading, spacing: 8) {
                    // Title
                    Text(event.title ?? "Untitled Event")
                        .font(.headline)
                        .foregroundColor(.white)
                        .lineLimit(1)
                    
                    // Time
                    HStack(spacing: 6) {
                        Image(systemName: "clock")
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.6))
                        
                        Text("\(calendarHelper.timeString(for: event.startDate ?? Date())) - \(calendarHelper.timeString(for: event.endDate ?? Date()))")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    
                    // Location and Category
                    HStack(spacing: 8) {
                        if let location = event.location, !location.isEmpty {
                            HStack(spacing: 4) {
                                Image(systemName: "location.fill")
                                    .font(.caption2)
                                Text(location)
                                    .font(.caption2)
                            }
                            .foregroundColor(.white.opacity(0.6))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(8)
                        }
                        
                        if let category = event.category {
                            HStack(spacing: 4) {
                                Circle()
                                    .fill(eventColor)
                                    .frame(width: 6, height: 6)
                                Text(category)
                                    .font(.caption2)
                                    .foregroundColor(eventColor)
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(eventColor.opacity(0.15))
                            .cornerRadius(8)
                        }
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.3))
            }
            .padding(.leading, 14)
            .padding(.trailing, 16)
            .padding(.vertical, 14)
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(isHovered ? 0.12 : 0.08), Color.white.opacity(isHovered ? 0.1 : 0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(isHovered ? 0.25 : 0.15), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.15), radius: isHovered ? 12 : 6, x: 0, y: isHovered ? 4 : 2)
        .scaleEffect(isHovered ? 1.02 : 1.0)
        .animation(DesignConstants.springAnimation, value: isHovered)
        .onHover { hovering in
            isHovered = hovering
        }
    }
}

// MARK: - Event Row View (Legacy - keeping for compatibility)

struct EventRowView: View {
    let event: CalendarEvent
    @StateObject private var calendarHelper = CalendarHelper.shared
    
    var body: some View {
        ModernEventCard(event: event)
    }
}

#Preview {
    DayView(date: Date())
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

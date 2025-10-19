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
                if isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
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
                        .padding()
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
        VStack(alignment: .leading, spacing: 4) {
            Text(calendarHelper.fullWeekdayString(for: date))
                .font(.title)
                .fontWeight(.bold)
            
            Text(calendarHelper.dateString(for: date))
                .font(.title3)
                .foregroundColor(.secondary)
        }
    }
    
    private var eventsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Events")
                .font(.headline)
                .fontWeight(.semibold)
            
            ForEach(events, id: \.id) { event in
                EventRowView(event: event)
                    .onTapGesture {
                        eventToEdit = event
                        showingEventEdit = true
                    }
            }
        }
    }
    
    private var tasksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Tasks")
                .font(.headline)
                .fontWeight(.semibold)
            
            ForEach(tasks, id: \.id) { task in
                TaskRowView(task: task) {
                    coreDataManager.updateTodoCompletion(task, isCompleted: !task.isCompleted)
                    loadData()
                }
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text("No Events or Tasks")
                .font(.title2)
                .fontWeight(.medium)
            
            Text("Add events and tasks for this day")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            HStack(spacing: 12) {
                Button("Add Event") {
                    showingEventCreation = true
                }
                .buttonStyle(.borderedProminent)
                
                Button("Add Task") {
                    showingTaskCreation = true
                }
                .buttonStyle(.bordered)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 40)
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

// MARK: - Event Row View

struct EventRowView: View {
    let event: CalendarEvent
    @StateObject private var calendarHelper = CalendarHelper.shared
    
    var body: some View {
        HStack(spacing: 12) {
            // Color indicator
            Rectangle()
                .fill(Color(hex: event.colorCode ?? "#007AFF"))
                .frame(width: 4)
                .cornerRadius(2)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(event.title ?? "Untitled Event")
                    .font(.headline)
                    .lineLimit(1)
                
                HStack {
                    Image(systemName: "clock")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("\(calendarHelper.timeString(for: event.startDate ?? Date())) - \(calendarHelper.timeString(for: event.endDate ?? Date()))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                if let location = event.location, !location.isEmpty {
                    HStack {
                        Image(systemName: "location")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(location)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                if let category = event.category {
                    Text(category)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.1))
                        .foregroundColor(.blue)
                        .cornerRadius(4)
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)
    }
}

#Preview {
    DayView(date: Date())
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

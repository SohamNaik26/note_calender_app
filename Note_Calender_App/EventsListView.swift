//
//  EventsListView.swift
//  Note_Calender_App
//
//  Created by Soham Mahesh Naik on 19/10/25.
//

import SwiftUI
import CoreData

/// View displaying all events organized by sections (Today, Upcoming, Past)
struct EventsListView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var coreDataManager = CoreDataManager.shared
    
    @State private var searchText = ""
    @State private var showingEventCreation = false
    @State private var events: [CalendarEvent] = []
    @State private var eventToEdit: CalendarEvent?
    @State private var showingEventEdit = false
    @State private var isLoading = false
    
    var filteredEvents: [CalendarEvent] {
        if searchText.isEmpty {
            return events
        } else {
            return coreDataManager.searchCalendarEvents(query: searchText)
        }
    }
    
    var todayEvents: [CalendarEvent] {
        filteredEvents.filter { event in
            guard let eventDate = event.startDate else { return false }
            return Calendar.current.isDateInToday(eventDate) && eventDate >= Date()
        }
    }
    
    var upcomingEvents: [CalendarEvent] {
        filteredEvents.filter { event in
            guard let eventDate = event.startDate else { return false }
            return !Calendar.current.isDateInToday(eventDate) && 
                   eventDate >= Date()
        }
    }
    
    var pastEvents: [CalendarEvent] {
        filteredEvents.filter { event in
            guard let eventDate = event.startDate else { return false }
            return eventDate < Date()
        }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                // Search Bar
                EventSearchBar(text: $searchText)
                    .padding(.horizontal)
                
                // Events List
                if isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if filteredEvents.isEmpty {
                    emptyStateView
                } else {
                    List {
                        // Today Section
                        if !todayEvents.isEmpty {
                            Section("Today") {
                                ForEach(todayEvents, id: \.id) { event in
                                    EventListRowView(event: event)
                                        .onTapGesture {
                                            eventToEdit = event
                                            showingEventEdit = true
                                        }
                                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                            Button(role: .destructive) {
                                                deleteEvent(event)
                                            } label: {
                                                Label("Delete", systemImage: "trash")
                                            }
                                            
                                            Button {
                                                eventToEdit = event
                                                showingEventEdit = true
                                            } label: {
                                                Label("Edit", systemImage: "pencil")
                                            }
                                            .tint(.blue)
                                        }
                                }
                                .onDelete { indexSet in
                                    deleteEvents(indexSet, from: todayEvents)
                                }
                            }
                        }
                        
                        // Upcoming Section
                        if !upcomingEvents.isEmpty {
                            Section("Upcoming") {
                                ForEach(upcomingEvents, id: \.id) { event in
                                    EventListRowView(event: event)
                                        .onTapGesture {
                                            eventToEdit = event
                                            showingEventEdit = true
                                        }
                                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                            Button(role: .destructive) {
                                                deleteEvent(event)
                                            } label: {
                                                Label("Delete", systemImage: "trash")
                                            }
                                            
                                            Button {
                                                eventToEdit = event
                                                showingEventEdit = true
                                            } label: {
                                                Label("Edit", systemImage: "pencil")
                                            }
                                            .tint(.blue)
                                        }
                                }
                                .onDelete { indexSet in
                                    deleteEvents(indexSet, from: upcomingEvents)
                                }
                            }
                        }
                        
                        // Past Section
                        if !pastEvents.isEmpty {
                            Section("Past") {
                                ForEach(pastEvents, id: \.id) { event in
                                    EventListRowView(event: event)
                                        .onTapGesture {
                                            eventToEdit = event
                                            showingEventEdit = true
                                        }
                                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                            Button(role: .destructive) {
                                                deleteEvent(event)
                                            } label: {
                                                Label("Delete", systemImage: "trash")
                                            }
                                            
                                            Button {
                                                eventToEdit = event
                                                showingEventEdit = true
                                            } label: {
                                                Label("Edit", systemImage: "pencil")
                                            }
                                            .tint(.blue)
                                        }
                                }
                                .onDelete { indexSet in
                                    deleteEvents(indexSet, from: pastEvents)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Events")
            .toolbar {
                #if os(iOS)
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingEventCreation = true
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "plus")
                            Text("Add Event")
                        }
                    }
                }
                #else
                ToolbarItem(placement: .primaryAction) {
                    Button(action: {
                        showingEventCreation = true
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "plus")
                            Text("Add Event")
                        }
                    }
                }
                #endif
            }
            .sheet(isPresented: $showingEventCreation) {
                EventCreationView(selectedDate: Date())
            }
            .sheet(isPresented: $showingEventEdit) {
                if let event = eventToEdit {
                    EventCreationView(selectedDate: event.startDate ?? Date(), eventToEdit: event)
                }
            }
        }
        .onAppear {
            loadEvents()
        }
        .onChange(of: showingEventCreation) { _, newValue in
            if !newValue {
                loadEvents()
            }
        }
        .onChange(of: showingEventEdit) { _, newValue in
            if !newValue {
                loadEvents()
            }
        }
        .refreshable {
            loadEvents()
        }
        .errorAlert(errorItem: $coreDataManager.lastError)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 24) {
            Image(systemName: "calendar.circle")
                .font(.system(size: 80))
                .foregroundColor(.blue)
            
            VStack(spacing: 8) {
                Text("No Events Yet")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Create your first event to get started with organizing your schedule")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            Button(action: {
                showingEventCreation = true
            }) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("Add Event")
                        .fontWeight(.medium)
                }
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(Color.blue)
                .cornerRadius(10)
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.vertical, 40)
    }
    
    private func loadEvents() {
        isLoading = true
        events = coreDataManager.fetchAllCalendarEvents()
        isLoading = false
    }
    
    private func deleteEvent(_ event: CalendarEvent) {
        withAnimation {
            coreDataManager.deleteObject(event)
            loadEvents()
        }
    }
    
    private func deleteEvents(_ indexSet: IndexSet, from section: [CalendarEvent]) {
        withAnimation {
            indexSet.forEach { index in
                let event = section[index]
                coreDataManager.deleteObject(event)
            }
            loadEvents()
        }
    }
}

// MARK: - Event List Row View

struct EventListRowView: View {
    let event: CalendarEvent
    
    private var timeRange: String {
        guard let startDate = event.startDate,
              let endDate = event.endDate else { return "" }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        
        let startTime = formatter.string(from: startDate)
        let endTime = formatter.string(from: endDate)
        
        return "\(startTime) - \(endTime)"
    }
    
    private var isAllDay: Bool {
        guard let startDate = event.startDate,
              let endDate = event.endDate else { return false }
        
        let calendar = Calendar.current
        let startComponents = calendar.dateComponents([.year, .month, .day], from: startDate)
        let endComponents = calendar.dateComponents([.year, .month, .day], from: endDate)
        
        return startComponents == endComponents
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // Color indicator
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.blue)
                .frame(width: 4, height: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                // Event Title
                Text(event.title ?? "Untitled Event")
                    .font(.headline)
                    .lineLimit(1)
                
                // Time and Location
                HStack {
                    if isAllDay {
                        Text("All Day")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    } else {
                        Text(timeRange)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    if let location = event.location, !location.isEmpty {
                        Text("•")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(location)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                }
                
                // Category and Recurrence
                HStack {
                    if let category = event.category {
                        Text(category)
                            .font(.caption)
                            .foregroundColor(.blue)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(4)
                    }
                    
                    if event.isRecurring {
                        Text("Recurring")
                            .font(.caption)
                            .foregroundColor(.green)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.green.opacity(0.1))
                            .cornerRadius(4)
                    }
                    
                    Spacer()
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Search Bar

struct EventSearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("Search events...", text: $text)
                .textFieldStyle(PlainTextFieldStyle())
            
            if !text.isEmpty {
                Button("Clear") {
                    text = ""
                }
                .font(.caption)
                .foregroundColor(.blue)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(10)
    }
}

#Preview {
    EventsListView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
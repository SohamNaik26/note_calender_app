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
            ZStack {
                // Modern gradient background
                LinearGradient(
                    gradient: Gradient(colors: [Color(hex: "#1a1a1a"), Color(hex: "#252525")]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Search Bar
                    EventSearchBar(text: $searchText)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                    
                    // Events List
                    if isLoading {
                        ProgressView()
                            .controlSize(.large)
                            .tint(.modernBlue)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else if filteredEvents.isEmpty {
                        emptyStateView
                    } else {
                        ScrollView {
                            VStack(spacing: 16) {
                                // Today Section
                                if !todayEvents.isEmpty {
                                    VStack(alignment: .leading, spacing: 12) {
                                        Text("Today")
                                            .font(.title3)
                                            .fontWeight(.bold)
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 16)
                                        
                                        ForEach(todayEvents, id: \.id) { event in
                                            EventListRowView(event: event)
                                                .onTapGesture {
                                                    eventToEdit = event
                                                    showingEventEdit = true
                                                }
                                                .contextMenu {
                                                    Button {
                                                        eventToEdit = event
                                                        showingEventEdit = true
                                                    } label: {
                                                        Label("Edit", systemImage: "pencil")
                                                    }
                                                    
                                                    Button(role: .destructive) {
                                                        deleteEvent(event)
                                                    } label: {
                                                        Label("Delete", systemImage: "trash")
                                                    }
                                                }
                                                .padding(.horizontal, 16)
                                        }
                                    }
                                }
                                
                                // Upcoming Section
                                if !upcomingEvents.isEmpty {
                                    VStack(alignment: .leading, spacing: 12) {
                                        Text("Upcoming")
                                            .font(.title3)
                                            .fontWeight(.bold)
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 16)
                                            .padding(.top, 8)
                                        
                                        ForEach(upcomingEvents, id: \.id) { event in
                                            EventListRowView(event: event)
                                                .onTapGesture {
                                                    eventToEdit = event
                                                    showingEventEdit = true
                                                }
                                                .contextMenu {
                                                    Button {
                                                        eventToEdit = event
                                                        showingEventEdit = true
                                                    } label: {
                                                        Label("Edit", systemImage: "pencil")
                                                    }
                                                    
                                                    Button(role: .destructive) {
                                                        deleteEvent(event)
                                                    } label: {
                                                        Label("Delete", systemImage: "trash")
                                                    }
                                                }
                                                .padding(.horizontal, 16)
                                        }
                                    }
                                }
                                
                                // Past Section
                                if !pastEvents.isEmpty {
                                    VStack(alignment: .leading, spacing: 12) {
                                        Text("Past")
                                            .font(.title3)
                                            .fontWeight(.bold)
                                            .foregroundColor(.white.opacity(0.7))
                                            .padding(.horizontal, 16)
                                            .padding(.top, 8)
                                        
                                        ForEach(pastEvents, id: \.id) { event in
                                            EventListRowView(event: event)
                                                .opacity(0.7)
                                                .onTapGesture {
                                                    eventToEdit = event
                                                    showingEventEdit = true
                                                }
                                                .contextMenu {
                                                    Button {
                                                        eventToEdit = event
                                                        showingEventEdit = true
                                                    } label: {
                                                        Label("Edit", systemImage: "pencil")
                                                    }
                                                    
                                                    Button(role: .destructive) {
                                                        deleteEvent(event)
                                                    } label: {
                                                        Label("Delete", systemImage: "trash")
                                                    }
                                                }
                                                .padding(.horizontal, 16)
                                        }
                                    }
                                }
                            }
                            .padding(.vertical, 16)
                        }
                    }
                }
            }
            .navigationTitle("Events")
            .toolbar {
                #if os(iOS)
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        withAnimation(DesignConstants.springAnimation) {
                            showingEventCreation = true
                        }
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title3)
                            Text("Event")
                                .fontWeight(.medium)
                        }
                        .foregroundColor(.modernPurple)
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
                        HStack(spacing: 6) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title3)
                            Text("Event")
                                .fontWeight(.medium)
                        }
                        .foregroundColor(.modernPurple)
                    }
                    .buttonStyle(ScaleButtonStyle())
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
        VStack(spacing: 32) {
            Image(systemName: "calendar.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.modernPurple, .modernPurple.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            VStack(spacing: 12) {
                Text("No Events Yet")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("Create your first event to get started with organizing your schedule")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            Button {
                withAnimation(DesignConstants.springAnimation) {
                    showingEventCreation = true
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                    Text("Add Your First Event")
                        .fontWeight(.semibold)
                }
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(
                        colors: [.modernPurple, .modernPurple.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(14)
                .shadow(color: .modernPurple.opacity(0.3), radius: 12, x: 0, y: 4)
            }
            .buttonStyle(ScaleButtonStyle())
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
    @State private var isHovered = false
    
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
    
    private var eventColor: Color {
        Color(hex: event.colorCode ?? "#8B5CF6")
    }
    
    var body: some View {
        HStack(spacing: 0) {
            // Color indicator with gradient
            LinearGradient(
                colors: [eventColor, eventColor.opacity(0.7)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(width: 4)
            .cornerRadius(2)
            
            HStack(spacing: 12) {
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
                    .frame(width: 36, height: 36)
                    .background(eventColor.opacity(0.15))
                    .cornerRadius(8)
                
                VStack(alignment: .leading, spacing: 6) {
                    // Event Title
                    Text(event.title ?? "Untitled Event")
                        .font(.headline)
                        .foregroundColor(.white)
                        .lineLimit(1)
                    
                    // Time and Location
                    HStack(spacing: 6) {
                        Image(systemName: "clock")
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.6))
                        
                        if isAllDay {
                            Text("All Day")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.7))
                        } else {
                            Text(timeRange)
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.7))
                        }
                        
                        if let location = event.location, !location.isEmpty {
                            Image(systemName: "location.fill")
                                .font(.caption2)
                                .foregroundColor(.white.opacity(0.6))
                            
                            Text(location)
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.7))
                                .lineLimit(1)
                        }
                    }
                    
                    // Category and Recurrence badges
                    HStack(spacing: 8) {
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
                        
                        if event.isRecurring {
                            HStack(spacing: 4) {
                                Image(systemName: "repeat")
                                    .font(.caption2)
                                Text("Recurring")
                                    .font(.caption2)
                            }
                            .foregroundColor(.modernGreen)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.modernGreen.opacity(0.15))
                            .cornerRadius(8)
                        }
                        
                        Spacer()
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.3))
            }
            .padding(.leading, 12)
            .padding(.trailing, 16)
            .padding(.vertical, 12)
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(isHovered ? 0.1 : 0.05), Color.white.opacity(isHovered ? 0.08 : 0.03)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(isHovered ? 0.2 : 0.1), lineWidth: 1)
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

// MARK: - Search Bar

struct EventSearchBar: View {
    @Binding var text: String
    @State private var isFocused = false
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.body)
                .foregroundColor(isFocused ? .modernPurple : .white.opacity(0.5))
            
            TextField("Search events...", text: $text)
                .textFieldStyle(PlainTextFieldStyle())
                .foregroundColor(.white)
                .font(.body)
                .onTapGesture {
                    isFocused = true
                }
            
            if !text.isEmpty {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        text = ""
                    }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.body)
                        .foregroundColor(.white.opacity(0.5))
                }
                .buttonStyle(ScaleButtonStyle())
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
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
                        .stroke(isFocused ? Color.modernPurple.opacity(0.5) : Color.white.opacity(0.15), lineWidth: isFocused ? 2 : 1)
                )
        )
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        .animation(DesignConstants.easeInOutAnimation, value: isFocused)
    }
}

#Preview {
    EventsListView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
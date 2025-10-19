//
//  EventCreationView.swift
//  Note_Calender_App
//
//  Created by Soham Mahesh Naik on 06/10/25.
//

import SwiftUI
import CoreData

/// View for creating and editing calendar events
struct EventCreationView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var coreDataManager = CoreDataManager.shared
    
    let selectedDate: Date
    let eventToEdit: CalendarEvent?
    
    @State private var title = ""
    @State private var startDate = Date()
    @State private var endDate = Date().addingTimeInterval(3600) // 1 hour later
    @State private var location = ""
    @State private var category = "Personal"
    @State private var notes = ""
    @State private var isRecurring = false
    @State private var recurrencePattern: RecurrencePattern = .daily
    @State private var recurrenceEndDate: Date?
    @State private var selectedColorHex = "#007AFF"
    
    private let categories = ["Personal", "Work", "Health", "Other"]
    
    // Validation
    private var isDateRangeValid: Bool {
        endDate > startDate
    }
    
    private var isSaveEnabled: Bool {
        !title.isEmpty && isDateRangeValid
    }
    
    init(selectedDate: Date, eventToEdit: CalendarEvent? = nil) {
        self.selectedDate = selectedDate
        self.eventToEdit = eventToEdit
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Event Details Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Event Details")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        VStack(spacing: 12) {
                            TextField("Event Title", text: $title)
                                .textFieldStyle(CustomTextFieldStyle())
                            
                            DatePicker("Start Date", selection: $startDate)
                                .datePickerStyle(CompactDatePickerStyle())
                            
                            DatePicker("End Date", selection: $endDate)
                                .datePickerStyle(CompactDatePickerStyle())
                            
                            // Date validation error
                            if !isDateRangeValid {
                                HStack {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .foregroundColor(.red)
                                        .font(.caption)
                                    Text("End date must be after start date")
                                        .font(.caption)
                                        .foregroundColor(.red)
                                }
                                .padding(.top, 4)
                            }
                            
                            TextField("Location (Optional)", text: $location)
                                .textFieldStyle(CustomTextFieldStyle())
                            
                            HStack {
                                Text("Category")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Spacer()
                                Picker("Category", selection: $category) {
                                    ForEach(categories, id: \.self) { category in
                                        Text(category).tag(category)
                                    }
                                }
                                .pickerStyle(MenuPickerStyle())
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(systemGray6Background)
                        .cornerRadius(12)
                    }
                    
                    // Color Selection Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Event Color")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 16) {
                                ForEach(Color.eventColorHexes, id: \.self) { hex in
                                    Circle()
                                        .fill(Color(hex: hex))
                                        .frame(width: 50, height: 50)
                                        .overlay(
                                            Circle()
                                                .stroke(selectedColorHex == hex ? Color.primary : Color.clear, lineWidth: 4)
                                        )
                                        .scaleEffect(selectedColorHex == hex ? 1.1 : 1.0)
                                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: selectedColorHex)
                                        .onTapGesture {
                                            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                                selectedColorHex = hex
                                            }
                                        }
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                        .padding(.vertical, 8)
                        .background(systemGray6Background)
                        .cornerRadius(12)
                    }
                    
                    // Notes Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Notes")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        TextField("Additional notes...", text: $notes, axis: .vertical)
                            .lineLimit(3...8)
                            .textFieldStyle(CustomTextFieldStyle())
                            .frame(minHeight: 80)
                    }
                    
                    // Recurrence Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Recurrence")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        VStack(spacing: 12) {
                            HStack {
                                Text("Recurring Event")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Spacer()
                                Toggle("", isOn: $isRecurring)
                                    .toggleStyle(SwitchToggleStyle())
                            }
                            
                            if isRecurring {
                                Divider()
                                
                                // Recurrence Pattern
                                HStack {
                                    Text("Repeat")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                    Spacer()
                                    Picker("Repeat", selection: $recurrencePattern) {
                                        ForEach(RecurrencePattern.allCases, id: \.self) { pattern in
                                            Text(pattern.displayName).tag(pattern)
                                        }
                                    }
                                    .pickerStyle(MenuPickerStyle())
                                }
                                
                                // Recurrence End Date
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("End Date (Optional)")
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                        if let endDate = recurrenceEndDate {
                                            Text("Until \(endDate, style: .date)")
                                                .font(.caption)
                                                .foregroundColor(.blue)
                                        }
                                    }
                                    Spacer()
                                    Button(recurrenceEndDate == nil ? "Set" : "Change") {
                                        if recurrenceEndDate == nil {
                                            recurrenceEndDate = Calendar.current.date(byAdding: .month, value: 1, to: startDate)
                                        }
                                    }
                                    .buttonStyle(.bordered)
                                    .font(.caption)
                                    
                                    if recurrenceEndDate != nil {
                                        Button("Clear") {
                                            recurrenceEndDate = nil
                                        }
                                        .buttonStyle(.bordered)
                                        .font(.caption)
                                    }
                                }
                                
                                if recurrenceEndDate != nil {
                                    DatePicker("", selection: Binding(
                                        get: { recurrenceEndDate ?? Date() },
                                        set: { recurrenceEndDate = $0 }
                                    ), displayedComponents: .date)
                                    .datePickerStyle(CompactDatePickerStyle())
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(systemGray6Background)
                        .cornerRadius(12)
                    }
                    
                    Spacer(minLength: 20)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
            }
            .navigationTitle(eventToEdit == nil ? "New Event" : "Edit Event")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                #if os(iOS)
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveEvent()
                    }
                    .disabled(!isSaveEnabled)
                }
                #else
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveEvent()
                    }
                    .disabled(!isSaveEnabled)
                }
                #endif
            }
        }
        #if os(iOS)
        .presentationDetents([.large, .medium])
        .presentationDragIndicator(.visible)
        .presentationBackground(.regularMaterial)
        #else
        .frame(minWidth: 640, minHeight: 560)
        #endif
        .onAppear {
            if let event = eventToEdit {
                loadEventData(event)
            } else {
                setupInitialDates()
            }
        }
        .errorAlert(errorItem: $coreDataManager.lastError)
    }
    
    private func loadEventData(_ event: CalendarEvent) {
        title = event.title ?? ""
        startDate = event.startDate ?? Date()
        endDate = event.endDate ?? Date().addingTimeInterval(3600)
        location = event.location ?? ""
        category = event.category ?? "Personal"
        notes = event.notes ?? ""
        isRecurring = event.isRecurring
        if let pattern = event.recurrencePattern {
            recurrencePattern = RecurrencePattern(rawValue: pattern) ?? .daily
        }
        recurrenceEndDate = event.recurrenceEndDate
        selectedColorHex = event.colorCode ?? "#007AFF"
    }
    
    private func setupInitialDates() {
        let calendar = Calendar.current
        startDate = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: selectedDate) ?? selectedDate
        endDate = startDate.addingTimeInterval(3600) // 1 hour later
        selectedColorHex = colorForCategory(category)
    }
    
    private func saveEvent() {
        if let event = eventToEdit {
            // Update existing event
            coreDataManager.updateCalendarEvent(
                event,
                title: title,
                startDate: startDate,
                endDate: endDate,
                location: location.isEmpty ? nil : location,
                category: category,
                colorCode: selectedColorHex,
                notes: notes.isEmpty ? nil : notes
            )
            // Update recurrence settings
            event.isRecurring = isRecurring
            event.recurrencePattern = isRecurring ? recurrencePattern.rawValue : nil
            event.recurrenceEndDate = isRecurring ? recurrenceEndDate : nil
            coreDataManager.saveContext()
        } else {
            // Create new event
            _ = coreDataManager.createCalendarEvent(
                title: title,
                startDate: startDate,
                endDate: endDate,
                location: location.isEmpty ? nil : location,
                category: category,
                colorCode: selectedColorHex,
                notes: notes.isEmpty ? nil : notes,
                isRecurring: isRecurring,
                recurrencePattern: isRecurring ? recurrencePattern.rawValue : nil,
                recurrenceEndDate: isRecurring ? recurrenceEndDate : nil
            )
        }
        
        dismiss()
    }
    
    private func colorForCategory(_ category: String) -> String {
        switch category {
        case "Work": return "#FF6B6B"
        case "Personal": return "#4ECDC4"
        case "Health": return "#45B7D1"
        case "Other": return "#96CEB4"
        default: return "#007AFF"
        }
    }
    
    private var systemGray6Background: Color {
        #if os(iOS)
        return Color(UIColor.systemGray6)
        #elseif os(macOS)
        return Color(NSColor.controlBackgroundColor)
        #else
        return Color.gray.opacity(0.1)
        #endif
    }
}

#Preview {
    EventCreationView(selectedDate: Date())
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

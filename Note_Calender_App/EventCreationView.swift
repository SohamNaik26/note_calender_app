//
//  EventCreationView.swift
//  Note_Calender_App
//
//  Created by Soham Mahesh Naik on 06/10/25.
//

import SwiftUI
import CoreData

/// View for creating new calendar events
struct EventCreationView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var coreDataManager = CoreDataManager.shared
    
    let selectedDate: Date
    
    @State private var title = ""
    @State private var startDate = Date()
    @State private var endDate = Date().addingTimeInterval(3600) // 1 hour later
    @State private var location = ""
    @State private var category = "Personal"
    @State private var notes = ""
    @State private var isRecurring = false
    
    private let categories = ["Personal", "Work", "Health", "Other"]
    
    var body: some View {
        NavigationView {
            Form {
                Section("Event Details") {
                    TextField("Event Title", text: $title)
                    
                    DatePicker("Start Date", selection: $startDate)
                    DatePicker("End Date", selection: $endDate)
                    
                    TextField("Location (Optional)", text: $location)
                    
                    Picker("Category", selection: $category) {
                        ForEach(categories, id: \.self) { category in
                            Text(category).tag(category)
                        }
                    }
                }
                
                Section("Notes") {
                    TextField("Additional notes...", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                Section("Recurrence") {
                    Toggle("Recurring Event", isOn: $isRecurring)
                }
            }
            .navigationTitle("New Event")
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
                    .disabled(title.isEmpty)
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
                    .disabled(title.isEmpty)
                }
                #endif
            }
        }
        .onAppear {
            setupInitialDates()
        }
    }
    
    private func setupInitialDates() {
        let calendar = Calendar.current
        startDate = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: selectedDate) ?? selectedDate
        endDate = startDate.addingTimeInterval(3600) // 1 hour later
    }
    
    private func saveEvent() {
        _ = coreDataManager.createCalendarEvent(
            title: title,
            startDate: startDate,
            endDate: endDate,
            location: location.isEmpty ? nil : location,
            category: category,
            colorCode: colorForCategory(category),
            notes: notes.isEmpty ? nil : notes,
            isRecurring: isRecurring
        )
        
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
}

#Preview {
    EventCreationView(selectedDate: Date())
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

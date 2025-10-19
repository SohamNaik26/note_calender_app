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
            ZStack {
                // Modern gradient background
                LinearGradient(
                    gradient: Gradient(colors: [Color(hex: "#1a1a1a"), Color(hex: "#252525")]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Custom Header with Buttons
                    HStack {
                        Button("Cancel") { dismiss() }
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(8)
                        
                        Spacer()
                        
                        Text(eventToEdit == nil ? "New Event" : "Edit Event")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Button("Save") { saveEvent() }
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(isSaveEnabled ? Color(hex: "#8B5CF6") : Color.gray)
                            .cornerRadius(8)
                            .disabled(!isSaveEnabled)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color.white.opacity(0.05))
                    
                    ScrollView {
                        VStack(spacing: 32) {
                        // Event Details Section
                        ModernFormSection(title: "Event Details", icon: "calendar", gradientColors: [Color(hex: "#8B5CF6"), Color(hex: "#A855F7")]) {
                            VStack(spacing: 20) {
                                ModernTextField(title: "Event Title", text: $title, placeholder: "Enter event title...")
                                
                                ModernDatePicker(title: "Start Date", selection: $startDate, icon: "calendar.badge.clock")
                                
                                ModernDatePicker(title: "End Date", selection: $endDate, icon: "calendar.badge.clock")
                                
                                // Date validation error
                                if !isDateRangeValid {
                                    HStack {
                                        Image(systemName: "exclamationmark.triangle.fill")
                                            .foregroundColor(.modernRed)
                                            .font(.caption)
                                        Text("End date must be after start date")
                                            .font(.caption)
                                            .foregroundColor(.modernRed)
                                    }
                                    .padding(.top, 4)
                                }
                                
                                ModernTextField(title: "Location (Optional)", text: $location, placeholder: "Enter location...")
                                
                                ModernCategoryPicker(title: "Category", selection: $category, categories: categories)
                            }
                        }
                        
                        // Color Selection Section
                        ModernFormSection(title: "Event Color", icon: "paintpalette.fill", gradientColors: [Color(hex: "#8B5CF6"), Color(hex: "#A855F7")]) {
                            VStack(spacing: 16) {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 16) {
                                        ForEach(Color.eventColorHexes, id: \.self) { hex in
                                            Button {
                                                withAnimation(DesignConstants.springAnimation) {
                                                    selectedColorHex = hex
                                                }
                                            } label: {
                                                Circle()
                                                    .fill(Color(hex: hex))
                                                    .frame(width: 50, height: 50)
                                                    .overlay(
                                                        Circle()
                                                            .stroke(selectedColorHex == hex ? Color.white : Color.clear, lineWidth: 4)
                                                    )
                                                    .scaleEffect(selectedColorHex == hex ? 1.1 : 1.0)
                                            }
                                            .buttonStyle(ScaleButtonStyle())
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                }
                            }
                        }
                        
                        // Notes Section
                        ModernFormSection(title: "Notes", icon: "note.text", gradientColors: [Color(hex: "#8B5CF6"), Color(hex: "#A855F7")]) {
                            VStack(spacing: 16) {
                                ModernTextEditor(title: "Additional notes...", text: $notes, placeholder: "Add any additional details about the event...")
                            }
                        }
                        
                        // Recurrence Section
                        ModernFormSection(title: "Recurrence", icon: "repeat", gradientColors: [Color(hex: "#8B5CF6"), Color(hex: "#A855F7")]) {
                            VStack(spacing: 20) {
                                ModernToggle(title: "Recurring Event", isOn: $isRecurring, icon: "repeat")
                                
                                if isRecurring {
                                    ModernRecurrencePicker(title: "Repeat", selection: $recurrencePattern)
                                    
                                    ModernRecurrenceEndDate(title: "End Date (Optional)", endDate: $recurrenceEndDate, startDate: startDate)
                                }
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.vertical, 32)
                    }
                }
            }
        }
            .navigationTitle(eventToEdit == nil ? "New Event" : "Edit Event")
            .navigationBarBackButtonHidden(true)
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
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

// End of file

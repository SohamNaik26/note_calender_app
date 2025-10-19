//
//  TaskCreationView.swift
//  Note_Calender_App
//
//  Created by Soham Mahesh Naik on 06/10/25.
//

import SwiftUI
import CoreData

/// View for creating and editing tasks
struct TaskCreationView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var coreDataManager = CoreDataManager.shared
    
    let taskToEdit: TodoItem?
    
    @State private var title = ""
    @State private var dueDate = Date()
    @State private var hasDueDate = false
    @State private var priority: Int16 = 1
    @State private var category = ""
    @State private var notes = ""
    
    private let priorities = [
        (value: Int16(1), name: "Low", color: Color.green),
        (value: Int16(2), name: "Medium", color: Color.orange),
        (value: Int16(3), name: "High", color: Color.red)
    ]
    
    init(taskToEdit: TodoItem? = nil) {
        self.taskToEdit = taskToEdit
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
                
                ScrollView {
                    VStack(spacing: 32) {
                        // Task Details Section
                        ModernFormSection(title: "Task Details", icon: "checklist") {
                            VStack(spacing: 20) {
                                ModernTextField(title: "Task Title", text: $title, placeholder: "Enter task title...")
                                
                                ModernToggle(title: "Set Due Date", isOn: $hasDueDate, icon: "calendar")
                                
                                if hasDueDate {
                                    ModernDatePicker(title: "Due Date", selection: $dueDate, icon: "calendar.badge.clock")
                                }
                            }
                        }
                        
                        // Priority Section
                        ModernFormSection(title: "Priority", icon: "flag.fill") {
                            VStack(spacing: 16) {
                                HStack(spacing: 12) {
                                    ForEach(priorities, id: \.value) { priorityOption in
                                        Button {
                                            withAnimation(DesignConstants.springAnimation) {
                                                priority = priorityOption.value
                                            }
                                        } label: {
                                            HStack(spacing: 8) {
                                                Circle()
                                                    .fill(priorityOption.color)
                                                    .frame(width: 12, height: 12)
                                                Text(priorityOption.name)
                                                    .fontWeight(.medium)
                                            }
                                            .foregroundColor(priority == priorityOption.value ? .white : .white.opacity(0.7))
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 12)
                                            .background(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .fill(priority == priorityOption.value ? 
                                                          LinearGradient(colors: [priorityOption.color, priorityOption.color.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing) :
                                                          LinearGradient(colors: [Color.white.opacity(0.1), Color.white.opacity(0.05)], startPoint: .topLeading, endPoint: .bottomTrailing)
                                                    )
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: 12)
                                                            .stroke(priority == priorityOption.value ? priorityOption.color.opacity(0.5) : Color.white.opacity(0.15), lineWidth: 1)
                                                    )
                                            )
                                        }
                                        .buttonStyle(ScaleButtonStyle())
                                    }
                                }
                            }
                        }
                        
                        // Category Section
                        ModernFormSection(title: "Category", icon: "tag.fill") {
                            VStack(spacing: 16) {
                                ModernTextField(title: "Category (Optional)", text: $category, placeholder: "e.g., Work, Personal, Health...")
                            }
                        }
                        
                        // Notes Section
                        ModernFormSection(title: "Notes", icon: "note.text") {
                            VStack(spacing: 16) {
                                ModernTextEditor(title: "Additional notes...", text: $notes, placeholder: "Add any additional details or context...")
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 32)
                }
            }
            .navigationTitle(taskToEdit == nil ? "New Task" : "Edit Task")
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
                        saveTask()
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
                        saveTask()
                    }
                    .disabled(title.isEmpty)
                }
                #endif
            }
        }
        #if os(iOS)
        .presentationDetents([.large, .medium])
        .presentationDragIndicator(.visible)
        #else
        .frame(minWidth: 580, minHeight: 520)
        #endif
        .onAppear {
            if let task = taskToEdit {
                loadTaskData(task)
            }
        }
        .errorAlert(errorItem: $coreDataManager.lastError)
    }
    
    private func loadTaskData(_ task: TodoItem) {
        title = task.title ?? ""
        hasDueDate = task.dueDate != nil
        if let date = task.dueDate {
            dueDate = date
        }
        priority = task.priority
        category = task.category ?? ""
        notes = task.notes ?? ""
    }
    
    private func saveTask() {
        if let task = taskToEdit {
            // Update existing task
            coreDataManager.updateTodoItem(
                task,
                title: title,
                dueDate: hasDueDate ? dueDate : nil,
                priority: priority,
                category: category.isEmpty ? nil : category,
                notes: notes.isEmpty ? nil : notes
            )
        } else {
            // Create new task
            _ = coreDataManager.createTodoItem(
                title: title,
                dueDate: hasDueDate ? dueDate : nil,
                priority: priority,
                category: category.isEmpty ? nil : category,
                notes: notes.isEmpty ? nil : notes
            )
        }
        
        dismiss()
    }
}

#Preview {
    TaskCreationView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

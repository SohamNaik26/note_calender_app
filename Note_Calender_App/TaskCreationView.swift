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
            Form {
                Section("Task Details") {
                    TextField("Task Title", text: $title)
                    
                    Toggle("Set Due Date", isOn: $hasDueDate)
                    
                    if hasDueDate {
                        DatePicker("Due Date", selection: $dueDate)
                    }
                }
                
                Section("Priority") {
                    Picker("Priority", selection: $priority) {
                        ForEach(priorities, id: \.value) { priority in
                            HStack {
                                Circle()
                                    .fill(priority.color)
                                    .frame(width: 12, height: 12)
                                Text(priority.name)
                            }
                            .tag(priority.value)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                Section("Category") {
                    TextField("Category (Optional)", text: $category)
                }
                
                Section("Notes") {
                    TextField("Additional notes...", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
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

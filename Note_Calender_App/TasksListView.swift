//
//  TasksListView.swift
//  Note_Calender_App
//
//  Created by Soham Mahesh Naik on 06/10/25.
//

import SwiftUI
import CoreData

/// View displaying all tasks organized by sections (Today, Upcoming, Completed)
struct TasksListView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var coreDataManager = CoreDataManager.shared
    
    @State private var showingTaskCreation = false
    @State private var tasks: [TodoItem] = []
    
    var todayTasks: [TodoItem] {
        tasks.filter { task in
            guard let dueDate = task.dueDate else { return false }
            return Calendar.current.isDateInToday(dueDate) && !task.isCompleted
        }
    }
    
    var upcomingTasks: [TodoItem] {
        tasks.filter { task in
            guard let dueDate = task.dueDate else { return false }
            return !Calendar.current.isDateInToday(dueDate) && 
                   dueDate >= Date() && 
                   !task.isCompleted
        }
    }
    
    var completedTasks: [TodoItem] {
        tasks.filter { $0.isCompleted }
    }
    
    var body: some View {
        NavigationView {
            List {
                // Today Section
                if !todayTasks.isEmpty {
                    Section("Today") {
                        ForEach(todayTasks, id: \.id) { task in
                            TaskRowView(task: task) {
                                toggleTaskCompletion(task)
                            }
                        }
                        .onDelete { indexSet in
                            deleteTasks(indexSet, from: todayTasks)
                        }
                    }
                }
                
                // Upcoming Section
                if !upcomingTasks.isEmpty {
                    Section("Upcoming") {
                        ForEach(upcomingTasks, id: \.id) { task in
                            TaskRowView(task: task) {
                                toggleTaskCompletion(task)
                            }
                        }
                        .onDelete { indexSet in
                            deleteTasks(indexSet, from: upcomingTasks)
                        }
                    }
                }
                
                // Completed Section
                if !completedTasks.isEmpty {
                    Section("Completed") {
                        ForEach(completedTasks, id: \.id) { task in
                            TaskRowView(task: task) {
                                toggleTaskCompletion(task)
                            }
                        }
                        .onDelete { indexSet in
                            deleteTasks(indexSet, from: completedTasks)
                        }
                    }
                }
                
                // Empty State
                if tasks.isEmpty {
                    Section {
                        emptyStateView
                    }
                }
            }
            .navigationTitle("Tasks")
            .toolbar {
                #if os(iOS)
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingTaskCreation = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
                #else
                ToolbarItem(placement: .primaryAction) {
                    Button(action: {
                        showingTaskCreation = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
                #endif
            }
            .sheet(isPresented: $showingTaskCreation) {
                TaskCreationView()
            }
        }
        .onAppear {
            loadTasks()
        }
        .refreshable {
            loadTasks()
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.circle")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text("No Tasks Yet")
                .font(.title2)
                .fontWeight(.medium)
            
            Text("Create your first task to get started")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button("Create Task") {
                showingTaskCreation = true
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity)
        .padding()
    }
    
    private func loadTasks() {
        tasks = coreDataManager.fetchAllTodoItems()
    }
    
    private func toggleTaskCompletion(_ task: TodoItem) {
        withAnimation {
            coreDataManager.updateTodoCompletion(task, isCompleted: !task.isCompleted)
            loadTasks()
        }
    }
    
    private func deleteTasks(_ indexSet: IndexSet, from section: [TodoItem]) {
        withAnimation {
            indexSet.forEach { index in
                let task = section[index]
                coreDataManager.deleteObject(task)
            }
            loadTasks()
        }
    }
}

// MARK: - Task Row View

struct TaskRowView: View {
    let task: TodoItem
    let onToggle: () -> Void
    
    private var priorityColor: Color {
        switch task.priority {
        case 3: return .red
        case 2: return .orange
        default: return .green
        }
    }
    
    private var priorityText: String {
        switch task.priority {
        case 3: return "High"
        case 2: return "Medium"
        default: return "Low"
        }
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // Checkbox
            Button(action: onToggle) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundColor(task.isCompleted ? .green : .secondary)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                // Task Title
                Text(task.title ?? "Untitled Task")
                    .font(.body)
                    .strikethrough(task.isCompleted)
                    .foregroundColor(task.isCompleted ? .secondary : .primary)
                
                // Due Date and Priority
                HStack {
                    if let dueDate = task.dueDate {
                        Text(dueDate, style: .date)
                            .font(.caption)
                            .foregroundColor(dueDate < Date() && !task.isCompleted ? .red : .secondary)
                    }
                    
                    if !task.isCompleted {
                        Text(priorityText)
                            .font(.caption)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(priorityColor.opacity(0.2))
                            .foregroundColor(priorityColor)
                            .cornerRadius(4)
                    }
                    
                    Spacer()
                }
                
                // Category
                if let category = task.category {
                    Text(category)
                        .font(.caption)
                        .foregroundColor(.blue)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(4)
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 2)
    }
}

#Preview {
    TasksListView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

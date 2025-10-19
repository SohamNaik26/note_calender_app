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
    @State private var taskToEdit: TodoItem?
    @State private var showingTaskEdit = false
    @State private var isLoading = false
    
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
            ZStack {
                if isLoading {
                    ProgressView()
                }
                
                List {
                // Today Section
                if !todayTasks.isEmpty {
                    Section("Today") {
                        ForEach(todayTasks, id: \.id) { task in
                            TaskRowView(task: task) {
                                toggleTaskCompletion(task)
                            }
                            .onTapGesture {
                                taskToEdit = task
                                showingTaskEdit = true
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    deleteTask(task)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                
                                Button {
                                    taskToEdit = task
                                    showingTaskEdit = true
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                .tint(.blue)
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
                            .onTapGesture {
                                taskToEdit = task
                                showingTaskEdit = true
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    deleteTask(task)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                
                                Button {
                                    taskToEdit = task
                                    showingTaskEdit = true
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                .tint(.blue)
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
                            .onTapGesture {
                                taskToEdit = task
                                showingTaskEdit = true
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    deleteTask(task)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                
                                Button {
                                    taskToEdit = task
                                    showingTaskEdit = true
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                .tint(.blue)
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
                    .listRowBackground(Color.clear)
                }
            }
            .opacity(isLoading ? 0.3 : 1.0)
            
            // Floating Add Task Button - Left Middle Section
            VStack {
                Spacer()
                HStack {
                    Button(action: {
                        showingTaskCreation = true
                    }) {
                        HStack(spacing: 8) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                            Text("Add Task")
                                .fontWeight(.medium)
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color.blue)
                        .cornerRadius(25)
                        .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                    }
                    .buttonStyle(.plain)
                    
                    Spacer()
                }
                .padding(.leading, 20)
                .padding(.bottom, 100)
            }
            }
            .navigationTitle("Tasks")
            .sheet(isPresented: $showingTaskCreation) {
                TaskCreationView()
            }
            .sheet(isPresented: $showingTaskEdit) {
                if let task = taskToEdit {
                    TaskCreationView(taskToEdit: task)
                }
            }
        }
        .onAppear {
            loadTasks()
        }
        .onChange(of: showingTaskCreation) { _, newValue in
            if !newValue {
                loadTasks()
            }
        }
        .onChange(of: showingTaskEdit) { _, newValue in
            if !newValue {
                loadTasks()
            }
        }
        .refreshable {
            loadTasks()
        }
        .errorAlert(errorItem: $coreDataManager.lastError)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 24) {
            Image(systemName: "list.bullet.circle")
                .font(.system(size: 80))
                .foregroundColor(.blue)
            
            VStack(spacing: 8) {
                Text("No Tasks Yet")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Create your first task to get started with organizing your day")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            Button(action: {
                showingTaskCreation = true
            }) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("Add Task")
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
    
    private func loadTasks() {
        isLoading = true
        tasks = coreDataManager.fetchAllTodoItems()
        isLoading = false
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
    
    private func deleteTask(_ task: TodoItem) {
        withAnimation {
            coreDataManager.deleteObject(task)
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

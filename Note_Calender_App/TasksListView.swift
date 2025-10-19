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
    
    @State private var searchText = ""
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
    
    var filteredTasks: [TodoItem] {
        if searchText.isEmpty {
            return tasks
        } else {
            return coreDataManager.searchTodoItems(query: searchText)
        }
    }
    
    var filteredTodayTasks: [TodoItem] {
        filteredTasks.filter { task in
            guard let dueDate = task.dueDate else { return false }
            return Calendar.current.isDateInToday(dueDate) && !task.isCompleted
        }
    }
    
    var filteredUpcomingTasks: [TodoItem] {
        filteredTasks.filter { task in
            guard let dueDate = task.dueDate else { return false }
            return !Calendar.current.isDateInToday(dueDate) && 
                   dueDate >= Date() && 
                   !task.isCompleted
        }
    }
    
    var filteredCompletedTasks: [TodoItem] {
        filteredTasks.filter { $0.isCompleted }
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
                
                HStack(spacing: 0) {
                    // Left Sidebar (like Notes page)
                    VStack(spacing: 0) {
                        // Search Bar
                        ModernTaskSearchBar(text: $searchText)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                        
                        // Sidebar content
                        ScrollView {
                            VStack(alignment: .leading, spacing: 16) {
                                // Quick Actions Card
                                SidebarCard {
                                    HStack(spacing: 10) {
                                        Image(systemName: "bolt.fill")
                                            .font(.headline)
                                            .foregroundStyle(LinearGradient(
                                                colors: [Color(hex: "#F59E0B"), Color(hex: "#FB923C")],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ))
                                            .frame(width: 32, height: 32)
                                            .background(Color.white.opacity(0.08))
                                            .cornerRadius(8)
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("Quick Actions")
                                                .font(.subheadline).bold()
                                                .foregroundColor(.white)
                                            Text("Create and manage your tasks")
                                                .font(.caption)
                                                .foregroundColor(.white.opacity(0.6))
                                        }
                                        Spacer()
                                    }
                                    Button {
                                        withAnimation(DesignConstants.springAnimation) {
                                            showingTaskCreation = true
                                        }
                                    } label: {
                                        HStack(spacing: 8) {
                                            Image(systemName: "plus")
                                            Text("Create Task")
                                                .fontWeight(.semibold)
                                        }
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 10)
                                        .background(
                                            LinearGradient(
                                                colors: [Color(hex: "#F59E0B"), Color(hex: "#FB923C")],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .cornerRadius(10)
                                    }
                                    .buttonStyle(ScaleButtonStyle())
                                }

                                // State-dependent content
                                if isLoading {
                                    ProgressView()
                                        .controlSize(.regular)
                                        .tint(.modernGreen)
                                        .frame(maxWidth: .infinity)
                                } else if tasks.isEmpty {
                                    emptyStateView
                                        .frame(maxWidth: .infinity)
                                } else {
                                    // Sections when tasks exist
                                    VStack(spacing: 16) {
                                        if !filteredTodayTasks.isEmpty {
                                            SectionHeader(title: "Today")
                                            ForEach(filteredTodayTasks, id: \.id) { task in
                                                TaskRowView(task: task) {
                                                    toggleTaskCompletion(task)
                                                }
                                                .onTapGesture { taskToEdit = task; showingTaskEdit = true }
                                                .contextMenu {
                                                    Button { taskToEdit = task; showingTaskEdit = true } label: { Label("Edit", systemImage: "pencil") }
                                                    Button(role: .destructive) { deleteTask(task) } label: { Label("Delete", systemImage: "trash") }
                                                }
                                                .padding(.horizontal, 16)
                                            }
                                        }
                                        if !filteredUpcomingTasks.isEmpty {
                                            SectionHeader(title: "Upcoming")
                                            ForEach(filteredUpcomingTasks, id: \.id) { task in
                                                TaskRowView(task: task) { toggleTaskCompletion(task) }
                                                    .onTapGesture { taskToEdit = task; showingTaskEdit = true }
                                                    .contextMenu {
                                                        Button { taskToEdit = task; showingTaskEdit = true } label: { Label("Edit", systemImage: "pencil") }
                                                        Button(role: .destructive) { deleteTask(task) } label: { Label("Delete", systemImage: "trash") }
                                                    }
                                                    .padding(.horizontal, 16)
                                            }
                                        }
                                        if !filteredCompletedTasks.isEmpty {
                                            SectionHeader(title: "Completed", dimmed: true)
                                            ForEach(filteredCompletedTasks, id: \.id) { task in
                                                TaskRowView(task: task) { toggleTaskCompletion(task) }
                                                    .opacity(0.7)
                                                    .onTapGesture { taskToEdit = task; showingTaskEdit = true }
                                                    .contextMenu {
                                                        Button { taskToEdit = task; showingTaskEdit = true } label: { Label("Edit", systemImage: "pencil") }
                                                        Button(role: .destructive) { deleteTask(task) } label: { Label("Delete", systemImage: "trash") }
                                                    }
                                                    .padding(.horizontal, 16)
                                            }
                                        }
                                    }
                                    .padding(.vertical, 4)
                                }

                                // Tips Card
                                SidebarCard {
                                    VStack(alignment: .leading, spacing: 10) {
                                        Text("Tips")
                                            .font(.subheadline).bold()
                                            .foregroundColor(.white)
                                        HintRow(icon: "calendar", text: "Set due dates to plan ahead")
                                        HintRow(icon: "flag.fill", text: "Use priorities to focus")
                                        HintRow(icon: "checkmark.circle", text: "Track progress easily")
                                    }
                                }
                            }
                            .padding(.horizontal, 12)
                            .padding(.bottom, 12)
                        }
                    }
                    .frame(width: 300)
                    .background(Color(hex: "#252525"))
                    
                    // Main Content Area (empty for now, like Notes page)
                    Rectangle()
                        .fill(Color(hex: "#1a1a1a"))
                        .frame(maxWidth: .infinity)
                }
                
                
            }
            .navigationTitle("Tasks")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        withAnimation(DesignConstants.springAnimation) {
                            showingTaskCreation = true
                        }
                    } label: {
                        Label("Add Task", systemImage: "plus.circle.fill")
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(hex: "#F59E0B"), Color(hex: "#FB923C")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
                    .buttonStyle(ScaleButtonStyle())
                }
            }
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
        VStack(spacing: 32) {
            Image(systemName: "checklist")
                .font(.system(size: 80))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(hex: "#F59E0B"), Color(hex: "#FB923C")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            VStack(spacing: 12) {
                Text("No Tasks Yet")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("Create your first task to get started")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            Button {
                withAnimation(DesignConstants.springAnimation) {
                    showingTaskCreation = true
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "plus")
                        .font(.title3)
                    Text("Create Task")
                        .fontWeight(.semibold)
                }
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(
                        colors: [Color(hex: "#F59E0B"), Color(hex: "#FB923C")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(14)
                .shadow(color: Color(hex: "#F59E0B").opacity(0.3), radius: 12, x: 0, y: 4)
            }
            .buttonStyle(ScaleButtonStyle())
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
    @State private var isHovered = false
    
    private var priorityColor: Color {
        switch task.priority {
        case 3: return .modernRed
        case 2: return .modernOrange
        default: return .modernGreen
        }
    }
    
    private var priorityText: String {
        switch task.priority {
        case 3: return "High"
        case 2: return "Medium"
        default: return "Low"
        }
    }
    
    private var isOverdue: Bool {
        guard let dueDate = task.dueDate, !task.isCompleted else { return false }
        return dueDate < Date()
    }
    
    var body: some View {
        HStack(spacing: 0) {
            // Priority indicator stripe
            LinearGradient(
                colors: [priorityColor, priorityColor.opacity(0.7)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(width: 4)
            .cornerRadius(2)
            
            HStack(spacing: 12) {
                // Checkbox with animation
                Button(action: {
                    withAnimation(DesignConstants.springAnimation) {
                        onToggle()
                    }
                }) {
                    Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                        .font(.title2)
                        .foregroundStyle(
                            task.isCompleted ?
                            LinearGradient(
                                colors: [.modernGreen, .modernGreen.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ) :
                            LinearGradient(
                                colors: [Color.white.opacity(0.5), Color.white.opacity(0.3)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                .buttonStyle(ScaleButtonStyle())
                
                VStack(alignment: .leading, spacing: 6) {
                    // Task Title
                    Text(task.title ?? "Untitled Task")
                        .font(.headline)
                        .foregroundColor(.white.opacity(task.isCompleted ? 0.5 : 0.9))
                        .strikethrough(task.isCompleted)
                    
                    // Due Date and indicators
                    HStack(spacing: 6) {
                        if let dueDate = task.dueDate {
                            HStack(spacing: 4) {
                                Image(systemName: isOverdue ? "exclamationmark.triangle.fill" : "calendar")
                                    .font(.caption2)
                                    .foregroundColor(isOverdue ? .modernRed : .white.opacity(0.6))
                                
                                Text(dueDate, style: .date)
                                    .font(.caption)
                                    .foregroundColor(isOverdue ? .modernRed : .white.opacity(0.7))
                            }
                        }
                    }
                    
                    // Priority and Category badges
                    HStack(spacing: 8) {
                        if !task.isCompleted {
                            HStack(spacing: 4) {
                                Circle()
                                    .fill(priorityColor)
                                    .frame(width: 6, height: 6)
                                Text(priorityText)
                                    .font(.caption2)
                                    .foregroundColor(priorityColor)
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(priorityColor.opacity(0.15))
                            .cornerRadius(8)
                        }
                        
                        if let category = task.category {
                            HStack(spacing: 4) {
                                Image(systemName: "tag.fill")
                                    .font(.caption2)
                                Text(category)
                                    .font(.caption2)
                            }
                            .foregroundColor(.modernBlue)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.modernBlue.opacity(0.15))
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

// MARK: - Modern Task Search Bar

struct ModernTaskSearchBar: View {
    @Binding var text: String
    @State private var isFocused = false
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.body)
                .foregroundColor(isFocused ? .modernGreen : .white.opacity(0.5))
            
            TextField("Search tasks...", text: $text)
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
                        .stroke(isFocused ? Color.modernGreen.opacity(0.5) : Color.white.opacity(0.15), lineWidth: isFocused ? 2 : 1)
                )
        )
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        .animation(DesignConstants.easeInOutAnimation, value: isFocused)
    }
}

// MARK: - Sidebar Helpers

@ViewBuilder
private func SectionHeader(title: String, dimmed: Bool = false) -> some View {
    Text(title)
        .font(.title3)
        .fontWeight(.bold)
        .foregroundColor(dimmed ? .white.opacity(0.7) : .white)
        .padding(.horizontal, 16)
        .padding(.top, 8)
}

struct SidebarCard<Content: View>: View {
    let content: () -> Content
    init(@ViewBuilder content: @escaping () -> Content) { self.content = content }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            content()
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.08), Color.white.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.15), radius: 6, x: 0, y: 2)
    }
}

struct HintRow: View {
    let icon: String
    let text: String
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
                .frame(width: 18)
            Text(text)
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
        }
    }
}

#Preview {
    TasksListView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

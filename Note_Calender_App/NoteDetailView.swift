//
//  NoteDetailView.swift
//  Note_Calender_App
//
//  Created by Soham Mahesh Naik on 06/10/25.
//

import SwiftUI
import CoreData

/// Detailed view for displaying and editing a note
struct NoteDetailView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var coreDataManager = CoreDataManager.shared
    
    let note: Note
    @State private var isEditing = false
    @State private var editedTitle: String = ""
    @State private var editedContent: String = ""
    @State private var editedTags: String = ""
    @State private var isPinned: Bool = false
    
    // Validation
    private var isSaveEnabled: Bool {
        !editedContent.isEmpty && editedContent.count <= 10000
    }
    
    private var characterCount: Int {
        editedContent.count
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if isEditing {
                    editingView
                } else {
                    displayView
                }
            }
            .padding()
        }
        .navigationTitle(note.title ?? "Note")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
            #if os(iOS)
            ToolbarItem(placement: .navigationBarLeading) {
                if isEditing {
                    Button("Cancel") {
                        cancelEditing()
                    }
                } else {
                    Button(action: togglePin) {
                        Image(systemName: isPinned ? "pin.fill" : "pin")
                            .foregroundColor(isPinned ? .orange : .primary)
                    }
                }
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                if isEditing {
                    Button("Save") {
                        saveChanges()
                    }
                    .disabled(!isSaveEnabled)
                } else {
                    Button("Edit") {
                        startEditing()
                    }
                }
            }
            #else
            ToolbarItem(placement: .cancellationAction) {
                if isEditing {
                    Button("Cancel") {
                        cancelEditing()
                    }
                }
            }
            
            ToolbarItem(placement: .primaryAction) {
                if isEditing {
                    Button("Save") {
                        saveChanges()
                    }
                    .disabled(!isSaveEnabled)
                } else {
                    Menu {
                        Button("Edit") {
                            startEditing()
                        }
                        Button(action: togglePin) {
                            Label(isPinned ? "Unpin" : "Pin", systemImage: isPinned ? "pin.slash" : "pin")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            #endif
        }
        .onAppear {
            setupInitialValues()
        }
        .errorAlert(errorItem: $coreDataManager.lastError)
    }
    
    private var displayView: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Title
            if let title = note.title, !title.isEmpty {
                Text(title)
                    .font(.title2)
                    .fontWeight(.bold)
            }
            
            // Content
            Text(note.content ?? "")
                .font(.body)
            
            // Metadata
            VStack(alignment: .leading, spacing: 8) {
                if let tags = note.tags, !tags.isEmpty {
                    Text("Tags: \(tags)")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
                
                Text("Created: \(note.createdDate ?? Date(), style: .date)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("Modified: \(note.modifiedDate ?? Date(), style: .date)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private var editingView: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Title
            VStack(alignment: .leading, spacing: 4) {
                Text("Title (Optional)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                TextField("Enter title...", text: $editedTitle)
                    .font(.title2)
                    .fontWeight(.bold)
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
                
                if !editedTitle.isEmpty && editedTitle.count > 100 {
                    Text("Title should be 100 characters or less")
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }
            
            // Content
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Content")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("\(characterCount) / 10,000")
                        .font(.caption)
                        .foregroundColor(characterCount > 10000 ? .red : .secondary)
                }
                
                TextEditor(text: $editedContent)
                    .frame(minHeight: 200)
                    .padding(8)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
                
                if editedContent.isEmpty {
                    Text("Content cannot be empty")
                        .font(.caption)
                        .foregroundColor(.red)
                } else if characterCount > 10000 {
                    Text("Content exceeds maximum length")
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }
            
            // Tags
            VStack(alignment: .leading, spacing: 4) {
                Text("Tags (comma-separated)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                TextField("work, personal, ideas...", text: $editedTags)
                    .font(.body)
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
            }
            
            // Pin toggle
            HStack {
                Text("Pin this note")
                    .font(.body)
                Spacer()
                Toggle("", isOn: $isPinned)
                    .toggleStyle(SwitchToggleStyle())
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(8)
        }
    }
    
    private func setupInitialValues() {
        editedTitle = note.title ?? ""
        editedContent = note.content ?? ""
        editedTags = note.tags ?? ""
        isPinned = note.isPinned
    }
    
    private func startEditing() {
        isEditing = true
    }
    
    private func cancelEditing() {
        // Revert changes
        setupInitialValues()
        isEditing = false
    }
    
    private func saveChanges() {
        guard isSaveEnabled else { return }
        
        coreDataManager.updateNote(
            note,
            title: editedTitle.isEmpty ? nil : editedTitle,
            content: editedContent,
            isPinned: isPinned,
            tags: editedTags.isEmpty ? nil : editedTags
        )
        isEditing = false
    }
    
    private func togglePin() {
        isPinned.toggle()
        coreDataManager.updateNote(
            note,
            title: note.title,
            content: note.content ?? "",
            isPinned: isPinned,
            tags: note.tags
        )
    }
}

#Preview {
    NavigationView {
        NoteDetailView(note: Note())
    }
    .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

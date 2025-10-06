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
            ToolbarItem(placement: .navigationBarTrailing) {
                if isEditing {
                    Button("Save") {
                        saveChanges()
                    }
                } else {
                    Button("Edit") {
                        startEditing()
                    }
                }
            }
            #else
            ToolbarItem(placement: .primaryAction) {
                if isEditing {
                    Button("Save") {
                        saveChanges()
                    }
                } else {
                    Button("Edit") {
                        startEditing()
                    }
                }
            }
            #endif
        }
        .onAppear {
            setupInitialValues()
        }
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
            TextField("Note Title", text: $editedTitle)
                .font(.title2)
                .fontWeight(.bold)
            
            TextField("Note Content", text: $editedContent, axis: .vertical)
                .lineLimit(10...20)
            
            TextField("Tags (comma-separated)", text: $editedTags)
                .font(.caption)
        }
    }
    
    private func setupInitialValues() {
        editedTitle = note.title ?? ""
        editedContent = note.content ?? ""
        editedTags = note.tags ?? ""
    }
    
    private func startEditing() {
        isEditing = true
    }
    
    private func saveChanges() {
        coreDataManager.updateNote(
            note,
            title: editedTitle.isEmpty ? nil : editedTitle,
            content: editedContent,
            tags: editedTags.isEmpty ? nil : editedTags
        )
        isEditing = false
    }
}

#Preview {
    NavigationView {
        NoteDetailView(note: Note())
    }
    .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

//
//  NoteCreationView.swift
//  Note_Calender_App
//
//  Created by Soham Mahesh Naik on 06/10/25.
//

import SwiftUI
import CoreData

/// View for creating and editing notes
struct NoteCreationView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var coreDataManager = CoreDataManager.shared
    
    let noteToEdit: Note?
    
    @State private var title = ""
    @State private var content = ""
    @State private var associatedDate = Date()
    @State private var hasAssociatedDate = false
    @State private var tags = ""
    @State private var isPinned = false
    
    init(noteToEdit: Note? = nil) {
        self.noteToEdit = noteToEdit
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Note Details") {
                    TextField("Note Title (Optional)", text: $title)
                    
                    Toggle("Pin Note", isOn: $isPinned)
                    
                    Toggle("Associate with Date", isOn: $hasAssociatedDate)
                    
                    if hasAssociatedDate {
                        DatePicker("Date", selection: $associatedDate)
                    }
                }
                
                Section("Content") {
                    TextField("Write your note...", text: $content, axis: .vertical)
                        .lineLimit(5...15)
                }
                
                Section("Tags") {
                    TextField("Tags (comma-separated)", text: $tags)
                }
            }
            .navigationTitle(noteToEdit == nil ? "New Note" : "Edit Note")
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
                        saveNote()
                    }
                    .disabled(content.isEmpty)
                }
                #else
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveNote()
                    }
                    .disabled(content.isEmpty)
                }
                #endif
            }
        }
        #if os(iOS)
        .presentationDetents([.large, .medium])
        .presentationDragIndicator(.visible)
        #else
        .frame(minWidth: 600, minHeight: 540)
        #endif
        .onAppear {
            if let note = noteToEdit {
                loadNoteData(note)
            }
        }
        .errorAlert(errorItem: $coreDataManager.lastError)
    }
    
    private func loadNoteData(_ note: Note) {
        title = note.title ?? ""
        content = note.content ?? ""
        hasAssociatedDate = note.associatedDate != nil
        if let date = note.associatedDate {
            associatedDate = date
        }
        tags = note.tags ?? ""
        isPinned = note.isPinned
    }
    
    private func saveNote() {
        if let note = noteToEdit {
            // Update existing note
            coreDataManager.updateNote(
                note,
                title: title.isEmpty ? nil : title,
                content: content,
                associatedDate: hasAssociatedDate ? associatedDate : nil,
                isPinned: isPinned,
                tags: tags.isEmpty ? nil : tags
            )
        } else {
            // Create new note
            _ = coreDataManager.createNote(
                title: title.isEmpty ? nil : title,
                content: content,
                associatedDate: hasAssociatedDate ? associatedDate : nil,
                isPinned: isPinned,
                tags: tags.isEmpty ? nil : tags
            )
        }
        
        dismiss()
    }
}

#Preview {
    NoteCreationView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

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
                        
                        Text(noteToEdit == nil ? "New Note" : "Edit Note")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Button("Save") { saveNote() }
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.gray : Color(hex: "#F59E0B"))
                            .cornerRadius(8)
                            .disabled(content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color.white.opacity(0.05))
                    
                    ScrollView {
                        VStack(spacing: 32) {
                        // Note Details Section
                        ModernFormSection(title: "Note Details", icon: "note.text", gradientColors: [Color(hex: "#F59E0B"), Color(hex: "#FB923C")]) {
                            VStack(spacing: 20) {
                                ModernTextField(title: "Note Title (Optional)", text: $title, placeholder: "Enter note title...")
                                
                                ModernToggle(title: "Pin Note", isOn: $isPinned, icon: "pin.fill")
                                
                                ModernToggle(title: "Associate with Date", isOn: $hasAssociatedDate, icon: "calendar")
                                
                                if hasAssociatedDate {
                                    ModernDatePicker(title: "Date", selection: $associatedDate, icon: "calendar.badge.clock")
                                }
                            }
                        }
                        
                        // Content Section
                        ModernFormSection(title: "Content", icon: "doc.text", gradientColors: [Color(hex: "#F59E0B"), Color(hex: "#FB923C")]) {
                            VStack(spacing: 16) {
                                ModernTextEditor(title: "Write your note...", text: $content, placeholder: "Start writing your thoughts, ideas, or any important information...")
                            }
                        }
                        
                        // Tags Section
                        ModernFormSection(title: "Tags", icon: "tag.fill", gradientColors: [Color(hex: "#F59E0B"), Color(hex: "#FB923C")]) {
                            VStack(spacing: 16) {
                                ModernTextField(title: "Tags (comma-separated)", text: $tags, placeholder: "e.g., work, personal, ideas, meeting...")
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.vertical, 32)
                    }
                }
            }
        }
            .navigationTitle(noteToEdit == nil ? "New Note" : "Edit Note")
            .navigationBarBackButtonHidden(true)
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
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

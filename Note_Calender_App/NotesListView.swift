//
//  NotesListView.swift
//  Note_Calender_App
//
//  Created by Soham Mahesh Naik on 06/10/25.
//

import SwiftUI
import CoreData

/// View displaying all notes with search and creation capabilities
struct NotesListView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var coreDataManager = CoreDataManager.shared
    
    @State private var searchText = ""
    @State private var showingNoteCreation = false
    @State private var notes: [Note] = []
    @State private var isLoading = false
    
    var filteredNotes: [Note] {
        if searchText.isEmpty {
            return notes
        } else {
            return coreDataManager.searchNotes(query: searchText)
        }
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
                    // Search Bar
                    ModernSearchBar(text: $searchText, placeholder: "Search notes...")
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                    
                    // Notes List
                    if isLoading {
                        ProgressView()
                            .controlSize(.large)
                            .tint(.modernBlue)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else if filteredNotes.isEmpty {
                        emptyStateView
                    } else {
                        ScrollView {
                            VStack(spacing: 12) {
                                ForEach(filteredNotes, id: \.id) { note in
                                    NavigationLink(destination: NoteDetailView(note: note)) {
                                        ModernNoteCard(note: note)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                    .contextMenu {
                                        Button {
                                            togglePin(note)
                                        } label: {
                                            Label(note.isPinned ? "Unpin" : "Pin", 
                                                  systemImage: note.isPinned ? "pin.slash" : "pin")
                                        }
                                        
                                        Button(role: .destructive) {
                                            deleteNote(note)
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                }
                            }
                            .padding(.vertical, 16)
                        }
                    }
                }
            }
            .navigationTitle("Notes")
            .toolbar {
                #if os(iOS)
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        withAnimation(DesignConstants.springAnimation) {
                            showingNoteCreation = true
                        }
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundColor(.modernYellow)
                    }
                    .buttonStyle(ScaleButtonStyle())
                }
                #else
                ToolbarItem(placement: .primaryAction) {
                    Button(action: {
                        withAnimation(DesignConstants.springAnimation) {
                            showingNoteCreation = true
                        }
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundColor(.modernYellow)
                    }
                    .buttonStyle(ScaleButtonStyle())
                }
                #endif
            }
            .sheet(isPresented: $showingNoteCreation) {
                NoteCreationView()
            }
        }
        .onAppear {
            loadNotes()
        }
        .refreshable {
            loadNotes()
        }
        .errorAlert(errorItem: $coreDataManager.lastError)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 32) {
            Image(systemName: "note.text.badge.plus")
                .font(.system(size: 70))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.modernYellow, .modernYellow.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            VStack(spacing: 12) {
                Text("No Notes Yet")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("Create your first note to get started")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
            }
            
            Button {
                withAnimation(DesignConstants.springAnimation) {
                    showingNoteCreation = true
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                    Text("Create Note")
                        .fontWeight(.semibold)
                }
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(
                        colors: [.modernYellow, .modernYellow.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(14)
                .shadow(color: .modernYellow.opacity(0.3), radius: 12, x: 0, y: 4)
            }
            .buttonStyle(ScaleButtonStyle())
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.vertical, 40)
    }
    
    private func loadNotes() {
        isLoading = true
        notes = coreDataManager.fetchAllNotes()
        isLoading = false
    }
    
    private func deleteNotes(offsets: IndexSet) {
        withAnimation {
            offsets.forEach { index in
                let note = filteredNotes[index]
                coreDataManager.deleteObject(note)
            }
            loadNotes()
        }
    }
    
    private func deleteNote(_ note: Note) {
        withAnimation {
            coreDataManager.deleteObject(note)
            loadNotes()
        }
    }
    
    private func togglePin(_ note: Note) {
        withAnimation {
            coreDataManager.updateNote(
                note,
                title: note.title,
                content: note.content ?? "",
                isPinned: !note.isPinned,
                tags: note.tags
            )
            loadNotes()
        }
    }
}

// MARK: - Note Row View

struct NoteRowView: View {
    let note: Note
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(note.title ?? "Untitled Note")
                    .font(.headline)
                    .lineLimit(1)
                
                Spacer()
                
                if note.isPinned {
                    Image(systemName: "pin.fill")
                        .foregroundColor(.orange)
                        .font(.caption)
                }
            }
            
            Text(note.content ?? "")
                .font(.body)
                .foregroundColor(.secondary)
                .lineLimit(2)
            
            HStack {
                Text(note.modifiedDate ?? Date(), style: .relative)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                if let tags = note.tags, !tags.isEmpty {
                    Text(tags)
                        .font(.caption)
                        .foregroundColor(.blue)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(4)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Search Bar

struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("Search notes...", text: $text)
                .textFieldStyle(PlainTextFieldStyle())
            
            if !text.isEmpty {
                Button("Clear") {
                    text = ""
                }
                .font(.caption)
                .foregroundColor(.blue)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(10)
    }
}

#Preview {
    NotesListView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

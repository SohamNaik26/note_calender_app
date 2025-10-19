//
//  ModernNoteCard.swift
//  Note_Calender_App
//
//  Modern card design for notes list
//

import SwiftUI

struct ModernNoteCard: View {
    let note: Note
    @State private var isHovered = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header with title and pin indicator
            HStack {
                Text(note.title ?? "Untitled Note")
                    .font(.headline)
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                Spacer()
                
                if note.isPinned {
                    Image(systemName: "pin.fill")
                        .foregroundColor(.modernOrange)
                        .font(.caption)
                }
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.3))
            }
            
            // Note content preview
            Text(note.content ?? "")
                .font(.body)
                .foregroundColor(.white.opacity(0.7))
                .lineLimit(2)
            
            // Footer with date and tags
            HStack {
                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.5))
                    
                    Text(note.modifiedDate ?? Date(), style: .relative)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }
                
                Spacer()
                
                if let tags = note.tags, !tags.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: "tag.fill")
                            .font(.caption2)
                        Text(tags)
                            .font(.caption2)
                    }
                    .foregroundColor(.modernYellow)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.modernYellow.opacity(0.15))
                    .cornerRadius(8)
                }
            }
        }
        .padding(16)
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

struct ModernSearchBar: View {
    @Binding var text: String
    var placeholder: String
    @State private var isFocused = false
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.body)
                .foregroundColor(isFocused ? .modernYellow : .white.opacity(0.5))
            
            TextField(placeholder, text: $text)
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
                        .stroke(isFocused ? Color.modernYellow.opacity(0.5) : Color.white.opacity(0.15), lineWidth: isFocused ? 2 : 1)
                )
        )
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        .animation(DesignConstants.easeInOutAnimation, value: isFocused)
    }
}


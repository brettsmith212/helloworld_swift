//
//  NotesListView.swift
//  HelloWorld
//

import SwiftUI
import SwiftData

struct NotesListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Note.updatedAt, order: .reverse) private var notes: [Note]
    @State private var showingNewNote = false
    
    var body: some View {
        NavigationStack {
            Group {
                if notes.isEmpty {
                    emptyStateView
                } else {
                    notesList
                }
            }
            .navigationTitle("Field Notes")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingNewNote = true
                        HapticManager.shared.impact(.light)
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Add new note")
                }
            }
            .sheet(isPresented: $showingNewNote) {
                NoteDetailView()
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "note.text")
                .font(.system(size: 64))
                .foregroundStyle(.secondary)
            
            Text("No Notes Yet")
                .font(.title2)
                .fontWeight(.medium)
            
            Text("Tap the + button to create your first field note")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            
            Button("Create First Note") {
                showingNewNote = true
                HapticManager.shared.impact(.light)
            }
            .buttonStyle(.borderedProminent)
            .padding(.top)
        }
        .padding()
    }
    
    private var notesList: some View {
        List {
            ForEach(notes) { note in
                NavigationLink {
                    NoteDetailView(note: note)
                } label: {
                    NoteRowView(note: note)
                }
            }
            .onDelete(perform: deleteNotes)
        }
    }
    
    private func deleteNotes(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(notes[index])
            }
            HapticManager.shared.notification(.warning)
        }
    }
}

struct NoteRowView: View {
    let note: Note
    @State private var showingShareSheet = false
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(note.title.isEmpty ? "Untitled Note" : note.title)
                    .font(.headline)
                    .lineLimit(1)
                
                if !note.content.isEmpty {
                    Text(note.content)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                
                HStack(spacing: 12) {
                    if note.hasLocation {
                        Label(note.locationName ?? "Location", systemImage: "location")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    if note.photoData != nil {
                        Label("Photo", systemImage: "photo")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    if note.isReminderActive {
                        Label("Reminder", systemImage: "bell")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    Spacer()
                    
                    Text(note.updatedAt, style: .relative)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
            
            if let photoData = note.photoData,
               let uiImage = UIImage(data: photoData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 60, height: 60)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
        .padding(.vertical, 4)
        .swipeActions(edge: .trailing) {
            Button {
                showingShareSheet = true
                HapticManager.shared.selection()
            } label: {
                Label("Share", systemImage: "square.and.arrow.up")
            }
            .tint(.blue)
        }
        .sheet(isPresented: $showingShareSheet) {
            ShareSheet(items: note.shareContent())
        }
    }
}

#Preview {
    NotesListView()
        .modelContainer(for: Note.self, inMemory: true)
}

//
//  NoteDetailView.swift
//  HelloWorld
//

import SwiftUI
import SwiftData
import PhotosUI

struct NoteDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    let note: Note?
    
    @State private var title = ""
    @State private var content = ""
    @State private var showingImagePicker = false
    @State private var showingLocationPicker = false
    @State private var showingDatePicker = false
    @State private var reminderDate = Date()
    @State private var isReminderEnabled = false
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var photoData: Data?
    @State private var showingShareSheet = false
    
    private var isEditing: Bool { note != nil }
    
    init(note: Note? = nil) {
        self.note = note
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Note Details") {
                    TextField("Title", text: $title)
                        .font(.headline)
                    
                    TextField("What did you observe?", text: $content, axis: .vertical)
                        .lineLimit(5...10)
                }
                
                Section("Photo") {
                    HStack {
                        if let photoData, let uiImage = UIImage(data: photoData) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 80, height: 80)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            
                            Spacer()
                            
                            Button("Change Photo") {
                                showingImagePicker = true
                            }
                            .buttonStyle(.bordered)
                        } else {
                            VStack {
                                Image(systemName: "camera")
                                    .font(.title2)
                                    .foregroundStyle(.secondary)
                                Text("Add Photo")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(width: 80, height: 80)
                            .background(.gray.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .onTapGesture {
                                showingImagePicker = true
                            }
                            
                            Spacer()
                            
                            PhotosPicker("Select Photo", selection: $selectedPhoto, matching: .images)
                                .buttonStyle(.bordered)
                        }
                    }
                }
                
                Section("Location") {
                    if note?.hasLocation == true {
                        HStack {
                            Image(systemName: "location")
                                .foregroundStyle(.blue)
                            Text(note?.locationName ?? "Current Location")
                            Spacer()
                            Button("View Map") {
                                showingLocationPicker = true
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                        }
                    } else {
                        Button {
                            showingLocationPicker = true
                        } label: {
                            HStack {
                                Image(systemName: "location")
                                Text("Add Current Location")
                                Spacer()
                            }
                        }
                    }
                }
                
                Section("Reminder") {
                    Toggle("Set Reminder", isOn: $isReminderEnabled)
                    
                    if isReminderEnabled {
                        DatePicker("Reminder Time", selection: $reminderDate)
                            .datePickerStyle(.compact)
                    }
                }
            }
            .navigationTitle(isEditing ? "Edit Note" : "New Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveNote()
                    }
                    .fontWeight(.semibold)
                }
                
                if isEditing {
                    ToolbarItem(placement: .primaryAction) {
                        Button {
                            showingShareSheet = true
                            HapticManager.shared.selection()
                        } label: {
                            Image(systemName: "square.and.arrow.up")
                        }
                    }
                }
            }
            .photosPicker(isPresented: $showingImagePicker, selection: $selectedPhoto, matching: .images)
            .sheet(isPresented: $showingLocationPicker) {
                LocationPickerView(note: note)
            }
            .sheet(isPresented: $showingShareSheet) {
                if let note = note {
                    ShareSheet(items: note.shareContent())
                }
            }
        }
        .onAppear {
            loadNoteData()
        }
        .onChange(of: selectedPhoto) { _, newValue in
            Task {
                if let data = try? await newValue?.loadTransferable(type: Data.self) {
                    photoData = data
                }
            }
        }
    }
    
    private func loadNoteData() {
        guard let note else { return }
        
        title = note.title
        content = note.content
        photoData = note.photoData
        isReminderEnabled = note.isReminderActive
        reminderDate = note.reminderDate ?? Date()
    }
    
    private func saveNote() {
        let noteToSave: Note
        
        if let existingNote = note {
            noteToSave = existingNote
        } else {
            noteToSave = Note()
            modelContext.insert(noteToSave)
        }
        
        noteToSave.title = title
        noteToSave.content = content
        noteToSave.setPhoto(photoData)
        
        if isReminderEnabled {
            noteToSave.setReminder(date: reminderDate)
            
            // Schedule notification
            Task {
                await NotificationManager.shared.scheduleNotification(for: noteToSave)
            }
        } else {
            noteToSave.setReminder(date: nil)
            NotificationManager.shared.cancelNotification(for: noteToSave)
        }
        
        // Haptic feedback
        HapticManager.shared.notification(.success)
        
        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    NoteDetailView()
        .modelContainer(for: Note.self, inMemory: true)
}

//
//  CameraView.swift
//  HelloWorld
//

import SwiftUI
import UIKit
import PhotosUI

struct CameraView: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) private var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .camera
        picker.allowsEditing = true
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraView
        
        init(_ parent: CameraView) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.editedImage] as? UIImage {
                parent.image = image
            } else if let image = info[.originalImage] as? UIImage {
                parent.image = image
            }
            
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

struct PhotoCaptureView: View {
    @Binding var photoData: Data?
    @State private var showingCamera = false
    @State private var showingPhotoPicker = false
    @State private var capturedImage: UIImage?
    @State private var selectedPhoto: PhotosPickerItem?
    
    var body: some View {
        VStack(spacing: 16) {
            if let photoData, let uiImage = UIImage(data: photoData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxHeight: 300)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                
                HStack(spacing: 16) {
                    Button("Retake") {
                        showingCamera = true
                    }
                    .buttonStyle(.bordered)
                    
                    Button("Choose Different") {
                        showingPhotoPicker = true
                    }
                    .buttonStyle(.bordered)
                    
                    Button("Remove", role: .destructive) {
                        self.photoData = nil
                    }
                    .buttonStyle(.bordered)
                }
            } else {
                VStack(spacing: 24) {
                    Image(systemName: "camera.viewfinder")
                        .font(.system(size: 60))
                        .foregroundStyle(.secondary)
                    
                    Text("Add a photo to your field note")
                        .font(.headline)
                        .multilineTextAlignment(.center)
                    
                    HStack(spacing: 16) {
                        Button {
                            showingCamera = true
                        } label: {
                            VStack {
                                Image(systemName: "camera")
                                    .font(.title2)
                                Text("Camera")
                                    .font(.caption)
                            }
                            .frame(width: 80, height: 80)
                        }
                        .buttonStyle(.bordered)
                        
                        Button {
                            showingPhotoPicker = true
                        } label: {
                            VStack {
                                Image(systemName: "photo.on.rectangle")
                                    .font(.title2)
                                Text("Library")
                                    .font(.caption)
                            }
                            .frame(width: 80, height: 80)
                        }
                        .buttonStyle(.bordered)
                    }
                }
                .padding()
            }
        }
        .sheet(isPresented: $showingCamera) {
            CameraView(image: $capturedImage)
        }
        .sheet(isPresented: $showingPhotoPicker) {
            PhotosPicker("Select Photo", selection: $selectedPhoto, matching: .images)
        }
        .onChange(of: capturedImage) { _, newImage in
            if let image = newImage {
                photoData = image.jpegData(compressionQuality: 0.8)
            }
        }
        .onChange(of: selectedPhoto) { _, newValue in
            Task {
                if let data = try? await newValue?.loadTransferable(type: Data.self) {
                    photoData = data
                }
            }
        }
    }
}

#Preview {
    PhotoCaptureView(photoData: .constant(nil))
}

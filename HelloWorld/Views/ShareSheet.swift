//
//  ShareSheet.swift
//  HelloWorld
//

import SwiftUI
import UIKit

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

extension Note {
    func shareContent() -> [Any] {
        var items: [Any] = []
        
        // Add text content
        var text = ""
        if !title.isEmpty {
            text += title + "\n\n"
        }
        if !content.isEmpty {
            text += content + "\n\n"
        }
        
        // Add location info
        if let locationName = locationName {
            text += "📍 \(locationName)\n"
        }
        
        // Add timestamp
        text += "📅 \(createdAt.formatted(date: .abbreviated, time: .shortened))"
        
        items.append(text)
        
        // Add photo if available
        if let photoData = photoData, let image = UIImage(data: photoData) {
            items.append(image)
        }
        
        return items
    }
}

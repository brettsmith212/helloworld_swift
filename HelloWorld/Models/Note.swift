//
//  Note.swift
//  HelloWorld
//

import Foundation
import SwiftData
import CoreLocation

@Model
final class Note {
    var id = UUID()
    var title: String = ""
    var content: String = ""
    var createdAt = Date()
    var updatedAt = Date()
    var reminderDate: Date?
    var isReminderActive: Bool = false
    
    // Photo data
    @Attribute(.externalStorage) var photoData: Data?
    
    // Location data
    var latitude: Double?
    var longitude: Double?
    var locationName: String?
    
    init(title: String = "", content: String = "") {
        self.title = title
        self.content = content
    }
    
    var hasLocation: Bool {
        latitude != nil && longitude != nil
    }
    
    var coordinate: CLLocationCoordinate2D? {
        guard let latitude, let longitude else { return nil }
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    func updateLocation(_ location: CLLocation, name: String? = nil) {
        latitude = location.coordinate.latitude
        longitude = location.coordinate.longitude
        locationName = name
        updatedAt = Date()
    }
    
    func setPhoto(_ data: Data?) {
        photoData = data
        updatedAt = Date()
    }
    
    func setReminder(date: Date?) {
        reminderDate = date
        isReminderActive = date != nil
        updatedAt = Date()
    }
}

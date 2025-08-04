//
//  NotificationManager.swift
//  HelloWorld
//

import Foundation
import UserNotifications
import SwiftUI

@MainActor
class NotificationManager: ObservableObject {
    static let shared = NotificationManager()
    
    @Published var authorizationStatus: UNAuthorizationStatus = .notDetermined
    
    private init() {
        Task {
            await checkAuthorizationStatus()
        }
    }
    
    func requestAuthorization() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(
                options: [.alert, .badge, .sound]
            )
            await checkAuthorizationStatus()
            return granted
        } catch {
            print("Notification authorization error: \(error)")
            return false
        }
    }
    
    func checkAuthorizationStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        authorizationStatus = settings.authorizationStatus
    }
    
    func scheduleNotification(for note: Note) async {
        guard let reminderDate = note.reminderDate,
              reminderDate > Date() else { return }
        
        // Request permission if needed
        if authorizationStatus == .notDetermined {
            let granted = await requestAuthorization()
            guard granted else { return }
        }
        
        guard authorizationStatus == .authorized else { return }
        
        // Remove existing notification for this note
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: [note.id.uuidString]
        )
        
        // Create notification content
        let content = UNMutableNotificationContent()
        content.title = "Field Note Reminder"
        content.body = note.title.isEmpty ? "Check your field note" : note.title
        content.sound = .default
        content.badge = 1
        
        // Add custom user info
        content.userInfo = [
            "noteId": note.id.uuidString,
            "noteTitle": note.title
        ]
        
        // Create trigger
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminderDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        
        // Create request
        let request = UNNotificationRequest(
            identifier: note.id.uuidString,
            content: content,
            trigger: trigger
        )
        
        do {
            try await UNUserNotificationCenter.current().add(request)
            print("Notification scheduled for \(reminderDate)")
        } catch {
            print("Failed to schedule notification: \(error)")
        }
    }
    
    func cancelNotification(for note: Note) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: [note.id.uuidString]
        )
    }
    
    func removeAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
    
    func getPendingNotifications() async -> [UNNotificationRequest] {
        return await UNUserNotificationCenter.current().pendingNotificationRequests()
    }
}

// MARK: - Haptic Feedback
class HapticManager {
    static let shared = HapticManager()
    
    private init() {}
    
    func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
    
    func notification(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(type)
    }
    
    func selection() {
        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
    }
}

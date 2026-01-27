//
//  NotificationService.swift
//  Nomad
//
//  Created by Sandesh on 26/01/26.
//

import UserNotifications

final class NotificationService {
        
    
    static let shared = NotificationService()
    
    func requestPermission() {
        UNUserNotificationCenter
            .current()
            .requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }
    
    func notifyRevisit() {
        let content = UNMutableNotificationContent()
        content.title = "Welcome back"
        content.body = "You've already been here before"
        content.sound = .default
        
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )
        UNUserNotificationCenter.current().add(request)

    }
}

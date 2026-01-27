//
//  RevisitDetector.swift
//  Nomad
//
//  Created by Sandesh on 26/01/26.
//

import Foundation
import CoreLocation

final class RevisitDetector {
    private let visitedLocationStore: VisitedLocationStore
    private let notificationService: NotificationService
    
    init(visitedLocationStore: VisitedLocationStore,
         notificationService: NotificationService = .shared) {
        self.visitedLocationStore = visitedLocationStore
        self.notificationService = notificationService
    }
    
    func handle(coordinate: CLLocationCoordinate2D) {
        if visitedLocationStore.hasVisited(coordinate) {
            notificationService.notifyRevisit()
        } else {
            visitedLocationStore.markVisited(coordinate)
        }
    }
    
    
    
}

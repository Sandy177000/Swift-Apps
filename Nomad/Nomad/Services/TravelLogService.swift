//
//  PhotoService.swift
//  Nomad
//
//  Created by Sandesh on 24/12/25.
//

import Foundation
import SwiftUI
import CoreLocation

class TravelLogService: ObservableObject {
    
    @Published var travelLogs: [TravelLog] = []
    
    func addLog(image: UIImage, location: CLLocation) {
        guard let data = image.jpegData(compressionQuality: 0.8) else { return }
    
        let log = TravelLog(
            id: UUID(),
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude,
            date: Date(),
            photoData: data
        )
        travelLogs.append(log)
    }
    
    func clearLogs() {
        travelLogs.removeAll()
    }
}



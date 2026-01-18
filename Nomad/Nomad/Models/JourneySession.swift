//
//  JourneySession.swift
//  Nomad
//
//  Created by Sandesh on 12/01/26.
//

import Foundation
import CoreLocation
import SwiftUI

struct JourneySession: Identifiable, Codable, Hashable {
    let id: UUID
    let startDate: Date
    let endDate: Date
    let route: [CodableCoordinate]
    let travelLogs: [TravelLog]
    static func == (lhs: JourneySession, rhs: JourneySession) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}


struct CodableCoordinate: Codable {
    
    let latitude: Double
    let longitude: Double
    
    
    init(_ coordinate: CLLocationCoordinate2D) {
        self.latitude = coordinate.latitude
        self.longitude = coordinate.longitude
    }
    
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

extension JourneySession {

    var coverImage: UIImage? {
        guard let data = travelLogs.first?.photoData else { return nil }
        return UIImage(data: data)
    }

    var durationText: String {
        let minutes = Int(endDate.timeIntervalSince(startDate) / 60)
        return minutes < 60 ? "\(minutes)m" : "\(minutes / 60)h"
    }
}

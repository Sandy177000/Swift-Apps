//
//  RouteStore.swift
//  Nomad
//
//  Created by Sandesh on 24/12/25.
//

import Foundation
import CoreLocation

class RouteService: ObservableObject {

    @Published var coordinates: [CodableCoordinate] = []

    func append(_ location: CLLocation) {
        guard let last = coordinates.last else {
            coordinates.append(CodableCoordinate(location.coordinate))
            return
        }

        let lastLocation = CLLocation(
            latitude: last.latitude,
            longitude: last.longitude
        )

        if location.distance(from: lastLocation) > 5 {
            coordinates.append(CodableCoordinate(location.coordinate))
        }
    }

    func reset() {
        coordinates.removeAll()
    }
}

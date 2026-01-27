//
//  VisitedLocationStore.swift
//  Nomad
//
//  Created by Sandesh on 26/01/26.
//

import Foundation
import CoreLocation



final class VisitedLocationStore: ObservableObject {
    
    @Published private(set) var visitedLocations: Set<LocationKey> = []
    
    
    func hasVisited(_ coordinate: CLLocationCoordinate2D) -> Bool{
        let key = LocationKey(coordinate: coordinate)
        return visitedLocations.contains(key)
    }
    
    func markVisited(_ coordinate: CLLocationCoordinate2D) {
        let key = LocationKey(coordinate: coordinate)
        visitedLocations.insert(key)
    }
    
    func reset() {
        visitedLocations.removeAll()
    }
    

}

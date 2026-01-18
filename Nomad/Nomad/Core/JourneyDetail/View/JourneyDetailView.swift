//
//  JourneyDetailView.swift
//  Nomad
//
//  Created by Sandesh on 16/01/26.
//

import Foundation
import SwiftUI
import MapKit

struct JourneyDetailView: View {
    let journey: JourneySession
    
    @State private var selectedPointAnnotation: PointAnnotation?
    
    var body: some View {
        RouteMapView(
            region: region,
            coordinates: journey.route.map(\.coordinate),
            pointAnnotations: annotations,
            selectedPointAnnotation: $selectedPointAnnotation
        )
        .sheet(item: $selectedPointAnnotation) { annotation in
            CarouselPreview(logs: annotation.logs)
        }
    }

    private var region: MKCoordinateRegion {
        MKCoordinateRegion(
            center: journey.route.first!.coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
        )
    }

    private var annotations: [PointAnnotation] {
        Dictionary(grouping: journey.travelLogs, by: \.locationKey)
            .map { PointAnnotation(logs: $0.value) }
    }
}

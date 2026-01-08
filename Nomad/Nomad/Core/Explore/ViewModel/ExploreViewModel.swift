//
//  ExploreViewModel.swift
//  Nomad
//
//  Created by Sandesh on 27/12/25.
//

import SwiftUI
import MapKit
import PhotosUI
import Combine


// This ViewModel is annotated with @MainActor to ensure all @Published
// state updates which are region changes, PhotoService mutations etc to
// occur on the main thread, which is required for SwiftUI UI updates.

@MainActor
class ExploreViewModel: ObservableObject {

    let locationManager: LocationManager
    let photoService: PhotoService
    
    @Published var region: MKCoordinateRegion
    @Published var recenterTriggered = false
    
    // didSet is like useEffect
    // here on change of startNavigation I want to start/stop locationTracking and routeStorage
    @Published var startNavigation: Bool = false {
          didSet {
              startNavigation ? startLocationTracking() : stopLocationTracking()
          }
    }
    
    @Published var pointAnnotations: [PointAnnotation] = []

    
    private var locationCancellable: AnyCancellable?
    
    private var cancellables = Set<AnyCancellable>()


    let routeService: RouteService

    init(
        locationManager: LocationManager,
        photoService: PhotoService
    ) {
       
        self.locationManager = locationManager
        self.photoService = photoService
        self.routeService = RouteService()

        self.region = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 37.334722, longitude: -122.008889),
            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
        )
        
        bindPhotos()
    }


    // on update of travel log
    // it will update point annotations
    // point annotations when updated help in triggering update in mapview
    private func bindPhotos() {
        photoService.$travelLogs
            .receive(on: DispatchQueue.main)
            .map { logs in
                Dictionary(grouping: logs) { $0.locationKey }
                    .map { PointAnnotation(logs: $0.value) }
            }
            .sink { [weak self] in self?.pointAnnotations = $0 }
            .store(in: &cancellables)
    }

    
    private func startLocationTracking() {
        locationCancellable = locationManager.$currentLocation
            .compactMap { $0 }
            .sink { [weak self] location in
                guard let self else { return }
                self.routeService.append(location)
                self.region.center = location.coordinate
            }
    }
    
    private func stopLocationTracking() {
        locationCancellable?.cancel()
        locationCancellable = nil
    }

    func recenter() {
        guard let location = locationManager.currentLocation else { return }
        region.center = location.coordinate
        recenterTriggered.toggle()
    }

    func addPhoto(_ image: UIImage) {
        guard let location = locationManager.currentLocation else { return }
        photoService.addPhoto(image: image, location: location)
    }

    func addPhoto(from item: PhotosPickerItem?) async {
        guard
            let data = try? await item?.loadTransferable(type: Data.self),
            let image = UIImage(data: data)
        else { return }

        addPhoto(image)
    }

}

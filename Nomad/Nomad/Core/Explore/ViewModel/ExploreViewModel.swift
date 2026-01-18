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
final class ExploreViewModel: ObservableObject {

    // MARK: - Dependencies (injected AFTER init)
    private var locationManager: LocationManager?
    private var travelLogService: TravelLogService?
    private var journeyStore: JourneyStore?

    // MARK: - Published UI State
    @Published var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 37.334722, longitude: -122.008889),
        span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
    )

    @Published var recenterTriggered = false

    @Published var startNavigation: Bool = false {
        didSet {
            startNavigation ? start() : stop()
        }
    }

    @Published var pointAnnotations: [PointAnnotation] = []

    // MARK: - Services
    let routeService = RouteService()

    // MARK: - Combine
    private var cancellables = Set<AnyCancellable>()
    private var locationCancellable: AnyCancellable?

    // MARK: - Init
    init() {}

    // MARK: - Configuration (called from View.onAppear)
    func configure(
        locationManager: LocationManager,
        travelLogService: TravelLogService,
        journeyStore: JourneyStore
    ) {
        // Prevent double configuration
        guard self.locationManager == nil else { return }

        self.locationManager = locationManager
        self.travelLogService = travelLogService
        self.journeyStore = journeyStore

        bindPhotos()
    }

    // MARK: - Bindings
    private func bindPhotos() {
        guard let travelLogService else { return }

        travelLogService.$travelLogs
            .receive(on: DispatchQueue.main)
            .map { logs in
                Dictionary(grouping: logs) { $0.locationKey }
                    .map { PointAnnotation(logs: $0.value) }
            }
            .sink { [weak self] annotations in
                self?.pointAnnotations = annotations
            }
            .store(in: &cancellables)
    }

    // MARK: - Navigation lifecycle
    private func start() {
        startLocationTracking()
    }
    
    func saveJourney() {
        guard
            let travelLogService,
            let journeyStore,
            !travelLogService.travelLogs.isEmpty
        else { return }

        let journey = JourneySession(
            id: UUID(),
            startDate: travelLogService.travelLogs.first!.date,
            endDate: Date(),
            route: routeService.coordinates,
            travelLogs: travelLogService.travelLogs
        )

        journeyStore.saveJourney(journey)

        // Reset for next journey
        resetCurrentJourney()
    }
    
    func discardJourney() {
        resetCurrentJourney()
    }

    private func stop() {
        stopLocationTracking()
    }
    
    private func resetCurrentJourney() {
        routeService.reset()
        travelLogService?.clearLogs()
        pointAnnotations.removeAll()
    }

    // MARK: - Location tracking
    private func startLocationTracking() {
        guard let locationManager else { return }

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

    // MARK: - UI Actions
    func recenter() {
        guard let location = locationManager?.currentLocation else { return }
        region.center = location.coordinate
        recenterTriggered.toggle()
    }

    func addPhoto(_ image: UIImage) {
        guard
            let locationManager,
            let travelLogService,
            let location = locationManager.currentLocation
        else { return }

        travelLogService.addLog(image: image, location: location)
    }

    func addPhoto(from item: PhotosPickerItem?) async {
        guard
            let item,
            let data = try? await item.loadTransferable(type: Data.self),
            let image = UIImage(data: data)
        else { return }

        addPhoto(image)
    }
    
    
}

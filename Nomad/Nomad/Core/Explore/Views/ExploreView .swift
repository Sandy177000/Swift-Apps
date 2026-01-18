//
//  ExploreVIew.swift
//  Nomad
//
//  Created by Sandesh on 25/12/25.
//

import SwiftUI
import MapKit
import PhotosUI
import UniformTypeIdentifiers

struct ExploreView: View {
    @EnvironmentObject private var locationManager: LocationManager
    @EnvironmentObject private var travelLogService: TravelLogService
    @EnvironmentObject private var journeyStore: JourneyStore

    @StateObject private var vm: ExploreViewModel = ExploreViewModel()


    @State private var selectedItem: PhotosPickerItem?
    @State private var showCamera: Bool = false
    @State private var selectedPointAnnotation: PointAnnotation?
    @State private var isFABExpanded = false
    @State private var showSaveAlert = false

    
    @Namespace private var navButtonNS
        
    var body: some View {
        ZStack{
            MapView
            ActionsView
            NavigationButton
            FloatingActionButton
        }
        .sheet(isPresented: $showCamera) {
            CameraView { image in
                handleImage(image: image)
            }
        }.onAppear {
            vm.configure(
                locationManager: locationManager,
                travelLogService: travelLogService,
                journeyStore: journeyStore
            )
        }.onChange(of: vm.startNavigation) { _, newValue in
            if !newValue {
                showSaveAlert = true
            }
        }
        .alert(isPresented: $showSaveAlert) {
            Alert(
                title: Text("Would you like to save this journey?"),
                primaryButton: .default(Text("Save")) {
                    vm.saveJourney()
                },
                secondaryButton: .destructive(Text("Discard")) {
                    vm.discardJourney()
                }
            )
        }
    }
    
    private func handleImage(image: UIImage) {
        if let location = locationManager.currentLocation {
            travelLogService.addLog(image: image, location: location)
        }
    }
    
    func handlePickedItem(_ item: PhotosPickerItem) async {
        guard let contentType = item.supportedContentTypes.first else { return }

        if contentType.conforms(to: .image) {
            await handleImage(item)
        } else if contentType.conforms(to: .movie) {
            await handleVideo(item)
        }
    }
}


extension ExploreView {
   
    private var mapCoordinates: [CLLocationCoordinate2D] {
        vm.routeService.coordinates.map {
            CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude)
        }
    }
    var MapView: some View {
        RouteMapView(
            region: vm.region,
            coordinates: mapCoordinates,
            polylineColor: UIColor.blue,
            polylinewidth: 4,
            pointAnnotations: vm.pointAnnotations,
            selectedPointAnnotation: $selectedPointAnnotation,
            recenterTriggered: vm.recenterTriggered
        )
        .sheet(item: $selectedPointAnnotation) { annotation in
            CarouselPreview(logs: annotation.logs)
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .padding(2)
    
    }
    
    var ActionsView: some View {
        VStack {
            Spacer()
            HStack {
                Spacer()
                Button(action: {
                    vm.recenter()
                }) {
                    Image(systemName: "scope")
                        .font(.title2)
                        .frame(width: 45, height: 45)
                        .foregroundStyle(Color.white)
                        
                }.background {
                    Circle()
                        .fill(Color.blue)
                        .shadow(radius: 1)
                }
            }
        }
        .padding(.trailing, 27)
        .padding(.bottom, vm.startNavigation ? 82: 15)
    }
    
    
    
    var FloatingActionButton: some View {
        FABView(
            isExpanded: $isFABExpanded,
            menuItems: [
                FABMenuItem(view: AnyView(
                    PhotosPicker(
                        selection: $selectedItem,
                        matching: .any(of: [.images, .videos])
                    ) {
                        Image(systemName: "photo")
                            .foregroundStyle(Color.white)
                    }
                )),
                FABMenuItem(view: AnyView(
                    Image(systemName: "camera")
                        .foregroundStyle(Color.white)
                        .onTapGesture {
                            showCamera.toggle()
                            isFABExpanded = false
                        }
                )),
            ]
        )
        .opacity(vm.startNavigation ? 1 : 0)
        .onChange(of: selectedItem) { _, newItem in
            isFABExpanded = false
            Task {
                await vm.addPhoto(from: newItem)
            }
        }
    }
    
    var NavigationButton: some View {
        VStack {
            Spacer()
            HStack {
                if vm.startNavigation {
                    Spacer()
                }

                Button {
                    withAnimation(.bouncy(duration: 0.4)) {
                        vm.startNavigation.toggle()
                    }
                } label: {
                    Group {
                        if vm.startNavigation {
                            Circle()
                                .fill(.blue)
                                .frame(width: 45, height: 45)
                                .overlay(
                                    Image(systemName: "stop.circle")
                                        .foregroundStyle(.white)
                                        .scaleEffect(1.2)
                                )
                        } else {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.blue)
                                .frame(width: 250, height: 50)
                                .overlay(
                                    HStack {
                                        Image(systemName: "restart.circle.fill")
                                            .rotationEffect(.degrees(180))
                                            .scaleEffect(1.5)
                                        Text("Start Nomading")
                                            .font(.headline)
                                    }
                                    .foregroundStyle(.white)
                                )
                        }
                    }
                    .matchedGeometryEffect(id: "navButton", in: navButtonNS)
                    
                    
                }

            }
            .padding(.horizontal, 28)
            .padding(.trailing, vm.startNavigation ? 0: 10)
            .padding(.bottom, vm.startNavigation ? 135 : 10)
        }
    }
    
}


#Preview {
    ExploreView()
        .environmentObject(LocationManager())
        .environmentObject(TravelLogService())
        .environmentObject(JourneyStore())
        
}

//
//  ExploreVIew.swift
//  Nomad
//
//  Created by Sandesh on 25/12/25.
//

import SwiftUI
import MapKit
import PhotosUI

struct ExploreView: View {
    @ObservedObject var vm: ExploreViewModel
    
    @State private var selectedItem: PhotosPickerItem?
    @State private var showCamera: Bool = false
    @State private var selectedPointAnnotation: PointAnnotation?
    @State private var isFABExpanded = false
    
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
        }
    }
    
    private func handleImage(image: UIImage) {
        if let location = vm.locationManager.currentLocation {
            vm.photoService.addPhoto(image: image, location: location)
        }
    }
}


extension ExploreView {
   
    var MapView: some View {
        RouteMapView(
            region: vm.region,
            coordinates: vm.routeService.coordinates,
            polylineColor: UIColor.blue,
            polylinewidth: 4,
            pointAnnotations: vm.pointAnnotations,
            selectedPointAnnotation: $selectedPointAnnotation,
            recenterTriggered: vm.recenterTriggered
        )
        .sheet(item: $selectedPointAnnotation) { annotation in
            CarouselPreview(logs: annotation.logs)
        }
    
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
        .padding(.bottom, 84)
    }
    
    var FloatingActionButton: some View {
        FABView(
            isExpanded: $isFABExpanded,
            menuItems: [
                FABMenuItem(view: AnyView(
                    PhotosPicker(selection: $selectedItem, matching: .images) {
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
                                    Image(systemName: "pause.fill")
                                        .foregroundStyle(.white)
                                        .scaleEffect(1.2)
                                )
                        } else {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.blue)
                                .frame(width: 300, height: 50)
                                .overlay(
                                    HStack {
                                        Image(systemName: "restart.circle.fill")
                                            .rotationEffect(.degrees(180))
                                            .scaleEffect(1.5)
                                        Text("Start Navigation")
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
            .padding(.bottom, vm.startNavigation ? 135 : 25)
        }
    }
    
}


#Preview {
    ExploreView(
        vm: ExploreViewModel(
            locationManager: LocationManager(),
            photoService: PhotoService()
        )
    )
}

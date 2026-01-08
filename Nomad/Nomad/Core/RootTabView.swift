//
//  RootTabView.swift
//  Nomad
//
//  Created by Sandesh on 25/12/25.
//

import SwiftUI


struct RootTabView: View {

    @EnvironmentObject var locationManager: LocationManager
    @EnvironmentObject var photoService: PhotoService
    @EnvironmentObject var authService: AuthService

    @StateObject private var exploreVM: ExploreViewModel

    init(
        locationManager: LocationManager,
        photoService: PhotoService
    ) {
        _exploreVM = StateObject(
            wrappedValue: ExploreViewModel(
                locationManager: locationManager,
                photoService: photoService
            )
        )
    }
    
    var body: some View {
        ZStack {
            TabView {
                ExploreView(vm: exploreVM)
                .tabItem {
                    Image(systemName: "map")
                    Text("Explore")
                }
                MemoriesView()
                    .tabItem {
                        Image(systemName: "memories")
                        Text("Memories")
                    }
                ProfileView()
                    .tabItem {
                        Image(systemName: "person.crop.circle.fill")
                        Text("Profile")
                    }
            }
        }
        
    }

}

#Preview {
    RootTabView(
        locationManager: LocationManager(),
        photoService: PhotoService()
    )
}

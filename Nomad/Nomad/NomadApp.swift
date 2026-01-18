//
//  NomadApp.swift
//  Nomad
//
//  Created by Sandesh on 23/12/25.
//

import SwiftUI

@main
struct NomadApp: App {
    @StateObject private var travelLogService = TravelLogService()
    @StateObject private var locationManager = LocationManager()
    @StateObject private var authService = AuthService()
    @StateObject private var journeyStore = JourneyStore()

    var body: some Scene {
        WindowGroup {
            if authService.isLoggedIn {
                RootTabView()
                .environmentObject(locationManager)
                .environmentObject(travelLogService)
                .environmentObject(journeyStore)
            } else {
                LoginView()
                    .environmentObject(authService)
            }
        }
    }
}

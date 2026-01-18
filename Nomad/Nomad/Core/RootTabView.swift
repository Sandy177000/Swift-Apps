//
//  RootTabView.swift
//  Nomad
//
//  Created by Sandesh on 25/12/25.
//

import SwiftUI


struct RootTabView: View {

    var body: some View {
        ZStack {
            TabView {
                ExploreView()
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
    RootTabView()
}

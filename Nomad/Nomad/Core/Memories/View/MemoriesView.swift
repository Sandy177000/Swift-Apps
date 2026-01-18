//
//  MemoriesView.swift
//  Nomad
//
//  Created by Sandesh on 25/12/25.
//

import SwiftUI

struct MemoriesView: View {
    @EnvironmentObject var journeyStore: JourneyStore
    @State private var selectedJourney: JourneySession?

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(journeyStore.journeys) { journey in
                        JourneyCard(journey: journey)
                            .onTapGesture {
                                selectedJourney = journey
                            }
                    }
                }
                .padding()
            }
            .navigationTitle("Memories")
            .navigationDestination(item: $selectedJourney) { journey in
                JourneyDetailView(journey: journey)
            }
        }
    }
}

struct JourneyCard: View {
    let journey: JourneySession

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {

            // Cover image
            if let image = journey.coverImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 180)
                    .clipped()
                    .cornerRadius(16)
            } else {
                Rectangle()
                    .fill(.gray.opacity(0.2))
                    .frame(height: 180)
                    .cornerRadius(16)
                    .overlay(
                        Image(systemName: "map")
                            .font(.largeTitle)
                            .foregroundStyle(.secondary)
                    )
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(journey.startDate, style: .date)
                    .font(.headline)

                HStack(spacing: 12) {
                    Label("\(journey.travelLogs.count) photos", systemImage: "camera")
                    Label(journey.durationText, systemImage: "clock")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 6)
        }
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.background)
                .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
        )
    }
}

#Preview {
    MemoriesView()
}

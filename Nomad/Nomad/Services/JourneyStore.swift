//
//  JourneySessionService.swift
//  Nomad
//
//  Created by Sandesh on 13/01/26.
//

import Foundation


class JourneyStore: ObservableObject {

    @Published private(set) var journeys: [JourneySession] = []

    private let saveURL: URL
    
    
    init() {
        saveURL = FileManager
                    .default
                    .urls(for: .documentDirectory, in: .userDomainMask)[0]
                    .appendingPathComponent("journeys.json")
        load()
    }
    
    
    func saveJourney(_ journey: JourneySession) {
        journeys.append(journey)
        persist()
        
    }

    private func persist() {
        do {
            let data = try JSONEncoder().encode(journeys)
            try data.write(to: saveURL, options: .atomic)
        } catch {
            print("Error while persist data: \(error)")
        }
    }

    func load() {
        // get the stored data using saveURL
        guard let data = try? Data(contentsOf: saveURL) else { return }
        // decode and store it.
        journeys = try! JSONDecoder().decode([JourneySession].self, from: data)
    }
}


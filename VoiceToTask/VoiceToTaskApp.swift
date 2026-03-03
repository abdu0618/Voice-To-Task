//
//  VoiceToTaskApp.swift
//  VoiceToTask
//
//  Created by hafi on 2026-03-02.
//

import SwiftUI

@main
struct VoiceToTaskApp: App {
    let persistence = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistence.viewContext)
        }
    }
}

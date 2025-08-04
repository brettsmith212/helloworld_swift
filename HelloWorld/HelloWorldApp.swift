//
//  HelloWorldApp.swift
//  HelloWorld
//
//  Created by Brett Smith on 8/3/25.
//

import SwiftUI
import SwiftData

@main
struct HelloWorldApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Note.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            NotesListView()
        }
        .modelContainer(sharedModelContainer)
    }
}

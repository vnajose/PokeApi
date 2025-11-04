//
//  ApiPokeApp.swift
//  ApiPoke
//
//  Created by COTEMIG on 04/11/25.
//

import SwiftUI

@main
struct ApiPokeApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}

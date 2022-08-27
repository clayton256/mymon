//
//  mymonApp.swift
//  mymon
//
//  Created by John M Clayton on 8/27/22.
//

import SwiftUI

@main
struct mymonApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}

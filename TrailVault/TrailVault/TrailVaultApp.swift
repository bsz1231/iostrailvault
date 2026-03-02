//
//  TrailVaultApp.swift
//  TrailVault
//
//  Created by Blahut Szabolcs on 2026. 02. 07..
//

import SwiftUI
import CoreData

@main
struct TrailVaultApp: App {
    let persistence = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(\.managedObjectContext, persistence.container.viewContext)
        }
    }
}

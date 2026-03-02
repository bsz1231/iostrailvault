//
//  PersistenceController.swift
//  TrailVault
//
//  Created by Blahut Szabolcs on 2026. 02. 07..
//
import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "Model")

        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }

        container.loadPersistentStores { [container] _, error in
            if let error = error as NSError? {
                print("❌ CoreData load error:", error, error.userInfo)

                // FALLBACK: in-memory store
                if let desc = container.persistentStoreDescriptions.first {
                    desc.url = URL(fileURLWithPath: "/dev/null")
                    container.loadPersistentStores { _, error2 in
                        if let error2 = error2 as NSError? {
                            print("❌ CoreData in-memory fallback failed:", error2, error2.userInfo)
                        } else {
                            print("✅ CoreData fallback (in-memory) loaded")
                        }
                    }
                }
            } else {
                print("✅ CoreData loaded")
            }
        }

        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
}

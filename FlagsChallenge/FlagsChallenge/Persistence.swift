//
//  Persistence.swift
//  FlagsChallenge
//
//  Created by Netcom on 04/08/25.
//

import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    // MARK: - Preview for SwiftUI Previews / Testing
    static var preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        let viewContext = controller.container.viewContext

        for i in 0..<10 {
            let newItem = QuestionEntity(context: viewContext)
            newItem.questionIndex = Int16(i)
            newItem.countryCode = "IN"
            newItem.correctOption = "India"
            newItem.options = ["India", "USA", "Japan", "Brazil"] as NSArray // ✅ Safe conversion
            newItem.flagURL = "https://flagcdn.com/w320/in.png"
            newItem.userAnswer = ""
        }

        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("❌ Unresolved error in preview: \(nsError), \(nsError.userInfo)")
        }

        return controller
    }()

    // MARK: - Persistent Container
    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "FlagsChallenge")

        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }

        container.loadPersistentStores { description, error in
            if let error = error as NSError? {
                fatalError("❌ Core Data failed to load: \(error), \(error.userInfo)")
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
    }
}

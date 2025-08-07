//
//  FlagsChallengeApp.swift
//  FlagsChallenge
//
//  Created by Netcom on 04/08/25.
//

import SwiftUI
import CoreData


@main
struct FlagsChallengeApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            AppView()
                .onAppear {
                    let context = persistenceController.container.viewContext

                    let fetchRequest: NSFetchRequest<QuestionEntity> = QuestionEntity.fetchRequest()
                    let count = (try? context.count(for: fetchRequest)) ?? 0

                    if count == 0 {
                        DataLoader.loadQuestions(context: context)
                    }
                }
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}


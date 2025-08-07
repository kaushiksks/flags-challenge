//
//  DataLoader.swift
//  FlagsChallenge
//
//  Created by Netcom on 04/08/25.
//


import Foundation
import CoreData

final class DataLoader {
    static func loadQuestions(context: NSManagedObjectContext) {
        guard let url = Bundle.main.url(forResource: "questions", withExtension: "json") else { return }

        do {
            let data = try Data(contentsOf: url)
            let decoded = try JSONDecoder().decode(QuestionData.self, from: data)

            for (index, question) in decoded.questions.enumerated() {
                let entity = QuestionEntity(context: context)
                entity.questionIndex = Int16(index + 1)
                entity.countryCode = question.country_code
                entity.flagURL = "https://flagcdn.com/w320/\(question.country_code.lowercased()).png"
                entity.correctOption = question.countries.first { $0.id == question.answer_id }?.country_name ?? ""
               // entity.options = question.countries.map { $0.country_name } as NSObject as NSObject
                entity.options = question.countries.map { $0.country_name } as NSArray

            }

            try context.save()
            print("Questions loaded into Core Data.")
        } catch {
            print("Error loading JSON: \(error)")
        }
    }
}

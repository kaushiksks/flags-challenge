//
//  QuestionModels.swift
//  FlagsChallenge
//
//  Created by Netcom on 04/08/25.
//

import Foundation

struct QuestionData: Codable {
    let questions: [Question]
}

struct Question: Codable, Identifiable {
    let id = UUID()
    let answer_id: Int
    let countries: [Country]
    let country_code: String
}

struct Country: Codable, Identifiable {
    let country_name: String
    let id: Int
}


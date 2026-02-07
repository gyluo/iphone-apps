//
//  Question.swift
//  uscitizenship-test
//
//  Created by Guoying Luo on 2/6/26.
//

import Foundation

struct Question: Identifiable, Codable, Hashable {
    let id: Int
    let question: String
    let answer: String
    let category: QuestionCategory
    let audioFilename: String?
    
    // For multiple choice tests
    var choices: [String]?
    
    init(id: Int, question: String, answer: String, category: QuestionCategory, audioFilename: String? = nil, choices: [String]? = nil) {
        self.id = id
        self.question = question
        self.answer = answer
        self.category = category
        self.audioFilename = audioFilename
        self.choices = choices
    }
}

enum QuestionCategory: String, Codable, CaseIterable {
    case principles = "American Government: Principles"
    case system = "American Government: System"
    case rights = "American Government: Rights & Responsibilities"
    case colonialPeriod = "American History: Colonial Period"
    case independence = "American History: 1800s"
    case recentHistory = "American History: Recent & Modern"
    case geography = "Integrated Civics: Geography"
    case symbols = "Integrated Civics: Symbols"
    case holidays = "Integrated Civics: Holidays"
    
    var icon: String {
        switch self {
        case .principles: return "building.columns"
        case .system: return "person.3"
        case .rights: return "hand.raised"
        case .colonialPeriod: return "flag"
        case .independence: return "bell"
        case .recentHistory: return "calendar"
        case .geography: return "map"
        case .symbols: return "star.circle"
        case .holidays: return "party.popper"
        }
    }
}

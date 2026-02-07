//
//  CivicsQuestion.swift
//  uscitizenship-test
//
//  Created by Guoying Luo on 2/6/26.
//

import Foundation

struct CivicsQuestion: Identifiable, Codable, Hashable {
    let id: Int
    let category: QuestionCategory
    let question: String
    let answer: String
    let acceptableAnswers: [String]? // For questions with multiple acceptable answers
    let audioFileName: String?
    
    enum QuestionCategory: String, Codable, CaseIterable {
        case americanGovernment = "American Government"
        case systemOfGovernment = "System of Government"
        case rightsAndResponsibilities = "Rights and Responsibilities"
        case americanHistory = "American History"
        case colonialAndIndependence = "Colonial Period and Independence"
        case the1800s = "1800s"
        case recentHistory = "Recent American History and Geography"
        case geography = "Geography"
        
        var icon: String {
            switch self {
            case .americanGovernment: return "building.columns"
            case .systemOfGovernment: return "scale.3d"
            case .rightsAndResponsibilities: return "hand.raised"
            case .americanHistory: return "book"
            case .colonialAndIndependence: return "flag"
            case .the1800s: return "newspaper"
            case .recentHistory: return "globe.americas"
            case .geography: return "map"
            }
        }
    }
}

// MARK: - User Progress Tracking
struct QuestionProgress: Identifiable, Codable {
    let id: UUID
    let questionId: Int
    var timesStudied: Int
    var timesCorrect: Int
    var timesIncorrect: Int
    var lastStudied: Date?
    var isFavorite: Bool
    var difficultyScore: Double // 0-1, used for adaptive learning
    
    init(questionId: Int) {
        self.id = UUID()
        self.questionId = questionId
        self.timesStudied = 0
        self.timesCorrect = 0
        self.timesIncorrect = 0
        self.lastStudied = nil
        self.isFavorite = false
        self.difficultyScore = 0.5
    }
    
    var accuracy: Double {
        let total = timesCorrect + timesIncorrect
        return total > 0 ? Double(timesCorrect) / Double(total) : 0
    }
}

// MARK: - Test Session
struct TestSession: Identifiable, Codable {
    let id: UUID
    let date: Date
    let questions: [Int] // question IDs
    let answers: [Int: Bool] // questionId: wasCorrect
    let duration: TimeInterval
    let testType: TestType
    
    enum TestType: String, Codable {
        case practice = "Practice Test"
        case daily = "Daily Test"
        case adaptive = "Adaptive Test"
        case mock = "Mock Interview"
    }
    
    var score: Double {
        let correct = answers.values.filter { $0 }.count
        return Double(correct) / Double(answers.count)
    }
    
    var correctCount: Int {
        answers.values.filter { $0 }.count
    }
    
    var totalQuestions: Int {
        answers.count
    }
}

// MARK: - User Stats
struct UserStats: Codable {
    var totalQuestionsStudied: Int
    var totalTestsTaken: Int
    var currentStreak: Int
    var longestStreak: Int
    var lastStudyDate: Date?
    var totalStudyTimeSeconds: TimeInterval
    var preferredLanguage: String
    var zipCode: String?
    
    init() {
        self.totalQuestionsStudied = 0
        self.totalTestsTaken = 0
        self.currentStreak = 0
        self.longestStreak = 0
        self.lastStudyDate = nil
        self.totalStudyTimeSeconds = 0
        self.preferredLanguage = "en"
        self.zipCode = nil
    }
}

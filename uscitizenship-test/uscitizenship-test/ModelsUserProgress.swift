//
//  UserProgress.swift
//  uscitizenship-test
//
//  Created by Guoying Luo on 2/6/26.
//

import Foundation

@Observable
class UserProgress {
    var favoriteQuestionIds: Set<Int> = []
    var answeredCorrectly: [Int: Int] = [:] // questionId: correctCount
    var answeredIncorrectly: [Int: Int] = [:] // questionId: incorrectCount
    var testScores: [TestScore] = []
    var currentStreak: Int = 0
    var longestStreak: Int = 0
    var lastStudyDate: Date?
    var totalStudyTimeMinutes: Int = 0
    var dailyGoalCompleted: Bool = false
    
    init() {
        loadProgress()
    }
    
    func markFavorite(_ questionId: Int) {
        if favoriteQuestionIds.contains(questionId) {
            favoriteQuestionIds.remove(questionId)
        } else {
            favoriteQuestionIds.insert(questionId)
        }
        saveProgress()
    }
    
    func recordAnswer(questionId: Int, correct: Bool) {
        if correct {
            answeredCorrectly[questionId, default: 0] += 1
            currentStreak += 1
            if currentStreak > longestStreak {
                longestStreak = currentStreak
            }
        } else {
            answeredIncorrectly[questionId, default: 0] += 1
            currentStreak = 0
        }
        saveProgress()
    }
    
    func recordTestScore(_ score: TestScore) {
        testScores.append(score)
        updateStreak()
        saveProgress()
    }
    
    func getWeakQuestions(allQuestions: [Question], limit: Int = 10) -> [Question] {
        let weakIds = answeredIncorrectly
            .filter { $0.value > (answeredCorrectly[$0.key] ?? 0) }
            .sorted { $0.value > $1.value }
            .prefix(limit)
            .map { $0.key }
        
        return allQuestions.filter { weakIds.contains($0.id) }
    }
    
    func getAccuracy(for questionId: Int) -> Double {
        let correct = answeredCorrectly[questionId] ?? 0
        let incorrect = answeredIncorrectly[questionId] ?? 0
        let total = correct + incorrect
        return total > 0 ? Double(correct) / Double(total) : 0.0
    }
    
    func overallAccuracy() -> Double {
        let totalCorrect = answeredCorrectly.values.reduce(0, +)
        let totalIncorrect = answeredIncorrectly.values.reduce(0, +)
        let total = totalCorrect + totalIncorrect
        return total > 0 ? Double(totalCorrect) / Double(total) : 0.0
    }
    
    private func updateStreak() {
        let calendar = Calendar.current
        if let lastDate = lastStudyDate {
            let isToday = calendar.isDateInToday(lastDate)
            let isYesterday = calendar.isDateInYesterday(lastDate)
            
            if !isToday {
                dailyGoalCompleted = false
            }
        }
        lastStudyDate = Date()
        dailyGoalCompleted = true
    }
    
    private func saveProgress() {
        // Save to UserDefaults
        if let encoded = try? JSONEncoder().encode(SavedProgress(from: self)) {
            UserDefaults.standard.set(encoded, forKey: "userProgress")
        }
    }
    
    private func loadProgress() {
        guard let data = UserDefaults.standard.data(forKey: "userProgress"),
              let saved = try? JSONDecoder().decode(SavedProgress.self, from: data) else {
            return
        }
        
        self.favoriteQuestionIds = saved.favoriteQuestionIds
        self.answeredCorrectly = saved.answeredCorrectly
        self.answeredIncorrectly = saved.answeredIncorrectly
        self.testScores = saved.testScores
        self.currentStreak = saved.currentStreak
        self.longestStreak = saved.longestStreak
        self.lastStudyDate = saved.lastStudyDate
        self.totalStudyTimeMinutes = saved.totalStudyTimeMinutes
    }
}

struct SavedProgress: Codable {
    var favoriteQuestionIds: Set<Int>
    var answeredCorrectly: [Int: Int]
    var answeredIncorrectly: [Int: Int]
    var testScores: [TestScore]
    var currentStreak: Int
    var longestStreak: Int
    var lastStudyDate: Date?
    var totalStudyTimeMinutes: Int
    
    init(from progress: UserProgress) {
        self.favoriteQuestionIds = progress.favoriteQuestionIds
        self.answeredCorrectly = progress.answeredCorrectly
        self.answeredIncorrectly = progress.answeredIncorrectly
        self.testScores = progress.testScores
        self.currentStreak = progress.currentStreak
        self.longestStreak = progress.longestStreak
        self.lastStudyDate = progress.lastStudyDate
        self.totalStudyTimeMinutes = progress.totalStudyTimeMinutes
    }
}

struct TestScore: Identifiable, Codable {
    let id: UUID
    let date: Date
    let correctAnswers: Int
    let totalQuestions: Int
    let testType: String
    
    var percentage: Double {
        Double(correctAnswers) / Double(totalQuestions) * 100
    }
    
    init(correctAnswers: Int, totalQuestions: Int, testType: String) {
        self.id = UUID()
        self.date = Date()
        self.correctAnswers = correctAnswers
        self.totalQuestions = totalQuestions
        self.testType = testType
    }
}

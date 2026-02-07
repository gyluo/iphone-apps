//
//  DataManager.swift
//  uscitizenship-test
//
//  Created by Guoying Luo on 2/6/26.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class DataManager: ObservableObject {
    static let shared = DataManager()
    
    @Published var questions: [CivicsQuestion] = []
    @Published var questionProgress: [Int: QuestionProgress] = [:] // questionId: progress
    @Published var testSessions: [TestSession] = []
    @Published var userStats: UserStats = UserStats()
    
    private let questionsKey = "civics_questions"
    private let progressKey = "question_progress"
    private let sessionsKey = "test_sessions"
    private let statsKey = "user_stats"
    
    init() {
        loadData()
        if questions.isEmpty {
            loadSampleQuestions()
        }
    }
    
    // MARK: - Data Persistence
    
    func saveData() {
        if let questionsData = try? JSONEncoder().encode(questions) {
            UserDefaults.standard.set(questionsData, forKey: questionsKey)
        }
        
        if let progressData = try? JSONEncoder().encode(questionProgress) {
            UserDefaults.standard.set(progressData, forKey: progressKey)
        }
        
        if let sessionsData = try? JSONEncoder().encode(testSessions) {
            UserDefaults.standard.set(sessionsData, forKey: sessionsKey)
        }
        
        if let statsData = try? JSONEncoder().encode(userStats) {
            UserDefaults.standard.set(statsData, forKey: statsKey)
        }
    }
    
    func loadData() {
        if let questionsData = UserDefaults.standard.data(forKey: questionsKey),
           let decoded = try? JSONDecoder().decode([CivicsQuestion].self, from: questionsData) {
            questions = decoded
        }
        
        if let progressData = UserDefaults.standard.data(forKey: progressKey),
           let decoded = try? JSONDecoder().decode([Int: QuestionProgress].self, from: progressData) {
            questionProgress = decoded
        }
        
        if let sessionsData = UserDefaults.standard.data(forKey: sessionsKey),
           let decoded = try? JSONDecoder().decode([TestSession].self, from: sessionsData) {
            testSessions = decoded
        }
        
        if let statsData = UserDefaults.standard.data(forKey: statsKey),
           let decoded = try? JSONDecoder().decode(UserStats.self, from: statsData) {
            userStats = decoded
        }
    }
    
    // MARK: - Question Management
    
    func getQuestion(by id: Int) -> CivicsQuestion? {
        questions.first { $0.id == id }
    }
    
    func getQuestionsByCategory(_ category: CivicsQuestion.QuestionCategory) -> [CivicsQuestion] {
        questions.filter { $0.category == category }
    }
    
    func getFavoriteQuestions() -> [CivicsQuestion] {
        questions.filter { questionProgress[$0.id]?.isFavorite ?? false }
    }
    
    // MARK: - Progress Tracking
    
    func getProgress(for questionId: Int) -> QuestionProgress {
        if let progress = questionProgress[questionId] {
            return progress
        } else {
            let newProgress = QuestionProgress(questionId: questionId)
            questionProgress[questionId] = newProgress
            return newProgress
        }
    }
    
    func toggleFavorite(for questionId: Int) {
        var progress = getProgress(for: questionId)
        progress.isFavorite.toggle()
        questionProgress[questionId] = progress
        saveData()
    }
    
    func recordStudySession(questionId: Int, wasCorrect: Bool) {
        var progress = getProgress(for: questionId)
        progress.timesStudied += 1
        progress.lastStudied = Date()
        
        if wasCorrect {
            progress.timesCorrect += 1
            progress.difficultyScore = max(0, progress.difficultyScore - 0.1)
        } else {
            progress.timesIncorrect += 1
            progress.difficultyScore = min(1, progress.difficultyScore + 0.15)
        }
        
        questionProgress[questionId] = progress
        userStats.totalQuestionsStudied += 1
        updateStreak()
        saveData()
    }
    
    func recordTestSession(_ session: TestSession) {
        testSessions.append(session)
        userStats.totalTestsTaken += 1
        
        // Update individual question progress
        for (questionId, wasCorrect) in session.answers {
            recordStudySession(questionId: questionId, wasCorrect: wasCorrect)
        }
        
        saveData()
    }
    
    // MARK: - Streak Management
    
    func updateStreak() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        if let lastDate = userStats.lastStudyDate {
            let lastStudyDay = calendar.startOfDay(for: lastDate)
            let daysDifference = calendar.dateComponents([.day], from: lastStudyDay, to: today).day ?? 0
            
            if daysDifference == 0 {
                // Same day, keep streak
            } else if daysDifference == 1 {
                // Consecutive day, increment streak
                userStats.currentStreak += 1
                userStats.longestStreak = max(userStats.longestStreak, userStats.currentStreak)
            } else {
                // Streak broken
                userStats.currentStreak = 1
            }
        } else {
            // First study session
            userStats.currentStreak = 1
            userStats.longestStreak = 1
        }
        
        userStats.lastStudyDate = Date()
    }
    
    // MARK: - Adaptive Learning
    
    func getDailyQuestions(count: Int = 10) -> [CivicsQuestion] {
        // Algorithm: prioritize difficult questions and questions not studied recently
        let sortedQuestions = questions.sorted { q1, q2 in
            let p1 = getProgress(for: q1.id)
            let p2 = getProgress(for: q2.id)
            
            // Weight: difficulty (50%), recency (30%), times studied (20%)
            let score1 = (p1.difficultyScore * 0.5) +
                        (daysSinceLastStudied(p1) * 0.3) +
                        (1.0 - min(1.0, Double(p1.timesStudied) / 10.0)) * 0.2
            
            let score2 = (p2.difficultyScore * 0.5) +
                        (daysSinceLastStudied(p2) * 0.3) +
                        (1.0 - min(1.0, Double(p2.timesStudied) / 10.0)) * 0.2
            
            return score1 > score2
        }
        
        return Array(sortedQuestions.prefix(count))
    }
    
    private func daysSinceLastStudied(_ progress: QuestionProgress) -> Double {
        guard let lastStudied = progress.lastStudied else { return 1.0 }
        let days = Calendar.current.dateComponents([.day], from: lastStudied, to: Date()).day ?? 0
        return min(1.0, Double(days) / 30.0) // Normalize to 0-1 over 30 days
    }
    
    func getRandomQuestions(count: Int) -> [CivicsQuestion] {
        Array(questions.shuffled().prefix(count))
    }
    
    // MARK: - Statistics
    
    func getOverallAccuracy() -> Double {
        let allProgress = questionProgress.values
        let totalAttempts = allProgress.reduce(0) { $0 + $1.timesCorrect + $1.timesIncorrect }
        let totalCorrect = allProgress.reduce(0) { $0 + $1.timesCorrect }
        
        return totalAttempts > 0 ? Double(totalCorrect) / Double(totalAttempts) : 0
    }
    
    func getWeakestCategories() -> [CivicsQuestion.QuestionCategory] {
        var categoryStats: [CivicsQuestion.QuestionCategory: (correct: Int, total: Int)] = [:]
        
        for question in questions {
            let progress = getProgress(for: question.id)
            let total = progress.timesCorrect + progress.timesIncorrect
            guard total > 0 else { continue }
            
            let current = categoryStats[question.category] ?? (0, 0)
            categoryStats[question.category] = (
                current.correct + progress.timesCorrect,
                current.total + total
            )
        }
        
        return categoryStats.sorted { pair1, pair2 in
            let accuracy1 = Double(pair1.value.correct) / Double(pair1.value.total)
            let accuracy2 = Double(pair2.value.correct) / Double(pair2.value.total)
            return accuracy1 < accuracy2
        }.map { $0.key }
    }
    
    // MARK: - Sample Data
    
    private func loadSampleQuestions() {
        questions = [
            // American Government
            CivicsQuestion(id: 1, category: .americanGovernment,
                          question: "What is the supreme law of the land?",
                          answer: "The Constitution",
                          acceptableAnswers: ["The Constitution", "U.S. Constitution", "Constitution"],
                          audioFileName: nil),
            
            CivicsQuestion(id: 2, category: .americanGovernment,
                          question: "What does the Constitution do?",
                          answer: "Sets up the government, defines the government, protects basic rights of Americans",
                          acceptableAnswers: nil,
                          audioFileName: nil),
            
            CivicsQuestion(id: 3, category: .americanGovernment,
                          question: "The idea of self-government is in the first three words of the Constitution. What are these words?",
                          answer: "We the People",
                          acceptableAnswers: ["We the People"],
                          audioFileName: nil),
            
            CivicsQuestion(id: 4, category: .americanGovernment,
                          question: "What is an amendment?",
                          answer: "A change to the Constitution, an addition to the Constitution",
                          acceptableAnswers: nil,
                          audioFileName: nil),
            
            CivicsQuestion(id: 5, category: .americanGovernment,
                          question: "What do we call the first ten amendments to the Constitution?",
                          answer: "The Bill of Rights",
                          acceptableAnswers: ["The Bill of Rights", "Bill of Rights"],
                          audioFileName: nil),
            
            // System of Government
            CivicsQuestion(id: 6, category: .systemOfGovernment,
                          question: "What is one right or freedom from the First Amendment?",
                          answer: "Speech, religion, assembly, press, petition the government",
                          acceptableAnswers: ["Speech", "Religion", "Assembly", "Press", "Petition the government"],
                          audioFileName: nil),
            
            CivicsQuestion(id: 7, category: .systemOfGovernment,
                          question: "How many amendments does the Constitution have?",
                          answer: "Twenty-seven (27)",
                          acceptableAnswers: ["27", "Twenty-seven", "Twenty seven"],
                          audioFileName: nil),
            
            CivicsQuestion(id: 8, category: .systemOfGovernment,
                          question: "What did the Declaration of Independence do?",
                          answer: "Announced our independence from Great Britain",
                          acceptableAnswers: nil,
                          audioFileName: nil),
            
            CivicsQuestion(id: 9, category: .systemOfGovernment,
                          question: "What are two rights in the Declaration of Independence?",
                          answer: "Life, liberty, pursuit of happiness",
                          acceptableAnswers: ["Life", "Liberty", "Pursuit of happiness"],
                          audioFileName: nil),
            
            CivicsQuestion(id: 10, category: .systemOfGovernment,
                          question: "What is freedom of religion?",
                          answer: "You can practice any religion, or not practice a religion",
                          acceptableAnswers: nil,
                          audioFileName: nil),
            
            // Rights and Responsibilities
            CivicsQuestion(id: 11, category: .rightsAndResponsibilities,
                          question: "What is the economic system in the United States?",
                          answer: "Capitalist economy, market economy",
                          acceptableAnswers: ["Capitalist economy", "Market economy", "Capitalism"],
                          audioFileName: nil),
            
            CivicsQuestion(id: 12, category: .rightsAndResponsibilities,
                          question: "What is the 'rule of law'?",
                          answer: "Everyone must follow the law, leaders must obey the law, government must obey the law, no one is above the law",
                          acceptableAnswers: nil,
                          audioFileName: nil),
            
            // American History
            CivicsQuestion(id: 13, category: .americanHistory,
                          question: "Who wrote the Declaration of Independence?",
                          answer: "Thomas Jefferson",
                          acceptableAnswers: ["Thomas Jefferson", "Jefferson"],
                          audioFileName: nil),
            
            CivicsQuestion(id: 14, category: .americanHistory,
                          question: "When was the Declaration of Independence adopted?",
                          answer: "July 4, 1776",
                          acceptableAnswers: ["July 4, 1776", "1776"],
                          audioFileName: nil),
            
            CivicsQuestion(id: 15, category: .colonialAndIndependence,
                          question: "There were 13 original states. Name three.",
                          answer: "New York, New Jersey, Pennsylvania, Virginia, Massachusetts, Maryland, Rhode Island, Connecticut, New Hampshire, North Carolina, South Carolina, Georgia, Delaware",
                          acceptableAnswers: ["New York", "New Jersey", "Pennsylvania", "Virginia", "Massachusetts", "Maryland", "Rhode Island", "Connecticut", "New Hampshire", "North Carolina", "South Carolina", "Georgia", "Delaware"],
                          audioFileName: nil),
            
            CivicsQuestion(id: 16, category: .americanHistory,
                          question: "Who is the 'Father of Our Country'?",
                          answer: "George Washington",
                          acceptableAnswers: ["George Washington", "Washington"],
                          audioFileName: nil),
            
            CivicsQuestion(id: 17, category: .americanHistory,
                          question: "Who was the first President?",
                          answer: "George Washington",
                          acceptableAnswers: ["George Washington", "Washington"],
                          audioFileName: nil),
            
            // Recent History
            CivicsQuestion(id: 18, category: .recentHistory,
                          question: "Name one U.S. territory.",
                          answer: "Puerto Rico, U.S. Virgin Islands, American Samoa, Northern Mariana Islands, Guam",
                          acceptableAnswers: ["Puerto Rico", "U.S. Virgin Islands", "American Samoa", "Northern Mariana Islands", "Guam"],
                          audioFileName: nil),
            
            CivicsQuestion(id: 19, category: .geography,
                          question: "Name one state that borders Canada.",
                          answer: "Maine, New Hampshire, Vermont, New York, Pennsylvania, Ohio, Michigan, Minnesota, North Dakota, Montana, Idaho, Washington, Alaska",
                          acceptableAnswers: ["Maine", "New Hampshire", "Vermont", "New York", "Pennsylvania", "Ohio", "Michigan", "Minnesota", "North Dakota", "Montana", "Idaho", "Washington", "Alaska"],
                          audioFileName: nil),
            
            CivicsQuestion(id: 20, category: .geography,
                          question: "Name one state that borders Mexico.",
                          answer: "California, Arizona, New Mexico, Texas",
                          acceptableAnswers: ["California", "Arizona", "New Mexico", "Texas"],
                          audioFileName: nil),
            
            // Add more questions as needed - in production you'd have all 100/128
            CivicsQuestion(id: 21, category: .systemOfGovernment,
                          question: "What are the three branches of government?",
                          answer: "Legislative, Executive, Judicial",
                          acceptableAnswers: ["Legislative", "Executive", "Judicial"],
                          audioFileName: nil),
            
            CivicsQuestion(id: 22, category: .systemOfGovernment,
                          question: "Who makes federal laws?",
                          answer: "Congress, Senate and House of Representatives, U.S. or national legislature",
                          acceptableAnswers: ["Congress", "Senate and House", "U.S. legislature"],
                          audioFileName: nil),
            
            CivicsQuestion(id: 23, category: .systemOfGovernment,
                          question: "What are the two parts of the U.S. Congress?",
                          answer: "The Senate and House of Representatives",
                          acceptableAnswers: ["Senate and House", "Senate and House of Representatives"],
                          audioFileName: nil),
            
            CivicsQuestion(id: 24, category: .systemOfGovernment,
                          question: "How many U.S. Senators are there?",
                          answer: "One hundred (100)",
                          acceptableAnswers: ["100", "One hundred", "One-hundred"],
                          audioFileName: nil),
            
            CivicsQuestion(id: 25, category: .systemOfGovernment,
                          question: "We elect a U.S. Senator for how many years?",
                          answer: "Six (6)",
                          acceptableAnswers: ["6", "Six"],
                          audioFileName: nil),
        ]
        
        saveData()
    }
}

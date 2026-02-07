//
//  TestSessionView.swift
//  uscitizenship-test
//
//  Created by Guoying Luo on 2/6/26.
//

import SwiftUI

struct TestSessionView: View {
    let questions: [CivicsQuestion]
    let timeLimit: TimeInterval?
    
    @EnvironmentObject var dataManager: DataManager
    @Environment(\.dismiss) var dismiss
    
    @State private var currentQuestionIndex = 0
    @State private var userAnswers: [Int: String] = [:] // questionId: answer
    @State private var startTime = Date()
    @State private var remainingTime: TimeInterval = 0
    @State private var timer: Timer?
    @State private var showingResults = false
    @State private var showingExitAlert = false
    
    private var currentQuestion: CivicsQuestion? {
        guard currentQuestionIndex < questions.count else { return nil }
        return questions[currentQuestionIndex]
    }
    
    private var progress: Double {
        Double(currentQuestionIndex + 1) / Double(questions.count)
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Header with progress and timer
                headerView
                
                // Question content
                if let question = currentQuestion {
                    questionView(for: question)
                }
                
                // Navigation buttons
                navigationButtons
            }
            .navigationTitle("Practice Test")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Exit") {
                        showingExitAlert = true
                    }
                }
            }
            .alert("Exit Test?", isPresented: $showingExitAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Exit", role: .destructive) {
                    stopTimer()
                    dismiss()
                }
            } message: {
                Text("Your progress will be lost if you exit now.")
            }
            .fullScreenCover(isPresented: $showingResults) {
                TestResultsView(
                    questions: questions,
                    userAnswers: userAnswers,
                    duration: Date().timeIntervalSince(startTime)
                )
            }
            .onAppear {
                if let limit = timeLimit {
                    remainingTime = limit
                    startTimer()
                }
            }
            .onDisappear {
                stopTimer()
            }
        }
    }
    
    // MARK: - Header View
    
    private var headerView: some View {
        VStack(spacing: 12) {
            // Progress bar
            HStack {
                Text("Question \(currentQuestionIndex + 1) of \(questions.count)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                Spacer()
                
                if let timeLimit = timeLimit {
                    Label(timeString(from: remainingTime), systemImage: "clock")
                        .font(.caption)
                        .foregroundStyle(remainingTime < 60 ? .red : .secondary)
                }
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                    
                    Rectangle()
                        .fill(Color.blue)
                        .frame(width: geometry.size.width * progress)
                        .animation(.spring(), value: progress)
                }
            }
            .frame(height: 4)
            .clipShape(Capsule())
        }
        .padding()
        .background(Color(.systemGroupedBackground))
    }
    
    // MARK: - Question View
    
    private func questionView(for question: CivicsQuestion) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Category badge
                Label(question.category.rawValue, systemImage: question.category.icon)
                    .font(.subheadline)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.blue.opacity(0.1))
                    .foregroundStyle(.blue)
                    .clipShape(Capsule())
                
                // Question text
                Text(question.question)
                    .font(.title2)
                    .fontWeight(.semibold)
                
                // Answer input
                VStack(alignment: .leading, spacing: 12) {
                    Text("Your Answer:")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    TextEditor(text: Binding(
                        get: { userAnswers[question.id] ?? "" },
                        set: { userAnswers[question.id] = $0 }
                    ))
                    .frame(height: 120)
                    .padding(8)
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
                }
                
                // Answer status
                if let answer = userAnswers[question.id], !answer.isEmpty {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                        Text("Answered")
                            .font(.subheadline)
                            .foregroundStyle(.green)
                    }
                } else {
                    HStack {
                        Image(systemName: "circle")
                            .foregroundStyle(.gray)
                        Text("Not answered")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding()
        }
    }
    
    // MARK: - Navigation Buttons
    
    private var navigationButtons: some View {
        HStack(spacing: 16) {
            if currentQuestionIndex > 0 {
                Button(action: goToPrevious) {
                    Label("Previous", systemImage: "chevron.left")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.systemGray5))
                        .foregroundStyle(.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            
            if currentQuestionIndex < questions.count - 1 {
                Button(action: goToNext) {
                    Label("Next", systemImage: "chevron.right")
                        .labelStyle(.titleAndIcon)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            } else {
                Button(action: finishTest) {
                    Label("Finish Test", systemImage: "checkmark")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
        .padding()
        .background(Color(.systemGroupedBackground))
    }
    
    // MARK: - Helper Methods
    
    private func goToNext() {
        withAnimation {
            currentQuestionIndex += 1
        }
    }
    
    private func goToPrevious() {
        withAnimation {
            currentQuestionIndex -= 1
        }
    }
    
    private func finishTest() {
        stopTimer()
        showingResults = true
    }
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if remainingTime > 0 {
                remainingTime -= 1
            } else {
                finishTest()
            }
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func timeString(from interval: TimeInterval) -> String {
        let minutes = Int(interval) / 60
        let seconds = Int(interval) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

// MARK: - Test Results View

struct TestResultsView: View {
    let questions: [CivicsQuestion]
    let userAnswers: [Int: String]
    let duration: TimeInterval
    
    @EnvironmentObject var dataManager: DataManager
    @Environment(\.dismiss) var dismiss
    @State private var showConfetti = false
    
    private var results: [(question: CivicsQuestion, userAnswer: String?, isCorrect: Bool)] {
        questions.map { question in
            let userAnswer = userAnswers[question.id]
            let isCorrect = checkAnswer(question: question, userAnswer: userAnswer)
            return (question, userAnswer, isCorrect)
        }
    }
    
    private var correctCount: Int {
        results.filter { $0.isCorrect }.count
    }
    
    private var score: Double {
        Double(correctCount) / Double(questions.count)
    }
    
    private var passed: Bool {
        score >= 0.6 // 60% to pass
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Score card
                    scoreCard
                    
                    // Stats
                    statsSection
                    
                    // Question results
                    resultsSection
                }
                .padding()
            }
            .navigationTitle("Test Results")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        saveResults()
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            if passed {
                showConfetti = true
            }
        }
    }
    
    // MARK: - Score Card
    
    private var scoreCard: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 12)
                
                Circle()
                    .trim(from: 0, to: score)
                    .stroke(
                        passed ? Color.green : Color.orange,
                        style: StrokeStyle(lineWidth: 12, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.spring(response: 1.0), value: score)
                
                VStack(spacing: 4) {
                    Text("\(Int(score * 100))%")
                        .font(.system(size: 48, weight: .bold))
                    
                    Text("\(correctCount)/\(questions.count)")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 200, height: 200)
            
            VStack(spacing: 8) {
                Text(passed ? "Congratulations! 🎉" : "Keep Practicing!")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text(passed ? "You passed the practice test!" : "You can do better next time")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            LinearGradient(
                colors: passed ? [Color.green.opacity(0.1), Color.blue.opacity(0.1)] : [Color.orange.opacity(0.1), Color.yellow.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    // MARK: - Stats Section
    
    private var statsSection: some View {
        HStack(spacing: 12) {
            StatCard(
                value: "\(correctCount)",
                label: "Correct",
                icon: "checkmark.circle.fill",
                color: .green
            )
            
            StatCard(
                value: "\(questions.count - correctCount)",
                label: "Incorrect",
                icon: "xmark.circle.fill",
                color: .red
            )
            
            StatCard(
                value: timeString(from: duration),
                label: "Time",
                icon: "clock.fill",
                color: .blue
            )
        }
    }
    
    // MARK: - Results Section
    
    private var resultsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Review Answers")
                .font(.headline)
            
            ForEach(Array(results.enumerated()), id: \.offset) { index, result in
                QuestionResultCard(
                    index: index + 1,
                    question: result.question,
                    userAnswer: result.userAnswer,
                    isCorrect: result.isCorrect
                )
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func checkAnswer(question: CivicsQuestion, userAnswer: String?) -> Bool {
        guard let userAnswer = userAnswer?.trimmingCharacters(in: .whitespacesAndNewlines),
              !userAnswer.isEmpty else {
            return false
        }
        
        let normalized = userAnswer.lowercased()
        let correctAnswer = question.answer.lowercased()
        
        // Check if answer contains key words from correct answer
        if correctAnswer.contains(normalized) && normalized.count > 2 {
            return true
        }
        
        // Check acceptable answers
        if let acceptable = question.acceptableAnswers {
            for answer in acceptable {
                if answer.lowercased().contains(normalized) && normalized.count > 2 {
                    return true
                }
            }
        }
        
        return false
    }
    
    private func saveResults() {
        let answers = results.reduce(into: [Int: Bool]()) { dict, result in
            dict[result.question.id] = result.isCorrect
        }
        
        let session = TestSession(
            id: UUID(),
            date: Date(),
            questions: questions.map { $0.id },
            answers: answers,
            duration: duration,
            testType: .practice
        )
        
        dataManager.recordTestSession(session)
    }
    
    private func timeString(from interval: TimeInterval) -> String {
        let minutes = Int(interval) / 60
        let seconds = Int(interval) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

// MARK: - Question Result Card

struct QuestionResultCard: View {
    let index: Int
    let question: CivicsQuestion
    let userAnswer: String?
    let isCorrect: Bool
    
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button(action: { isExpanded.toggle() }) {
                HStack {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(isCorrect ? Color.green.opacity(0.2) : Color.red.opacity(0.2))
                                .frame(width: 40, height: 40)
                            
                            Image(systemName: isCorrect ? "checkmark" : "xmark")
                                .foregroundStyle(isCorrect ? .green : .red)
                                .fontWeight(.bold)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Question \(index)")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            
                            Text(question.question)
                                .font(.body)
                                .lineLimit(isExpanded ? nil : 2)
                        }
                    }
                    
                    Spacer()
                    
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundStyle(.secondary)
                }
            }
            .buttonStyle(.plain)
            
            if isExpanded {
                Divider()
                
                VStack(alignment: .leading, spacing: 12) {
                    // User's answer
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Your Answer:")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                        Text(userAnswer ?? "Not answered")
                            .font(.subheadline)
                            .foregroundStyle(isCorrect ? .green : .red)
                    }
                    
                    // Correct answer
                    if !isCorrect {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Correct Answer:")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            
                            Text(question.answer)
                                .font(.subheadline)
                                .foregroundStyle(.green)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }
}

#Preview {
    TestSessionView(
        questions: DataManager.shared.getRandomQuestions(count: 5),
        timeLimit: 300
    )
    .environmentObject(DataManager.shared)
}

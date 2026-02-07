//
//  QuestionDetailView.swift
//  uscitizenship-test
//
//  Created by Guoying Luo on 2/6/26.
//

import SwiftUI
import AVFoundation

struct QuestionDetailView: View {
    let question: CivicsQuestion
    @EnvironmentObject var dataManager: DataManager
    @State private var showAnswer = false
    @State private var userAnswer = ""
    @State private var isCorrect: Bool?
    
    private var progress: QuestionProgress {
        dataManager.getProgress(for: question.id)
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Category badge
                HStack {
                    Label(question.category.rawValue, systemImage: question.category.icon)
                        .font(.subheadline)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.blue.opacity(0.1))
                        .foregroundStyle(.blue)
                        .clipShape(Capsule())
                    
                    Spacer()
                    
                    Button(action: toggleFavorite) {
                        Image(systemName: progress.isFavorite ? "star.fill" : "star")
                            .foregroundStyle(.yellow)
                            .font(.title3)
                    }
                    
                    Button(action: speakQuestion) {
                        Image(systemName: "speaker.wave.2.fill")
                            .foregroundStyle(.blue)
                            .font(.title3)
                    }
                }
                
                // Question
                VStack(alignment: .leading, spacing: 12) {
                    Text("Question")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                        .tracking(1.2)
                    
                    Text(question.question)
                        .font(.title2)
                        .fontWeight(.semibold)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                // Answer section
                if showAnswer {
                    answerSection
                        .transition(.move(edge: .top).combined(with: .opacity))
                } else {
                    Button(action: {
                        withAnimation(.spring()) {
                            showAnswer = true
                        }
                    }) {
                        Label("Reveal Answer", systemImage: "eye")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                
                // Study statistics
                if progress.timesStudied > 0 {
                    studyStatsSection
                }
                
                // Practice section
                practiceSection
            }
            .padding()
        }
        .navigationTitle("Question #\(question.id)")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - Answer Section
    
    private var answerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Answer")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                    .tracking(1.2)
                
                Spacer()
                
                Button(action: speakAnswer) {
                    Image(systemName: "speaker.wave.2.fill")
                        .foregroundStyle(.green)
                }
            }
            
            Text(question.answer)
                .font(.title3)
                .fontWeight(.medium)
            
            // Acceptable answers
            if let acceptable = question.acceptableAnswers, !acceptable.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Acceptable Answers:")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    ForEach(acceptable, id: \.self) { answer in
                        Label(answer, systemImage: "checkmark.circle.fill")
                            .font(.subheadline)
                            .foregroundStyle(.green)
                    }
                }
                .padding(.top, 8)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.green.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.green.opacity(0.3), lineWidth: 2)
        )
    }
    
    // MARK: - Study Stats Section
    
    private var studyStatsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Your Progress")
                .font(.headline)
            
            HStack(spacing: 16) {
                StatBox(
                    title: "Studied",
                    value: "\(progress.timesStudied)",
                    icon: "book.fill",
                    color: .blue
                )
                
                StatBox(
                    title: "Correct",
                    value: "\(progress.timesCorrect)",
                    icon: "checkmark.circle.fill",
                    color: .green
                )
                
                StatBox(
                    title: "Accuracy",
                    value: "\(Int(progress.accuracy * 100))%",
                    icon: "target",
                    color: progress.accuracy >= 0.7 ? .green : .orange
                )
            }
            
            // Last studied
            if let lastStudied = progress.lastStudied {
                Text("Last studied: \(lastStudied, style: .relative) ago")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    // MARK: - Practice Section
    
    private var practiceSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Quick Practice")
                .font(.headline)
            
            VStack(spacing: 12) {
                TextField("Type your answer here...", text: $userAnswer)
                    .textFieldStyle(.roundedBorder)
                    .autocapitalization(.none)
                    .autocorrectionDisabled()
                
                HStack(spacing: 12) {
                    Button(action: checkAnswer) {
                        Label("Check Answer", systemImage: "checkmark")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .disabled(userAnswer.isEmpty)
                    
                    Button(action: {
                        userAnswer = ""
                        isCorrect = nil
                    }) {
                        Image(systemName: "arrow.counterclockwise")
                            .padding()
                            .background(Color(.systemGray5))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
                
                // Result feedback
                if let correct = isCorrect {
                    HStack {
                        Image(systemName: correct ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .foregroundStyle(correct ? .green : .red)
                        
                        Text(correct ? "Correct! Great job!" : "Not quite. Try again or reveal the answer.")
                            .font(.subheadline)
                            .foregroundStyle(correct ? .green : .red)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background((correct ? Color.green : Color.red).opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    // MARK: - Helper Methods
    
    private func toggleFavorite() {
        dataManager.toggleFavorite(for: question.id)
    }
    
    private func speakQuestion() {
        speak(text: question.question)
    }
    
    private func speakAnswer() {
        speak(text: question.answer)
    }
    
    private func speak(text: String) {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = 0.5
        
        let synthesizer = AVSpeechSynthesizer()
        synthesizer.speak(utterance)
    }
    
    private func checkAnswer() {
        let normalizedUserAnswer = userAnswer.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let normalizedCorrectAnswer = question.answer.lowercased()
        
        // Check against main answer
        var correct = normalizedCorrectAnswer.contains(normalizedUserAnswer) && normalizedUserAnswer.count > 3
        
        // Check against acceptable answers
        if !correct, let acceptableAnswers = question.acceptableAnswers {
            for acceptable in acceptableAnswers {
                if acceptable.lowercased().contains(normalizedUserAnswer) && normalizedUserAnswer.count > 3 {
                    correct = true
                    break
                }
            }
        }
        
        isCorrect = correct
        dataManager.recordStudySession(questionId: question.id, wasCorrect: correct)
        
        if correct {
            withAnimation(.spring()) {
                showAnswer = true
            }
        }
    }
}

// MARK: - Stat Box

struct StatBox: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

#Preview {
    NavigationStack {
        QuestionDetailView(
            question: CivicsQuestion(
                id: 1,
                category: .americanGovernment,
                question: "What is the supreme law of the land?",
                answer: "The Constitution",
                acceptableAnswers: ["The Constitution", "U.S. Constitution"],
                audioFileName: nil
            )
        )
        .environmentObject(DataManager.shared)
    }
}

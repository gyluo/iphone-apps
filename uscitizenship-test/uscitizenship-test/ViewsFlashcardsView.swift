//
//  FlashcardsView.swift
//  uscitizenship-test
//
//  Created by Guoying Luo on 2/6/26.
//

import SwiftUI
import AVFoundation

struct FlashcardsView: View {
    @EnvironmentObject var dataManager: DataManager
    @Environment(\.dismiss) var dismiss
    @State private var currentIndex = 0
    @State private var isFlipped = false
    @State private var dragOffset: CGSize = .zero
    @State private var selectedCategory: CivicsQuestion.QuestionCategory?
    @State private var showFavoritesOnly = false
    
    private var questions: [CivicsQuestion] {
        if showFavoritesOnly {
            return dataManager.getFavoriteQuestions()
        } else if let category = selectedCategory {
            return dataManager.getQuestionsByCategory(category)
        } else {
            return dataManager.questions
        }
    }
    
    private var currentQuestion: CivicsQuestion? {
        guard currentIndex < questions.count else { return nil }
        return questions[currentIndex]
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // Progress indicator
                progressBar
                
                // Filter controls
                filterControls
                
                if let question = currentQuestion {
                    // Main flashcard
                    flashcardView(for: question)
                        .padding(.horizontal)
                    
                    // Controls
                    controlButtons
                } else {
                    emptyStateView
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Flashcards")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    // MARK: - Progress Bar
    
    private var progressBar: some View {
        VStack(spacing: 8) {
            HStack {
                Text("\(currentIndex + 1) of \(questions.count)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                Spacer()
                
                Text("\(Int((Double(currentIndex + 1) / Double(max(1, questions.count))) * 100))%")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                    
                    Rectangle()
                        .fill(Color.blue)
                        .frame(width: geometry.size.width * (Double(currentIndex + 1) / Double(max(1, questions.count))))
                }
            }
            .frame(height: 4)
            .clipShape(Capsule())
        }
    }
    
    // MARK: - Filter Controls
    
    private var filterControls: some View {
        HStack {
            Menu {
                Button(action: { selectedCategory = nil }) {
                    Label("All Questions", systemImage: selectedCategory == nil ? "checkmark" : "")
                }
                
                Divider()
                
                ForEach(CivicsQuestion.QuestionCategory.allCases, id: \.self) { category in
                    Button(action: {
                        selectedCategory = category
                        currentIndex = 0
                        isFlipped = false
                    }) {
                        Label(category.rawValue, systemImage: selectedCategory == category ? "checkmark" : category.icon)
                    }
                }
            } label: {
                HStack {
                    Image(systemName: "line.3.horizontal.decrease.circle")
                    Text(selectedCategory?.rawValue ?? "All Categories")
                        .font(.subheadline)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.blue.opacity(0.1))
                .clipShape(Capsule())
            }
            
            Spacer()
            
            Button(action: {
                showFavoritesOnly.toggle()
                currentIndex = 0
                isFlipped = false
            }) {
                Image(systemName: showFavoritesOnly ? "star.fill" : "star")
                    .foregroundStyle(showFavoritesOnly ? .yellow : .secondary)
                    .padding(8)
                    .background(Color.gray.opacity(0.1))
                    .clipShape(Circle())
            }
        }
    }
    
    // MARK: - Flashcard View
    
    private func flashcardView(for question: CivicsQuestion) -> some View {
        ZStack {
            // Back (Answer)
            FlashcardFace(
                content: question.answer,
                isAnswer: true,
                icon: "checkmark.circle.fill"
            )
            .rotation3DEffect(
                .degrees(isFlipped ? 0 : 180),
                axis: (x: 0, y: 1, z: 0)
            )
            .opacity(isFlipped ? 1 : 0)
            
            // Front (Question)
            FlashcardFace(
                content: question.question,
                isAnswer: false,
                icon: "questionmark.circle.fill"
            )
            .rotation3DEffect(
                .degrees(isFlipped ? 180 : 0),
                axis: (x: 0, y: 1, z: 0)
            )
            .opacity(isFlipped ? 0 : 1)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 400)
        .offset(dragOffset)
        .rotationEffect(.degrees(Double(dragOffset.width) / 20))
        .gesture(
            DragGesture()
                .onChanged { gesture in
                    dragOffset = gesture.translation
                }
                .onEnded { gesture in
                    if abs(gesture.translation.width) > 100 {
                        // Swipe to next/previous
                        if gesture.translation.width > 0 {
                            goToPrevious()
                        } else {
                            goToNext()
                        }
                    }
                    withAnimation(.spring()) {
                        dragOffset = .zero
                    }
                }
        )
        .onTapGesture {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                isFlipped.toggle()
            }
        }
    }
    
    // MARK: - Control Buttons
    
    private var controlButtons: some View {
        HStack(spacing: 40) {
            // Previous
            Button(action: goToPrevious) {
                Image(systemName: "arrow.left.circle.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(.blue)
            }
            .disabled(currentIndex == 0)
            .opacity(currentIndex == 0 ? 0.3 : 1)
            
            // Favorite
            Button(action: toggleFavorite) {
                Image(systemName: isFavorite ? "star.fill" : "star")
                    .font(.system(size: 36))
                    .foregroundStyle(.yellow)
            }
            
            // Flip
            Button(action: {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    isFlipped.toggle()
                }
            }) {
                Image(systemName: "arrow.2.squarepath")
                    .font(.system(size: 36))
                    .foregroundStyle(.purple)
            }
            
            // Audio (placeholder - would integrate AVSpeechSynthesizer)
            Button(action: speakCurrentCard) {
                Image(systemName: "speaker.wave.2.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(.green)
            }
            
            // Next
            Button(action: goToNext) {
                Image(systemName: "arrow.right.circle.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(.blue)
            }
            .disabled(currentIndex >= questions.count - 1)
            .opacity(currentIndex >= questions.count - 1 ? 0.3 : 1)
        }
    }
    
    // MARK: - Empty State
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "tray")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            
            Text("No Questions Available")
                .font(.title3)
                .fontWeight(.semibold)
            
            Text("Try changing your filters or add some favorites")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
    
    // MARK: - Helper Methods
    
    private var isFavorite: Bool {
        guard let question = currentQuestion else { return false }
        return dataManager.getProgress(for: question.id).isFavorite
    }
    
    private func toggleFavorite() {
        guard let question = currentQuestion else { return }
        dataManager.toggleFavorite(for: question.id)
    }
    
    private func goToNext() {
        guard currentIndex < questions.count - 1 else { return }
        withAnimation {
            currentIndex += 1
            isFlipped = false
        }
    }
    
    private func goToPrevious() {
        guard currentIndex > 0 else { return }
        withAnimation {
            currentIndex -= 1
            isFlipped = false
        }
    }
    
    private func speakCurrentCard() {
        guard let question = currentQuestion else { return }
        let text = isFlipped ? question.answer : question.question
        
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = 0.5
        
        let synthesizer = AVSpeechSynthesizer()
        synthesizer.speak(utterance)
    }
}

// MARK: - Flashcard Face Component

struct FlashcardFace: View {
    let content: String
    let isAnswer: Bool
    let icon: String
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: icon)
                .font(.system(size: 40))
                .foregroundStyle(isAnswer ? .green : .blue)
            
            Text(isAnswer ? "Answer" : "Question")
                .font(.caption)
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .tracking(1.5)
            
            ScrollView {
                Text(content)
                    .font(.title3)
                    .multilineTextAlignment(.center)
                    .padding()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 20, y: 10)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(isAnswer ? Color.green.opacity(0.3) : Color.blue.opacity(0.3), lineWidth: 2)
        )
    }
}

#Preview {
    FlashcardsView()
        .environmentObject(DataManager.shared)
}

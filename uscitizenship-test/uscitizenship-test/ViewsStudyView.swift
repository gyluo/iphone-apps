//
//  StudyView.swift
//  uscitizenship-test
//
//  Created by Guoying Luo on 2/6/26.
//

import SwiftUI

struct StudyView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var searchText = ""
    @State private var selectedCategory: CivicsQuestion.QuestionCategory?
    @State private var showFavoritesOnly = false
    
    private var filteredQuestions: [CivicsQuestion] {
        var questions = dataManager.questions
        
        // Filter by category
        if let category = selectedCategory {
            questions = questions.filter { $0.category == category }
        }
        
        // Filter by favorites
        if showFavoritesOnly {
            questions = questions.filter { dataManager.getProgress(for: $0.id).isFavorite }
        }
        
        // Filter by search text
        if !searchText.isEmpty {
            questions = questions.filter {
                $0.question.localizedCaseInsensitiveContains(searchText) ||
                $0.answer.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return questions
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Filter controls
                filterSection
                
                // Questions list
                questionsList
            }
            .navigationTitle("Study")
            .searchable(text: $searchText, prompt: "Search questions...")
        }
    }
    
    // MARK: - Filter Section
    
    private var filterSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                // All questions chip
                FilterChip(
                    title: "All",
                    isSelected: selectedCategory == nil && !showFavoritesOnly,
                    icon: "list.bullet"
                ) {
                    selectedCategory = nil
                    showFavoritesOnly = false
                }
                
                // Favorites chip
                FilterChip(
                    title: "Favorites",
                    isSelected: showFavoritesOnly,
                    icon: "star.fill"
                ) {
                    showFavoritesOnly.toggle()
                    selectedCategory = nil
                }
                
                Divider()
                    .frame(height: 20)
                
                // Category chips
                ForEach(CivicsQuestion.QuestionCategory.allCases, id: \.self) { category in
                    FilterChip(
                        title: category.rawValue,
                        isSelected: selectedCategory == category,
                        icon: category.icon
                    ) {
                        if selectedCategory == category {
                            selectedCategory = nil
                        } else {
                            selectedCategory = category
                            showFavoritesOnly = false
                        }
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
        .background(Color(.systemGroupedBackground))
    }
    
    // MARK: - Questions List
    
    private var questionsList: some View {
        Group {
            if filteredQuestions.isEmpty {
                emptyStateView
            } else {
                List {
                    ForEach(filteredQuestions) { question in
                        NavigationLink {
                            QuestionDetailView(question: question)
                        } label: {
                            QuestionRow(question: question)
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
    }
    
    // MARK: - Empty State
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            
            Text("No Questions Found")
                .font(.title3)
                .fontWeight(.semibold)
            
            Text("Try adjusting your filters or search terms")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }
}

// MARK: - Question Row

struct QuestionRow: View {
    let question: CivicsQuestion
    @EnvironmentObject var dataManager: DataManager
    
    private var progress: QuestionProgress {
        dataManager.getProgress(for: question.id)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                // Category badge
                Label(question.category.rawValue, systemImage: question.category.icon)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.blue.opacity(0.1))
                    .foregroundStyle(.blue)
                    .clipShape(Capsule())
                
                Spacer()
                
                // Favorite indicator
                if progress.isFavorite {
                    Image(systemName: "star.fill")
                        .foregroundStyle(.yellow)
                        .font(.caption)
                }
                
                // Study count
                if progress.timesStudied > 0 {
                    HStack(spacing: 4) {
                        Image(systemName: "book.fill")
                        Text("\(progress.timesStudied)")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }
            
            Text(question.question)
                .font(.body)
                .lineLimit(2)
            
            // Accuracy indicator
            if progress.timesStudied > 0 {
                HStack {
                    Text("Accuracy:")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    Text("\(Int(progress.accuracy * 100))%")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(accuracyColor(progress.accuracy))
                    
                    Spacer()
                    
                    // Mini progress bar
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                            
                            Rectangle()
                                .fill(accuracyColor(progress.accuracy))
                                .frame(width: geometry.size.width * progress.accuracy)
                        }
                    }
                    .frame(height: 4)
                    .clipShape(Capsule())
                    .frame(width: 60)
                }
            }
        }
        .padding(.vertical, 4)
    }
    
    private func accuracyColor(_ accuracy: Double) -> Color {
        if accuracy >= 0.8 { return .green }
        if accuracy >= 0.6 { return .orange }
        return .red
    }
}

// MARK: - Filter Chip

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let icon: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.subheadline)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(isSelected ? Color.blue : Color(.systemGray5))
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
    }
}

// MARK: - Category Questions View

struct CategoryQuestionsView: View {
    let category: CivicsQuestion.QuestionCategory
    @EnvironmentObject var dataManager: DataManager
    
    private var questions: [CivicsQuestion] {
        dataManager.getQuestionsByCategory(category)
    }
    
    var body: some View {
        List {
            ForEach(questions) { question in
                NavigationLink {
                    QuestionDetailView(question: question)
                } label: {
                    QuestionRow(question: question)
                }
            }
        }
        .navigationTitle(category.rawValue)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        StudyView()
            .environmentObject(DataManager.shared)
    }
}

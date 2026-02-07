//
//  HomeView.swift
//  uscitizenship-test
//
//  Created by Guoying Luo on 2/6/26.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var showingDailyTest = false
    @State private var showingFlashcards = false
    @State private var showingMockInterview = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Welcome Banner
                    welcomeBanner
                    
                    // Quick Actions
                    quickActionsSection
                    
                    // Study Stats Overview
                    statsOverviewSection
                    
                    // Categories
                    categoriesSection
                }
                .padding()
            }
            .navigationTitle("US Citizenship")
            .sheet(isPresented: $showingDailyTest) {
                DailyTestView()
            }
            .sheet(isPresented: $showingFlashcards) {
                FlashcardsView()
            }
            .sheet(isPresented: $showingMockInterview) {
                MockInterviewView()
            }
        }
    }
    
    // MARK: - Welcome Banner
    
    private var welcomeBanner: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "flag.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(.blue, .red)
                
                VStack(alignment: .leading) {
                    Text("Welcome!")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Ready to become a U.S. Citizen?")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
            }
            .padding()
            .background(
                LinearGradient(
                    colors: [Color.blue.opacity(0.1), Color.red.opacity(0.1)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
    
    // MARK: - Quick Actions
    
    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Quick Start")
                .font(.title3)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                QuickActionCard(
                    title: "Daily Practice",
                    subtitle: "\(dataManager.userStats.currentStreak) day streak 🔥",
                    icon: "calendar",
                    color: .orange
                ) {
                    showingDailyTest = true
                }
                
                QuickActionCard(
                    title: "Flashcards",
                    subtitle: "\(dataManager.questions.count) questions available",
                    icon: "rectangle.stack.fill",
                    color: .blue
                ) {
                    showingFlashcards = true
                }
                
                QuickActionCard(
                    title: "Mock Interview",
                    subtitle: "Practice with realistic scenarios",
                    icon: "person.wave.2.fill",
                    color: .green
                ) {
                    showingMockInterview = true
                }
            }
        }
    }
    
    // MARK: - Stats Overview
    
    private var statsOverviewSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Your Progress")
                .font(.title3)
                .fontWeight(.semibold)
            
            HStack(spacing: 12) {
                StatCard(
                    value: "\(dataManager.userStats.totalQuestionsStudied)",
                    label: "Questions Studied",
                    icon: "book.fill",
                    color: .blue
                )
                
                StatCard(
                    value: "\(dataManager.userStats.totalTestsTaken)",
                    label: "Tests Taken",
                    icon: "checkmark.circle.fill",
                    color: .green
                )
                
                StatCard(
                    value: String(format: "%.0f%%", dataManager.getOverallAccuracy() * 100),
                    label: "Accuracy",
                    icon: "target",
                    color: .orange
                )
            }
        }
    }
    
    // MARK: - Categories
    
    private var categoriesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Study by Category")
                .font(.title3)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(CivicsQuestion.QuestionCategory.allCases, id: \.self) { category in
                    NavigationLink {
                        CategoryQuestionsView(category: category)
                    } label: {
                        CategoryCard(category: category)
                    }
                }
            }
        }
    }
}

// MARK: - Supporting Views

struct QuickActionCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 32))
                    .foregroundStyle(color)
                    .frame(width: 60, height: 60)
                    .background(color.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundStyle(.secondary)
            }
            .padding()
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
        }
    }
}

struct StatCard: View {
    let value: String
    let label: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }
}

struct CategoryCard: View {
    let category: CivicsQuestion.QuestionCategory
    @EnvironmentObject var dataManager: DataManager
    
    var questionCount: Int {
        dataManager.getQuestionsByCategory(category).count
    }
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: category.icon)
                .font(.system(size: 32))
                .foregroundStyle(.blue)
            
            Text(category.rawValue)
                .font(.subheadline)
                .fontWeight(.medium)
                .multilineTextAlignment(.center)
                .foregroundStyle(.primary)
            
            Text("\(questionCount) questions")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }
}

#Preview {
    NavigationStack {
        HomeView()
            .environmentObject(DataManager.shared)
    }
}

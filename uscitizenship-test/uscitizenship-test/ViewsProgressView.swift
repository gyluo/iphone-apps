//
//  ProgressView.swift
//  uscitizenship-test
//
//  Created by Guoying Luo on 2/6/26.
//

import SwiftUI
import Charts

struct ProgressView: View {
    @EnvironmentObject var dataManager: DataManager
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Overall stats
                    overallStatsSection
                    
                    // Study streak
                    streakSection
                    
                    // Performance by category
                    categoryPerformanceSection
                    
                    // Recent activity
                    recentActivitySection
                    
                    // Test history
                    testHistorySection
                }
                .padding()
            }
            .navigationTitle("Progress")
        }
    }
    
    // MARK: - Overall Stats
    
    private var overallStatsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Overview")
                .font(.headline)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ProgressStatCard(
                    value: "\(dataManager.userStats.totalQuestionsStudied)",
                    label: "Questions Studied",
                    icon: "book.fill",
                    color: .blue
                )
                
                ProgressStatCard(
                    value: "\(dataManager.userStats.totalTestsTaken)",
                    label: "Tests Completed",
                    icon: "checkmark.circle.fill",
                    color: .green
                )
                
                ProgressStatCard(
                    value: String(format: "%.0f%%", dataManager.getOverallAccuracy() * 100),
                    label: "Overall Accuracy",
                    icon: "target",
                    color: .orange
                )
                
                ProgressStatCard(
                    value: studyTimeString,
                    label: "Study Time",
                    icon: "clock.fill",
                    color: .purple
                )
            }
        }
    }
    
    private var studyTimeString: String {
        let hours = Int(dataManager.userStats.totalStudyTimeSeconds) / 3600
        let minutes = (Int(dataManager.userStats.totalStudyTimeSeconds) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    // MARK: - Streak Section
    
    private var streakSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Study Streak")
                .font(.headline)
            
            HStack(spacing: 16) {
                VStack(spacing: 8) {
                    HStack(spacing: 4) {
                        Text("\(dataManager.userStats.currentStreak)")
                            .font(.system(size: 48, weight: .bold))
                        
                        Text("🔥")
                            .font(.system(size: 48))
                    }
                    
                    Text("Current Streak")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    LinearGradient(
                        colors: [Color.orange.opacity(0.2), Color.red.opacity(0.2)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                VStack(spacing: 8) {
                    Text("\(dataManager.userStats.longestStreak)")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundStyle(.blue)
                    
                    Text("Best Streak")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }
    
    // MARK: - Category Performance
    
    private var categoryPerformanceSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Performance by Category")
                .font(.headline)
            
            VStack(spacing: 12) {
                ForEach(CivicsQuestion.QuestionCategory.allCases, id: \.self) { category in
                    CategoryPerformanceRow(category: category)
                }
            }
        }
    }
    
    // MARK: - Recent Activity
    
    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Recent Activity")
                .font(.headline)
            
            if let lastStudyDate = dataManager.userStats.lastStudyDate {
                HStack {
                    Image(systemName: "calendar")
                        .foregroundStyle(.blue)
                    
                    Text("Last studied: \(lastStudyDate, style: .relative) ago")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                Text("No activity yet - start studying to track your progress!")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }
    
    // MARK: - Test History
    
    private var testHistorySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Recent Tests")
                    .font(.headline)
                
                Spacer()
                
                if !dataManager.testSessions.isEmpty {
                    NavigationLink {
                        TestHistoryView()
                    } label: {
                        Text("View All")
                            .font(.subheadline)
                            .foregroundStyle(.blue)
                    }
                }
            }
            
            if dataManager.testSessions.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "chart.bar")
                        .font(.system(size: 40))
                        .foregroundStyle(.secondary)
                    
                    Text("No tests completed yet")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 32)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                VStack(spacing: 12) {
                    ForEach(dataManager.testSessions.suffix(3).reversed()) { session in
                        TestSessionRow(session: session)
                    }
                }
            }
        }
    }
}

// MARK: - Progress Stat Card

struct ProgressStatCard: View {
    let value: String
    let label: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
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
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }
}

// MARK: - Category Performance Row

struct CategoryPerformanceRow: View {
    let category: CivicsQuestion.QuestionCategory
    @EnvironmentObject var dataManager: DataManager
    
    private var categoryStats: (studied: Int, correct: Int, total: Int) {
        let questions = dataManager.getQuestionsByCategory(category)
        var studied = 0
        var correct = 0
        var total = 0
        
        for question in questions {
            let progress = dataManager.getProgress(for: question.id)
            if progress.timesStudied > 0 {
                studied += 1
                correct += progress.timesCorrect
                total += progress.timesCorrect + progress.timesIncorrect
            }
        }
        
        return (studied, correct, total)
    }
    
    private var accuracy: Double {
        let stats = categoryStats
        return stats.total > 0 ? Double(stats.correct) / Double(stats.total) : 0
    }
    
    private var accuracyColor: Color {
        if accuracy >= 0.8 { return .green }
        if accuracy >= 0.6 { return .orange }
        return .red
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label(category.rawValue, systemImage: category.icon)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                if categoryStats.studied > 0 {
                    Text("\(Int(accuracy * 100))%")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(accuracyColor)
                }
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                    
                    Rectangle()
                        .fill(accuracyColor)
                        .frame(width: geometry.size.width * accuracy)
                }
            }
            .frame(height: 6)
            .clipShape(Capsule())
            
            Text("\(categoryStats.studied) questions studied")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }
}

// MARK: - Test History View

struct TestHistoryView: View {
    @EnvironmentObject var dataManager: DataManager
    
    var body: some View {
        List {
            ForEach(dataManager.testSessions.reversed()) { session in
                TestSessionRow(session: session)
                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                    .listRowBackground(Color.clear)
            }
        }
        .listStyle(.plain)
        .navigationTitle("Test History")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        ProgressView()
            .environmentObject(DataManager.shared)
    }
}

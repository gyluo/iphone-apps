//
//  PracticeTestView.swift
//  uscitizenship-test
//
//  Created by Guoying Luo on 2/6/26.
//

import SwiftUI

struct PracticeTestView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var showingTestSetup = false
    @State private var showingDailyTest = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    headerSection
                    
                    // Test modes
                    testModesSection
                    
                    // Recent tests
                    recentTestsSection
                }
                .padding()
            }
            .navigationTitle("Practice Tests")
            .sheet(isPresented: $showingTestSetup) {
                TestSetupView()
            }
            .sheet(isPresented: $showingDailyTest) {
                DailyTestView()
            }
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 60))
                .foregroundStyle(.blue)
            
            Text("Ready to Test Your Knowledge?")
                .font(.title2)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
            
            Text("Choose a test mode below to begin")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.blue.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    // MARK: - Test Modes Section
    
    private var testModesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Choose Test Mode")
                .font(.headline)
            
            VStack(spacing: 12) {
                TestModeCard(
                    title: "Daily Practice",
                    description: "Adaptive test based on your performance",
                    icon: "calendar.badge.clock",
                    color: .orange,
                    badge: "Recommended"
                ) {
                    showingDailyTest = true
                }
                
                TestModeCard(
                    title: "Quick Test",
                    description: "10 random questions for quick practice",
                    icon: "bolt.fill",
                    color: .yellow,
                    badge: nil
                ) {
                    showingTestSetup = true
                }
                
                TestModeCard(
                    title: "Full Practice Test",
                    description: "Simulate the official 20-question test",
                    icon: "doc.text.fill",
                    color: .blue,
                    badge: nil
                ) {
                    showingTestSetup = true
                }
                
                TestModeCard(
                    title: "Category Focus",
                    description: "Focus on specific question categories",
                    icon: "square.grid.2x2.fill",
                    color: .purple,
                    badge: nil
                ) {
                    showingTestSetup = true
                }
                
                TestModeCard(
                    title: "Weak Areas",
                    description: "Practice questions you struggle with",
                    icon: "chart.line.uptrend.xyaxis",
                    color: .red,
                    badge: nil
                ) {
                    showingTestSetup = true
                }
            }
        }
    }
    
    // MARK: - Recent Tests Section
    
    private var recentTestsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Recent Tests")
                    .font(.headline)
                
                Spacer()
                
                if !dataManager.testSessions.isEmpty {
                    NavigationLink {
                        TestHistoryView()
                    } label: {
                        Text("See All")
                            .font(.subheadline)
                            .foregroundStyle(.blue)
                    }
                }
            }
            
            if dataManager.testSessions.isEmpty {
                emptyTestsView
            } else {
                VStack(spacing: 12) {
                    ForEach(dataManager.testSessions.suffix(3).reversed()) { session in
                        TestSessionRow(session: session)
                    }
                }
            }
        }
    }
    
    // MARK: - Empty State
    
    private var emptyTestsView: some View {
        VStack(spacing: 12) {
            Image(systemName: "tray")
                .font(.system(size: 40))
                .foregroundStyle(.secondary)
            
            Text("No tests taken yet")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            Text("Start your first practice test above!")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Test Mode Card

struct TestModeCard: View {
    let title: String
    let description: String
    let icon: String
    let color: Color
    let badge: String?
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
                    HStack {
                        Text(title)
                            .font(.headline)
                            .foregroundStyle(.primary)
                        
                        if let badge = badge {
                            Text(badge)
                                .font(.caption2)
                                .fontWeight(.semibold)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.orange)
                                .foregroundStyle(.white)
                                .clipShape(Capsule())
                        }
                    }
                    
                    Text(description)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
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

// MARK: - Test Session Row

struct TestSessionRow: View {
    let session: TestSession
    
    private var scoreColor: Color {
        if session.score >= 0.8 { return .green }
        if session.score >= 0.6 { return .orange }
        return .red
    }
    
    var body: some View {
        HStack(spacing: 16) {
            // Score circle
            ZStack {
                Circle()
                    .stroke(scoreColor.opacity(0.2), lineWidth: 4)
                
                Circle()
                    .trim(from: 0, to: session.score)
                    .stroke(scoreColor, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                
                Text("\(Int(session.score * 100))%")
                    .font(.headline)
                    .foregroundStyle(scoreColor)
            }
            .frame(width: 60, height: 60)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(session.testType.rawValue)
                    .font(.headline)
                
                HStack {
                    Text("\(session.correctCount)/\(session.totalQuestions) correct")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    Text("•")
                        .foregroundStyle(.secondary)
                    
                    Text(session.date, style: .date)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }
}

// MARK: - Test Setup View

struct TestSetupView: View {
    @EnvironmentObject var dataManager: DataManager
    @Environment(\.dismiss) var dismiss
    @State private var questionCount = 10
    @State private var selectedCategories: Set<CivicsQuestion.QuestionCategory> = []
    @State private var includeTimer = false
    @State private var timerMinutes = 10
    @State private var showingTest = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Test Settings") {
                    Stepper("Questions: \(questionCount)", value: $questionCount, in: 5...25, step: 5)
                    
                    Toggle("Include Timer", isOn: $includeTimer)
                    
                    if includeTimer {
                        Stepper("Time: \(timerMinutes) minutes", value: $timerMinutes, in: 5...30, step: 5)
                    }
                }
                
                Section("Categories") {
                    if selectedCategories.isEmpty {
                        Text("All categories (random)")
                            .foregroundStyle(.secondary)
                    }
                    
                    ForEach(CivicsQuestion.QuestionCategory.allCases, id: \.self) { category in
                        Toggle(isOn: Binding(
                            get: { selectedCategories.contains(category) },
                            set: { isSelected in
                                if isSelected {
                                    selectedCategories.insert(category)
                                } else {
                                    selectedCategories.remove(category)
                                }
                            }
                        )) {
                            Label(category.rawValue, systemImage: category.icon)
                        }
                    }
                }
            }
            .navigationTitle("Setup Test")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Start") {
                        showingTest = true
                    }
                }
            }
            .fullScreenCover(isPresented: $showingTest) {
                dismiss()
            } content: {
                TestSessionView(
                    questions: getSelectedQuestions(),
                    timeLimit: includeTimer ? TimeInterval(timerMinutes * 60) : nil
                )
            }
        }
    }
    
    private func getSelectedQuestions() -> [CivicsQuestion] {
        var questions: [CivicsQuestion]
        
        if selectedCategories.isEmpty {
            questions = dataManager.questions
        } else {
            questions = dataManager.questions.filter { selectedCategories.contains($0.category) }
        }
        
        return Array(questions.shuffled().prefix(questionCount))
    }
}

#Preview {
    NavigationStack {
        PracticeTestView()
            .environmentObject(DataManager.shared)
    }
}

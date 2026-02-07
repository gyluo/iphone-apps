//
//  DailyTestView.swift
//  uscitizenship-test
//
//  Created by Guoying Luo on 2/6/26.
//

import SwiftUI

struct DailyTestView: View {
    @EnvironmentObject var dataManager: DataManager
    @Environment(\.dismiss) var dismiss
    @State private var showingTest = false
    
    private var dailyQuestions: [CivicsQuestion] {
        dataManager.getDailyQuestions(count: 10)
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    dailyTestHeader
                    
                    // Streak info
                    streakSection
                    
                    // Today's focus
                    focusSection
                    
                    // Start button
                    Button(action: {
                        showingTest = true
                    }) {
                        Label("Start Daily Practice", systemImage: "play.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.orange)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding()
            }
            .navigationTitle("Daily Practice")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .fullScreenCover(isPresented: $showingTest) {
                dismiss()
            } content: {
                TestSessionView(questions: dailyQuestions, timeLimit: nil)
            }
        }
    }
    
    // MARK: - Daily Test Header
    
    private var dailyTestHeader: some View {
        VStack(spacing: 12) {
            Image(systemName: "calendar.badge.clock")
                .font(.system(size: 60))
                .foregroundStyle(.orange)
            
            Text("Today's Practice")
                .font(.title)
                .fontWeight(.bold)
            
            Text("Personalized questions based on your performance")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.orange.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    // MARK: - Streak Section
    
    private var streakSection: some View {
        HStack(spacing: 16) {
            VStack(spacing: 8) {
                HStack(spacing: 4) {
                    Text("\(dataManager.userStats.currentStreak)")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text("🔥")
                        .font(.title)
                }
                
                Text("Current Streak")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
            
            VStack(spacing: 8) {
                Text("\(dataManager.userStats.longestStreak)")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("Best Streak")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
        }
    }
    
    // MARK: - Focus Section
    
    private var focusSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Today's Focus")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 12) {
                FocusItem(
                    icon: "target",
                    title: "Smart Selection",
                    description: "Questions chosen based on your weak areas"
                )
                
                FocusItem(
                    icon: "clock.arrow.circlepath",
                    title: "Spaced Repetition",
                    description: "Review questions at optimal intervals"
                )
                
                FocusItem(
                    icon: "chart.line.uptrend.xyaxis",
                    title: "Progress Tracking",
                    description: "Build your streak and improve daily"
                )
            }
        }
    }
}

// MARK: - Focus Item

struct FocusItem: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.orange)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }
}

#Preview {
    DailyTestView()
        .environmentObject(DataManager.shared)
}

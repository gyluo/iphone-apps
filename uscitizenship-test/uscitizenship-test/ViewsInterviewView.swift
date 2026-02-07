//
//  InterviewView.swift
//  uscitizenship-test
//
//  Created by Guoying Luo on 2/6/26.
//

import SwiftUI

struct InterviewView: View {
    @State private var showingMockInterview = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    interviewHeader
                    
                    // What to expect
                    expectationsSection
                    
                    // Tips
                    tipsSection
                    
                    // Start button
                    Button(action: {
                        showingMockInterview = true
                    }) {
                        Label("Start Mock Interview", systemImage: "mic.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding()
            }
            .navigationTitle("Interview Practice")
            .sheet(isPresented: $showingMockInterview) {
                MockInterviewView()
            }
        }
    }
    
    // MARK: - Header
    
    private var interviewHeader: some View {
        VStack(spacing: 12) {
            Image(systemName: "person.wave.2.fill")
                .font(.system(size: 60))
                .foregroundStyle(.green)
            
            Text("Mock Interview")
                .font(.title)
                .fontWeight(.bold)
            
            Text("Practice with realistic citizenship interview scenarios")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.green.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    // MARK: - Expectations Section
    
    private var expectationsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("What to Expect")
                .font(.headline)
            
            VStack(spacing: 12) {
                ExpectationItem(
                    number: 1,
                    title: "10 Random Questions",
                    description: "Answer questions just like in the real interview"
                )
                
                ExpectationItem(
                    number: 2,
                    title: "Voice Guidance",
                    description: "Questions will be read aloud to you"
                )
                
                ExpectationItem(
                    number: 3,
                    title: "Type or Speak",
                    description: "Provide your answers via text or voice"
                )
                
                ExpectationItem(
                    number: 4,
                    title: "Immediate Feedback",
                    description: "See correct answers and explanations"
                )
            }
        }
    }
    
    // MARK: - Tips Section
    
    private var tipsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Interview Tips")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 12) {
                TipItem(
                    icon: "checkmark.circle.fill",
                    text: "Speak clearly and confidently",
                    color: .green
                )
                
                TipItem(
                    icon: "ear.fill",
                    text: "Listen carefully to each question",
                    color: .blue
                )
                
                TipItem(
                    icon: "exclamationmark.triangle.fill",
                    text: "If you don't understand, ask the officer to repeat",
                    color: .orange
                )
                
                TipItem(
                    icon: "hand.raised.fill",
                    text: "Be honest - it's okay to say you don't know",
                    color: .purple
                )
            }
        }
    }
}

// MARK: - Supporting Views

struct ExpectationItem: View {
    let number: Int
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.green.opacity(0.2))
                    .frame(width: 40, height: 40)
                
                Text("\(number)")
                    .font(.headline)
                    .foregroundStyle(.green)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }
}

struct TipItem: View {
    let icon: String
    let text: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .frame(width: 24)
            
            Text(text)
                .font(.subheadline)
        }
    }
}

// MARK: - Mock Interview View

struct MockInterviewView: View {
    @EnvironmentObject var dataManager: DataManager
    @Environment(\.dismiss) var dismiss
    
    private let interviewQuestions: [CivicsQuestion]
    
    init() {
        // Select 10 random questions for the interview
        self.interviewQuestions = DataManager.shared.getRandomQuestions(count: 10)
    }
    
    var body: some View {
        TestSessionView(questions: interviewQuestions, timeLimit: nil)
    }
}

#Preview {
    NavigationStack {
        InterviewView()
            .environmentObject(DataManager.shared)
    }
}

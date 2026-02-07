//
//  SettingsView.swift
//  uscitizenship-test
//
//  Created by Guoying Luo on 2/6/26.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var dataManager: DataManager
    @AppStorage("isDarkMode") private var isDarkMode = false
    @AppStorage("autoPlayAudio") private var autoPlayAudio = false
    @AppStorage("showHints") private var showHints = true
    @AppStorage("dailyReminderEnabled") private var dailyReminderEnabled = false
    @AppStorage("reminderTime") private var reminderTime = Date()
    
    @State private var zipCode = ""
    @State private var showingLanguageSheet = false
    @State private var showingResetAlert = false
    
    var body: some View {
        NavigationStack {
            Form {
                // Profile section
                profileSection
                
                // Appearance
                appearanceSection
                
                // Study preferences
                studyPreferencesSection
                
                // Notifications
                notificationsSection
                
                // Local information
                localInfoSection
                
                // About
                aboutSection
                
                // Data management
                dataSection
            }
            .navigationTitle("Settings")
            .onAppear {
                zipCode = dataManager.userStats.zipCode ?? ""
            }
            .sheet(isPresented: $showingLanguageSheet) {
                LanguageSelectionView()
            }
            .alert("Reset All Data?", isPresented: $showingResetAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Reset", role: .destructive) {
                    resetAllData()
                }
            } message: {
                Text("This will delete all your progress, test history, and settings. This action cannot be undone.")
            }
        }
    }
    
    // MARK: - Profile Section
    
    private var profileSection: some View {
        Section {
            VStack(spacing: 12) {
                Image(systemName: "person.circle.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.blue)
                
                VStack(spacing: 4) {
                    Text("US Citizenship Student")
                        .font(.headline)
                    
                    Text("Member since \(dataManager.userStats.lastStudyDate ?? Date(), style: .date)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical)
        }
    }
    
    // MARK: - Appearance Section
    
    private var appearanceSection: some View {
        Section("Appearance") {
            Toggle(isOn: $isDarkMode) {
                Label("Dark Mode", systemImage: "moon.fill")
            }
            .onChange(of: isDarkMode) { _, newValue in
                // Note: In a real app, you'd need to apply this to the window scene
                // For now, this demonstrates the UI pattern
            }
        }
    }
    
    // MARK: - Study Preferences
    
    private var studyPreferencesSection: some View {
        Section("Study Preferences") {
            Toggle(isOn: $autoPlayAudio) {
                Label("Auto-play Audio", systemImage: "speaker.wave.2.fill")
            }
            
            Toggle(isOn: $showHints) {
                Label("Show Hints", systemImage: "lightbulb.fill")
            }
            
            Button(action: { showingLanguageSheet = true }) {
                HStack {
                    Label("Language", systemImage: "globe")
                        .foregroundStyle(.primary)
                    
                    Spacer()
                    
                    Text(languageName(for: dataManager.userStats.preferredLanguage))
                        .foregroundStyle(.secondary)
                    
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
        }
    }
    
    // MARK: - Notifications Section
    
    private var notificationsSection: some View {
        Section {
            Toggle(isOn: $dailyReminderEnabled) {
                Label("Daily Study Reminder", systemImage: "bell.fill")
            }
            
            if dailyReminderEnabled {
                DatePicker(
                    "Reminder Time",
                    selection: $reminderTime,
                    displayedComponents: .hourAndMinute
                )
            }
        } header: {
            Text("Reminders")
        } footer: {
            Text("Get daily reminders to practice your citizenship test questions")
        }
    }
    
    // MARK: - Local Info Section
    
    private var localInfoSection: some View {
        Section {
            HStack {
                Label("ZIP Code", systemImage: "location.fill")
                
                TextField("Enter ZIP", text: $zipCode)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .onChange(of: zipCode) { _, newValue in
                        dataManager.userStats.zipCode = newValue
                        dataManager.saveData()
                    }
            }
            
            if let zip = dataManager.userStats.zipCode, !zip.isEmpty {
                NavigationLink {
                    LocalRepresentativesView(zipCode: zip)
                } label: {
                    Label("View Local Representatives", systemImage: "person.3.fill")
                }
            }
        } header: {
            Text("Local Information")
        } footer: {
            Text("Enter your ZIP code to view information about your local government representatives")
        }
    }
    
    // MARK: - About Section
    
    private var aboutSection: some View {
        Section("About") {
            HStack {
                Text("Version")
                Spacer()
                Text("1.0.0")
                    .foregroundStyle(.secondary)
            }
            
            Link(destination: URL(string: "https://www.uscis.gov/citizenship")!) {
                Label("Official USCIS Website", systemImage: "link")
            }
            
            NavigationLink {
                HelpView()
            } label: {
                Label("Help & Support", systemImage: "questionmark.circle")
            }
            
            NavigationLink {
                PrivacyView()
            } label: {
                Label("Privacy Policy", systemImage: "hand.raised.fill")
            }
        }
    }
    
    // MARK: - Data Section
    
    private var dataSection: some View {
        Section("Data") {
            Button(action: exportData) {
                Label("Export Progress", systemImage: "square.and.arrow.up")
            }
            
            Button(role: .destructive, action: { showingResetAlert = true }) {
                Label("Reset All Data", systemImage: "trash")
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func languageName(for code: String) -> String {
        let languages = [
            "en": "English",
            "es": "Español",
            "zh": "中文",
            "fr": "Français",
            "de": "Deutsch",
            "ja": "日本語",
            "ko": "한국어",
            "ar": "العربية",
            "hi": "हिन्दी",
            "pt": "Português",
            "ru": "Русский",
            "it": "Italiano"
        ]
        return languages[code] ?? "English"
    }
    
    private func exportData() {
        // In a real app, this would export data to a file
        // For now, just show an alert
    }
    
    private func resetAllData() {
        dataManager.questionProgress.removeAll()
        dataManager.testSessions.removeAll()
        dataManager.userStats = UserStats()
        dataManager.saveData()
    }
}

// MARK: - Language Selection View

struct LanguageSelectionView: View {
    @EnvironmentObject var dataManager: DataManager
    @Environment(\.dismiss) var dismiss
    
    private let languages = [
        ("en", "English", "🇺🇸"),
        ("es", "Español", "🇪🇸"),
        ("zh", "中文", "🇨🇳"),
        ("fr", "Français", "🇫🇷"),
        ("de", "Deutsch", "🇩🇪"),
        ("ja", "日本語", "🇯🇵"),
        ("ko", "한국어", "🇰🇷"),
        ("ar", "العربية", "🇸🇦"),
        ("hi", "हिन्दी", "🇮🇳"),
        ("pt", "Português", "🇵🇹"),
        ("ru", "Русский", "🇷🇺"),
        ("it", "Italiano", "🇮🇹")
    ]
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(languages, id: \.0) { code, name, flag in
                    Button(action: {
                        dataManager.userStats.preferredLanguage = code
                        dataManager.saveData()
                        dismiss()
                    }) {
                        HStack {
                            Text(flag)
                                .font(.title2)
                            
                            Text(name)
                                .foregroundStyle(.primary)
                            
                            Spacer()
                            
                            if dataManager.userStats.preferredLanguage == code {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.blue)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Select Language")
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
}

// MARK: - Local Representatives View

struct LocalRepresentativesView: View {
    let zipCode: String
    
    var body: some View {
        List {
            Section("Federal Representatives") {
                RepresentativeRow(
                    title: "U.S. Senators",
                    icon: "person.2.fill",
                    description: "Your state has 2 senators"
                )
                
                RepresentativeRow(
                    title: "U.S. Representative",
                    icon: "person.fill",
                    description: "Based on your congressional district"
                )
            }
            
            Section("State Government") {
                RepresentativeRow(
                    title: "Governor",
                    icon: "building.columns.fill",
                    description: "Your state's chief executive"
                )
                
                RepresentativeRow(
                    title: "State Legislators",
                    icon: "person.3.fill",
                    description: "Your state representatives"
                )
            }
            
            Section {
                Text("Representative information would be loaded based on ZIP code: \(zipCode)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding()
            }
        }
        .navigationTitle("Your Representatives")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct RepresentativeRow: View {
    let title: String
    let icon: String
    let description: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.blue)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Help View

struct HelpView: View {
    var body: some View {
        List {
            Section("Getting Started") {
                HelpItem(
                    question: "How do I use flashcards?",
                    answer: "Tap on a flashcard to flip it and see the answer. Swipe left or right to navigate between cards."
                )
                
                HelpItem(
                    question: "What is the daily practice?",
                    answer: "Daily practice provides adaptive questions based on your performance, focusing on areas where you need improvement."
                )
            }
            
            Section("Study Tips") {
                HelpItem(
                    question: "How many questions should I study daily?",
                    answer: "We recommend studying at least 10 questions per day to build a strong foundation."
                )
                
                HelpItem(
                    question: "What score do I need to pass?",
                    answer: "On the actual test, you need to answer 6 out of 10 questions correctly (60%)."
                )
            }
            
            Section("Support") {
                Link(destination: URL(string: "mailto:support@example.com")!) {
                    Label("Contact Support", systemImage: "envelope.fill")
                }
            }
        }
        .navigationTitle("Help & Support")
    }
}

struct HelpItem: View {
    let question: String
    let answer: String
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button(action: { isExpanded.toggle() }) {
                HStack {
                    Text(question)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                    
                    Spacer()
                    
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            
            if isExpanded {
                Text(answer)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Privacy View

struct PrivacyView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Privacy Policy")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("Last updated: February 6, 2026")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                privacySection(
                    title: "Data Collection",
                    content: "This app stores your study progress, test results, and settings locally on your device. We do not collect or transmit any personal information to external servers."
                )
                
                privacySection(
                    title: "Data Storage",
                    content: "All data is stored locally using iOS's secure storage mechanisms. Your data remains on your device and is included in your device backups."
                )
                
                privacySection(
                    title: "Third-Party Services",
                    content: "This app does not use any third-party analytics or advertising services."
                )
                
                privacySection(
                    title: "Your Rights",
                    content: "You can reset all data at any time from the Settings screen. This will permanently delete all your progress and preferences."
                )
            }
            .padding()
        }
        .navigationTitle("Privacy")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func privacySection(title: String, content: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            
            Text(content)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView()
            .environmentObject(DataManager.shared)
    }
}

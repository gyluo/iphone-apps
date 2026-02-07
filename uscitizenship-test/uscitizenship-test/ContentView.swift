//
//  ContentView.swift
//  uscitizenship-test
//
//  Created by Guoying Luo on 2/6/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var dataManager = DataManager.shared
    @State private var selectedTab: Tab = .home
    
    enum Tab {
        case home, study, practice, interview, progress, settings
    }
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(Tab.home)
            
            StudyView()
                .tabItem {
                    Label("Study", systemImage: "book.fill")
                }
                .tag(Tab.study)
            
            PracticeTestView()
                .tabItem {
                    Label("Practice", systemImage: "checkmark.circle.fill")
                }
                .tag(Tab.practice)
            
            InterviewView()
                .tabItem {
                    Label("Interview", systemImage: "mic.fill")
                }
                .tag(Tab.interview)
            
            ProgressView()
                .tabItem {
                    Label("Progress", systemImage: "chart.bar.fill")
                }
                .tag(Tab.progress)
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
                .tag(Tab.settings)
        }
        .environmentObject(dataManager)
    }
}

#Preview {
    ContentView()
}

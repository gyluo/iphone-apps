# 📱 App Architecture & Flow Diagram

## 🏗️ System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    uscitizenship_testApp                     │
│                    (App Entry Point)                         │
└────────────────────────────┬────────────────────────────────┘
                             │
                             ↓
┌─────────────────────────────────────────────────────────────┐
│                      ContentView                             │
│                   (TabView Navigation)                       │
│  ┌──────┬──────┬──────┬──────┬──────┬──────┐               │
│  │ Home │Study │Test  │Inter │Prog  │Set   │               │
│  └──────┴──────┴──────┴──────┴──────┴──────┘               │
└─────────────────────────────────────────────────────────────┘
                             │
                             │ @EnvironmentObject
                             ↓
┌─────────────────────────────────────────────────────────────┐
│                      DataManager                             │
│                  (Singleton, @MainActor)                     │
│  ┌───────────────────────────────────────────────┐          │
│  │  @Published var questions: [CivicsQuestion]   │          │
│  │  @Published var questionProgress: [Int: ...]  │          │
│  │  @Published var testSessions: [TestSession]   │          │
│  │  @Published var userStats: UserStats          │          │
│  └───────────────────────────────────────────────┘          │
│                                                               │
│  Methods:                                                    │
│  • loadData() / saveData()                                   │
│  • getDailyQuestions() - Adaptive algorithm                 │
│  • recordStudySession() - Progress tracking                 │
│  • toggleFavorite() - Bookmarks                             │
│  • getOverallAccuracy() - Statistics                        │
└─────────────────────────────────────────────────────────────┘
                             │
                             ↓
┌─────────────────────────────────────────────────────────────┐
│                      UserDefaults                            │
│                    (Local Storage)                           │
│  • civics_questions (encoded data)                          │
│  • question_progress (encoded data)                         │
│  • test_sessions (encoded data)                             │
│  • user_stats (encoded data)                                │
└─────────────────────────────────────────────────────────────┘
```

## 📊 Data Flow

```
User Action → View Updates State → State Change Triggers DataManager
     ↓              ↓                        ↓
   Input      @State/@Published         Business Logic
     ↓              ↓                        ↓
  Gesture      View Re-renders         Data Mutation
     ↓              ↓                        ↓
  Animation    UI Updates              Save to Storage
```

## 🔄 Study Session Flow

```
┌──────────────┐
│  User Opens  │
│  Flashcards  │
└──────┬───────┘
       │
       ↓
┌────────────────────────────────┐
│   FlashcardsView Loads         │
│   • Get questions from manager │
│   • Apply filters              │
│   • Show first card            │
└──────┬─────────────────────────┘
       │
       ↓
┌────────────────────────────────┐
│   User Interacts               │
│   • Tap → Flip animation       │
│   • Swipe → Next/Previous      │
│   • Audio → Text-to-speech     │
│   • Star → Toggle favorite     │
└──────┬─────────────────────────┘
       │
       ↓
┌────────────────────────────────┐
│   DataManager Updates          │
│   • Update questionProgress    │
│   • Increment timesStudied     │
│   • Update lastStudied date    │
│   • Save to UserDefaults       │
└──────┬─────────────────────────┘
       │
       ↓
┌────────────────────────────────┐
│   View Refreshes               │
│   • @Published triggers update │
│   • UI reflects new state      │
│   • Progress bars update       │
└────────────────────────────────┘
```

## 🧪 Test Taking Flow

```
User Taps "Start Test"
       │
       ↓
┌──────────────────────────┐
│  TestSetupView           │
│  • Choose count          │
│  • Select categories     │
│  • Enable timer          │
│  • Tap "Start"           │
└──────┬───────────────────┘
       │
       ↓
┌──────────────────────────┐
│  TestSessionView         │
│  • Load questions        │
│  • Start timer (if set)  │
│  • Show question 1       │
└──────┬───────────────────┘
       │
       ↓ (Loop for each question)
┌──────────────────────────┐
│  User Answers            │
│  • Type in TextEditor    │
│  • Tap "Next"            │
│  • Repeat for all Qs     │
└──────┬───────────────────┘
       │
       ↓
┌──────────────────────────┐
│  Tap "Finish Test"       │
└──────┬───────────────────┘
       │
       ↓
┌──────────────────────────┐
│  TestResultsView         │
│  • Calculate score       │
│  • Show pass/fail        │
│  • Display breakdown     │
│  • Allow review          │
└──────┬───────────────────┘
       │
       ↓ (On Done)
┌──────────────────────────┐
│  Save Results            │
│  • Create TestSession    │
│  • Update question stats │
│  • Update user stats     │
│  • Update streak         │
│  • Save to storage       │
└──────┬───────────────────┘
       │
       ↓
Back to Home
```

## 🎯 Adaptive Learning Algorithm

```
Daily Question Selection Algorithm:

For each question:
  1. Calculate Difficulty Score (0-1)
     • Starts at 0.5
     • +0.15 for wrong answer
     • -0.10 for correct answer
     • Clamped between 0-1
  
  2. Calculate Recency Score (0-1)
     • Days since last study / 30
     • Never studied = 1.0
     • Studied today = 0.0
  
  3. Calculate Frequency Score (0-1)
     • 1 - (timesStudied / 10)
     • Never studied = 1.0
     • Studied 10+ times = 0.0
  
  4. Combined Score:
     Score = (Difficulty × 0.5) + 
             (Recency × 0.3) + 
             (Frequency × 0.2)
  
  5. Sort all questions by Score (highest first)
  
  6. Return top N questions

Result: Questions you need most appear in Daily Practice
```

## 🗂️ File Dependencies

```
uscitizenship_testApp.swift
    └── ContentView.swift (TabView)
            ├── @EnvironmentObject DataManager
            │
            ├── HomeView.swift
            │   ├── Uses: DataManager
            │   ├── Presents: DailyTestView (sheet)
            │   ├── Presents: FlashcardsView (sheet)
            │   ├── Presents: MockInterviewView (sheet)
            │   └── Navigates: CategoryQuestionsView
            │
            ├── StudyView.swift
            │   ├── Uses: DataManager
            │   ├── Navigates: QuestionDetailView
            │   └── Navigates: CategoryQuestionsView
            │
            ├── PracticeTestView.swift
            │   ├── Uses: DataManager
            │   ├── Presents: TestSetupView (sheet)
            │   ├── Presents: DailyTestView (sheet)
            │   └── Navigates: TestHistoryView
            │
            ├── InterviewView.swift
            │   ├── Presents: MockInterviewView (sheet)
            │   └── MockInterviewView → TestSessionView
            │
            ├── ProgressView.swift
            │   ├── Uses: DataManager
            │   └── Navigates: TestHistoryView
            │
            └── SettingsView.swift
                ├── Uses: DataManager
                ├── Presents: LanguageSelectionView (sheet)
                └── Navigates: LocalRepresentativesView

Supporting Views:
    ├── QuestionDetailView.swift (detail view)
    ├── FlashcardsView.swift (modal)
    ├── TestSessionView.swift (full screen)
    │   └── Presents: TestResultsView (full screen)
    └── DailyTestView.swift (modal)
        └── Presents: TestSessionView (full screen)
```

## 💾 Data Models Relationships

```
CivicsQuestion (1)
    ↓ has one
QuestionProgress (1)
    ↓ references in
TestSession (many)
    ↓ aggregates to
UserStats (1)

Details:
• Each Question has an ID
• Each Question has one Progress record (lazy created)
• Progress tracks: times studied, correct, incorrect, favorite
• TestSession records which questions were in a test
• TestSession maps question ID → was correct
• UserStats aggregates all progress globally
```

## 🎨 View Component Hierarchy

```
ContentView (TabView)
├─ Tab 1: HomeView
│  ├─ WelcomeBanner
│  ├─ QuickActionsSection
│  │  ├─ QuickActionCard (Daily)
│  │  ├─ QuickActionCard (Flashcards)
│  │  └─ QuickActionCard (Interview)
│  ├─ StatsOverviewSection
│  │  ├─ StatCard (Questions)
│  │  ├─ StatCard (Tests)
│  │  └─ StatCard (Accuracy)
│  └─ CategoriesSection
│     └─ CategoryCard (×8)
│
├─ Tab 2: StudyView
│  ├─ FilterSection
│  │  └─ FilterChip (×9)
│  └─ QuestionsList
│     └─ QuestionRow (×N)
│
├─ Tab 3: PracticeTestView
│  ├─ HeaderSection
│  ├─ TestModesSection
│  │  ├─ TestModeCard (Daily)
│  │  ├─ TestModeCard (Quick)
│  │  ├─ TestModeCard (Full)
│  │  ├─ TestModeCard (Category)
│  │  └─ TestModeCard (Weak Areas)
│  └─ RecentTestsSection
│     └─ TestSessionRow (×N)
│
├─ Tab 4: InterviewView
│  ├─ InterviewHeader
│  ├─ ExpectationsSection
│  │  └─ ExpectationItem (×4)
│  └─ TipsSection
│     └─ TipItem (×4)
│
├─ Tab 5: ProgressView
│  ├─ OverallStatsSection
│  │  └─ ProgressStatCard (×4)
│  ├─ StreakSection
│  ├─ CategoryPerformanceSection
│  │  └─ CategoryPerformanceRow (×8)
│  └─ TestHistorySection
│     └─ TestSessionRow (×N)
│
└─ Tab 6: SettingsView
   ├─ ProfileSection
   ├─ AppearanceSection (Dark mode toggle)
   ├─ StudyPreferencesSection
   ├─ NotificationsSection
   ├─ LocalInfoSection
   ├─ AboutSection
   └─ DataSection
```

## 🔄 State Management Flow

```
┌─────────────────────────────────────────────────────┐
│                    View Layer                        │
│  @State (local view state)                          │
│  @EnvironmentObject (shared state)                  │
│  @AppStorage (persisted preferences)                │
└─────────────────┬───────────────────────────────────┘
                  │
                  ↓
┌─────────────────────────────────────────────────────┐
│               DataManager Layer                      │
│  @Published (triggers view updates)                 │
│  @MainActor (ensures main thread)                   │
└─────────────────┬───────────────────────────────────┘
                  │
                  ↓
┌─────────────────────────────────────────────────────┐
│              Persistence Layer                       │
│  UserDefaults (key-value storage)                   │
│  JSONEncoder/Decoder (serialization)                │
└─────────────────────────────────────────────────────┘

State Update Flow:
User Action → @State update → View re-renders
     ↓
Call DataManager method → @Published update → All dependent views update
     ↓
Save to UserDefaults → Data persisted
```

## 🎬 Animation Flow

```
Flashcard Flip:
┌──────────────┐
│ User Taps    │
│ Card         │
└──────┬───────┘
       │
       ↓
@State isFlipped.toggle()
       │
       ↓
withAnimation(.spring()) { }
       │
       ↓
rotation3DEffect modifies
       │
       ↓
SwiftUI animates rotation from 0° → 180°
       │
       ↓
Opacity fades between front/back
       │
       ↓
Animation completes (0.6s)
```

## 📱 Navigation Patterns

```
Tab Navigation (TabView)
├─ Always visible at bottom
├─ Persistent across app
└─ Maintains state per tab

Stack Navigation (NavigationStack)
├─ Push/pop within tabs
├─ Back button automatic
└─ Deep linking support

Modal Presentation (.sheet)
├─ Slides up from bottom
├─ Dismissible with swipe down
└─ For temporary contexts

Full Screen (.fullScreenCover)
├─ Takes over entire screen
├─ Requires explicit dismiss
└─ For focused experiences (tests)
```

## 🧩 Component Reusability

```
Reusable Components Created:

QuickActionCard
├─ Used in: HomeView
└─ Displays: Icon, Title, Subtitle, Arrow

StatCard
├─ Used in: HomeView, ProgressView, QuestionDetailView
└─ Displays: Value, Label, Icon, Color

CategoryCard
├─ Used in: HomeView
└─ Displays: Category Icon, Name, Count

TestSessionRow
├─ Used in: PracticeTestView, ProgressView, TestHistoryView
└─ Displays: Score Circle, Test Info, Date

FilterChip
├─ Used in: StudyView
└─ Displays: Category Filter Toggle

QuestionRow
├─ Used in: StudyView, CategoryQuestionsView
└─ Displays: Question Preview, Stats, Category

All components:
• Accept parameters for customization
• Use semantic colors
• Support dark mode
• Are accessibility-ready
```

---

## 🎓 Key Takeaways

**Architecture Principles:**
1. **Single Source of Truth** - DataManager owns all data
2. **Unidirectional Data Flow** - Data flows down, events up
3. **Separation of Concerns** - Views render, Manager manages
4. **Reactive Updates** - @Published triggers automatic UI updates
5. **Persistent State** - UserDefaults maintains data across launches

**Design Patterns:**
- ✅ Singleton (DataManager)
- ✅ Observer (Combine @Published)
- ✅ MVVM (Views + DataManager)
- ✅ Dependency Injection (EnvironmentObject)
- ✅ Factory (Question creation)

**SwiftUI Features Used:**
- TabView for navigation
- NavigationStack for hierarchy
- Sheet/FullScreenCover for modals
- @State for local state
- @Published for shared state
- @EnvironmentObject for DI
- @AppStorage for preferences
- Animations with .spring()
- Gestures (tap, swipe, drag)

This architecture is:
✅ Scalable
✅ Testable  
✅ Maintainable
✅ Performant
✅ Production-ready


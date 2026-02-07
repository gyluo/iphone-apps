# US Citizenship Test - iOS App

A comprehensive iOS application for studying and preparing for the United States Citizenship Test, built with SwiftUI.

## 📱 Features

### Core Functionality

#### 🏠 Home Screen
- Welcome banner with personalized greeting
- Quick action cards for Daily Practice, Flashcards, and Mock Interview
- Study statistics overview (questions studied, tests taken, accuracy)
- Browse by category with visual cards
- Current streak tracking with fire emoji 🔥

#### 📚 Study Mode
- Complete list of all 100+ USCIS civics questions
- Filter by category (American Government, History, Geography, etc.)
- Search functionality to find specific questions
- Favorites system with star bookmarks
- Track study progress per question
- View accuracy and study statistics for each question
- Audio playback using text-to-speech for questions and answers

#### 🎴 Flashcards
- Interactive card-flip animations (tap to flip, swipe to navigate)
- Question on front, answer on back with color-coded design
- Star/favorite questions for later review
- Filter by category or view favorites only
- Audio playback for hands-free studying
- Progress bar showing position in deck
- Acceptable answers displayed for questions with multiple correct responses

#### ✅ Practice Tests
- Multiple test modes:
  - **Daily Practice**: Adaptive test based on your weak areas
  - **Quick Test**: 10 random questions
  - **Full Practice Test**: 20 questions simulating the real exam
  - **Category Focus**: Test specific topic areas
  - **Weak Areas**: Focus on questions you struggle with
- Optional timer for realistic test conditions
- Test session interface with progress tracking
- Comprehensive results screen with:
  - Score percentage with visual circular progress
  - Pass/fail indication (60% required)
  - Breakdown of correct vs incorrect answers
  - Detailed review of each question with explanations
  - Time tracking
- Test history with all past attempts

#### 🎤 Mock Interview
- Simulates the actual citizenship interview experience
- 10 random questions in interview format
- Audio playback of questions
- Text input for answers
- Immediate feedback on responses
- Tips and expectations guide before starting

#### 📊 Progress Tracking
- Overall statistics dashboard
- Study streak tracking (current and longest)
- Performance breakdown by category with visual progress bars
- Test history with scores and dates
- Total study time calculation
- Overall accuracy percentage
- Category-specific weak areas identification

#### ⚙️ Settings
- Dark/Light mode toggle (UI prepared)
- Multi-language support (15+ languages)
- Audio preferences (auto-play toggle)
- Study preferences (hints, etc.)
- Daily reminder notifications setup
- ZIP code entry for local representative information
- Data export functionality
- Reset all data option
- Help & Support section
- Privacy policy

### 🧠 Smart Features

#### Adaptive Learning Algorithm
The app uses an intelligent algorithm to select daily practice questions based on:
- **Difficulty Score** (50% weight): Questions you get wrong more often
- **Recency** (30% weight): Questions not studied recently
- **Study Frequency** (20% weight): Questions studied less often

#### Progress Tracking
- Individual question statistics (times studied, correct, incorrect)
- Difficulty scoring that adjusts based on performance
- Streak tracking with last study date monitoring
- Category-level performance analysis
- Overall accuracy calculations

#### Data Persistence
All data is stored locally using UserDefaults:
- Question database
- User progress for each question
- Test session history
- User statistics and preferences

## 🎨 UI/UX Highlights

### Design Patterns
- **Tab-based navigation**: 6 main sections (Home, Study, Practice, Interview, Progress, Settings)
- **Card-based UI**: Modern card layouts throughout
- **Color coding**: 
  - Blue for general actions
  - Orange for daily practice/streaks
  - Green for correct/success
  - Red for incorrect/destructive actions
- **System icons**: Extensive use of SF Symbols
- **Animations**:
  - 3D card flip for flashcards
  - Smooth transitions between views
  - Progress bar animations
  - Circular score animations

### Accessibility
- Large, readable text
- Clear visual hierarchy
- Color-coded indicators with icon support
- Audio playback with AVSpeechSynthesizer
- VoiceOver support (through standard SwiftUI components)

### User Experience
- Intuitive navigation patterns
- Clear progress indicators throughout
- Instant feedback on actions
- Undo/reset options where appropriate
- Confirmation dialogs for destructive actions
- Empty states with helpful guidance

## 📂 Project Structure

```
uscitizenship-test/
├── Models/
│   └── CivicsQuestion.swift          # Data models and structures
├── Managers/
│   └── DataManager.swift             # Data persistence and business logic
├── Views/
│   ├── HomeView.swift                # Home dashboard
│   ├── StudyView.swift               # Study mode with list
│   ├── FlashcardsView.swift          # Interactive flashcards
│   ├── QuestionDetailView.swift     # Individual question view
│   ├── PracticeTestView.swift        # Test mode selection
│   ├── TestSessionView.swift         # Active test taking
│   ├── DailyTestView.swift           # Daily practice intro
│   ├── InterviewView.swift           # Mock interview
│   ├── ProgressView.swift            # Statistics and analytics
│   └── SettingsView.swift            # App settings
├── ContentView.swift                 # Main tab navigation
└── uscitizenship_testApp.swift       # App entry point
```

## 🔧 Technical Details

### Requirements
- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+

### Frameworks Used
- **SwiftUI**: Modern declarative UI framework
- **Foundation**: Core data types and utilities
- **AVFoundation**: Text-to-speech audio playback
- **Combine**: Reactive programming (via @Published)

### Architecture
- **MVVM Pattern**: Clear separation of views and data
- **Singleton DataManager**: Centralized data management
- **Environment Objects**: Shared state across views
- **@AppStorage**: Persistent user preferences
- **ObservableObject**: Reactive data updates

### Key Components

#### DataManager
Singleton class managing:
- Question database (25 sample questions, expandable to 100-128)
- User progress tracking per question
- Test session history
- User statistics and streaks
- Adaptive learning algorithm
- Data persistence to UserDefaults

#### Question Categories
- American Government
- System of Government
- Rights and Responsibilities
- American History
- Colonial Period and Independence
- 1800s
- Recent American History
- Geography

#### Test Session Types
- Practice Test
- Daily Test
- Adaptive Test
- Mock Interview

## 🚀 Getting Started

1. Open the project in Xcode 15 or later
2. Select an iOS 17+ simulator or device
3. Build and run (⌘R)
4. The app will automatically load sample questions on first launch

## 📝 Sample Data

The app includes 25 sample questions covering all categories. In a production app, you would:
1. Add all 100 or 128 official USCIS questions
2. Include audio files for each question
3. Add translations for multiple languages
4. Implement actual API calls for local representative lookup

## 🎯 Future Enhancements

### Already Planned (UI Prepared)
- Full question database (100-128 questions)
- Audio file integration
- Multi-language translations
- Real-time local representative API
- Push notifications for daily reminders
- iCloud sync for cross-device progress
- Widget support for daily questions
- Apple Watch companion app

### Advanced Features (Optional)
- AI-powered mock interviewer with natural language processing
- Speech recognition for verbal answers
- Spaced repetition algorithm refinement
- Social features (compare with friends)
- Achievement system with badges
- Export progress as PDF certificate
- In-app purchases for premium features

## 🔐 Privacy

- All data stored locally on device
- No external data collection
- No third-party analytics
- User can reset all data at any time
- Follows Apple's privacy guidelines

## 📄 License

This is a sample educational project. For production use, ensure compliance with USCIS content usage policies.

## 🙏 Credits

- Question content based on official USCIS civics test materials
- UI design inspired by modern iOS learning apps
- Built with SwiftUI and Apple's Human Interface Guidelines

---

**Note**: This app is designed for educational purposes to help users prepare for the US Citizenship Test. It is not affiliated with or endorsed by USCIS or the US government.

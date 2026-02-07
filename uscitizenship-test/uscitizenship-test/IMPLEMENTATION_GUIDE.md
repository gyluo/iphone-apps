//
//  IMPLEMENTATION_GUIDE.md
//  uscitizenship-test
//
//  Implementation notes and future development guide
//

# Implementation Guide

## ✅ What's Implemented

### Data Layer
- ✅ Complete data models (CivicsQuestion, QuestionProgress, TestSession, UserStats)
- ✅ DataManager with full CRUD operations
- ✅ Local persistence using UserDefaults
- ✅ Adaptive learning algorithm
- ✅ Streak tracking system
- ✅ Category-based organization
- ✅ 25 sample questions across all categories

### Views & UI
- ✅ Tab-based navigation structure
- ✅ Home screen with quick actions
- ✅ Study mode with filtering and search
- ✅ Interactive flashcards with 3D flip animation
- ✅ Question detail view with practice mode
- ✅ Multiple practice test modes
- ✅ Test session interface with timer
- ✅ Comprehensive test results view
- ✅ Daily practice mode
- ✅ Mock interview preparation
- ✅ Progress tracking dashboard
- ✅ Complete settings screen
- ✅ Test history view
- ✅ Category performance tracking

### Features
- ✅ Favorite/bookmark system
- ✅ Audio playback (text-to-speech)
- ✅ Progress tracking per question
- ✅ Adaptive question selection
- ✅ Test timer functionality
- ✅ Score calculation and grading
- ✅ Answer validation
- ✅ Swipe gestures on flashcards
- ✅ Dark mode toggle (UI prepared)
- ✅ Language selection (UI prepared)
- ✅ Data reset functionality

## 🚧 To Complete for Production

### 1. Complete Question Database
**Priority: High**

The app currently has 25 sample questions. You need to add:
- All 100 official USCIS questions (or 128 for extended version)
- Verify all answers against official USCIS materials
- Add all acceptable answer variations

```swift
// Add questions to DataManager.loadSampleQuestions()
// Follow this format:
CivicsQuestion(
    id: 26,
    category: .systemOfGovernment,
    question: "Who is in charge of the executive branch?",
    answer: "The President",
    acceptableAnswers: ["The President", "President"],
    audioFileName: "question_26"
)
```

### 2. Audio Files Integration
**Priority: Medium**

Currently using AVSpeechSynthesizer for TTS. For production:

1. Record or source professional audio files
2. Add audio files to project bundle
3. Update audio playback code:

```swift
// In FlashcardsView.swift and QuestionDetailView.swift
// Replace speakCurrentCard() with:
private func playAudioFile() {
    guard let question = currentQuestion,
          let audioFile = question.audioFileName else {
        // Fallback to TTS
        speakCurrentCard()
        return
    }
    
    guard let url = Bundle.main.url(forResource: audioFile, withExtension: "mp3") else {
        return
    }
    
    do {
        let player = try AVAudioPlayer(contentsOf: url)
        player.play()
    } catch {
        print("Error playing audio: \(error)")
    }
}
```

### 3. Multi-Language Support
**Priority: Medium**

UI is prepared but translations needed:

1. Add Localizable.strings files for each language
2. Create translated question databases
3. Update DataManager to load questions based on selected language
4. Wrap all UI text with NSLocalizedString

```swift
// Example localization
Text("Home")  →  Text(NSLocalizedString("tab.home", comment: ""))
```

### 4. Local Representatives API
**Priority: Low**

Currently shows placeholder. To implement:

1. Choose an API (Google Civic Information API, OpenStates, etc.)
2. Create a new RepresentativesManager class
3. Implement API calls:

```swift
class RepresentativesManager: ObservableObject {
    @Published var representatives: [Representative] = []
    
    func fetchRepresentatives(for zipCode: String) async {
        // API call implementation
    }
}
```

4. Update LocalRepresentativesView to display real data

### 5. Push Notifications
**Priority: Medium**

Settings UI is ready. To implement:

1. Request notification permissions
2. Schedule local notifications

```swift
import UserNotifications

class NotificationManager {
    static func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, _ in
            print("Permission granted: \(granted)")
        }
    }
    
    static func scheduleDailyReminder(at time: Date) {
        let content = UNMutableNotificationContent()
        content.title = "Time to Study!"
        content.body = "Practice your citizenship questions today"
        content.sound = .default
        
        let components = Calendar.current.dateComponents([.hour, .minute], from: time)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        
        let request = UNNotificationRequest(identifier: "dailyReminder", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }
}
```

3. Call in SettingsView when toggle changes

### 6. Dark Mode Implementation
**Priority: Low**

Toggle exists but doesn't apply system-wide:

```swift
// In uscitizenship_testApp.swift
@main
struct uscitizenship_testApp: App {
    @AppStorage("isDarkMode") private var isDarkMode = false
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(isDarkMode ? .dark : .light)
        }
    }
}
```

### 7. Data Export
**Priority: Low**

```swift
// In SettingsView.swift
private func exportData() {
    let encoder = JSONEncoder()
    encoder.outputFormatting = .prettyPrinted
    
    guard let data = try? encoder.encode(dataManager.userStats) else { return }
    
    let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    let fileURL = documentsPath.appendingPathComponent("USCitizenship_Progress.json")
    
    try? data.write(to: fileURL)
    
    // Show share sheet
    let activityVC = UIActivityViewController(activityItems: [fileURL], applicationActivities: nil)
    // Present activityVC
}
```

## 🎨 UI Enhancements

### 1. Animations
Consider adding:
- Confetti animation on test pass
- Particle effects for streak milestones
- Smooth transitions between questions
- Loading states

### 2. Haptic Feedback
Add subtle haptics for:
- Button taps
- Correct/incorrect answers
- Achievement unlocks

```swift
import UIKit

let generator = UIImpactFeedbackGenerator(style: .medium)
generator.impactOccurred()
```

### 3. Custom Fonts
Apply consistent typography:
```swift
.font(.custom("YourFontName", size: 18))
```

## 📊 Analytics (Optional)

If you want to track usage:

1. Choose analytics provider (Firebase, Mixpanel, etc.)
2. Add tracking events:
   - Questions studied
   - Tests completed
   - Streak achievements
   - Time spent in app

**Note**: Update privacy policy if adding analytics

## 🔐 Security Improvements

### For Production
1. Obfuscate stored data if needed
2. Add biometric authentication option
3. Implement data encryption for sensitive info
4. Add rate limiting for answer checking

## 🧪 Testing

### Recommended Tests
1. **Unit Tests**: DataManager logic, algorithms
2. **UI Tests**: Navigation flows, test taking
3. **Performance Tests**: Large question sets
4. **Accessibility Tests**: VoiceOver, Dynamic Type

```swift
import Testing

@Test func testAdaptiveLearning() async throws {
    let manager = DataManager()
    let questions = manager.getDailyQuestions(count: 10)
    #expect(questions.count == 10)
}
```

## 📱 Platform Extensions

### Widgets
Show daily question or streak:
```swift
import WidgetKit

struct DailyQuestionWidget: Widget {
    // Implementation
}
```

### Apple Watch
Companion app for quick review:
- Daily question
- Streak display
- Quick quiz

### iPad
- Multi-column layout
- Drag-and-drop flashcards
- Picture-in-picture for videos

## 🚀 Performance Optimization

### Current Performance: Good
- Using UserDefaults (suitable for current data size)
- Lazy loading where appropriate
- Efficient SwiftUI updates

### For Scale (1000+ questions)
Consider:
1. **Core Data** instead of UserDefaults
2. **Pagination** for question lists
3. **Image caching** if adding photos
4. **Background processing** for heavy calculations

```swift
// Example Core Data migration
import CoreData

@Model
class QuestionEntity {
    var id: Int
    var question: String
    var answer: String
    // ... other properties
}
```

## 📖 Documentation

### For Future Developers
- ✅ Code is well-commented
- ✅ README is comprehensive
- ✅ Clear file structure
- Consider adding:
  - API documentation
  - Architecture diagrams
  - Onboarding guide

## 🎯 Quick Wins

Easy improvements with high impact:

1. **Add more questions** (30 minutes per 10 questions)
2. **Implement notifications** (1-2 hours)
3. **Add haptic feedback** (30 minutes)
4. **Create app icon** (design time)
5. **Add launch screen** (30 minutes)
6. **Write App Store description** (1 hour)

## 🐛 Known Limitations

1. **UserDefaults limits**: Fine for MVP, may need Core Data for scale
2. **TTS voice**: Basic, professional audio would be better
3. **Answer validation**: Basic string matching, could use NLP
4. **No offline maps**: Representative lookup requires internet
5. **No cloud sync**: Progress is device-only

## 📝 App Store Preparation

### Required
1. App icon (1024x1024)
2. Screenshots (various device sizes)
3. Privacy policy
4. App description
5. Keywords
6. Age rating
7. Support URL

### Recommended
1. Video preview
2. Localized descriptions
3. Search ads preparation
4. Press kit

## 🎓 Learning Resources

For extending the app:
- Apple Human Interface Guidelines
- SwiftUI Documentation
- USCIS Official Materials
- AVFoundation Audio Guide
- Core Data Documentation

---

## 💡 Tips for Maintenance

1. **Test on real devices** before each release
2. **Monitor crash reports** via App Store Connect
3. **Update questions** when USCIS changes content
4. **Keep dependencies updated**
5. **Collect user feedback** early and often

## 🏆 Success Metrics

Track these KPIs:
- Daily active users
- Study streak retention
- Test completion rate
- Average score improvement
- User ratings/reviews

---

**Ready to Build?** Start with completing the question database, then add audio, then tackle the nice-to-haves!

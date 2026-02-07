# 🚀 Quick Build & Run Guide

## File Organization

Your project should be organized as follows in Xcode:

```
uscitizenship-test/
├── uscitizenship_testApp.swift          # App entry point ✅
├── ContentView.swift                     # Main tab navigation ✅
│
├── Models/
│   └── CivicsQuestion.swift             # Data models
│
├── Managers/
│   └── DataManager.swift                # Data management
│
└── Views/
    ├── HomeView.swift                   # Home dashboard
    ├── StudyView.swift                  # Study mode
    ├── FlashcardsView.swift            # Flashcards
    ├── QuestionDetailView.swift        # Question detail
    ├── PracticeTestView.swift          # Test selection
    ├── TestSessionView.swift           # Active test
    ├── DailyTestView.swift             # Daily practice
    ├── InterviewView.swift             # Mock interview
    ├── ProgressView.swift              # Analytics
    └── SettingsView.swift              # Settings
```

## ⚠️ Important: File Names

The files created are:
- `ModelsCivicsQuestion.swift` → Should be in `Models/CivicsQuestion.swift`
- `ManagersDataManager.swift` → Should be in `Managers/DataManager.swift`
- `ViewsHomeView.swift` → Should be in `Views/HomeView.swift`
- etc.

In Xcode:
1. Create folders: **Models**, **Managers**, **Views**
2. Move each file to its appropriate folder
3. The flat file names will work, but folders are cleaner

## 🔧 Build Steps

### 1. In Xcode
```
File → New → Project → iOS App
Product Name: uscitizenship-test
Interface: SwiftUI
Language: Swift
```

### 2. Add All Files
- Replace `ContentView.swift` with the new version
- Replace `uscitizenship_testApp.swift` with the new version
- Add all other files to the project

### 3. Build & Run
```
⌘ + R
```

## ✅ Verification Checklist

After building, verify:
- [ ] App launches without crashes
- [ ] All 6 tabs appear at bottom
- [ ] Home screen shows with cards
- [ ] Daily Practice opens
- [ ] Flashcards work with flip animation
- [ ] Study mode shows questions
- [ ] Settings screen displays
- [ ] Progress tab shows stats

## 🐛 Common Issues

### Issue: "Cannot find type 'CivicsQuestion' in scope"
**Fix**: Make sure `CivicsQuestion.swift` is added to target

### Issue: "Cannot find 'DataManager' in scope"
**Fix**: Ensure `DataManager.swift` is in project and target membership is checked

### Issue: Missing views
**Fix**: Add all view files to project target

### Issue: Build errors about missing files
**Fix**: Make sure all files are included:
1. Project Navigator (⌘+1)
2. Select each file
3. Check "Target Membership" in File Inspector (⌘+⌥+1)

## 📱 Running on Device

1. Connect your iPhone
2. Select device from target menu
3. Trust developer certificate if needed
4. Run (⌘+R)

## 🧪 Testing the App

### Quick Test Flow
1. **Launch** → See Home screen
2. **Tap "Daily Practice"** → Opens daily test sheet
3. **Tap "Start"** → See test questions
4. **Answer questions** → Type in text field
5. **Finish test** → See results with score
6. **Tap "Done"** → Return to home
7. **Tap "Study" tab** → See question list
8. **Tap a question** → See detail view
9. **Tap "Flashcards"** → Cards appear
10. **Tap card** → Flips to show answer
11. **Swipe** → Navigate to next card
12. **Tap speaker icon** → Hear question read aloud
13. **Tap "Progress" tab** → See your stats
14. **Tap "Settings" tab** → View settings

### Verify Key Features
- ✅ Navigation works smoothly
- ✅ Animations are smooth
- ✅ Audio plays (TTS)
- ✅ Favorites toggle works
- ✅ Test results display correctly
- ✅ Progress updates in real-time
- ✅ Settings save and persist

## 🎨 Customization Points

### Change App Colors
In each view file, find:
```swift
Color.blue    // Change to your brand color
Color.green   // Success color
Color.orange  // Accent color
```

### Modify Question Count
In `DataManager.swift`:
```swift
func getDailyQuestions(count: Int = 10) // Change 10 to your preference
```

### Adjust Adaptive Algorithm
In `DataManager.swift`, find `getDailyQuestions()`:
```swift
let score1 = (p1.difficultyScore * 0.5) +  // Difficulty weight
            (daysSinceLastStudied(p1) * 0.3) +  // Recency weight
            (1.0 - min(1.0, Double(p1.timesStudied) / 10.0)) * 0.2  // Frequency weight
```
Adjust these weights to change behavior.

## 📊 Check Persistence

1. Study some questions
2. Close app completely (swipe up from multitasking)
3. Reopen app
4. Verify:
   - Favorites are still saved
   - Study stats remain
   - Test history is intact

## 🎯 Performance Check

- App should launch in < 2 seconds
- Flashcard flips should be smooth (60fps)
- No lag when scrolling question lists
- Navigation transitions should be instantaneous

## 🔧 Xcode Settings

### Recommended Settings
```
Product → Scheme → Edit Scheme
Build Configuration: Debug (for development)
Run destination: Any iOS 17+ device/simulator
```

### For Release Build
```
Product → Archive
(For App Store submission)
```

## 📝 Next Steps After Building

1. **Add More Questions** - Edit `DataManager.loadSampleQuestions()`
2. **Test on Multiple Devices** - iPhone SE, iPhone 15 Pro, iPad
3. **Create App Icon** - Design a 1024x1024 icon
4. **Add Launch Screen** - Create a launch screen storyboard
5. **Test Accessibility** - Enable VoiceOver and test
6. **Profile Performance** - Use Instruments to check memory/CPU

## 🆘 Need Help?

### Debug Mode
Add breakpoints to:
- `DataManager.init()` - Check data loading
- `recordStudySession()` - Verify progress tracking
- Any view's `body` - Check UI rendering

### Console Logs
Add print statements:
```swift
print("DEBUG: Current question count: \(questions.count)")
```

### Common Fixes
```swift
// If views don't update:
.environmentObject(dataManager)  // Make sure this is present

// If data doesn't persist:
dataManager.saveData()  // Call after changes

// If navigation doesn't work:
NavigationStack { }  // Ensure views are wrapped
```

## ✨ Success!

If you can:
- ✅ Open all 6 tabs
- ✅ Study questions
- ✅ Take a test
- ✅ See your progress
- ✅ Flip flashcards

**Congratulations! The app is working perfectly!** 🎉

---

## 🎓 What You've Built

You now have a fully functional US Citizenship test prep app with:
- 25 sample questions (expandable)
- 5 study modes
- Adaptive learning
- Progress tracking
- Beautiful UI
- Smooth animations

**Ready to customize and publish to the App Store!**

---

**Quick Commands**
- Build: ⌘ + B
- Run: ⌘ + R
- Clean: ⌘ + Shift + K
- Stop: ⌘ + .

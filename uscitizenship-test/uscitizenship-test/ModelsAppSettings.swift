//
//  AppSettings.swift
//  uscitizenship-test
//
//  Created by Guoying Luo on 2/6/26.
//

import Foundation
import SwiftUI

@Observable
class AppSettings {
    var preferredLanguage: SupportedLanguage = .english
    var colorScheme: AppColorScheme = .system
    var audioEnabled: Bool = true
    var autoPlayAudio: Bool = false
    var userZipCode: String = ""
    var dailyReminderEnabled: Bool = false
    var dailyReminderTime: Date = Date()
    var questionSetSize: Int = 10
    
    init() {
        loadSettings()
    }
    
    func saveSettings() {
        UserDefaults.standard.set(preferredLanguage.rawValue, forKey: "preferredLanguage")
        UserDefaults.standard.set(colorScheme.rawValue, forKey: "colorScheme")
        UserDefaults.standard.set(audioEnabled, forKey: "audioEnabled")
        UserDefaults.standard.set(autoPlayAudio, forKey: "autoPlayAudio")
        UserDefaults.standard.set(userZipCode, forKey: "userZipCode")
        UserDefaults.standard.set(dailyReminderEnabled, forKey: "dailyReminderEnabled")
        UserDefaults.standard.set(dailyReminderTime, forKey: "dailyReminderTime")
        UserDefaults.standard.set(questionSetSize, forKey: "questionSetSize")
    }
    
    func loadSettings() {
        if let langCode = UserDefaults.standard.string(forKey: "preferredLanguage"),
           let lang = SupportedLanguage(rawValue: langCode) {
            preferredLanguage = lang
        }
        
        if let schemeCode = UserDefaults.standard.string(forKey: "colorScheme"),
           let scheme = AppColorScheme(rawValue: schemeCode) {
            colorScheme = scheme
        }
        
        audioEnabled = UserDefaults.standard.bool(forKey: "audioEnabled")
        autoPlayAudio = UserDefaults.standard.bool(forKey: "autoPlayAudio")
        userZipCode = UserDefaults.standard.string(forKey: "userZipCode") ?? ""
        dailyReminderEnabled = UserDefaults.standard.bool(forKey: "dailyReminderEnabled")
        
        if let reminderTime = UserDefaults.standard.object(forKey: "dailyReminderTime") as? Date {
            dailyReminderTime = reminderTime
        }
        
        let savedSize = UserDefaults.standard.integer(forKey: "questionSetSize")
        questionSetSize = savedSize > 0 ? savedSize : 10
    }
}

enum SupportedLanguage: String, CaseIterable {
    case english = "en"
    case spanish = "es"
    case chinese = "zh"
    case vietnamese = "vi"
    case korean = "ko"
    case tagalog = "tl"
    case french = "fr"
    case german = "de"
    case russian = "ru"
    case arabic = "ar"
    
    var displayName: String {
        switch self {
        case .english: return "English"
        case .spanish: return "Español"
        case .chinese: return "中文"
        case .vietnamese: return "Tiếng Việt"
        case .korean: return "한국어"
        case .tagalog: return "Tagalog"
        case .french: return "Français"
        case .german: return "Deutsch"
        case .russian: return "Русский"
        case .arabic: return "العربية"
        }
    }
}

enum AppColorScheme: String, CaseIterable {
    case light
    case dark
    case system
    
    var displayName: String {
        switch self {
        case .light: return "Light"
        case .dark: return "Dark"
        case .system: return "System"
        }
    }
    
    var colorScheme: ColorScheme? {
        switch self {
        case .light: return .light
        case .dark: return .dark
        case .system: return nil
        }
    }
}

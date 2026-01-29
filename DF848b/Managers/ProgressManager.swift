//
//  ProgressManager.swift
//  DF848b
//

import Foundation
import SwiftUI
import Combine

final class ProgressManager: ObservableObject {
    static let shared = ProgressManager()
    
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false
    @AppStorage("selectedDifficulty") private var selectedDifficultyRaw: String = Difficulty.calm.rawValue
    @AppStorage("levelProgress") private var levelProgressData: Data = Data()
    @AppStorage("relicCollection") private var relicCollectionData: Data = Data()
    @AppStorage("orbAuraStyle") var orbAuraStyle: Int = 0
    @AppStorage("dailyChallengeDate") private var dailyChallengeDateString: String = ""
    @AppStorage("dailyChallengeLevel") var dailyChallengeLevel: Int = 1
    @AppStorage("totalPlayTime") var totalPlayTime: TimeInterval = 0
    @AppStorage("lastSessionStart") private var lastSessionStart: TimeInterval = 0
    @AppStorage("bestStreak") var bestStreak: Int = 0
    @AppStorage("currentStreak") var currentStreak: Int = 0
    @AppStorage("lastCompletedLevel") private var lastCompletedLevelString: String = ""
    
    @Published var selectedDifficulty: Difficulty = .calm {
        didSet {
            selectedDifficultyRaw = selectedDifficulty.rawValue
        }
    }
    
    @Published var levelProgress: [Difficulty: [LevelProgress]] = [:]
    @Published var relicCollection = RelicCollection()
    
    private init() {
        loadProgress()
        startSessionTracking()
    }
    
    func startSessionTracking() {
        lastSessionStart = Date().timeIntervalSince1970
    }
    
    func updatePlayTime() {
        let now = Date().timeIntervalSince1970
        let sessionTime = now - lastSessionStart
        totalPlayTime += sessionTime
        lastSessionStart = now
    }
    
    func loadProgress() {
        selectedDifficulty = Difficulty(rawValue: selectedDifficultyRaw) ?? .calm
        
        if let decoded = try? JSONDecoder().decode([String: [LevelProgress]].self, from: levelProgressData) {
            levelProgress = Dictionary(uniqueKeysWithValues: decoded.map { (Difficulty(rawValue: $0.key) ?? .calm, $0.value) })
        } else {
            initializeProgress()
        }
        
        if let decoded = try? JSONDecoder().decode(RelicCollection.self, from: relicCollectionData) {
            relicCollection = decoded
        }
        
        updateDailyChallenge()
    }
    
    func saveProgress() {
        updatePlayTime()
        
        let encoded = Dictionary(uniqueKeysWithValues: levelProgress.map { ($0.key.rawValue, $0.value) })
        if let data = try? JSONEncoder().encode(encoded) {
            levelProgressData = data
        }
        
        if let data = try? JSONEncoder().encode(relicCollection) {
            relicCollectionData = data
        }
    }
    
    private func initializeProgress() {
        for difficulty in Difficulty.allCases {
            var levels: [LevelProgress] = []
            for i in 1...12 {
                levels.append(LevelProgress(id: i, isUnlocked: i == 1))
            }
            levelProgress[difficulty] = levels
        }
        saveProgress()
    }
    
    func getLevelProgress(difficulty: Difficulty, levelId: Int) -> LevelProgress {
        if levelProgress[difficulty] == nil {
            levelProgress[difficulty] = (1...12).map { LevelProgress(id: $0, isUnlocked: $0 == 1) }
        }
        if let level = levelProgress[difficulty]?.first(where: { $0.id == levelId }) {
            return level
        }
        return LevelProgress(id: levelId, isUnlocked: levelId == 1)
    }
    
    func updateLevelProgress(difficulty: Difficulty, levelId: Int, stars: Int, time: TimeInterval, moves: Int, relics: [RelicType: Int]) {
        if levelProgress[difficulty] == nil {
            levelProgress[difficulty] = (1...12).map { LevelProgress(id: $0, isUnlocked: $0 == 1) }
        }
        
        guard let index = levelProgress[difficulty]?.firstIndex(where: { $0.id == levelId }) else { return }
        
        var progress = levelProgress[difficulty]![index]
        progress.stars = max(progress.stars, stars)
        
        if progress.bestTime == 0 || time < progress.bestTime {
            progress.bestTime = time
        }
        
        if progress.bestMoves == 0 || moves < progress.bestMoves {
            progress.bestMoves = moves
        }
        
        for (type, count) in relics {
            progress.relicsCollected[type, default: 0] += count
            relicCollection.add(type, count: count)
        }
        
        levelProgress[difficulty]![index] = progress
        
        if levelId < 12, let nextIndex = levelProgress[difficulty]?.firstIndex(where: { $0.id == levelId + 1 }) {
            levelProgress[difficulty]![nextIndex].isUnlocked = true
        }
        
        updateStreak(difficulty: difficulty, levelId: levelId)
        saveProgress()
    }
    
    private func updateStreak(difficulty: Difficulty, levelId: Int) {
        let key = "\(difficulty.rawValue)-\(levelId)"
        if lastCompletedLevelString == key {
            return
        }
        
        if lastCompletedLevelString.isEmpty || isConsecutive(difficulty: difficulty, levelId: levelId) {
            currentStreak += 1
            bestStreak = max(bestStreak, currentStreak)
        } else {
            currentStreak = 1
        }
        
        lastCompletedLevelString = key
    }
    
    private func isConsecutive(difficulty: Difficulty, levelId: Int) -> Bool {
        let parts = lastCompletedLevelString.split(separator: "-")
        guard parts.count == 2,
              let lastDiff = Difficulty(rawValue: String(parts[0])),
              let lastId = Int(parts[1]) else {
            return false
        }
        
        if lastDiff == difficulty && lastId == levelId - 1 {
            return true
        }
        if lastDiff == difficulty && levelId == 1 && lastId == 12 {
            return true
        }
        if difficulty == .skilled && lastDiff == .calm && lastId == 12 && levelId == 1 {
            return true
        }
        if difficulty == .expert && lastDiff == .skilled && lastId == 12 && levelId == 1 {
            return true
        }
        return false
    }
    
    func updateDailyChallenge() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        var lastDate: Date?
        if !dailyChallengeDateString.isEmpty {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            lastDate = formatter.date(from: dailyChallengeDateString)
        }
        
        if lastDate == nil || !calendar.isDate(lastDate!, inSameDayAs: today) {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            dailyChallengeDateString = formatter.string(from: today)
            dailyChallengeLevel = Int.random(in: 1...36)
        }
    }
    
    var totalLevelsCompleted: Int {
        levelProgress.values.flatMap { $0 }.filter { $0.stars > 0 }.count
    }
    
    var totalStarsEarned: Int {
        levelProgress.values.flatMap { $0 }.map { $0.stars }.reduce(0, +)
    }
    
    func resetProgress() {
        hasCompletedOnboarding = false
        selectedDifficulty = .calm
        levelProgress = [:]
        relicCollection = RelicCollection()
        orbAuraStyle = 0
        totalPlayTime = 0
        bestStreak = 0
        currentStreak = 0
        lastCompletedLevelString = ""
        dailyChallengeDateString = ""
        dailyChallengeLevel = 1
        initializeProgress()
        saveProgress()
    }
}

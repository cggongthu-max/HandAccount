//
//  JournalViewModel.swift
//  HandAccount
//
//  Created by chengguang-macmini on 2026/7/8.
//

import Foundation
import SwiftUI
import Combine

class JournalViewModel: ObservableObject {
    @Published var entries: [JournalEntry] = []
    @Published var selectedDate: Date = Date()
    @Published var searchText: String = ""
    
    private let storageKey = "journal_entries"
    
    init() {
        loadEntries()
        if entries.isEmpty {
            generateSampleData()
        }
    }
    
    /// ✅ 统一排序逻辑：
    /// 比较基准为“最后活跃时间”：如果有置顶时间则用置顶时间，否则用创建时间。
    /// 降序排列（时间越晚越靠前）。
    private var sortedEntries: [JournalEntry] {
        entries.sorted { lhs, rhs in
            let lhsTime = lhs.pinnedAt ?? lhs.createdAt
            let rhsTime = rhs.pinnedAt ?? rhs.createdAt
            return lhsTime > rhsTime
        }
    }
    
    // MARK: - CRUD Operations
    
    func addEntry(_ entry: JournalEntry) {
        var newEntry = entry
        newEntry.createdAt = Date()
        newEntry.updatedAt = Date()
        entries.append(newEntry)
        saveEntries()
    }
    
    func updateEntry(_ entry: JournalEntry) {
        if let index = entries.firstIndex(where: { $0.id == entry.id }) {
            var updated = entry
            updated.updatedAt = Date()
            entries[index] = updated
            saveEntries()
        }
    }
    
    func deleteEntry(_ entry: JournalEntry) {
        entries.removeAll { $0.id == entry.id }
        saveEntries()
    }
    
    func deleteEntries(at offsets: IndexSet, for date: Date? = nil) {
        if let date = date {
            let dateEntries = entriesForDate(date)
            for offset in offsets {
                if offset < dateEntries.count {
                    deleteEntry(dateEntries[offset])
                }
            }
        }
    }
    
    // MARK: - Query
    
    func entriesForDate(_ date: Date) -> [JournalEntry] {
        entries.filter { Calendar.current.isDate($0.date, inSameDayAs: date) }
    }
    
    func entriesForMonth(_ date: Date) -> [JournalEntry] {
        let calendar = Calendar.current
        return entries.filter {
            calendar.isDate($0.date, equalTo: date, toGranularity: .month)
        }
    }
    
    func hasEntry(for date: Date) -> Bool {
        !entriesForDate(date).isEmpty
    }
    
    func mood(for date: Date) -> Mood? {
        entriesForDate(date).first?.mood
    }
    
    var filteredEntries: [JournalEntry] {
        if searchText.isEmpty {
            return entries.sorted { $0.date > $1.date }
        }
        return entries.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            $0.content.localizedCaseInsensitiveContains(searchText) ||
            $0.tags.contains { $0.localizedCaseInsensitiveContains(searchText) }
        }.sorted { $0.date > $1.date }
    }
    
    // MARK: - Stats
    
    var moodDistribution: [(Mood, Int)] {
        Mood.allCases.map { mood in
            (mood, entries.filter { $0.mood == mood }.count)
        }.filter { $0.1 > 0 }.sorted { $0.1 > $1.1 }
    }
    
    var streakDays: Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        var streak = 0
        var checkDate = today
        
        while hasEntry(for: checkDate) {
            streak += 1
            checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate)!
        }
        
        return streak
    }
    
    var totalEntries: Int { entries.count }
    
    var thisMonthEntries: Int {
        entriesForMonth(Date()).count
    }
    
    // MARK: - Tags
    
    var allTags: [String] {
        Array(Set(entries.flatMap { $0.tags })).sorted()
    }
    
    // MARK: - ✅ Pin / Unpin
    
    func togglePin(_ entry: JournalEntry) {
        if let index = entries.firstIndex(where: { $0.id == entry.id }) {
            if entries[index].pinnedAt != nil {
                entries[index].pinnedAt = nil // 取消置顶，恢复按创建时间排序
            } else {
                entries[index].pinnedAt = Date() // 置顶，记录当前时间
            }
        }
        saveEntries()
    }
    
    // MARK: - Persistence
    
    private func saveEntries() {
        if let data = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
    
    private func loadEntries() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let loaded = try? JSONDecoder().decode([JournalEntry].self, from: data) {
            entries = loaded
        }
    }
    
    // MARK: - Sample Data
    
    private func generateSampleData() {
        let calendar = Calendar.current
        let sampleEntries: [JournalEntry] = [
            JournalEntry(
                date: calendar.date(byAdding: .day, value: 0, to: Date())!,
                title: "今天去了咖啡店 ☕",
                content: "发现了一家超棒的咖啡店！拿铁拉花很漂亮，环境也很安静，适合看书。下午读完了《小王子》，每次读都有新的感悟。",
                mood: .happy,
                weather: .sunny,
                tags: ["咖啡", "阅读", "日常"],
                stickers: [
                    Sticker(emoji: "☕", x: 0.8, y: 0.1),
                    Sticker(emoji: "📚", x: 0.1, y: 0.85)
                ]
            ),
            JournalEntry(
                date: calendar.date(byAdding: .day, value: -1, to: Date())!,
                title: "和朋友聚餐 🍕",
                content: "好久没见的朋友们终于约上了！去了一家新开的意大利餐厅，披萨超好吃。聊了很多近况，感觉友情还是需要经常维护的。",
                mood: .excited,
                weather: .cloudy,
                tags: ["朋友", "美食", "社交"],
                stickers: [
                    Sticker(emoji: "🍕", x: 0.75, y: 0.15),
                    Sticker(emoji: "👯", x: 0.15, y: 0.8)
                ]
            ),
            JournalEntry(
                date: calendar.date(byAdding: .day, value: -3, to: Date())!,
                title: "加班的一天 💻",
                content: "项目deadline快到了，今天加班到很晚。虽然很累但是完成了一个重要的功能，还是很有成就感的。明天要早点休息。",
                mood: .tired,
                weather: .rainy,
                tags: ["工作", "加班"],
                stickers: [
                    Sticker(emoji: "💻", x: 0.8, y: 0.1)
                ]
            ),
            JournalEntry(
                date: calendar.date(byAdding: .day, value: -5, to: Date())!,
                title: "周末徒步 🏔️",
                content: "去了郊外徒步，空气清新，风景很美。走了大概10公里，虽然腿很酸但心情特别好。大自然真的是最好的治愈。",
                mood: .grateful,
                weather: .sunny,
                tags: ["运动", "户外", "周末"],
                stickers: [
                    Sticker(emoji: "🏔️", x: 0.8, y: 0.05),
                    Sticker(emoji: "🌿", x: 0.1, y: 0.9),
                    Sticker(emoji: "🦋", x: 0.7, y: 0.85)
                ]
            ),
            JournalEntry(
                date: calendar.date(byAdding: .day, value: -7, to: Date())!,
                title: "学了新的菜谱 🍳",
                content: "今天尝试做了日式咖喱饭，按照网上的教程一步一步来，没想到味道还不错！下次想挑战一下提拉米苏。",
                mood: .happy,
                weather: .cloudy,
                tags: ["料理", "学习", "日常"],
                stickers: [
                    Sticker(emoji: "🍳", x: 0.8, y: 0.1),
                    Sticker(emoji: "👨‍🍳", x: 0.15, y: 0.85)
                ]
            ),
        ]
        
        entries = sampleEntries
        saveEntries()
    }
}

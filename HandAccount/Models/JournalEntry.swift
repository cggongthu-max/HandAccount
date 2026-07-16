//
//  JournalEntry.swift
//  HandAccount
//
//  Created by chengguang-macmini on 2026/7/8.
//

import Foundation
import SwiftUI

struct JournalEntry: Identifiable, Codable {
    var id: UUID = UUID()
    var date: Date
    var title: String
    var content: String
    var mood: Mood
    var weather: Weather
    var tags: [String]
    var stickers: [Sticker]
    var imageData: Data?
    var createdAt: Date = Date()
    var updatedAt: Date = Date()

    var pinnedAt: Date? = nil
    var isPinned: Bool {
        pinnedAt != nil
    }
    
    init(
        date: Date = Date(),
        title: String = "",
        content: String = "",
        mood: Mood = .neutral,
        weather: Weather = .sunny,
        tags: [String] = [],
        stickers: [Sticker] = [],
        imageData: Data? = nil,
        pinnedAt: Date? = nil
    ) {
        self.id = UUID()
        self.date = date
        self.title = title
        self.content = content
        self.mood = mood
        self.weather = weather
        self.tags = tags
        self.stickers = stickers
        self.pinnedAt = pinnedAt
        self.imageData = imageData
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

struct Sticker: Identifiable, Codable {
    var id: UUID = UUID()
    var emoji: String
    var x: CGFloat
    var y: CGFloat
    var scale: CGFloat
    var rotation: Double
    
    init(emoji: String, x: CGFloat = 0, y: CGFloat = 0, scale: CGFloat = 1.0, rotation: Double = 0) {
        self.id = UUID()
        self.emoji = emoji
        self.x = x
        self.y = y
        self.scale = scale
        self.rotation = rotation
    }
}

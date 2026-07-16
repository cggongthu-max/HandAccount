//
//  Weather.swift
//  HandAccount
//
//  Created by chengguang-macmini on 2026/7/8.
//

import Foundation

enum Weather: String, CaseIterable, Codable {
    case sunny = "晴天"
    case cloudy = "多云"
    case rainy = "下雨"
    case snowy = "下雪"
    case windy = "大风"
    case foggy = "雾天"
    case stormy = "暴风雨"
    
    var emoji: String {
        switch self {
        case .sunny: return "☀️"
        case .cloudy: return "⛅"
        case .rainy: return "🌧️"
        case .snowy: return "❄️"
        case .windy: return "💨"
        case .foggy: return "🌫️"
        case .stormy: return "⛈️"
        }
    }
}

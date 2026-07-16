//
//  Mood.swift
//  HandAccount
//
//  Created by chengguang-macmini on 2026/7/8.
//

import Foundation

enum Mood: String, CaseIterable, Codable {
    case excited = "太棒了"
    case happy = "开心"
    case neutral = "一般"
    case sad = "难过"
    case angry = "生气"
    case tired = "疲惫"
    case anxious = "焦虑"
    case grateful = "感恩"
    
    var emoji: String {
        switch self {
        case .excited: return "🤩"
        case .happy: return "😊"
        case .neutral: return "😐"
        case .sad: return "😢"
        case .angry: return "😠"
        case .tired: return "😴"
        case .anxious: return "😰"
        case .grateful: return "🥰"
        }
    }
    
    var color: String {
        switch self {
        case .excited: return "FF6B6B"
        case .happy: return "FECA57"
        case .neutral: return "A0A0A0"
        case .sad: return "5B9BD5"
        case .angry: return "FF4757"
        case .tired: return "8854D0"
        case .anxious: return "FC5C65"
        case .grateful: return "FF9FF3"
        }
    }
}

//
//  StatsView.swift
//  HandAccount
//
//  Created by chengguang-macmini on 2026/7/8.
//


import SwiftUI

struct StatsView: View {
    @EnvironmentObject var viewModel: JournalViewModel
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Stats cards
                    statsCards
                    
                    // Mood distribution
                    moodSection
                    
                    // Recent tags
                    tagsSection
                    
                    // Monthly activity
                    activitySection
                }
                .padding()
            }
            .background(Color(hex: "F5F5F7"))
            .navigationTitle("统计")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    // MARK: - Stats Cards
    
    private var statsCards: some View {
        HStack(spacing: 12) {
            StatCard(
                icon: "book.fill",
                value: "\(viewModel.totalEntries)",
                label: "总手账",
                color: Color(hex: "FF6B6B")
            )
            
            StatCard(
                icon: "calendar",
                value: "\(viewModel.thisMonthEntries)",
                label: "本月",
                color: Color(hex: "FECA57")
            )
            
            StatCard(
                icon: "flame.fill",
                value: "\(viewModel.streakDays)",
                label: "连续天数",
                color: Color(hex: "FF9F43")
            )
        }
    }
    
    // MARK: - Mood Distribution
    
    private var moodSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("心情分布")
                .font(.headline)
            
            let moods = viewModel.moodDistribution
            let maxCount = moods.map { $0.1 }.max() ?? 1
            
            VStack(spacing: 12) {
                ForEach(moods, id: \.0) { mood, count in
                    HStack(spacing: 12) {
                        Text(mood.emoji)
                            .font(.title3)
                            .frame(width: 36)
                        
                        Text(mood.rawValue)
                            .font(.caption)
                            .frame(width: 40, alignment: .leading)
                        
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(Color.gray.opacity(0.1))
                                    .frame(height: 12)
                                
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(Color(hex: mood.color))
                                    .frame(width: geo.size.width * CGFloat(count) / CGFloat(maxCount), height: 12)
                            }
                        }
                        .frame(height: 12)
                        
                        Text("\(count)")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.secondary)
                            .frame(width: 24, alignment: .trailing)
                    }
                }
            }
            
            if moods.isEmpty {
                Text("还没有数据")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)
    }
    
    // MARK: - Tags
    
    private var tagsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("热门标签")
                .font(.headline)
            
            let tagCounts = calculateTagCounts()
            
            if tagCounts.isEmpty {
                Text("还没有标签")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding()
            } else {
                FlowLayout(spacing: 8) {
                    ForEach(tagCounts.prefix(15), id: \.0) { tag, count in
                        HStack(spacing: 4) {
                            Text("#\(tag)")
                                .font(.caption)
                            Text("\(count)")
                                .font(.system(size: 10))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color(hex: "FF6B6B").opacity(0.2))
                                .cornerRadius(8)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color(hex: "FF6B6B").opacity(0.08))
                        .foregroundColor(Color(hex: "FF6B6B"))
                        .cornerRadius(14)
                    }
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)
    }
    
    // MARK: - Activity
    
    private var activitySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("本周活跃度")
                .font(.headline)
            
            HStack(spacing: 8) {
                let weekDays = generateWeekDays()
                ForEach(weekDays, id: \.0) { date, label in
                    VStack(spacing: 6) {
                        Text(label)
                            .font(.system(size: 10))
                            .foregroundColor(.secondary)
                        
                        let hasEntry = viewModel.hasEntry(for: date)
                        let mood = viewModel.mood(for: date)
                        
                        ZStack {
                            Circle()
                                .fill(hasEntry ? Color(hex: (mood?.color ?? "FF6B6B")).opacity(0.2) : Color.gray.opacity(0.1))
                                .frame(width: 36, height: 36)
                            
                            if hasEntry, let mood = mood {
                                Text(mood.emoji)
                                    .font(.system(size: 18))
                            } else {
                                Text("\(Calendar.current.component(.day, from: date))")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)
    }
    
    // MARK: - Helpers
    
    private func calculateTagCounts() -> [(String, Int)] {
        var counts: [String: Int] = [:]
        for entry in viewModel.entries {
            for tag in entry.tags {
                counts[tag, default: 0] += 1
            }
        }
        return counts.sorted { $0.value > $1.value }
    }
    
    private func generateWeekDays() -> [(Date, String)] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let weekday = calendar.component(.weekday, from: today)
        let startOfWeek = calendar.date(byAdding: .day, value: -(weekday - 1), to: today)!
        
        let daysOfWeek = ["日", "一", "二", "三", "四", "五", "六"]
        
        return (0..<7).map { offset in
            let date = calendar.date(byAdding: .day, value: offset, to: startOfWeek)!
            return (date, daysOfWeek[offset])
        }
    }
}

// Stat Card Component
struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 3)
    }
}

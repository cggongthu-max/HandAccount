//
//  Untitled.swift
//  HandAccount
//
//  Created by chengguang-macmini on 2026/7/8.
//

import SwiftUI

struct CalendarView: View {
    @EnvironmentObject var viewModel: JournalViewModel
    @State private var currentMonth: Date = Date()
    @State private var showEditor = false
    @State private var selectedEntry: JournalEntry?
    @State private var showDetail = false
    
    private let calendar = Calendar.current
    private let daysOfWeek = ["日", "一", "二", "三", "四", "五", "六"]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Month Header
                    monthHeader
                    
                    // Calendar Grid
                    calendarGrid
                    
                    // Today's entries
                    todaySection
                }
                .padding()
            }
            .background(backgroundColor)
            .navigationTitle("我的手账")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showEditor = true }) {
                        Image(systemName: "square.and.pencil")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $showEditor) {
                JournalEditorView(entry: JournalEntry(date: viewModel.selectedDate))
            }
            .sheet(isPresented: $showDetail) {
                if let entry = selectedEntry {
                    JournalDetailView(entry: entry)
                }
            }
        }
    }
    
    // MARK: - Month Header
    
    private var monthHeader: some View {
        HStack {
            Button(action: { changeMonth(-1) }) {
                Image(systemName: "chevron.left")
                    .font(.title3)
                    .foregroundColor(.primary)
                    .padding(10)
                    .background(Color.white)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.1), radius: 3)
            }
            
            Spacer()
            
            Text(monthYearString(currentMonth))
                .font(.title2)
                .fontWeight(.bold)
            
            Spacer()
            
            Button(action: { changeMonth(1) }) {
                Image(systemName: "chevron.right")
                    .font(.title3)
                    .foregroundColor(.primary)
                    .padding(10)
                    .background(Color.white)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.1), radius: 3)
            }
        }
        .padding(.horizontal, 4)
    }
    
    // MARK: - Calendar Grid
    
    private var calendarGrid: some View {
        VStack(spacing: 8) {
            // Days of week header
            HStack {
                ForEach(daysOfWeek, id: \.self) { day in
                    Text(day)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
            
            // Days grid
            let days = generateDays()
            ForEach(Array(days.chunked(into: 7).enumerated()), id: \.offset) { _, week in
                HStack(spacing: 0) {
                    ForEach(Array(week.enumerated()), id: \.offset) { _, date in
                        if let date = date {
                            dayCell(for: date)
                        } else {
                            Color.clear.frame(height: 52)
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
    
    private func dayCell(for date: Date) -> some View {
        let isToday = calendar.isDateInToday(date)
        let isSelected = calendar.isDate(date, inSameDayAs: viewModel.selectedDate)
        let hasEntry = viewModel.hasEntry(for: date)
        let mood = viewModel.mood(for: date)
        let isCurrentMonth = calendar.isDate(date, equalTo: currentMonth, toGranularity: .month)
        
        return Button(action: {
            withAnimation(.spring(response: 0.3)) {
                viewModel.selectedDate = date
            }
        }) {
            VStack(spacing: 2) {
                Text("\(calendar.component(.day, from: date))")
                    .font(.system(size: 16, weight: isToday ? .bold : .regular))
                    .foregroundColor(isToday ? .white : (isCurrentMonth ? .primary : .secondary.opacity(0.4)))
                
                if hasEntry, let mood = mood {
                    Text(mood.emoji)
                        .font(.system(size: 12))
                } else {
                    Circle()
                        .fill(Color.clear)
                        .frame(width: 12, height: 12)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                ZStack {
                    if isToday {
                        Circle()
                            .fill(Color(hex: "FF6B6B"))
                            .frame(width: 40, height: 40)
                    } else if isSelected {
                        Circle()
                            .fill(Color(hex: "FF6B6B").opacity(0.15))
                            .frame(width: 40, height: 40)
                    }
                }
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Today Section
    
    private var todaySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(dateString(viewModel.selectedDate))
                    .font(.headline)
                
                Spacer()
                
                if viewModel.hasEntry(for: viewModel.selectedDate) {
                    Button(action: {
                        let new = JournalEntry(date: viewModel.selectedDate)
                        viewModel.addEntry(new)
                        showEditor = true
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundColor(Color(hex: "FF6B6B"))
                    }
                }
            }
            
            let dayEntries = viewModel.entriesForDate(viewModel.selectedDate)
            
            if dayEntries.isEmpty {
                emptyDayView
            } else {
                ForEach(dayEntries) { entry in
                    entryCard(for: entry)
                }
            }
        }
    }
    
    private var emptyDayView: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.text")
                .font(.system(size: 40))
                .foregroundColor(.secondary.opacity(0.4))
            
            Text("今天还没有手账")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Button(action: { showEditor = true }) {
                HStack {
                    Image(systemName: "plus")
                    Text("写一篇手账")
                }
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(Color(hex: "FF6B6B"))
                .cornerRadius(20)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)
    }
    
    private func entryCard(for entry: JournalEntry) -> some View {
        Button(action: {
            selectedEntry = entry
            showDetail = true
        }) {
            HStack(spacing: 12) {
                // Mood indicator
                Text(entry.mood.emoji)
                    .font(.title2)
                    .frame(width: 44, height: 44)
                    .background(Color(hex: entry.mood.color).opacity(0.15))
                    .cornerRadius(12)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(entry.title.isEmpty ? "无标题" : entry.title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    
                    HStack(spacing: 8) {
                        Text(entry.weather.emoji)
                            .font(.caption)
                        
                        Text(entry.content)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                    
                    if !entry.tags.isEmpty {
                        HStack(spacing: 4) {
                            ForEach(entry.tags.prefix(3), id: \.self) { tag in
                                Text("#\(tag)")
                                    .font(.system(size: 10))
                                    .foregroundColor(Color(hex: "FF6B6B"))
                            }
                        }
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary.opacity(0.5))
            }
            .padding()
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 3)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Helpers
    
    private func generateDays() -> [Date?] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: currentMonth),
              let firstWeek = calendar.dateInterval(of: .weekOfMonth, for: monthInterval.start),
              let lastWeek = calendar.dateInterval(of: .weekOfMonth, for: monthInterval.end - 1) else {
            return []
        }
        
        var days: [Date?] = []
        var date = firstWeek.start
        
        while date < lastWeek.end {
            let isCurrentMonth = calendar.isDate(date, equalTo: currentMonth, toGranularity: .month)
            days.append(isCurrentMonth || days.count % 7 != 0 ? date : nil)
            if !isCurrentMonth && calendar.component(.day, from: date) > 7 {
                days[days.count - 1] = date
            }
            date = calendar.date(byAdding: .day, value: 1, to: date)!
        }
        
        // Fill remaining days
        while days.count % 7 != 0 {
            days.append(nil)
        }
        
        return days
    }
    
    private func changeMonth(_ offset: Int) {
        withAnimation(.easeInOut) {
            currentMonth = calendar.date(byAdding: .month, value: offset, to: currentMonth)!
        }
    }
    
    private func monthYearString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月"
        return formatter.string(from: date)
    }
    
    private func dateString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        if calendar.isDateInToday(date) {
            formatter.dateFormat = "M月d日 EEEE · 今天"
        } else {
            formatter.dateFormat = "M月d日 EEEE"
        }
        return formatter.string(from: date)
    }
    
    private var backgroundColor: Color {
        Color(hex: "F5F5F7")
    }
}

// Array chunking extension
extension Array {
    func chunked(into size: Int) -> [[Element]] {
        stride(from: 0, to: count, by: size).map {
            Array(self[$0..<Swift.min($0 + size, count)])
        }
    }
}

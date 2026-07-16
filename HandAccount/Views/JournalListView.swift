//
//  JournalListView.swift
//  HandAccount
//
//  Created by chengguang-macmini on 2026/7/8.
//

import SwiftUI

struct JournalListView: View {
    @EnvironmentObject var viewModel: JournalViewModel
    @State private var showEditor = false
    @State private var selectedEntry: JournalEntry?
    @State private var selectedTag: String?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                searchBar
                
                if !viewModel.allTags.isEmpty {
                    tagsFilter
                }
                
                if displayedEntries.isEmpty {
                    emptyState
                } else {
                    List {
                        // ✅ 直接使用按时间流分组的数据
                        ForEach(groupedEntries, id: \.key) { date, entries in
                            Section(header: sectionHeader(for: date)) {
                                ForEach(entries) { entry in
                                    Button(action: {
                                        selectedEntry = entry
                                    }) {
                                        listRow(for: entry)
                                    }
                                    .listRowBackground(Color.white)
                                    .listRowSeparator(.hidden)
                                    .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                                    .swipeActions(edge: .leading) {
                                        Button {
                                            viewModel.togglePin(entry)
                                        } label: {
                                            Label(
                                                entry.isPinned ? "取消置顶" : "置顶",
                                                systemImage: entry.isPinned ? "pin.slash.fill" : "pin.fill"
                                            )
                                        }
                                        .tint(entry.isPinned ? .gray : .orange)
                                    }
                                }
                                .onDelete { offsets in
                                    for offset in offsets {
                                        viewModel.deleteEntry(entries[offset])
                                    }
                                }
                            }
                        }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .background(Color(hex: "F5F5F7"))
            .navigationTitle("所有手账")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showEditor = true }) {
                        Image(systemName: "plus").font(.title3)
                    }
                }
            }
            .sheet(isPresented: $showEditor) {
                JournalEditorView(entry: JournalEntry())
            }
            .sheet(item: $selectedEntry) { entry in
                JournalDetailView(entry: entry)
            }
        }
    }
    
    private var displayedEntries: [JournalEntry] {
        var entries = viewModel.filteredEntries
        if let tag = selectedTag {
            entries = entries.filter { $0.tags.contains(tag) }
        }
        return entries
    }
    
    /// ✅ 核心分组逻辑：基于“最后活跃时间”分组
    private var groupedEntries: [(key: Date, value: [JournalEntry])] {
        // 1. 按照“最后活跃时间”（置顶时间或创建时间）的日期进行分组
        let grouped = Dictionary(grouping: displayedEntries) { entry in
            let sortDate = entry.pinnedAt ?? entry.createdAt
            return Calendar.current.startOfDay(for: sortDate)
        }
        
        // 2. 组内按“最后活跃时间”降序排序
        let sortedGroups = grouped.map { (key, value) in
            let sortedValue = value.sorted {
                ($0.pinnedAt ?? $0.createdAt) > ($1.pinnedAt ?? $1.createdAt)
            }
            return (key: key, value: sortedValue)
        }
        
        // 3. 分组按日期降序排序（今天、昨天、更早...）
        return sortedGroups.sorted { $0.key > $1.key }
    }
    
    // MARK: - Subviews
    
    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("搜索手账...", text: $viewModel.searchText)
                .font(.subheadline)
            
            if !viewModel.searchText.isEmpty {
                Button(action: { viewModel.searchText = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(12)
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
    
    private var tagsFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                tagButton(tag: nil, label: "全部")
                ForEach(viewModel.allTags, id: \.self) { tag in
                    tagButton(tag: tag, label: "#\(tag)")
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 8)
        }
    }
    
    private func tagButton(tag: String?, label: String) -> some View {
        let isSelected = selectedTag == tag
        
        return Button(action: {
            withAnimation {
                selectedTag = tag
            }
        }) {
            Text(label)
                .font(.caption)
                .fontWeight(.medium)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(isSelected ? Color(hex: "FF6B6B") : Color.white)
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(15)
                .shadow(color: .black.opacity(0.05), radius: 3)
        }
    }
    
    private func sectionHeader(for date: Date) -> some View {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        
        if Calendar.current.isDateInToday(date) {
            formatter.dateFormat = "M月d日 · 今天"
        } else if Calendar.current.isDateInYesterday(date) {
            formatter.dateFormat = "M月d日 · 昨天"
        } else {
            formatter.dateFormat = "M月d日 EEEE"
        }
        
        return Text(formatter.string(from: date))
            .font(.caption)
            .fontWeight(.semibold)
            .foregroundColor(.secondary)
    }
    
    private func listRow(for entry: JournalEntry) -> some View {
        HStack(spacing: 14) {
            // Mood + Weather column
            VStack(spacing: 4) {
                Text(entry.mood.emoji)
                    .font(.title3)
                Text(entry.weather.emoji)
                    .font(.caption2)
            }
            .frame(width: 44)
            
            // Content
            VStack(alignment: .leading, spacing: 6) {
                Text(entry.title.isEmpty ? "无标题" : entry.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                    .lineLimit(1)
                
                Text(entry.content)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                
                HStack(spacing: 6) {
                    // Mood tag
                    Text(entry.mood.rawValue)
                        .font(.system(size: 10))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color(hex: entry.mood.color).opacity(0.15))
                        .foregroundColor(Color(hex: entry.mood.color))
                        .cornerRadius(8)
                    
                    ForEach(entry.tags.prefix(2), id: \.self) { tag in
                        Text("#\(tag)")
                            .font(.system(size: 10))
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Text(timeString(entry.date))
                        .font(.system(size: 10))
                        .foregroundColor(.secondary.opacity(0.6))
                }
            }
        }
        .padding(.vertical, 6)
    }
    
    private var emptyState: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "book.closed")
                .font(.system(size: 60))
                .foregroundColor(.secondary.opacity(0.3))
            
            Text("还没有手账")
                .font(.title3)
                .foregroundColor(.secondary)
            
            Text("点击右上角 + 开始记录你的生活")
                .font(.subheadline)
                .foregroundColor(.secondary.opacity(0.7))
            
            Button(action: { showEditor = true }) {
                Text("写第一篇手账")
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Color(hex: "FF6B6B"))
                    .cornerRadius(20)
            }
            
            Spacer()
        }
    }
    
    private func timeString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
}

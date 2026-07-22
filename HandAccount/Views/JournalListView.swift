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
                        // ✅ 直接遍历排序后的扁平列表，去掉分组
                        ForEach(sortedEntries) { entry in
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
                                        entry.isPinned ? "取消顶" : "顶",
                                        systemImage: entry.isPinned ? "pin.slash.fill" : "pin.fill"
                                    )
                                }
                                .tint(entry.isPinned ? .gray : .orange)
                            }
                        }
                        .onDelete { offsets in
                            for offset in offsets {
                                viewModel.deleteEntry(sortedEntries[offset])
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
    
    /// ✅ 核心排序逻辑：去掉分组，直接按“最后活跃时间”降序排列
    private var sortedEntries: [JournalEntry] {
        displayedEntries.sorted {
            ($0.pinnedAt ?? $0.createdAt) > ($1.pinnedAt ?? $1.createdAt)
        }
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
                // 标题字体 (18pt)，颜色黑色
                Text(entry.title.isEmpty ? "无标题" : entry.title)
                    .font(.system(size: 18))
                    .fontWeight(.semibold)
                    .foregroundColor(.black)
                    .lineLimit(1)
                
                // 内容字体 (16pt)，颜色黑色
                Text(entry.content)
                    .font(.system(size: 16))
                    .foregroundColor(.black)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                
                HStack(spacing: 6) {
                    // ✅ Mood tag 字体调大两号 (10 -> 12)
                    Text(entry.mood.rawValue)
                        .font(.system(size: 12))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3) // 微调垂直内边距以适应新字号
                        .background(Color(hex: entry.mood.color).opacity(0.15))
                        .foregroundColor(Color(hex: entry.mood.color))
                        .cornerRadius(8)
                    
                    // ✅ 普通 tag 字体调大两号 (10 -> 12)
                    ForEach(entry.tags.prefix(2), id: \.self) { tag in
                        Text("#\(tag)")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    // ✅ 日期字体调大两号 (11 -> 13)，颜色黑色
                    Text(dateString(entry.date))
                        .font(.system(size: 13))
                        .foregroundColor(.black)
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
    
    private func dateString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        
        if Calendar.current.isDateInToday(date) {
            return "今天"
        } else if Calendar.current.isDateInYesterday(date) {
            return "昨天"
        } else {
            formatter.dateFormat = "M月d日"
            return formatter.string(from: date)
        }
    }
}

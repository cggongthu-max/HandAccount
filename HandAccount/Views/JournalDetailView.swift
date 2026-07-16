//
//  JournalDetailView.swift
//  HandAccount
//
//  Created by chengguang-macmini on 2026/7/8.
//

import SwiftUI

struct JournalDetailView: View {
    @EnvironmentObject var viewModel: JournalViewModel
    @Environment(\.dismiss) private var dismiss
    
    let entry: JournalEntry
    @State private var showEditor = false
    @State private var showDeleteAlert = false
    
    /// ✅ 核心：实时从 ViewModel 获取最新数据，确保置顶/编辑状态即时刷新
    private var currentEntry: JournalEntry {
        viewModel.entries.first(where: { $0.id == entry.id }) ?? entry
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 0) {
                    // Header with mood and weather
                    headerSection
                    
                    // Stickers overlay
                    if !currentEntry.stickers.isEmpty {
                        stickersOverlay
                    }
                    
                    // Image
                    if let imageData = currentEntry.imageData, let uiImage = UIImage(data: imageData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 250)
                            .clipped()
                    }
                    
                    // Content
                    contentSection
                }
            }
            .background(Color(hex: "FFF8F0"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundColor(.secondary)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        // ✅ 新增：置顶 / 取消置顶 按钮
                        Button {
                            withAnimation {
                                viewModel.togglePin(currentEntry)
                            }
                        } label: {
                            Label(
                                currentEntry.isPinned ? "取消置顶" : "置顶",
                                systemImage: currentEntry.isPinned ? "pin.slash.fill" : "pin.fill"
                            )
                        }
                        
                        Button(action: { showEditor = true }) {
                            Label("编辑", systemImage: "pencil")
                        }
                        
                        Divider()
                        
                        Button(role: .destructive, action: { showDeleteAlert = true }) {
                            Label("删除", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.title3)
                    }
                }
            }
            // ✅ 传入 currentEntry，确保编辑的是最新状态
            .sheet(isPresented: $showEditor) {
                JournalEditorView(entry: currentEntry)
            }
            .alert("确认删除", isPresented: $showDeleteAlert) {
                Button("取消", role: .cancel) { }
                Button("删除", role: .destructive) {
                    viewModel.deleteEntry(currentEntry)
                    dismiss()
                }
            } message: {
                Text("删除后无法恢复，确定要删除这篇手账吗？")
            }
        }
    }
    
    private var headerSection: some View {
        VStack(spacing: 16) {
            // ✅ 新增：如果已置顶，在顶部显示一个显眼的状态标签
            if currentEntry.isPinned {
                HStack(spacing: 4) {
                    Image(systemName: "pin.fill")
                        .font(.caption2)
                    Text("已置顶")
                        .font(.caption2)
                        .fontWeight(.medium)
                }
                .foregroundColor(.orange)
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(Color.orange.opacity(0.12))
                .cornerRadius(10)
            }
            
            // Date
            Text(fullDateString(currentEntry.date))
                .font(.caption)
                .foregroundColor(.secondary)
            
            // Mood & Weather
            HStack(spacing: 20) {
                VStack(spacing: 4) {
                    Text(currentEntry.mood.emoji)
                        .font(.system(size: 50))
                    Text(currentEntry.mood.rawValue)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(Color(hex: currentEntry.mood.color))
                }
                .padding(16)
                .background(Color(hex: currentEntry.mood.color).opacity(0.1))
                .cornerRadius(20)
                
                VStack(spacing: 4) {
                    Text(currentEntry.weather.emoji)
                        .font(.system(size: 50))
                    Text(currentEntry.weather.rawValue)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                }
                .padding(16)
                .background(Color.gray.opacity(0.08))
                .cornerRadius(20)
            }
            
            // Title
            if !currentEntry.title.isEmpty {
                Text(currentEntry.title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                    .padding(.top, 4)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
    }
    
    private var stickersOverlay: some View {
        ZStack {
            ForEach(entry.stickers) { sticker in
                Text(sticker.emoji)
                    .font(.system(size: 28))
                    .rotationEffect(.degrees(sticker.rotation))
                    .scaleEffect(sticker.scale)
                    .padding(4)
                    .background(Color.white.opacity(0.8))
                    .cornerRadius(8)
            }
        }
        .padding(.bottom, 8)
    }
    
    private var contentSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Content text
            Text(entry.content)
                .font(.body)
                .lineSpacing(8)
                .foregroundColor(.primary)
            
            // Tags
            if !entry.tags.isEmpty {
                FlowLayout(spacing: 8) {
                    ForEach(entry.tags, id: \.self) { tag in
                        Text("#\(tag)")
                            .font(.caption)
                            .fontWeight(.medium)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color(hex: "FF6B6B").opacity(0.1))
                            .foregroundColor(Color(hex: "FF6B6B"))
                            .cornerRadius(12)
                    }
                }
            }
            
            // Metadata
            HStack {
                Spacer()
                Text("写于 \(timeString(entry.createdAt))")
                    .font(.caption2)
                    .foregroundColor(.secondary.opacity(0.6))
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(20, corners: [.topLeft, .topRight])
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: -5)
    }
    
    private func fullDateString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月d日 EEEE"
        return formatter.string(from: date)
    }
    
    private func timeString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
}

// Flow Layout for tags
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrange(proposal: proposal, subviews: subviews)
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }
    
    private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var rowHeight: CGFloat = 0
        var maxX: CGFloat = 0
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            
            if currentX + size.width > maxWidth && currentX > 0 {
                currentX = 0
                currentY += rowHeight + spacing
                rowHeight = 0
            }
            
            positions.append(CGPoint(x: currentX, y: currentY))
            rowHeight = max(rowHeight, size.height)
            currentX += size.width + spacing
            maxX = max(maxX, currentX)
        }
        
        return (CGSize(width: maxX, height: currentY + rowHeight), positions)
    }
}

// Corner radius for specific corners
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}

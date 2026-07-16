//
//  JournalEditorView.swift
//  HandAccount
//
//  Created by chengguang-macmini on 2026/7/8.
//

import SwiftUI
import PhotosUI

struct JournalEditorView: View {
    @EnvironmentObject var viewModel: JournalViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var entry: JournalEntry
    @State private var titleText: String
    @State private var contentText: String
    @State private var selectedMood: Mood
    @State private var selectedWeather: Weather
    @State private var tagsText: String
    @State private var showStickerPicker = false
    @State private var showImagePicker = false
    @State private var selectedImageData: Data?
    // 新增：用于绑定 PhotosPicker 的选择状态
    @State private var pickerItem: PhotosPickerItem?
    
    private let stickerCategories: [(String, [String])] = [
        ("食物", ["🍕", "🍔", "🍜", "🍰", "☕", "🧋", "🍣", "🍩", "🍎", "🥗"]),
        ("自然", ["🌸", "🌺", "🌻", "🌿", "🍀", "🌈", "⭐", "🌙", "🦋", "🐝"]),
        ("活动", ["📚", "🎵", "🎨", "📷", "🏃", "🧘", "🎮", "✈️", "🏖️", "🎪"]),
        ("表情", ["❤️", "💕", "✨", "💫", "🎀", "💐", "🧸", "💌", "🎈", "🎁"]),
    ]
    
    init(entry: JournalEntry) {
        self.entry = entry
        _titleText = State(initialValue: entry.title)
        _contentText = State(initialValue: entry.content)
        _selectedMood = State(initialValue: entry.mood)
        _selectedWeather = State(initialValue: entry.weather)
        _tagsText = State(initialValue: entry.tags.joined(separator: ", "))
        _selectedImageData = State(initialValue: entry.imageData)
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Date & Weather
                    dateAndWeatherSection
                    
                    // Mood Picker
                    moodSection
                    
                    // Title
                    titleSection
                    
                    // Image
                    imageSection
                    
                    // Content
                    contentSection
                    
                    // Tags
                    tagsSection
                    
                    // Stickers
                    stickerSection
                }
                .padding()
            }
            .background(Color(hex: "FFF8F0"))
            .navigationTitle("写手账")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        saveEntry()
                    }
                    .fontWeight(.bold)
                    .foregroundColor(Color(hex: "FF6B6B"))
                }
            }
            .sheet(isPresented: $showStickerPicker) {
                stickerPickerSheet
            }
        }
    }
    
    // MARK: - Sections
    
    private var dateAndWeatherSection: some View {
        HStack {
            // Date
            DatePicker("", selection: $entry.date, displayedComponents: [.date])
                .labelsHidden()
                .datePickerStyle(.compact)
                .font(.subheadline)
            
            Spacer()
            
            // Weather
            Menu {
                ForEach(Weather.allCases, id: \.self) { weather in
                    Button(action: { selectedWeather = weather }) {
                        HStack {
                            Text(weather.emoji)
                            Text(weather.rawValue)
                            if weather == selectedWeather {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Text(selectedWeather.emoji)
                    Text(selectedWeather.rawValue)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.white)
                .cornerRadius(15)
            }
        }
    }
    
    private var moodSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("今天的心情")
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Mood.allCases, id: \.self) { mood in
                        moodButton(mood)
                    }
                }
            }
        }
    }
    
    private func moodButton(_ mood: Mood) -> some View {
        let isSelected = selectedMood == mood
        
        return Button(action: {
            withAnimation(.spring(response: 0.3)) {
                selectedMood = mood
            }
        }) {
            VStack(spacing: 4) {
                Text(mood.emoji)
                    .font(.title2)
                    .scaleEffect(isSelected ? 1.2 : 1.0)
                
                Text(mood.rawValue)
                    .font(.system(size: 10))
                    .foregroundColor(isSelected ? Color(hex: mood.color) : .secondary)
            }
            .frame(width: 52, height: 58)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(isSelected ? Color(hex: mood.color).opacity(0.15) : Color.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(isSelected ? Color(hex: mood.color) : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("标题")
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
            
            TextField("给今天的手账起个标题吧...", text: $titleText)
                .font(.title3)
                .fontWeight(.semibold)
                .padding()
                .background(Color.white)
                .cornerRadius(14)
        }
    }
    
    private var imageSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("照片")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                if selectedImageData != nil {
                    Button(action: {
                        selectedImageData = nil
                        pickerItem = nil // 移除图片时同步清空 pickerItem
                    }) {
                        Text("移除")
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
            }
            
            if let imageData = selectedImageData, let uiImage = UIImage(data: imageData) {
                ZStack(alignment: .topTrailing) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 200)
                        .clipped()
                        .cornerRadius(16)
                }
            } else {
                // 使用 PhotosPicker 替换原来的 Button
                PhotosPicker(selection: $pickerItem, matching: .images, photoLibrary: .shared()) {
                    VStack(spacing: 8) {
                        Image(systemName: "photo.badge.plus")
                            .font(.title2)
                            .foregroundColor(.secondary)
                        Text("添加照片")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 120)
                    .background(Color(.systemBackground)) // 适配深色模式，比纯 Color.white 更好
                    .cornerRadius(16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.secondary.opacity(0.3), style: StrokeStyle(lineWidth: 1, dash: [5]))
                    )
                }
            }
        }
        // 监听图片选择变化，异步加载并压缩图片
        .onChange(of: pickerItem) { newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                    // 【关键优化】压缩图片，防止手账数据文件过大
                    if let image = UIImage(data: data),
                       let compressedData = image.jpegData(compressionQuality: 0.5) {
                        selectedImageData = compressedData
                    } else {
                        selectedImageData = data // 如果压缩失败则使用原图
                    }
                }
            }
        }
    }
    
    private var contentSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("内容")
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
            
            TextEditor(text: $contentText)
                .font(.body)
                .frame(minHeight: 200)
                .padding(8)
                .background(Color.white)
                .cornerRadius(14)
                .overlay(alignment: .topLeading) {
                    if contentText.isEmpty {
                        Text("记录今天的故事...")
                            .foregroundColor(.secondary.opacity(0.5))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 16)
                            .allowsHitTesting(false)
                    }
                }
        }
    }
    
    private var tagsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("标签（用逗号分隔）")
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
            
            HStack {
                Image(systemName: "tag")
                    .foregroundColor(.secondary)
                
                TextField("日常, 美食, 旅行...", text: $tagsText)
                    .font(.subheadline)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(14)
            
            // Suggested tags
            if !viewModel.allTags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(viewModel.allTags.prefix(8), id: \.self) { tag in
                            Button(action: { addTag(tag) }) {
                                Text("#\(tag)")
                                    .font(.caption)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(Color(hex: "FF6B6B").opacity(0.1))
                                    .foregroundColor(Color(hex: "FF6B6B"))
                                    .cornerRadius(10)
                            }
                        }
                    }
                }
            }
        }
    }
    
    private var stickerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("贴纸装饰")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Button(action: { showStickerPicker = true }) {
                    HStack(spacing: 4) {
                        Image(systemName: "plus.circle")
                        Text("添加贴纸")
                    }
                    .font(.caption)
                    .foregroundColor(Color(hex: "FF6B6B"))
                }
            }
            
            if entry.stickers.isEmpty {
                HStack {
                    Spacer()
                    VStack(spacing: 4) {
                        Image(systemName: "sparkles")
                            .font(.title3)
                            .foregroundColor(.secondary.opacity(0.3))
                        Text("点击添加贴纸装饰")
                            .font(.caption2)
                            .foregroundColor(.secondary.opacity(0.5))
                    }
                    .padding(.vertical, 20)
                    Spacer()
                }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(entry.stickers) { sticker in
                            ZStack(alignment: .topTrailing) {
                                Text(sticker.emoji)
                                    .font(.system(size: 32))
                                    .padding(8)
                                    .background(Color.white)
                                    .cornerRadius(12)
                                
                                Button(action: {
                                    entry.stickers.removeAll { $0.id == sticker.id }
                                }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.caption)
                                        .foregroundColor(.red)
                                }
                                .offset(x: 4, y: -4)
                            }
                        }
                    }
                }
            }
        }
    }
    
    private var stickerPickerSheet: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    ForEach(stickerCategories, id: \.0) { category in
                        VStack(alignment: .leading, spacing: 10) {
                            Text(category.0)
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(.secondary)
                            
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                                ForEach(category.1, id: \.self) { emoji in
                                    Button(action: {
                                        entry.stickers.append(Sticker(emoji: emoji))
                                    }) {
                                        Text(emoji)
                                            .font(.system(size: 36))
                                            .frame(width: 60, height: 60)
                                            .background(Color(hex: "FFF8F0"))
                                            .cornerRadius(14)
                                    }
                                }
                            }
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(16)
                    }
                }
                .padding()
            }
            .background(Color(hex: "F5F5F7"))
            .navigationTitle("选择贴纸")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        showStickerPicker = false
                    }
                }
            }
        }
    }
    
    // MARK: - Actions
    
    private func addTag(_ tag: String) {
        var currentTags = tagsText.components(separatedBy: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        
        if !currentTags.contains(tag) {
            currentTags.append(tag)
            tagsText = currentTags.joined(separator: ", ")
        }
    }
    
    private func saveEntry() {
        var updated = entry
        updated.title = titleText
        updated.content = contentText
        updated.mood = selectedMood
        updated.weather = selectedWeather
        updated.imageData = selectedImageData
        
        let tags = tagsText.components(separatedBy: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        updated.tags = tags
        
        if viewModel.entries.contains(where: { $0.id == updated.id }) {
            viewModel.updateEntry(updated)
        } else {
            viewModel.addEntry(updated)
        }
        
        dismiss()
    }
}

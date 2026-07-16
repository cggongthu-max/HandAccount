//
//  ContentView.swift
//  HandAccount
//
//  Created by chengguang-macmini on 2026/7/7.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var viewModel: JournalViewModel
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            CalendarView()
                .tabItem {
                    Label("日历", systemImage: "calendar")
                }
                .tag(0)
            
            JournalListView()
                .tabItem {
                    Label("手账", systemImage: "book.fill")
                }
                .tag(1)
            
            StatsView()
                .tabItem {
                    Label("统计", systemImage: "chart.bar.fill")
                }
                .tag(2)
        }
        .tint(Color(hex: "FF6B6B"))
    }
}

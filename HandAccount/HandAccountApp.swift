//
//  HandAccountApp.swift
//  HandAccount
//
//  Created by chengguang-macmini on 2026/7/7.
//

import SwiftUI

@main
struct HandAccountApp: App {
    @StateObject private var viewModel = JournalViewModel()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
        }
    }
}

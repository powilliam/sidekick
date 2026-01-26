//
//  SidekickApp.swift
//
//  Created by William on 24/01/26.
//

import SwiftUI

@main
struct SidekickApp: App {
    @StateObject private var devicesViewModel = DevicesViewModel.shared
    
    var body: some Scene {
        MenuBarExtra("My Macos App", systemImage: "iphone.gen3.motion") {
            MainView()
                .environmentObject(devicesViewModel)
        }
        .menuBarExtraStyle(.window)
    }
}

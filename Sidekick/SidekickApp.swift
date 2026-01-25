//
//  SidekickApp.swift
//
//  Created by William on 24/01/26.
//

import SwiftUI

@main
struct SidekickApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @State private var devicesViewModel = DevicesViewModel.shared
    
    var body: some Scene {
        MenuBarExtra("My Macos App", systemImage: "iphone.gen3.motion") {
            MainView()
                .environment(devicesViewModel)
        }
        .menuBarExtraStyle(.window)
    }
}

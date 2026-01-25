//
//  AppDelegate.swift
//  Sideckick
//
//  Created by William on 25/01/26.
//

import AppKit

class AppDelegate: NSObject, NSApplicationDelegate {
    private var timer: Timer?
    
    func applicationWillFinishLaunching(_ notification: Notification) {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            Task {
                await DevicesViewModel.shared.populate()
            }
        }
    }
    
    func applicationWillTerminate(_ notification: Notification) {
        timer?.invalidate()
        timer = nil
    }
}

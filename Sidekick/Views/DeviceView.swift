//
//  DeviceView.swift
//  Sidekick
//
//  Created by William on 25/01/26.
//

import SwiftUI

struct DeviceView: View {
    let device: Device
    let action: () -> Void
    
    var body: some View {
        if let ios = device as? IOS {
            IOSView(device: ios, action: action)
        }
        
        if let android = device as? Android {
            AndroidView(device: android, action: action)
        }
    }
}

private struct IOSView: View {
    let device: IOS
    let action: () -> Void
    
    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Button(action: action) {
                VStack {
                    if device.state == "Booted" {
                        Image(systemName: "pause")
                    } else {
                        Image(systemName: "play")
                    }
                }
                .frame(width: 18, height: 18)
            }
            .buttonBorderShape(.circle)
            .foregroundStyle(device.state == "Booted" ? .red : .cyan)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(device.name)
                Text(device.id)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

private struct AndroidView: View {
    let device: Android
    let action: () -> Void
    
    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Button(action: action) {
                VStack {
                    if device.running {
                        Image(systemName: "pause")
                    } else {
                        Image(systemName: "play")
                    }
                }
                .frame(width: 18, height: 18)
            }
            .buttonBorderShape(.circle)
            .foregroundStyle(device.running ? .red : .cyan)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(device.name)
                Text(device.id)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

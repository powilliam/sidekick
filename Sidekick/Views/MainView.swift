//
//  MainView.swift
//  Sidekick
//
//  Created by William on 25/01/26.
//

import SwiftUI

struct MainView: View {
    @EnvironmentObject private var viewModel: DevicesViewModel

    /// Height of the device list content. A ScrollView inside a MenuBarExtra
    /// window has no ideal height and collapses to ~0, hiding every device,
    /// so we measure the content and size the ScrollView explicitly.
    @State private var listHeight: CGFloat = 0
    private let maxListHeight: CGFloat = 480

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Devices")
                        .font(.headline)
                    
                    Text("\(viewModel.count) available")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                Button(action: {
                    NSApplication.shared.terminate(nil)
                }) {
                    Image(systemName: "xmark")
                }
                .buttonStyle(.borderless)
            }
   
            Divider()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    if viewModel.ios.count > 0 {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("iOS")
                            
                            ForEach(viewModel.ios) { device in
                                DeviceView(device: device) {
                                    Task {
                                        await viewModel.interact(device)
                                    }
                                }
                            }
                        }
                    }
                    
                    if viewModel.android.count > 0 {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Android")
                            
                            ForEach(viewModel.android) { device in
                                DeviceView(device: device) {
                                    Task {
                                        await viewModel.interact(device)
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.vertical, 1)
                .onGeometryChange(for: CGFloat.self) { proxy in
                    proxy.size.height
                } action: { height in
                    listHeight = height
                }
            }
            .frame(height: min(listHeight, maxListHeight))
            .scrollIndicators(listHeight > maxListHeight ? .automatic : .hidden)
        }
        .padding()
    }
}

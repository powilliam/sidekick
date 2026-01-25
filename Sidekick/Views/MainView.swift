//
//  MainView.swift
//  Sidekick
//
//  Created by William on 25/01/26.
//

import SwiftUI

struct MainView: View {
    @Environment(DevicesViewModel.self) private var viewModel
    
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
                LazyVStack(alignment: .leading, spacing: 8, pinnedViews: []) {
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
            }
            .scrollIndicators(.visible)
        }
        .padding()
    }
}

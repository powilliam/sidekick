//
//  DevicesViewModel.swift
//  Sidekick
//
//  Created by William on 25/01/26.
//

import Foundation
import Combine

class DevicesViewModel: ObservableObject {
    static let shared = DevicesViewModel()
    
    @Published var ios: [IOS] = []
    @Published var android: [Android] = []
    
    var count: Int {
        ios.count + android.count
    }
    
    private let xcrun: any DeviceServiceProtocol<IOS>
    private let avd: any DeviceServiceProtocol<Android>
    
    init(
        xcrun: any DeviceServiceProtocol<IOS> = XCrunService(),
        avd: any DeviceServiceProtocol<Android> = AvdService()
    ) {
        self.xcrun = xcrun
        self.avd = avd
        
        xcrun.devices()
            .receive(on: DispatchQueue.main)
            .assign(to: &$ios)
        
        avd.devices()
            .receive(on: DispatchQueue.main)
            .assign(to: &$android)
    }
    
    func interact(_ device: Device) async {
        if let ios = device as? IOS {
            if ios.state == "Booted" {
                await xcrun.shutdown(device)
            } else if ios.state == "Shutdown" {
                await xcrun.boot(device)
            }
        }
        
        if let android = device as? Android {
            if android.running {
                await avd.shutdown(device)
            } else {
                await avd.boot(device)
            }
        }
    }
}

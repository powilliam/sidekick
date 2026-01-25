//
//  DevicesViewModel.swift
//  Sidekick
//
//  Created by William on 25/01/26.
//

import Foundation

@Observable
class DevicesViewModel {
    static let shared = DevicesViewModel()
    
    var ios: [Device] = []
    var android: [Device] = []
    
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
    }
    
    func populate() async {
        self.ios = await xcrun.devices()
        self.android = await avd.devices()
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

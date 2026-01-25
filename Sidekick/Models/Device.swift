//
//  Device.swift
//  Sidekick
//
//  Created by William on 25/01/26.
//

class Device: Identifiable {
    let id: String
    let name: String
    
    init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}

class IOS: Device {
    let state: String
    
    init(id: String, name: String, state: String) {
        self.state = state
        super.init(id: id, name: name)
    }
}

class Android: Device {
    let running: Bool
    
    init(id: String, name: String, running: Bool) {
        self.running = running
        super.init(id: id, name: name)
    }
}

//
//  Device.swift
//  Sidekick
//
//  Created by William on 25/01/26.
//

class Device: Identifiable, Equatable {
    let id: String
    let name: String
    
    init(id: String, name: String) {
        self.id = id
        self.name = name
    }
    
    static func == (lhs: Device, rhs: Device) -> Bool {
        return lhs.id == rhs.id && lhs.name == rhs.name
    }
}

class IOS: Device {
    let state: String
    
    init(id: String, name: String, state: String) {
        self.state = state
        super.init(id: id, name: name)
    }
    
    static func == (lhs: IOS, rhs: IOS) -> Bool {
        return (lhs as Device) == (rhs as Device) && lhs.state == rhs.state
    }
}

class Android: Device {
    let running: Bool
    
    init(id: String, name: String, running: Bool) {
        self.running = running
        super.init(id: id, name: name)
    }
    
    static func == (lhs: Android, rhs: Android) -> Bool {
        return (lhs as Device) == (rhs as Device) && lhs.running == rhs.running
    }
}

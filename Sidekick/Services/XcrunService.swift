//
//  XcrunService.swift
//  Sidekick
//
//  Created by William on 25/01/26.
//

import Foundation
import Combine

class XCrunService: DeviceServiceProtocol {
    func devices() -> AnyPublisher<[IOS], Never> {
        return Timer.publish(every: 1.0, on: .main, in: .common)
            .autoconnect()
            .flatMap { _ in
                Future { promise in
                    Task {
                        let result = await self.all()
                        promise(.success(result))
                    }
                }
            }
            .eraseToAnyPublisher()
    }
    
    func boot(_ device: Device) async {
        return await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                let xcrun = Process()
                let bash = Process()
                
                xcrun.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
                xcrun.arguments = ["simctl", "boot", device.id]
                
                bash.executableURL = URL(fileURLWithPath: "/bin/bash")
                bash.arguments = ["-c", "open -a Simulator --args -CurrentDeviceUDID \(device.id)"]
                
                do {
                    try xcrun.run()
                    xcrun.waitUntilExit()
                    
                    try bash.run()
                    bash.waitUntilExit()
                    
                    continuation.resume()
                } catch {
                    continuation.resume()
                }
            }
        }
    }
    
    func shutdown(_ device: Device) async {
        return await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                let process = Process()
                
                process.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
                process.arguments = ["simctl", "shutdown", device.id]
                
                do {
                    try process.run()
                    process.waitUntilExit()
                    continuation.resume()
                } catch {
                    continuation.resume()
                }
            }
        }
    }
    
    private func all() async -> [IOS] {
        return await withCheckedContinuation { continuation in
            DispatchQueue.global().async {
                let process = Process()
                let output = Pipe()
                
                process.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
                process.arguments = ["simctl", "list", "devices", "available", "--json"]
                process.standardOutput = output
                
                do {
                    try process.run()
                    process.waitUntilExit()
                    
                    if process.terminationStatus != 0 {
                        continuation.resume(returning: [])
                        return
                    }
                    
                    let data = output.fileHandleForReading.readDataToEndOfFile()
                    guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                        continuation.resume(returning: [])
                        return
                    }
                    
                    guard let all = json["devices"] as? [String: [[String: Any]]] else {
                        continuation.resume(returning: [])
                        return
                    }
                    
                    var entities: [IOS] = []
                    for (runtime, devices) in all {
                        guard runtime.contains("iOS") else { continue }
                        
                        for device in devices {
                            guard let name = device["name"] as? String,
                                  name.contains("iPhone") else { continue }
                            
                            let entity = IOS(
                                id: device["udid"] as? String ?? UUID().uuidString,
                                name: name,
                                state: device["state"] as? String ?? "Shutdown"
                            )
                            
                            entities.append(entity)
                        }
                    }
                    
                    continuation.resume(returning: entities)
                } catch {
                    continuation.resume(returning: [])
                }
            }
        }
    }
}

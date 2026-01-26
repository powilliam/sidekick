//
//  AvdService.swift
//  Sidekick
//
//  Created by William on 25/01/26.
//

import Foundation
import Combine

class AvdService: DeviceServiceProtocol {
    private let emulatorPath = "/Users/\(NSUserName())/Library/Android/sdk/emulator/emulator"
    private let adbPath = "/Users/\(NSUserName())/Library/Android/sdk/platform-tools/adb"

    func devices() -> AnyPublisher<[Android], Never> {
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
            .removeDuplicates()
            .eraseToAnyPublisher()
    }

    func boot(_ device: Device) async {
        return await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                let process = Process()
                
                process.executableURL = URL(fileURLWithPath: self.emulatorPath)
                process.arguments = ["-avd", device.id]
                
                do {
                    try process.run()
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
                process.executableURL = URL(fileURLWithPath: self.adbPath)
                process.arguments = ["-s", device.id, "emu", "kill"]
                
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
    
    private func all() async -> [Android] {
        let availableAvdNames = await getAvailableAvdNames()
        let runningDevices = await getRunningDevices()
        
        var entities: [Android] = []
        
        for name in availableAvdNames {
            let runningMatch = runningDevices.first(where: { $0.name == name })
            let entity = Android(
                id: runningMatch?.id ?? name,
                name: name,
                running: runningMatch != nil
            )
            
            entities.append(entity)
        }
        
        return entities
    }

    private func getAvailableAvdNames() async -> [String] {
        return await shell(path: emulatorPath, args: ["-list-avds"])
            .components(separatedBy: .newlines)
            .filter { !$0.isEmpty }
    }

    private func getRunningDevices() async -> [(id: String, name: String)] {
        let adbOutput = await shell(path: adbPath, args: ["devices"])
        let lines = adbOutput.components(separatedBy: .newlines)
            .filter { $0.contains("\tdevice") }
        
        var running: [(id: String, name: String)] = []
        
        for line in lines {
            let serial = line.components(separatedBy: "\t")[0]
            let rawName = await shell(path: adbPath, args: ["-s", serial, "emu", "avd", "name"])
            
            let cleanName = rawName.components(separatedBy: .newlines)
                .first?
                .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                
            if !cleanName.isEmpty {
                running.append((id: serial, name: cleanName))
            }
        }
        
        return running
    }

    private func shell(path: String, args: [String]) async -> String {
        return await withCheckedContinuation { continuation in
            let process = Process()
            let pipe = Pipe()
            
            process.executableURL = URL(fileURLWithPath: path)
            process.arguments = args
            process.standardOutput = pipe
            
            do {
                try process.run()
                process.waitUntilExit()
                
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                continuation.resume(returning: String(data: data, encoding: .utf8) ?? "")
            } catch {
                continuation.resume(returning: "")
            }
        }
    }
}

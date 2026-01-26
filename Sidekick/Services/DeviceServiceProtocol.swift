//
//  DeviceServiceProtocol.swift
//  Sidekick
//
//  Created by William on 25/01/26.
//

import Combine

protocol DeviceServiceProtocol<T> {
    associatedtype T: Device
    
    func devices() -> AnyPublisher<[T], Never>
    func boot(_ device: Device) async -> Void
    func shutdown(_ device: Device) async -> Void
}

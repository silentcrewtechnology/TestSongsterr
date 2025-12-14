//
//  PlaybackEngine.swift
//  Test
//
//  Created by Валерий Васин on 14.12.2025.
//

import Foundation

protocol PlaybackEngine: AnyObject {
    var isRunning: Bool { get }
    var onTick: (() -> Void)? { get set }
    
    func start(interval: TimeInterval)
    func pause()
    func stop()
    func updateInterval(_ interval: TimeInterval)
}


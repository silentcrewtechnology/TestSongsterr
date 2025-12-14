//
//  MainViewInput.swift
//  Test
//
//  Created by Валерий Васин on 14.12.2025.
//

import Foundation

protocol MainViewInput: AnyObject {
    func renderRows(_ rows: [[String]])
    func updateLoop(_ settings: LoopSettings)
    func updatePlayback(_ isPlaying: Bool, speed: Double)
    func movePlayhead(to cursor: PlaybackCursor, from previousCursor: PlaybackCursor?)
    func clearPlayhead(at rows: [Int])
    func showInputError(_ message: String)
    func clearInputError()
}


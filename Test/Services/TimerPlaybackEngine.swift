//
//  TimerPlaybackEngine.swift
//  Test
//
//  Created by Валерий Васин on 14.12.2025.
//

import Foundation

final class TimerPlaybackEngine: PlaybackEngine {
    
    // MARK: - Properties
    
    private(set) var isRunning: Bool = false
    var onTick: (() -> Void)?
    
    private var timer: DispatchSourceTimer?
    private var currentInterval: TimeInterval = 0.5
    private let queue = DispatchQueue(label: "com.test.playback.timer", attributes: .concurrent)
    
    // MARK: - Deinitialization
    
    deinit {
        stop()
    }
    
    // MARK: - PlaybackEngine
    
    func start(interval: TimeInterval) {
        // Останавливаем предыдущий timer если есть
        stop()
        
        currentInterval = interval
        isRunning = true
        
        let timer = DispatchSource.makeTimerSource(queue: queue)
        timer.schedule(deadline: .now() + currentInterval, repeating: currentInterval, leeway: .milliseconds(10))
        
        timer.setEventHandler { [weak self] in
            guard let self = self else { return }
            
            DispatchQueue.main.async { [weak self] in
                self?.onTick?()
            }
        }
        
        timer.resume()
        self.timer = timer
    }
    
    func pause() {
        guard let timer = timer, isRunning else { return }
        
        timer.suspend()
        isRunning = false
    }
    
    func stop() {
        guard let timer = timer else { return }
        
        // Если timer был приостановлен, нужно возобновить перед отменой
        if !isRunning {
            timer.resume()
        }
        
        timer.cancel()
        self.timer = nil
        isRunning = false
    }
    
    func updateInterval(_ interval: TimeInterval) {
        currentInterval = interval
        
        // Если timer запущен, пересоздаем его с новым интервалом
        guard isRunning, let oldTimer = timer else {
            return
        }
        
        // Сохраняем состояние
        let wasRunning = isRunning
        
        // Отменяем старый timer
        oldTimer.cancel()
        
        // Создаем новый timer с новым интервалом
        let newTimer = DispatchSource.makeTimerSource(queue: queue)
        newTimer.schedule(deadline: .now() + currentInterval, repeating: currentInterval, leeway: .milliseconds(10))
        
        newTimer.setEventHandler { [weak self] in
            guard let self = self else { return }
            
            DispatchQueue.main.async { [weak self] in
                self?.onTick?()
            }
        }
        
        if wasRunning {
            newTimer.resume()
        }
        
        self.timer = newTimer
    }
}


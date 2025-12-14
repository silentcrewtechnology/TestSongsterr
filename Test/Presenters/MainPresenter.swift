//
//  MainPresenter.swift
//  Test
//
//  Created by Валерий Васин on 14.12.2025.
//

import Foundation

// MARK: - MainPresenting

protocol MainPresenting: AnyObject {
    func viewDidLoad()
    func didTapApply(rowsText: String, positionsText: String)
    func didTapPlayPause()
    func didToggleLoop(_ enabled: Bool)
    func didSelectRow(_ index: Int)
    func didChangeSpeed(_ speed: Double)
}

// MARK: - MainPresenter

class MainPresenter: MainPresenting {
    
    // MARK: - Properties
    
    weak var view: MainViewInput?
    private let validation: ValidationServicing
    private let engine: PlaybackEngine
    private let navigator: PlaybackNavigating
    
    private var rowsCount: Int = 4
    private var positionsCount: Int = 8
    private var loopEnabled: Bool = false
    private var selectedLoopRow: Int? = nil
    private var settings: LoopSettings = LoopSettings(startPosition: 0, endPosition: 0, isEnabled: false, selectedRow: nil, stepInterval: 0.5)
    private var cursor: PlaybackCursor?
    private var previousCursor: PlaybackCursor?
    private var isPlaying: Bool = false
    private var currentSpeed: Double = 0.5
    
    // MARK: - Initialization
    
    init(view: MainViewInput, validation: ValidationServicing, engine: PlaybackEngine, navigator: PlaybackNavigating) {
        self.view = view
        self.validation = validation
        self.engine = engine
        self.navigator = navigator
        
        setupEngine()
    }
    
    private func setupEngine() {
        engine.onTick = { [weak self] in
            self?.handleTick()
        }
    }
    
    // MARK: - MainPresenting
    
    func viewDidLoad() {
        updateLoopView()
        renderRows()
    }
    
    func didTapApply(rowsText: String, positionsText: String) {
        let result = validation.validate(rowsText: rowsText, positionsText: positionsText)
        
        switch result {
        case .success(let values):
            // Применяем новую settings
            rowsCount = values.rows
            positionsCount = values.positions
            
            // Если воспроизведение активно, останавливаем
            if isPlaying {
                engine.stop()
                isPlaying = false
                view?.updatePlayback(false, speed: currentSpeed)
            }
            
            // Сбрасываем cursor в (0,0)
            cursor = PlaybackCursor(position: 0, row: 0)
            
            // Очищаем/сбрасываем отображение playhead (скрываем предыдущий, если был)
            if let prev = previousCursor {
                let clearCursor = PlaybackCursor(position: -1, row: prev.row)
                view?.movePlayhead(to: clearCursor, from: prev)
            }
            previousCursor = nil
            
            // Сбрасываем selectedLoopRow (чтобы не ссылаться на старый индекс после изменения rowsCount)
            selectedLoopRow = nil
            
            view?.clearInputError()
            
            // Обновляем view
            renderRows()
            updateLoopView()
            
        case .failure(let error):
            view?.showInputError(error.localizedDescription)
        }
    }
    
    func didTapPlayPause() {
        if isPlaying {
            // Пауза
            engine.pause()
            isPlaying = false
            view?.updatePlayback(false, speed: currentSpeed)
        } else {
            // Запуск
            // Проверка edge case: loopEnabled == true && selectedLoopRow == nil
            if loopEnabled && selectedLoopRow == nil {
                view?.showInputError("Выберите строку для Loop")
                return
            }
            
            view?.clearInputError()
            
            // Устанавливаем стартовый cursor
            if loopEnabled, let selectedRow = selectedLoopRow {
                cursor = PlaybackCursor(position: 0, row: selectedRow)
            } else {
                cursor = PlaybackCursor(position: 0, row: 0)
            }
            
            previousCursor = nil
            
            // Запускаем engine
            engine.start(interval: currentSpeed)
            isPlaying = true
            view?.updatePlayback(true, speed: currentSpeed)
        }
    }
    
    func didToggleLoop(_ enabled: Bool) {
        loopEnabled = enabled
        
        if !loopEnabled {
            selectedLoopRow = nil
        } else {
            // При включении loop, selectedRow пока nil
            selectedLoopRow = nil
        }
        
        updateLoopView()
    }
    
    func didSelectRow(_ index: Int) {
        if loopEnabled {
            selectedLoopRow = index
            updateLoopView()
        }
    }
    
    func didChangeSpeed(_ interval: TimeInterval) {
        currentSpeed = interval
        
        // Обновляем settings.stepInterval
        settings = LoopSettings(
            startPosition: settings.startPosition,
            endPosition: settings.endPosition,
            isEnabled: settings.isEnabled,
            selectedRow: settings.selectedRow,
            stepInterval: interval
        )
        
        // Если воспроизведение активно, обновляем интервал engine
        if isPlaying {
            engine.updateInterval(interval)
        }
        
        view?.updatePlayback(isPlaying, speed: interval)
    }
    
    // MARK: - Private Methods
    
    private func renderRows() {
        // Создаем массив строк для каждой строки таблицы
        let rows: [[String]] = (0..<rowsCount).map { rowIndex in
            // Для каждой строки создаем массив из positionsCount пустых строк
            Array(repeating: "", count: positionsCount)
        }
        view?.renderRows(rows)
    }
    
    private func updateLoopView() {
        settings = LoopSettings(
            startPosition: 0,
            endPosition: 0,
            isEnabled: loopEnabled,
            selectedRow: selectedLoopRow,
            stepInterval: settings.stepInterval
        )
        view?.updateLoop(settings)
    }
    
    private func handleTick() {
        guard let currentCursor = cursor else {
            engine.stop()
            isPlaying = false
            view?.updatePlayback(false, speed: currentSpeed)
            return
        }
        
        // Вычисляем nextCursor через navigator
        let loopRow = loopEnabled ? selectedLoopRow : nil
        guard let nextCursor = navigator.nextCursor(
            from: currentCursor,
            positionsCount: positionsCount,
            rowsCount: rowsCount,
            loopRow: loopRow
        ) else {
            // Достигли конца - останавливаем
            engine.stop()
            isPlaying = false
            view?.updatePlayback(false, speed: currentSpeed)
            
            // Очищаем playhead в предыдущей строке
            if let prev = previousCursor, prev.row >= 0, prev.row < rowsCount {
                // Скрываем playhead в предыдущей строке
                view?.movePlayhead(to: PlaybackCursor(position: -1, row: prev.row), from: prev)
            }
            cursor = nil
            previousCursor = nil
            return
        }
        
        // Сохраняем previousCursor, обновляем cursor
        previousCursor = currentCursor
        cursor = nextCursor
        
        // Вызываем view.movePlayhead
        view?.movePlayhead(to: nextCursor, from: previousCursor)
    }
}


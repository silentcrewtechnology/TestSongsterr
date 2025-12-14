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
        debugLog("didTapApply: rowsText=\(rowsText), positionsText=\(positionsText)")
        logState("Before didTapApply")
        
        let result = validation.validate(rowsText: rowsText, positionsText: positionsText)
        
        switch result {
        case .success(let values):
            // Применяем новую settings
            rowsCount = values.rows
            positionsCount = values.positions
            
            // Собираем строки для очистки
            var rowsToClear: [Int] = []
            if let oldCursor = cursor {
                rowsToClear.append(oldCursor.row)
            }
            if let prev = previousCursor {
                rowsToClear.append(prev.row)
            }
            
            // Если воспроизведение активно, останавливаем
            if isPlaying {
                engine.stop()
                isPlaying = false
                view?.updatePlayback(false, speed: currentSpeed)
            }
            
            // Очищаем старые курсоры
            if !rowsToClear.isEmpty {
                view?.clearPlayhead(at: Array(Set(rowsToClear)))
            }
            
            // Сбрасываем cursor в (0,0)
            cursor = PlaybackCursor(position: 0, row: 0)
            previousCursor = nil
            
            // Сбрасываем selectedLoopRow (чтобы не ссылаться на старый индекс после изменения rowsCount)
            selectedLoopRow = nil
            
            view?.clearInputError()
            
            // Обновляем view
            renderRows()
            updateLoopView()
            
            logState("After didTapApply (success)")
            
        case .failure(let error):
            debugLog("didTapApply: validation failed - \(error.localizedDescription)")
            view?.showInputError(error.localizedDescription)
        }
    }
    
    func didTapPlayPause() {
        debugLog("didTapPlayPause: current isPlaying=\(isPlaying)")
        logState("Before didTapPlayPause")
        
        if isPlaying {
            // Пауза
            engine.pause()
            isPlaying = false
            view?.updatePlayback(false, speed: currentSpeed)
            logState("After didTapPlayPause (pause)")
        } else {
            // Запуск
            // Проверка edge case: loopEnabled == true && selectedLoopRow == nil
            if loopEnabled && selectedLoopRow == nil {
                view?.showInputError("Выберите строку для Loop")
                debugLog("didTapPlayPause: loop enabled but no row selected")
                return
            }
            
            view?.clearInputError()
            
            // Устанавливаем стартовый cursor
            if loopEnabled, let selectedRow = selectedLoopRow {
                cursor = PlaybackCursor(position: 0, row: selectedRow)
                debugLog("didTapPlayPause: starting in loop mode, row=\(selectedRow)")
            } else {
                cursor = PlaybackCursor(position: 0, row: 0)
                debugLog("didTapPlayPause: starting in normal mode, row=0")
            }
            
            previousCursor = nil
            
            // Запускаем engine
            engine.start(interval: currentSpeed)
            isPlaying = true
            view?.updatePlayback(true, speed: currentSpeed)
            
            // Показываем начальный курсор
            if let startCursor = cursor {
                view?.movePlayhead(to: startCursor, from: nil)
            }
            
            logState("After didTapPlayPause (play)")
        }
    }
    
    func didToggleLoop(_ enabled: Bool) {
        debugLog("didToggleLoop: enabled=\(enabled)")
        logState("Before didToggleLoop")
        
        loopEnabled = enabled
        
        if !loopEnabled {
            selectedLoopRow = nil
            debugLog("didToggleLoop: loop disabled, selectedLoopRow set to nil")
        } else {
            // При включении loop, selectedRow пока nil
            selectedLoopRow = nil
            debugLog("didToggleLoop: loop enabled, selectedLoopRow is nil (user should select row)")
        }
        
        updateLoopView()
        logState("After didToggleLoop")
    }
    
    func didSelectRow(_ index: Int) {
        debugLog("didSelectRow: index=\(index), loopEnabled=\(loopEnabled)")
        logState("Before didSelectRow")
        
        if loopEnabled {
            selectedLoopRow = index
            
            // Если играет, нужно очистить старые курсоры и переключиться на новую строку
            if isPlaying {
                // Переключаемся в loop mode на новую строку
                switchToLoopMode(newLoopRow: index)
                
                // Показываем новый курсор
                if let newCursor = cursor {
                    view?.movePlayhead(to: newCursor, from: nil)
                }
            }
            
            updateLoopView()
            logState("After didSelectRow")
        } else {
            debugLog("didSelectRow: loop not enabled, ignoring")
        }
    }
    
    func didChangeSpeed(_ interval: TimeInterval) {
        debugLog("didChangeSpeed: interval=\(interval)")
        logState("Before didChangeSpeed")
        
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
        logState("After didChangeSpeed")
    }
    
    // MARK: - Private Methods
    
    private func logState(_ event: String) {
        debugLog("=== \(event) ===")
        debugLog("isPlaying: \(isPlaying)")
        debugLog("loopEnabled: \(loopEnabled)")
        debugLog("selectedLoopRow: \(selectedLoopRow?.description ?? "nil")")
        debugLog("cursor: \(cursor != nil ? "(row: \(cursor!.row), pos: \(cursor!.position))" : "nil")")
        debugLog("previousCursor: \(previousCursor != nil ? "(row: \(previousCursor!.row), pos: \(previousCursor!.position))" : "nil")")
        debugLog("rowsCount: \(rowsCount)")
        debugLog("positionsCount: \(positionsCount)")
        debugLog("stepInterval: \(settings.stepInterval)")
        debugLog("==================")
    }
    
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
    
    private func switchToLoopMode(newLoopRow: Int) {
        debugLog("switchToLoopMode: newLoopRow=\(newLoopRow), isPlaying=\(isPlaying)")
        
        guard isPlaying else {
            debugLog("switchToLoopMode: not playing, skipping cleanup")
            return
        }
        
        // Сохраняем старые курсоры для очистки
        var rowsToClear: Set<Int> = []
        if let oldCursor = cursor {
            rowsToClear.insert(oldCursor.row)
            debugLog("switchToLoopMode: will clear old cursor row \(oldCursor.row)")
        }
        if let prevCursor = previousCursor {
            rowsToClear.insert(prevCursor.row)
            debugLog("switchToLoopMode: will clear previous cursor row \(prevCursor.row)")
        }
        // Исключаем новую строку из очистки, так как она будет установлена
        rowsToClear.remove(newLoopRow)
        
        // Очищаем старые курсоры
        if !rowsToClear.isEmpty {
            view?.clearPlayhead(at: Array(rowsToClear))
            debugLog("switchToLoopMode: cleared playhead at rows \(Array(rowsToClear))")
        }
        
        // Устанавливаем новый курсор на выбранную строку
        cursor = PlaybackCursor(position: 0, row: newLoopRow)
        previousCursor = nil
        
        debugLog("switchToLoopMode: new cursor set to row \(newLoopRow), position 0")
        logState("After switchToLoopMode")
    }
    
    private func handleTick() {
        guard let currentCursor = cursor else {
            debugLog("handleTick: cursor is nil, stopping")
            engine.stop()
            isPlaying = false
            view?.updatePlayback(false, speed: currentSpeed)
            return
        }
        
        // Вычисляем nextCursor через navigator
        let loopRow = loopEnabled ? selectedLoopRow : nil
        debugLog("handleTick: current cursor=(row: \(currentCursor.row), pos: \(currentCursor.position)), loopRow=\(loopRow?.description ?? "nil")")
        
        guard let nextCursor = navigator.nextCursor(
            from: currentCursor,
            positionsCount: positionsCount,
            rowsCount: rowsCount,
            loopRow: loopRow
        ) else {
            // Достигли конца - останавливаем
            debugLog("handleTick: reached end, stopping")
            engine.stop()
            isPlaying = false
            view?.updatePlayback(false, speed: currentSpeed)
            
            // Очищаем playhead
            var rowsToClear: [Int] = []
            if let prev = previousCursor {
                rowsToClear.append(prev.row)
            }
            if currentCursor.row != previousCursor?.row {
                rowsToClear.append(currentCursor.row)
            }
            if !rowsToClear.isEmpty {
                view?.clearPlayhead(at: Array(Set(rowsToClear)))
            }
            
            cursor = nil
            previousCursor = nil
            return
        }
        
        debugLog("handleTick: next cursor=(row: \(nextCursor.row), pos: \(nextCursor.position))")
        
        // Сохраняем previousCursor, обновляем cursor
        previousCursor = currentCursor
        cursor = nextCursor
        
        // Вызываем view.movePlayhead
        view?.movePlayhead(to: nextCursor, from: previousCursor)
    }
}


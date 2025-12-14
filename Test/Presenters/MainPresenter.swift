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
    
    private var rowsCount: Int = 4
    private var positionsCount: Int = 8
    private var loopEnabled: Bool = false
    private var selectedLoopRow: Int? = nil
    
    // MARK: - Initialization
    
    init(view: MainViewInput, validation: ValidationServicing) {
        self.view = view
        self.validation = validation
    }
    
    // MARK: - MainPresenting
    
    func viewDidLoad() {
        renderRows()
    }
    
    func didTapApply(rowsText: String, positionsText: String) {
        let result = validation.validate(rowsText: rowsText, positionsText: positionsText)
        
        switch result {
        case .success(let values):
            rowsCount = values.rows
            positionsCount = values.positions
            view?.clearInputError()
            renderRows()
            
        case .failure(let error):
            view?.showInputError(error.localizedDescription)
        }
    }
    
    func didTapPlayPause() {
        // TODO: Реализовать логику play/pause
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
    
    func didChangeSpeed(_ speed: Double) {
        // TODO: Реализовать логику изменения скорости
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
        let settings = LoopSettings(
            startPosition: 0,
            endPosition: 0,
            isEnabled: loopEnabled,
            selectedRow: selectedLoopRow
        )
        view?.updateLoop(settings)
    }
}


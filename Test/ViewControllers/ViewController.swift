//
//  ViewController.swift
//  Test
//
//  Created by Валерий Васин on 14.12.2025.
//

import UIKit
import SnapKit

#if DEBUG
func debugLog(_ message: String) {
    print("[DEBUG] \(message)")
}
#else
func debugLog(_ message: String) {}
#endif

class ViewController: UIViewController {
    
    // MARK: - Properties
    
    private var rowsCount: Int = 4
    private var positionsCount: Int = 8
    private var rowsData: [[String]] = []
    private var currentSelectedLoopRow: Int? = nil
    
    private lazy var presenter: MainPresenting = {
        let validation = ValidationService()
        let engine = TimerPlaybackEngine()
        let navigator = PlaybackNavigator()
        return MainPresenter(view: self, validation: validation, engine: engine, navigator: navigator)
    }()
    
    // MARK: - UI Components
    
    private lazy var settingsPanelView: SettingsPanelView = {
        let view = SettingsPanelView()
        view.onApply = { [weak self] rowsText, positionsText in
            self?.presenter.didTapApply(rowsText: rowsText, positionsText: positionsText)
        }
        return view
    }()
    
    private lazy var playbackControlsView: PlaybackControlsView = {
        let view = PlaybackControlsView()
        view.onPlayPause = { [weak self] in
            self?.presenter.didTapPlayPause()
        }
        view.onLoopToggle = { [weak self] isEnabled in
            self?.presenter.didToggleLoop(isEnabled)
        }
        view.onSpeedChanged = { [weak self] speed in
            self?.presenter.didChangeSpeed(speed)
        }
        return view
    }()
    
    private lazy var tableView: UITableView = {
        let tableView = UITableView()
        tableView.backgroundColor = .systemBackground
        tableView.register(MeasureRowCell.self, forCellReuseIdentifier: MeasureRowCell.identifier)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = 60 // 20 (высота строки) + 40 (расстояние между строками)
        tableView.separatorStyle = .none
        return tableView
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        presenter.viewDidLoad()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        // Добавляем subviews
        view.addSubview(settingsPanelView)
        view.addSubview(playbackControlsView)
        view.addSubview(tableView)
        
        // Настройка констрейнтов
        setupConstraints()
    }
    
    private func setupConstraints() {
        // SettingsPanelView сверху
        settingsPanelView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide)
            make.leading.trailing.equalToSuperview()
        }
        
        // PlaybackControlsView ниже SettingsPanelView
        playbackControlsView.snp.makeConstraints { make in
            make.top.equalTo(settingsPanelView.snp.bottom)
            make.leading.trailing.equalToSuperview()
        }
        
        // UITableView снизу, закреплен до safeArea
        tableView.snp.makeConstraints { make in
            make.top.equalTo(playbackControlsView.snp.bottom)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide)
        }
    }
}

// MARK: - UITableViewDataSource

extension ViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return rowsCount
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: MeasureRowCell.identifier, for: indexPath) as! MeasureRowCell
        
        // Проверяем, является ли эта строка выбранной для loop
        let isSelected = currentSelectedLoopRow == indexPath.row
        
        // Конфигурируем ячейку с данными из rowsData
        cell.configure(positionsCount: positionsCount, playhead: nil, isSelectedRow: isSelected)
        
        return cell
    }
}

// MARK: - UITableViewDelegate

extension ViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60 // 20 (высота строки) + 40 (расстояние между строками)
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        presenter.didSelectRow(indexPath.row)
    }
}

// MARK: - MainViewInput

extension ViewController: MainViewInput {
    func renderRows(_ rows: [[String]]) {
        rowsData = rows
        rowsCount = rows.count
        if let firstRow = rows.first {
            positionsCount = firstRow.count
        }
        tableView.reloadData()
    }
    
    func updateLoop(_ settings: LoopSettings) {
        let previousSelectedRow = currentSelectedLoopRow
        currentSelectedLoopRow = settings.selectedRow
        
        // Обновляем состояние кнопки Loop в PlaybackControlsView
        playbackControlsView.setLoopEnabled(settings.isEnabled)
        
        // Обновляем видимые ячейки через reloadRows для старой и новой выбранной строки
        var indexPathsToReload: [IndexPath] = []
        
        if let previousRow = previousSelectedRow, previousRow >= 0, previousRow < rowsCount {
            indexPathsToReload.append(IndexPath(row: previousRow, section: 0))
        }
        
        if let newRow = currentSelectedLoopRow, newRow >= 0, newRow < rowsCount {
            indexPathsToReload.append(IndexPath(row: newRow, section: 0))
        }
        
        // Убираем дубликаты
        indexPathsToReload = Array(Set(indexPathsToReload))
        
        if !indexPathsToReload.isEmpty {
            tableView.reloadRows(at: indexPathsToReload, with: .none)
        }
    }
    
    func updatePlayback(_ isPlaying: Bool, speed: Double) {
        playbackControlsView.setPlaying(isPlaying)
        playbackControlsView.setSpeed(speed)
    }
    
    func movePlayhead(to cursor: PlaybackCursor, from previousCursor: PlaybackCursor?) {
        // Обновляем только затронутые ячейки (prev и current) если они видимы
        var indexPathsToUpdate: [IndexPath] = []
        
        // Предыдущая ячейка
        if let prev = previousCursor, prev.row >= 0, prev.row < rowsCount {
            indexPathsToUpdate.append(IndexPath(row: prev.row, section: 0))
        }
        
        // Текущая ячейка
        if cursor.row >= 0, cursor.row < rowsCount {
            indexPathsToUpdate.append(IndexPath(row: cursor.row, section: 0))
        }
        
        // Убираем дубликаты
        indexPathsToUpdate = Array(Set(indexPathsToUpdate))
        
        // Обновляем только видимые ячейки через cellForRow
        for indexPath in indexPathsToUpdate {
            if let cell = tableView.cellForRow(at: indexPath) as? MeasureRowCell {
                let isCurrentRow = indexPath.row == cursor.row
                let playheadPosition: Int? = isCurrentRow ? (cursor.position >= 0 ? cursor.position : nil) : nil
                let isSelected = currentSelectedLoopRow == indexPath.row
                
                cell.configure(positionsCount: positionsCount, playhead: playheadPosition, isSelectedRow: isSelected)
            }
        }
    }
    
    func showInputError(_ message: String) {
        settingsPanelView.setError(message)
    }
    
    func clearInputError() {
        settingsPanelView.setError(nil)
    }
    
    func clearPlayhead(at rows: [Int]) {
        debugLog("clearPlayhead: rows=\(rows)")
        
        var indexPathsToUpdate: [IndexPath] = []
        
        for row in rows {
            guard row >= 0, row < rowsCount else {
                debugLog("clearPlayhead: skipping invalid row \(row)")
                continue
            }
            
            indexPathsToUpdate.append(IndexPath(row: row, section: 0))
        }
        
        // Убираем дубликаты
        indexPathsToUpdate = Array(Set(indexPathsToUpdate))
        
        debugLog("clearPlayhead: updating \(indexPathsToUpdate.count) visible cells")
        
        // Обновляем только видимые ячейки через cellForRow
        for indexPath in indexPathsToUpdate {
            if let cell = tableView.cellForRow(at: indexPath) as? MeasureRowCell {
                let isSelected = currentSelectedLoopRow == indexPath.row
                cell.configure(positionsCount: positionsCount, playhead: nil, isSelectedRow: isSelected)
                debugLog("clearPlayhead: cleared playhead at row \(indexPath.row)")
            }
        }
    }
}


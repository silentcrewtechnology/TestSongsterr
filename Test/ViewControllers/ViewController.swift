//
//  ViewController.swift
//  Test
//
//  Created by Валерий Васин on 14.12.2025.
//

import UIKit
import SnapKit

class ViewController: UIViewController {
    
    // MARK: - Properties
    
    private var rowsCount: Int = 4
    private var positionsCount: Int = 8
    private var rowsData: [[String]] = []
    
    private lazy var presenter: MainPresenting = {
        let validation = ValidationService()
        return MainPresenter(view: self, validation: validation)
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
        
        // Конфигурируем ячейку с данными из rowsData
        cell.configure(positionsCount: positionsCount, playhead: nil, isSelectedRow: false)
        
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
    
    func updateLoop(_ settings: LoopSettings) {
        // TODO: Реализовать обновление настроек цикла
    }
    
    func updatePlayback(_ isPlaying: Bool, speed: Double) {
        playbackControlsView.setPlaying(isPlaying)
        playbackControlsView.setSpeed(speed)
    }
    
    func movePlayhead(_ cursor: PlaybackCursor) {
        // TODO: Реализовать перемещение playhead
        // Обновить ячейку с индексом cursor.row
        if cursor.row < rowsCount {
            let indexPath = IndexPath(row: cursor.row, section: 0)
            if let cell = tableView.cellForRow(at: indexPath) as? MeasureRowCell {
                cell.configure(positionsCount: positionsCount, playhead: cursor.position, isSelectedRow: false)
            }
        }
    }
    
    func showInputError(_ message: String) {
        settingsPanelView.setError(message)
    }
    
    func clearInputError() {
        settingsPanelView.setError(nil)
    }
}


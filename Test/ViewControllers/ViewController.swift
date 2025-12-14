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
    
    // MARK: - UI Components
    
    private lazy var settingsPanelView: SettingsPanelView = {
        let view = SettingsPanelView()
        view.onApply = { [weak self] rowsText, positionsText in
            guard let self = self else { return }
            if let rows = Int(rowsText), let positions = Int(positionsText) {
                self.rowsCount = rows
                self.positionsCount = positions
                self.tableView.reloadData()
            }
        }
        return view
    }()
    
    private lazy var playbackControlsView: PlaybackControlsView = {
        let view = PlaybackControlsView()
        view.onPlayPause = { [weak self] in
            print("Play/Pause tapped")
        }
        view.onLoopToggle = { [weak self] isEnabled in
            print("Loop toggled: \(isEnabled)")
        }
        view.onSpeedChanged = { [weak self] speed in
            print("Speed changed: \(speed)")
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
        
        // Временно: playhead на первой позиции первой строки, selected на первой строке
        let playhead: Int? = indexPath.row == 0 ? 0 : nil
        let isSelected = indexPath.row == 0
        
        cell.configure(positionsCount: positionsCount, playhead: playhead, isSelectedRow: isSelected)
        
        return cell
    }
}

// MARK: - UITableViewDelegate

extension ViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60 // 20 (высота строки) + 40 (расстояние между строками)
    }
}


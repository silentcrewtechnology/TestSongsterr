//
//  ViewController.swift
//  Test
//
//  Created by Валерий Васин on 14.12.2025.
//

import UIKit
import SnapKit

class ViewController: UIViewController {
    
    // MARK: - UI Components
    
    private lazy var settingsPanelView: SettingsPanelView = {
        let view = SettingsPanelView()
        view.onApply = { [weak self] rowsText, positionsText in
            print("Rows Count: \(rowsText), Positions Count: \(positionsText)")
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
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "Cell")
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


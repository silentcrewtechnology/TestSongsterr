//
//  PlaybackControlsView.swift
//  Test
//
//  Created by Валерий Васин on 14.12.2025.
//

import UIKit
import SnapKit

class PlaybackControlsView: UIView {
    
    // MARK: - Callbacks
    
    var onPlayPause: (() -> Void)?
    var onLoopToggle: ((Bool) -> Void)?
    var onSpeedChanged: ((Double) -> Void)?
    
    // MARK: - Properties
    
    private var isPlaying: Bool = false
    private var isLoopEnabled: Bool = false
    private var currentSpeed: Double = 0.5
    
    private let minSpeed: Double = 0.05
    private let maxSpeed: Double = 1.0
    
    // MARK: - UI Components
    
    private let playPauseButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Play", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        return button
    }()
    
    private let loopButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Loop", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.setTitleColor(.systemGray, for: .normal)
        return button
    }()
    
    private let speedSlider: UISlider = {
        let slider = UISlider()
        slider.minimumValue = 0.05
        slider.maximumValue = 1.0
        slider.value = 0.5
        return slider
    }()
    
    private let intervalLabel: UILabel = {
        let label = UILabel()
        label.text = "0.50s"
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textAlignment = .center
        return label
    }()
    
    private let controlsStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 16
        stackView.distribution = .fill
        stackView.alignment = .center
        return stackView
    }()
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    
    private func setupView() {
        backgroundColor = .systemGray5
        
        // Настройка stack view
        controlsStackView.addArrangedSubview(playPauseButton)
        controlsStackView.addArrangedSubview(loopButton)
        controlsStackView.addArrangedSubview(speedSlider)
        controlsStackView.addArrangedSubview(intervalLabel)
        
        // Настройка размеров
        playPauseButton.snp.makeConstraints { make in
            make.width.equalTo(60)
        }
        
        loopButton.snp.makeConstraints { make in
            make.width.equalTo(60)
        }
        
        intervalLabel.snp.makeConstraints { make in
            make.width.equalTo(50)
        }
        
        // Добавление subviews
        addSubview(controlsStackView)
        
        // Настройка констрейнтов
        setupConstraints()
        
        // Настройка действий
        playPauseButton.addTarget(self, action: #selector(playPauseButtonTapped), for: .touchUpInside)
        loopButton.addTarget(self, action: #selector(loopButtonTapped), for: .touchUpInside)
        speedSlider.addTarget(self, action: #selector(speedSliderChanged), for: .valueChanged)
        
        // Обновление UI с начальными значениями
        updateIntervalLabel()
    }
    
    private func setupConstraints() {
        controlsStackView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(16)
            make.leading.equalToSuperview().offset(16)
            make.trailing.equalToSuperview().offset(-16)
            make.bottom.equalToSuperview().offset(-16)
        }
    }
    
    // MARK: - Actions
    
    @objc private func playPauseButtonTapped() {
        onPlayPause?()
    }
    
    @objc private func loopButtonTapped() {
        isLoopEnabled.toggle()
        onLoopToggle?(isLoopEnabled)
        updateLoopButtonAppearance()
    }
    
    @objc private func speedSliderChanged() {
        // Округляем значение до 0.01
        let roundedValue = round(speedSlider.value * 100) / 100.0
        speedSlider.value = Float(roundedValue)
        currentSpeed = Double(roundedValue)
        
        updateIntervalLabel()
        onSpeedChanged?(currentSpeed)
    }
    
    // MARK: - Private Methods
    
    private func updateIntervalLabel() {
        intervalLabel.text = String(format: "%.2fs", currentSpeed)
    }
    
    private func updateLoopButtonAppearance() {
        if isLoopEnabled {
            loopButton.setTitleColor(.systemBlue, for: .normal)
        } else {
            loopButton.setTitleColor(.systemGray, for: .normal)
        }
    }
    
    // MARK: - Public Methods
    
    func setPlaying(_ playing: Bool) {
        isPlaying = playing
        playPauseButton.setTitle(playing ? "Pause" : "Play", for: .normal)
    }
    
    func setLoopEnabled(_ enabled: Bool) {
        isLoopEnabled = enabled
        updateLoopButtonAppearance()
    }
    
    func setSpeed(_ speed: Double) {
        let clampedSpeed = max(minSpeed, min(maxSpeed, speed))
        let roundedSpeed = round(clampedSpeed * 100) / 100.0
        currentSpeed = roundedSpeed
        speedSlider.value = Float(roundedSpeed)
        updateIntervalLabel()
    }
}


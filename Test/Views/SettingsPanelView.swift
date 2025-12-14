//
//  SettingsPanelView.swift
//  Test
//
//  Created by Валерий Васин on 14.12.2025.
//

import UIKit
import SnapKit

class SettingsPanelView: UIView {
    
    // MARK: - Callbacks
    
    var onApply: ((String, String) -> Void)?
    
    // MARK: - UI Components
    
    private let rowsCountTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Rows Count"
        textField.borderStyle = .roundedRect
        textField.keyboardType = .numberPad
        return textField
    }()
    
    private let positionsCountTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Positions Count"
        textField.borderStyle = .roundedRect
        textField.keyboardType = .numberPad
        return textField
    }()
    
    private let applyButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Apply", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        return button
    }()
    
    private let errorLabel: UILabel = {
        let label = UILabel()
        label.textColor = .systemRed
        label.font = .systemFont(ofSize: 14)
        label.numberOfLines = 0
        label.isHidden = true
        return label
    }()
    
    private let fieldsStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 12
        stackView.distribution = .fillEqually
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
        backgroundColor = .systemGray6
        
        // Настройка stack view для полей
        fieldsStackView.addArrangedSubview(rowsCountTextField)
        fieldsStackView.addArrangedSubview(positionsCountTextField)
        fieldsStackView.addArrangedSubview(applyButton)
        
        // Добавление subviews
        addSubview(fieldsStackView)
        addSubview(errorLabel)
        
        // Настройка констрейнтов
        setupConstraints()
        
        // Настройка действий
        applyButton.addTarget(self, action: #selector(applyButtonTapped), for: .touchUpInside)
    }
    
    private func setupConstraints() {
        fieldsStackView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(16)
            make.leading.equalToSuperview().offset(16)
            make.trailing.equalToSuperview().offset(-16)
        }
        
        errorLabel.snp.makeConstraints { make in
            make.top.equalTo(fieldsStackView.snp.bottom).offset(8)
            make.leading.equalToSuperview().offset(16)
            make.trailing.equalToSuperview().offset(-16)
            make.bottom.equalToSuperview().offset(-16)
        }
    }
    
    // MARK: - Actions
    
    @objc private func applyButtonTapped() {
        let rowsText = rowsCountTextField.text ?? ""
        let positionsText = positionsCountTextField.text ?? ""
        onApply?(rowsText, positionsText)
    }
    
    // MARK: - Public Methods
    
    func setError(_ text: String?) {
        if let text = text, !text.isEmpty {
            errorLabel.text = text
            errorLabel.isHidden = false
        } else {
            errorLabel.text = nil
            errorLabel.isHidden = true
        }
    }
}


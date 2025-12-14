//
//  MeasureRowView.swift
//  Test
//
//  Created by Валерий Васин on 14.12.2025.
//

import UIKit
import SnapKit

class MeasureRowView: UIView {
    
    // MARK: - Properties
    
    private var positionsCount: Int = 0
    private var playheadPositionIndex: Int?
    private var playheadLeadingConstraint: Constraint?
    private var isSelected: Bool = false
    
    // MARK: - UI Components
    
    private let shapeLayer: CAShapeLayer = {
        let layer = CAShapeLayer()
        layer.strokeColor = UIColor.systemGray.cgColor
        layer.lineWidth = 1.0
        layer.fillColor = UIColor.clear.cgColor
        return layer
    }()
    
    private let playheadView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGreen
        view.isHidden = true
        return view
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
        backgroundColor = .systemBackground
        layer.borderWidth = 1.0
        layer.borderColor = UIColor.systemGray4.cgColor
        
        // Добавляем shape layer
        layer.addSublayer(shapeLayer)
        
        // Добавляем playhead view
        addSubview(playheadView)
        
        // Настройка констрейнтов для playhead
        playheadView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.width.equalTo(2)
            playheadLeadingConstraint = make.leading.equalToSuperview().constraint
        }
    }
    
    // MARK: - Layout
    
    override func layoutSubviews() {
        super.layoutSubviews()
        updateShapeLayerPath()
        updatePlayheadPosition()
    }
    
    private func updateShapeLayerPath() {
        guard positionsCount > 0, bounds.width > 0, bounds.height > 0 else {
            shapeLayer.path = nil
            return
        }
        
        let path = UIBezierPath()
        let step = bounds.width / CGFloat(positionsCount)
        
        // Рисуем вертикальные деления
        for i in 0...positionsCount {
            let x = CGFloat(i) * step
            path.move(to: CGPoint(x: x, y: 0))
            path.addLine(to: CGPoint(x: x, y: bounds.height))
        }
        
        shapeLayer.path = path.cgPath
        shapeLayer.frame = bounds
    }
    
    // MARK: - Public Methods
    
    func configure(positionsCount: Int) {
        self.positionsCount = positionsCount
        setNeedsLayout()
    }
    
    func setPlayhead(positionIndex: Int?) {
        guard let index = positionIndex, index >= 0, index < positionsCount else {
            playheadPositionIndex = nil
            playheadView.isHidden = true
            return
        }
        
        playheadPositionIndex = index
        playheadView.isHidden = false
        updatePlayheadPosition()
    }
    
    private func updatePlayheadPosition() {
        guard let index = playheadPositionIndex,
              positionsCount > 0,
              bounds.width > 0 else {
            return
        }
        
        let step = bounds.width / CGFloat(positionsCount)
        let xPosition = CGFloat(index) * step
        
        playheadLeadingConstraint?.update(offset: xPosition)
    }
    
    func setSelected(_ selected: Bool) {
        isSelected = selected
        
        if selected {
            layer.borderColor = UIColor.systemGreen.cgColor
            layer.borderWidth = 2.0
            backgroundColor = UIColor.systemGreen.withAlphaComponent(0.1)
        } else {
            layer.borderColor = UIColor.systemGray4.cgColor
            layer.borderWidth = 1.0
            backgroundColor = .systemBackground
        }
    }
}


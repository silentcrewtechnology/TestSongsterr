//
//  MeasureRowCell.swift
//  Test
//
//  Created by Валерий Васин on 14.12.2025.
//

import UIKit
import SnapKit

class MeasureRowCell: UITableViewCell {
    
    static let identifier = "MeasureRowCell"
    
    // MARK: - UI Components
    
    private let measureRowView: MeasureRowView = {
        let view = MeasureRowView()
        return view
    }()
    
    // MARK: - Initialization
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupCell()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    
    private func setupCell() {
        selectionStyle = .none
        contentView.addSubview(measureRowView)
        
        measureRowView.snp.makeConstraints { make in
            make.height.equalTo(20)
            make.leading.trailing.equalToSuperview().inset(16)
            make.centerY.equalToSuperview()
        }
    }
    
    // MARK: - Configuration
    
    func configure(positionsCount: Int, playhead: Int?, isSelectedRow: Bool) {
        measureRowView.configure(positionsCount: positionsCount)
        measureRowView.setPlayhead(positionIndex: playhead)
        measureRowView.setSelected(isSelectedRow)
    }
}


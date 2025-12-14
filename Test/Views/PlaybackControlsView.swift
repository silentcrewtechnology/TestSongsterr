//
//  PlaybackControlsView.swift
//  Test
//
//  Created by Валерий Васин on 14.12.2025.
//

import UIKit
import SnapKit

class PlaybackControlsView: UIView {
    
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
        
        // Временная заглушка
        let label = UILabel()
        label.text = "Playback Controls"
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 16, weight: .semibold)
        addSubview(label)
        
        label.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
    }
}


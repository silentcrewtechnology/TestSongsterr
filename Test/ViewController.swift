//
//  ViewController.swift
//  Test
//
//  Created by Валерий Васин on 14.12.2025.
//

import UIKit
import SnapKit

class ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .systemBackground
        
        let label = UILabel()
        label.text = "Hello, World!"
        label.textAlignment = .center
        view.addSubview(label)
        label.snp.makeConstraints {
            $0.height.equalTo(50)
            $0.width.equalTo(200)
            $0.left.equalToSuperview().offset(20)
            $0.centerY.equalToSuperview()
        }
    }


}


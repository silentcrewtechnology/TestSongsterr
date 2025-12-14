//
//  ValidationService.swift
//  Test
//
//  Created by Валерий Васин on 14.12.2025.
//

import Foundation

// MARK: - ValidationError

enum ValidationError: Error {
    case empty
    case notNumber
    case outOfRange(message: String)
    
    var localizedDescription: String {
        switch self {
        case .empty:
            return "Fields cannot be empty"
        case .notNumber:
            return "Please enter valid numbers"
        case .outOfRange(let message):
            return message
        }
    }
}

// MARK: - ValidationServicing

protocol ValidationServicing {
    func validate(rowsText: String, positionsText: String) -> Result<(rows: Int, positions: Int), ValidationError>
}

// MARK: - ValidationService

class ValidationService: ValidationServicing {
    
    private let minRows = 1
    private let maxRows = 200
    private let minPositions = 2
    private let maxPositions = 64
    
    func validate(rowsText: String, positionsText: String) -> Result<(rows: Int, positions: Int), ValidationError> {
        // Проверка на пустые строки
        let trimmedRowsText = rowsText.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPositionsText = positionsText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedRowsText.isEmpty || trimmedPositionsText.isEmpty {
            return .failure(.empty)
        }
        
        // Парсинг чисел
        guard let rows = Int(trimmedRowsText) else {
            return .failure(.notNumber)
        }
        
        guard let positions = Int(trimmedPositionsText) else {
            return .failure(.notNumber)
        }
        
        // Валидация диапазона rows
        if rows < minRows || rows > maxRows {
            return .failure(.outOfRange(message: "Rows: \(minRows)…\(maxRows)"))
        }
        
        // Валидация диапазона positions
        if positions < minPositions || positions > maxPositions {
            return .failure(.outOfRange(message: "Positions: \(minPositions)…\(maxPositions)"))
        }
        
        return .success((rows: rows, positions: positions))
    }
}


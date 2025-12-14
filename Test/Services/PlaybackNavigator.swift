//
//  PlaybackNavigator.swift
//  Test
//
//  Created by Валерий Васин on 14.12.2025.
//

import Foundation

// MARK: - PlaybackNavigating

protocol PlaybackNavigating {
    func nextCursor(from cursor: PlaybackCursor, positionsCount: Int, rowsCount: Int, loopRow: Int?) -> PlaybackCursor?
}

// MARK: - PlaybackNavigator

class PlaybackNavigator: PlaybackNavigating {
    
    func nextCursor(from cursor: PlaybackCursor, positionsCount: Int, rowsCount: Int, loopRow: Int?) -> PlaybackCursor? {
        // Если loopRow задан, работаем в режиме loop
        if let loopRow = loopRow {
            return nextCursorInLoopMode(from: cursor, positionsCount: positionsCount, loopRow: loopRow)
        } else {
            return nextCursorInNormalMode(from: cursor, positionsCount: positionsCount, rowsCount: rowsCount)
        }
    }
    
    // MARK: - Private Methods
    
    private func nextCursorInLoopMode(from cursor: PlaybackCursor, positionsCount: Int, loopRow: Int) -> PlaybackCursor? {
        // В loop режиме row фиксирован на loopRow
        // Position циклично переходит от 0 до positionsCount-1
        
        let nextPosition = (cursor.position + 1) % positionsCount
        return PlaybackCursor(position: nextPosition, row: loopRow)
    }
    
    private func nextCursorInNormalMode(from cursor: PlaybackCursor, positionsCount: Int, rowsCount: Int) -> PlaybackCursor? {
        // В обычном режиме сначала идем по positions в текущей строке,
        // затем переходим на следующую строку
        
        let nextPosition = cursor.position + 1
        
        if nextPosition < positionsCount {
            // Остаемся в той же строке, просто увеличиваем position
            return PlaybackCursor(position: nextPosition, row: cursor.row)
        } else {
            // Переходим на следующую строку, position = 0
            let nextRow = cursor.row + 1
            
            if nextRow < rowsCount {
                return PlaybackCursor(position: 0, row: nextRow)
            } else {
                // Достигли конца всех строк - возвращаем nil
                return nil
            }
        }
    }
}


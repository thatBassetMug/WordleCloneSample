import SwiftUI

enum LetterState: Equatable {
    case empty       // not yet filled
    case pending     // filled but not yet submitted
    case correct     // green: right letter, right position
    case misplaced   // yellow: right letter, wrong position
    case absent      // gray: letter not in word
    
    func color() -> Color {
        switch self {
        case .empty: Color.gray.opacity(0.3)
        case .pending: Color.gray.opacity(0.6)
        case .correct: Color.green
        case .misplaced: Color.yellow
        case .absent: Color.white
        }
    }
    
    static func <(lh: LetterState, rh: LetterState) -> Bool {
        switch (lh, rh) {
        case (_, .correct): true
        case (.correct, _): false
        case (_, .misplaced): true
        case (.misplaced, _): false
        case (_, .absent): true
        case (.absent, _): false
        case (_, .pending): true
        case (.pending, _): false
        case (.empty, .empty): false
        }
    }
}

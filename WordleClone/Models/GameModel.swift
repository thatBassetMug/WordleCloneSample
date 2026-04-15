import SwiftUI

@Observable
class GameModel {
    private(set) var guesses: [Guess] = []
    private(set) var currentGuess: Guess = Guess()
    private(set) var gameOver: Bool = false
    private(set) var won: Bool = false
    private(set) var keyboardColors: [Character: LetterState] = [:]
    private(set) var shouldShake: Bool = false
    private(set) var targetWord: String = ""
    
    
    init(targetWord: String = "SWIFT") {
        newGame()
    }
    
    func contentFor(_ guessIndex: Int, _ letterIndex: Int) -> Letter {
        // previous guesses
        if guessIndex < guesses.count {
            return guesses[guessIndex].letters[letterIndex]
        // current guess
        } else if guessIndex == guesses.count {
            if currentGuess.count > letterIndex {
                return currentGuess.letters[letterIndex]
            } else {
                return Letter()
            }
        // empty rows
        } else {
            return Letter()
        }
    }
    
    func typeLetter(_ letter: Character) {
        guard currentGuess.count < GameModel.wordLength else {
            return
        }
        
        currentGuess.append(
            letter: letter,
            evaluation: .pending
        )
    }
    
    func deleteLetter() {
        guard !currentGuess.isEmpty else { return }
        currentGuess.removeLast()
    }
    
    func submitGuess() {
        guard currentGuess.count == GameModel.wordLength else {
            return
        }
        
        let validWord = GameModel.validWords.contains(currentGuess.word())
        if !validWord {
            shouldShake = true
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(1))
                shouldShake = false
            }
            return
        }
        
        let currentEvaluations = currentGuess.evaluations()
        let targetWord = Array(self.targetWord)
        let currentWord = currentGuess.enumerated()
        
        // primary: find correct matches. Do this first before looking for duplicate letters.
        currentWord.forEach { (index, letter) in
            if targetWord[index] == letter.letter {
                currentGuess.letters[index].setEvaluation(.correct)
            }
        }
        
        // new target state
        var unclaimedTargetWord = targetWord.enumerated().filter { currentEvaluations[$0.0] != .correct }
        
        // secondary: now if we find unclaimed letters in the remaining unmatched we can confidently mark them as out of place
        currentWord.forEach { (index, letter) in
            guard ![.correct, .absent, .misplaced].contains(currentEvaluations[index]) else { return }
            
            guard let indexToRemove = unclaimedTargetWord.firstIndex(where: {$0.1 == letter.letter}) else {
                currentGuess.letters[index].setEvaluation(.absent)
                return
            }
            
            currentGuess.letters[index].setEvaluation(.misplaced)
            
            unclaimedTargetWord.remove(at: Int(indexToRemove))
        }
        
        currentGuess.enumerated().forEach { index, letter in
            let currentEvaluation = currentGuess.letters[index].evaluation
            if let keyboardColor = keyboardColors[letter.letter], keyboardColor < currentEvaluation {
                keyboardColors[letter.letter] = currentEvaluation
            }
        }
        
        guesses.append(currentGuess)
        currentGuess = Guess()
                
        checkForWin()
    }
    
    func newGame() {
        self.guesses.removeAll()
        self.currentGuess = Guess()
        self.gameOver = false
        self.won = false
        self.keyboardColors.removeAll()
        self.shouldShake = false
        
        self.targetWord = GameModel.validWords.randomElement() ?? "SWIFT"
        
        self.keyboardColors = Dictionary(uniqueKeysWithValues: "ABCDEFGHIJKLMNOPQRSTUVWXYZ".map { ($0, LetterState.empty) })
    }
    
    // MARK: - Helper methods
    
    private func latestGuess() -> Guess {
        currentGuess.isEmpty ? guesses[guesses.count - 1] : currentGuess
    }
    
    private func checkForWin() {
        let guess = latestGuess()
        won = guess.word() == targetWord
        Task { @MainActor in // wait for cells to stop flipping
              try? await Task.sleep(for: .seconds(2.4))
            gameOver = won || (guesses.count == GameModel.maxGuesses)
          }
    }
    
    // MARK: - Static properties
    static let wordLength = 5
    static let maxGuesses = 6
    static let validWords: Set<String> = [
        "SWIFT", "SWIRL", "STALE", "STACK", "CRANE", "SLATE", "TRACE",
        "CRATE", "RAISE", "ARISE", "AUDIO", "ADIEU", "ABOUT", "ABOVE",
        "ABUSE", "AGREE", "ALERT", "ALIVE", "ALLOW", "ALONE", "ANGEL",
        "ANGRY", "APPLE", "BRAIN", "BREAD", "BRING", "BUILD", "CHAIR",
        "CHARM", "CHASE", "CHEAP", "CHECK", "CLEAN", "CLEAR", "CLIMB",
        "CLOSE", "CLOUD", "DANCE", "DRIVE", "EARTH", "FLAME", "FLOAT",
        "GRIND", "HOUSE", "LIGHT", "MOIST", "PARTY", "PLANT", "QUEST",
        "ROVER", "TIGER", "ULTRA", "VALUE", "WATCH", "YOUTH", "ZEBRA",
        "PAPER", "WORLD", "PRIDE", "GRAPE", "DRINK", "FOUND", "WORST",
    ]
    
}

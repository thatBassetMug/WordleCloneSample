struct Guess {
    var letters: [Letter] = []
    
    func word() -> String {
        String(letters.map { $0.letter })
    }
    
    func evaluations() -> [LetterState] {
        letters.map { $0.evaluation }
    }
    
    var count: Int {
        letters.count
    }
    
    var isEmpty: Bool {
        letters.isEmpty
    }
    
    func enumerated() -> EnumeratedSequence<[Letter]> {
        letters.enumerated()
    }
    
    mutating func append(letter: Character, evaluation: LetterState) {
        self.letters.append(Letter(letter: letter, evaluation: evaluation))
    }
    
    mutating func removeLast() {
        self.letters.removeLast()
    }
}

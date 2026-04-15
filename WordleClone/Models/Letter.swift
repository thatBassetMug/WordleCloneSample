struct Letter {
    var letter: Character
    var evaluation: LetterState
    
    init(letter: Character = " ", evaluation: LetterState = .empty) {
        self.letter = letter
        self.evaluation = evaluation
    }
    
    mutating func setEvaluation(_ eval: LetterState) {
        self.evaluation = eval
    }
}

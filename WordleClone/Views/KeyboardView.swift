import SwiftUI

// qwertyuiop
// asdfghjkl
// del zxcvbnm enter
struct KeyboardView: View {
    @State var game: GameModel

    var body: some View {
        VStack(alignment: .center) {
            keyboardRow(for: Array("QWERTYUIOP"))
            keyboardRow(for: Array("ASDFGHJKL"))
            keyboardRow(for: Array("ZXCVBNM"), withActions: true)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .disabled(!(game.currentGuess.count < GameModel.maxGuesses))
    }
    
    @ViewBuilder
    private func keyboardRow(for chars: [Character], withActions: Bool = false) -> some View {
        if withActions {
            withButtons(row(for: chars))
        } else {
            row(for: chars)
        }
    }
    
    @ViewBuilder
    private func row(for chars: [Character]) -> some View {
        HStack(alignment: .center, spacing: 2) {
            ForEach(chars, id: \.self) { letter in
                letterKey(letter)
                    .frame(minWidth: 30, maxWidth: .infinity, minHeight: 42)
            }
        }
    }
    
    @ViewBuilder
    private func withButtons(_ row: some View) -> some View {
        HStack(spacing: 3) {
            deleteButton()
            row
            enterButton()
        }
    }
    
    @ViewBuilder
    private func letterKey(_ letter: Character) -> some View {
        Button( action: {
            game.typeLetter(letter)
        }) {
            Rectangle()
                .fill(color(for: letter))
                .border(Color.black)
                .overlay {
                    Text(String(letter))
                        .tint(Color.black)
                }
        }
    }
    
    private func color(for letter: Character) -> Color {
        guard let state = game.keyboardColors[letter] else { return LetterState.empty.color() }
        if state == .correct || state == .misplaced || state == .absent {
            return state.color()
        }
        
        return game.currentGuess.letters.first(where: { $0.letter == letter })?.evaluation.color() ?? LetterState.empty.color()
    }
    
    @ViewBuilder
    private func deleteButton() -> some View {
        Button(action: {
            game.deleteLetter()
        }) {
            Text("del".uppercased())
                .frame(maxHeight: .infinity)
                .padding(EdgeInsets(top: 2.0, leading: 8.0, bottom: 2.0, trailing: 8.0))
                .background(Color.gray.opacity(0.3))
                .border(Color.blue)
        }
    }
    
    @ViewBuilder
    private func enterButton() -> some View {
        Button(action: {
            game.submitGuess()
        }) {
                Text("enter".uppercased())
                    .frame(maxHeight: .infinity)
                    .padding(EdgeInsets(top: 2.0, leading: 8.0, bottom: 2.0, trailing: 8.0))
                    .background(game.currentGuess.count == GameModel.wordLength ? Color.gray.opacity(0.3) : Color.white)
                    .border(game.currentGuess.count == GameModel.wordLength ? Color.blue : Color.gray)
        }
        .disabled(game.currentGuess.count < GameModel.wordLength)
    }
}

#Preview {
    ContentView()
}

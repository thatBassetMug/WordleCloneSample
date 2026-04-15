import SwiftUI

struct LetterView: View {
    let letter: Letter
    let letterIndex: Int
    
    init(letter: Letter, letterIndex: Int) {
        self.letter = letter
        self.letterIndex = letterIndex
    }
    
    var body: some View {
        ZStack {
            Rectangle()
                .fill(letter.evaluation.color())
                .border(Color.gray.opacity(0.5))
                .frame(minWidth: 30, maxWidth: .infinity, minHeight: 42)
            Text(String(letter.letter))
                .padding()
                .font(.largeTitle.bold())
                .scaleEffect(x: [.empty, .pending].contains(letter.evaluation) ? 1 : -1
                )
        }
        .rotation3DEffect(
            [.empty, .pending].contains(letter.evaluation)
            ? .degrees(0.0)
            : .degrees(180),
            axis: (x: 0.0, y: 1.0, z: 0.0))
        .animation(
            [.empty, .pending].contains(letter.evaluation)
            ? .none
            : .easeInOut(duration: 0.4).delay(Double(letterIndex) * 0.4),
            value: letter.evaluation
        )
    }
}

#Preview {
    ContentView()
}

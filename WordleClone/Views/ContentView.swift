//
//  ContentView.swift
//  WordleClone
//
//  Created by Amanda Basset on 4/7/26.
//

import SwiftUI

struct ContentView: View {
    @State private var game = GameModel()
    
    struct ShakeEffect: GeometryEffect {
        var amount: CGFloat = 5
        var shakes: Int = 4
        var animatableData: CGFloat
        
        func effectValue(size: CGSize) -> ProjectionTransform {
            return ProjectionTransform(
                CGAffineTransform(translationX: amount * sin(animatableData * .pi * CGFloat(shakes)), y: 0)
            )
        }
    }
    
    var body: some View {
        VStack {
            Grid {
                ForEach(0..<GameModel.maxGuesses, id: \.self) { guessIndex in
                    let shouldShake = shouldShake(guessIndex)
                    GridRow {
                        HStack {
                            ForEach(0..<GameModel.wordLength, id: \.self) { letterIndex in
                                let letter = game.contentFor(guessIndex, letterIndex)
                                LetterView(
                                    letter: letter,
                                    letterIndex: letterIndex
                                )
                                .id("\(guessIndex)-\(letterIndex)")
                            }
                        }
                        .modifier(ShakeEffect(animatableData: shouldShake ? 1 : 0))
                        .animation(shouldShake ? .easeInOut(duration: 0.4) : .none, value: shouldShake)
                    }
                    
                }
            }
            .padding(EdgeInsets(top: 8.0, leading: 16.0, bottom: 0.0, trailing: 16.0))
            
            KeyboardView(game: game)
                .overlay {
                    if game.gameOver {
                        ZStack {
                            Rectangle()
                                .fill(Color.white)
                                .border(Color.blue, width: 4)
                                .padding()
                            VStack {
                                Text(game.won ?"You guessed it in \(game.guesses.count) tries" : "Too bad. The word was \(game.targetWord)")
                                Button(action: {
                                    self.game.newGame()
                                }) {
                                    Text("Play again")
                                        .padding()
                                        .background(Color.white)
                                        .border(Color.blue)
                                        
                                }
                            }
                        }
                    }
                }
        }
        .frame(maxWidth: .infinity)
    }
    
    private func shouldShake(_ row: Int) -> Bool {
        guard game.shouldShake,
            row == game.guesses.count
        else {
            return false
        }
        
        return true
    }
}

#Preview {
    ContentView()
}

//
//  ContentView.swift
//  gameOfLife
//
//  Created by Emmanuel Zambrano on 31/08/25.
//

import SwiftUI

final class gameOfLife: ObservableObject {
    @Published var initialState: [[Int]] = [[0,0,0,0,0,0,0,0,0,0],
                                            [0,0,0,0,0,0,0,0,0,0],
                                            [0,0,0,0,0,0,0,0,0,0],
                                            [0,0,0,0,1,0,0,0,0,0],
                                            [0,0,0,0,1,0,0,0,0,0],
                                            [0,0,0,0,1,0,0,0,0,0],
                                            [0,0,0,0,0,0,0,0,0,0],
                                            [0,0,0,0,0,0,0,0,0,0],
                                            [0,0,0,0,0,0,0,0,0,0],
                                            [0,0,0,0,0,0,0,0,0,0]]
    
    @Published private(set) var isPlaying: Bool = true
    
    func togglePlay() {
        self.isPlaying.toggle()
    }
    
    func newGame() async {
        await self.initialState = setInitialState()
        while true {
            try? await Task.sleep(for: .seconds(0.5))
            if isPlaying {
                await newGeneration()
            }
        }
    }
    
    func setInitialState() async -> [[Int]] {
        let size = Int.random(in: 50...100)
        var initialState = [[Int]]()
        for _ in 0..<size {
            var newArray = [Int]()
            for _ in 0..<size {
                newArray.append(Int.random(in: 0...1))
            }
            initialState.append(newArray)
        }
        return await MainActor.run {
            initialState
        }
    }
    
    @MainActor
    func newGeneration() {
        let size = initialState.count
        var nextGeneration = initialState
        for i in 0..<size {
            for j in 0..<size {
                initialState[i][j] == 0 ? calculateCero(nextGeneration: &nextGeneration, i: i, j: j) :
                calculateOne(nextGeneration: &nextGeneration, i: i, j: j)
            }
        }
        initialState = nextGeneration
    }
    
    private func calculateCero(nextGeneration: inout  [[Int]], i: Int, j: Int) {
        let count = calculateScore(i: i, j: j)
        if count == 3 {
            nextGeneration[i][j] = 1
        }
    }
    
    private func calculateOne(nextGeneration: inout  [[Int]], i: Int, j: Int) {
        let count = calculateScore(i: i, j: j)
        if count <= 1 || count >= 4 {
            nextGeneration[i][j] = 0
        }
    }
    
    private func calculateScore(i: Int, j: Int) -> Int {
        var count = 0
        if let item = initialState[safe: i-1]?[safe: j], item == 1 { count += 1 }
        if let item = initialState[safe: i+1]?[safe: j], item == 1 { count += 1 }
        if let item = initialState[safe: i]?[safe: j+1], item == 1 { count += 1 }
        if let item = initialState[safe: i]?[safe: j-1], item == 1 { count += 1 }
        
        if let item = initialState[safe: i-1]?[safe: j-1], item == 1 { count += 1 }
        if let item = initialState[safe: i-1]?[safe: j+1], item == 1 { count += 1 }
        if let item = initialState[safe: i+1]?[safe: j-1], item == 1 { count += 1 }
        if let item = initialState[safe: i+1]?[safe: j+1], item == 1 { count += 1 }
        return count
    }
}

struct ContentView: View {
    @StateObject var game = gameOfLife()
    var body: some View {
        VStack(spacing: 0) {
            ForEach($game.initialState.indices, id: \.self) { rowIndex in
                HStack(spacing: 0) {
                    ForEach($game.initialState[rowIndex].indices, id: \.self) { colIndex in
                        ZStack {
                            Rectangle()
                                .foregroundStyle(.black)
                            Rectangle()
                                .foregroundStyle(game.initialState[rowIndex][colIndex] == 1 ? .blue : .white)
                                .padding(0.5)
                        }
                    }
                }
            }
            HStack {
                Button("New game") {
                    Task {
                        await game.newGame()
                    }
                }
                Button("Next generation") {
                    game.newGeneration()
                }
                Button(game.isPlaying ? "Pause" : "Play") {
                    game.togglePlay()
                }
            }
        }
        .padding()
    }
}

extension Collection {
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

#Preview {
    ContentView()
}

import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: GameViewModel

    var body: some View {
        ZStack {
            switch viewModel.gameState {
            case .playing, .paused:
                GameView(viewModel: viewModel)

            case .gameOver:
                GameOverView(
                    score: viewModel.game.score,
                    onRestart: {
                        viewModel.startGame()
                    }
                )
            }
        }
        .onAppear {
            viewModel.startGame()
        }
    }
}

// MARK: - GameOverView

struct GameOverView: View {
    let score: Int
    let onRestart: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Text("Game Over")
                .font(.largeTitle.bold())
                .foregroundColor(.red)

            Text("Score: \(score)")
                .font(.title)

            Button("Play Again") {
                onRestart()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding(40)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

// MARK: - Preview

#Preview {
    ContentView(viewModel: GameViewModel())
}

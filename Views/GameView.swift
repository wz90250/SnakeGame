import SwiftUI

struct GameView: View {
    @ObservedObject var viewModel: GameViewModel

    var body: some View {
        VStack(spacing: 0) {
            // Score bar
            HStack {
                Text("Score: \(viewModel.game.score)")
                    .font(.title2.bold())
                    .foregroundColor(.primary)
                Spacer()
                if viewModel.gameState == .paused {
                    Label("Paused", systemImage: "pause.fill")
                        .foregroundColor(.orange)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 12)

            // Game board
            GameBoardView(
                snake: viewModel.game.body,
                food: viewModel.game.food,
                board: viewModel.game.board
            )
            .aspectRatio(1, contentMode: .fit)
            .padding(8)

            // Control hints
            if viewModel.gameState == .paused {
                Button("Resume") {
                    viewModel.resume()
                }
                .buttonStyle(.borderedProminent)
                .padding()
            }
        }
        .gesture(
            DragGesture(minimumDistance: 20)
                .onEnded { value in
                    guard viewModel.gameState == .playing else { return }
                    let dx = value.translation.width
                    let dy = value.translation.height
                    if abs(dx) > abs(dy) {
                        viewModel.changeDirection(dx > 0 ? .right : .left)
                    } else {
                        viewModel.changeDirection(dy > 0 ? .down : .up)
                    }
                }
        )
    }
}

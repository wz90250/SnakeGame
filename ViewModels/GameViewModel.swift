import Foundation
import Combine

// MARK: - GameViewModel

@MainActor
final class GameViewModel: ObservableObject {

    // MARK: Published

    @Published private(set) var game: SnakeModel
    @Published private(set) var gameState: GameState

    // MARK: Timer

    private let tickInterval: TimeInterval = 0.15
    private var timerCancellable: AnyCancellable?

    // MARK: Init

    init() {
        let board = Board(width: 20, height: 20)
        let model = SnakeModel(board: board, initialLength: 3)
        self.game = model
        self.gameState = model.state
    }

    // MARK: Public API

    func changeDirection(_ newDirection: Direction) {
        game.changeDirection(newDirection)
        publishState()
    }

    func startGame() {
        game = SnakeModel(board: game.board, initialLength: 3)
        gameState = .playing
        startTimer()
    }

    func pause() {
        game.pause()
        publishState()
        stopTimer()
    }

    func resume() {
        game.resume()
        publishState()
        startTimer()
    }

    func reset() {
        stopTimer()
        game.reset()
        publishState()
    }

    // MARK: Tick

    private func tick() {
        let result = game.tick()
        publishState()
        if result == .died {
            stopTimer()
        }
    }

    // MARK: Helpers

    private func publishState() {
        gameState = game.state
        // `game` is already @Published; assignment above triggers objectWillChange.
        // We explicitly poke the publisher so the view picks up the new model instance.
        objectWillChange.send()
    }

    private func startTimer() {
        stopTimer()
        timerCancellable = Timer.publish(every: tickInterval, on: .main, in: .common)
            .autoconnect()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.tick()
            }
    }

    private func stopTimer() {
        timerCancellable?.cancel()
        timerCancellable = nil
    }
}

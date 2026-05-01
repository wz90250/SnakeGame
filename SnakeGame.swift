import Foundation

// MARK: - Point

struct Point: Hashable {
    var x: Int
    var y: Int
}

// MARK: - Direction

enum Direction {
    case up, down, left, right

    var vector: (dx: Int, dy: Int) {
        switch self {
        case .up:    return (0, -1)
        case .down:  return (0, 1)
        case .left:  return (-1, 0)
        case .right: return (1, 0)
        }
    }

    var isHorizontal: Bool { self == .left || self == .right }
    var isVertical: Bool   { self == .up || self == .down }

    /// Returns whether a change from `self` to `new` is a valid 90° turn.
    func canTurn(to new: Direction) -> Bool {
        self.isHorizontal != new.isHorizontal
    }
}

// MARK: - GameState

enum GameState {
    case playing
    case paused
    case gameOver
}

// MARK: - Board

struct Board {
    let width: Int
    let height: Int

    func contains(_ point: Point) -> Bool {
        (0..<width).contains(point.x) && (0..<height).contains(point.y)
    }

    func randomPoint() -> Point {
        Point(x: Int.random(in: 0..<width), y: Int.random(in: 0..<height))
    }
}

// MARK: - SnakeModel

struct SnakeModel {
    private(set) var body: [Point]
    private(set) var direction: Direction
    private(set) var food: Point
    private(set) var score: Int
    private(set) var state: GameState
    let board: Board

    /// The head of the snake.
    var head: Point { body[0] }
    /// The tail tip (last segment).
    var tail: Point { body[body.count - 1] }

    init(board: Board, initialLength: Int = 3) {
        precondition(initialLength >= 1, "Snake must have at least one segment.")

        self.board = board
        let startX = board.width / 2
        let startY = board.height / 2

        // Place snake horizontally to the left from center.
        body = (0..<initialLength).map { Point(x: startX - $0, y: startY) }
        direction = .right
        score = 0
        state = .playing
        food = .init(x: 0, y: 0)
        // Place first food avoiding initial snake position.
        placeFood()
    }

    // MARK: - Public API

    /// Attempt to change direction. Ignores 180° reverses and same direction.
    mutating func changeDirection(_ newDirection: Direction) {
        guard state == .playing else { return }
        guard newDirection != direction else { return }
        guard direction.canTurn(to: newDirection) else { return }
        direction = newDirection
    }

    /// Advance one tick. Returns the outcome (ate food or died).
    @discardableResult
    mutating func tick() -> TickResult {
        guard state == .playing else { return .none }

        let nextHead = Point(
            x: head.x + direction.vector.dx,
            y: head.y + direction.vector.dy
        )

        // Wall collision
        guard board.contains(nextHead) else {
            state = .gameOver
            return .died
        }

        // Self-intersection (check against body except the last segment which
        // will vacate its position unless we just ate).
        let checkBody = willGrow(nextHead) ? body : body.dropLast()
        guard !checkBody.contains(nextHead) else {
            state = .gameOver
            return .died
        }

        // Move
        body.insert(nextHead, at: 0)

        if nextHead == food {
            score += 1
            placeFood()
            return .ate
        } else {
            body.removeLast()
            return .none
        }
    }

    mutating func pause() {
        if state == .playing { state = .paused }
    }

    mutating func resume() {
        if state == .paused { state = .playing }
    }

    mutating func reset() {
        let initialLength = body.count
        self = SnakeModel(board: board, initialLength: initialLength)
    }

    // MARK: - Private

    private mutating func placeFood() {
        let occupied = Set(body)
        var candidate: Point
        repeat {
            candidate = board.randomPoint()
        } while occupied.contains(candidate)
        food = candidate
    }

    private func willGrow(_ nextHead: Point) -> Bool {
        nextHead == food
    }
}

// MARK: - TickResult

enum TickResult {
    case none
    case ate
    case died
}

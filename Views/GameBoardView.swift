import SwiftUI

// MARK: - GameBoardView

struct GameBoardView: View {
    let snake: [Point]
    let food: Point
    let board: Board

    var body: some View {
        GeometryReader { geometry in
            let availableSize = geometry.size
            let cellSize = min(availableSize.width, availableSize.height)
                         / CGFloat(max(board.width, board.height))
            let gridWidth  = CGFloat(board.width) * cellSize
            let gridHeight = CGFloat(board.height) * cellSize
            let _offsetX    = (availableSize.width  - gridWidth)  / 2
            let _offsetY    = (availableSize.height - gridHeight) / 2

            Canvas { context, size in
                // ── Background ──
                context.fill(
                    Path(CGRect(origin: .zero, size: size)),
                    with: .color(.white)
                )

                // ── Grid lines (light gray) ──
                for row in 0...board.height {
                    let y = CGFloat(row) * cellSize
                    var line = Path()
                    line.move(to: CGPoint(x: 0, y: y))
                    line.addLine(to: CGPoint(x: gridWidth, y: y))
                    context.stroke(line, with: .color(.gray.opacity(0.25)), lineWidth: 0.5)
                }
                for col in 0...board.width {
                    let x = CGFloat(col) * cellSize
                    var line = Path()
                    line.move(to: CGPoint(x: x, y: 0))
                    line.addLine(to: CGPoint(x: x, y: gridHeight))
                    context.stroke(line, with: .color(.gray.opacity(0.25)), lineWidth: 0.5)
                }

                // ── Food (red circle) ──
                let foodRect = CGRect(
                    x: CGFloat(food.x) * cellSize,
                    y: CGFloat(food.y) * cellSize,
                    width: cellSize,
                    height: cellSize
                )
                context.fill(
                    Path(ellipseIn: foodRect.insetBy(dx: cellSize * 0.1, dy: cellSize * 0.1)),
                    with: .color(.red)
                )

                // ── Snake body ──
                for (index, segment) in snake.enumerated() {
                    let isHead = index == 0
                    let segmentRect = CGRect(
                        x: CGFloat(segment.x) * cellSize,
                        y: CGFloat(segment.y) * cellSize,
                        width: cellSize,
                        height: cellSize
                    )
                    let color: Color = isHead ? .green : Color(red: 0.1, green: 0.55, blue: 0.1)
                    let inset = cellSize * 0.08
                    let roundedRect = Path(
                        roundedRect: segmentRect.insetBy(dx: inset, dy: inset),
                        cornerRadius: cellSize * 0.2
                    )
                    context.fill(roundedRect, with: .color(color))

                    // ── Eyes on the head ──
                    if isHead {
                        let eyeSize   = cellSize * 0.15
                        let eyeOffset = cellSize * 0.22
                        for eyeCenter in [
                            CGPoint(x: segmentRect.midX - eyeOffset, y: segmentRect.midY - eyeOffset),
                            CGPoint(x: segmentRect.midX + eyeOffset, y: segmentRect.midY - eyeOffset)
                        ] {
                            let eyeRect = CGRect(
                                x: eyeCenter.x - eyeSize / 2,
                                y: eyeCenter.y - eyeSize / 2,
                                width: eyeSize,
                                height: eyeSize
                            )
                            context.fill(Path(ellipseIn: eyeRect), with: .color(.white))
                        }
                    }
                }
            }
            .frame(width: gridWidth, height: gridHeight)
            .position(x: availableSize.width / 2, y: availableSize.height / 2)
        }
    }
}

// MARK: - Preview

#Preview {
    let board = Board(width: 20, height: 20)
    let snake = [
        Point(x: 5, y: 5),
        Point(x: 4, y: 5),
        Point(x: 3, y: 5),
    ]
    let food = Point(x: 10, y: 10)
    GameBoardView(snake: snake, food: food, board: board)
        .frame(width: 400, height: 400)
}

# 🐍 SnakeGame

iOS 贪吃蛇游戏 — 纯 SwiftUI + Canvas 渲染，无外部依赖。

## 技术栈

- **语言**: Swift 6.1
- **UI框架**: SwiftUI
- **架构**: MVVM (ObservableObject + @Published)
- **游戏循环**: Timer.publish (Combine)
- **渲染**: Canvas API (GraphicsContext)
- **输入**: DragGesture 滑动手势
- **Xcode**: 26.3 / iOS 18.0+

## 快速开始

```bash
# 直接编译运行
cd SnakeGame
SDK=$(xcrun --sdk iphonesimulator --show-sdk-path)
swiftc -sdk "$SDK" -target arm64-apple-ios18.0-simulator \
  -o build/SnakeGame.app/SnakeGame -module-name SnakeGame -parse-as-library \
  SnakeGameApp.swift SnakeGame.swift \
  Views/*.swift ViewModels/*.swift
cp Supporting/Info.plist build/SnakeGame.app/
xcrun simctl install booted build/SnakeGame.app
xcrun simctl launch booted com.tuky.snakegame
```

## 项目结构

```
SnakeGame/
├── SnakeGame.swift           # 核心模型层 (SnakeModel/Board/Point)
├── SnakeGameApp.swift        # @main App入口
├── Views/
│   ├── ContentView.swift     # 根视图 + 状态路由
│   ├── GameView.swift        # 游戏主界面 + 手势
│   └── GameBoardView.swift   # Canvas棋盘渲染
├── ViewModels/
│   └── GameViewModel.swift   # 视图模型 + 游戏循环
└── Supporting/
    └── Info.plist
```

## 操作

- 滑动控制蛇的方向（上/下/左/右）
- 吃食物增长并加分
- 撞墙或撞自己则 Game Over
- 点击 Play Again 重新开始

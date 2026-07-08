package main

import rl "vendor:raylib"

import "constants"

main :: proc() {

	rl.SetConfigFlags({.WINDOW_RESIZABLE})

	rl.InitWindow(
		constants.SCREEN_WIDTH,
		constants.SCREEN_HEIGHT,
		"PongGame",
	); defer rl.CloseWindow()
	rl.SetTargetFPS(60)

	// rl.GuiLoadStyle("./resources/raylibStyles/lavanda.rgs")

	for !rl.WindowShouldClose() {

		if rl.IsKeyPressed(rl.KeyboardKey.P) && currentGameMode != .None {
			isGamePaused = !isGamePaused
		}

		rl.BeginDrawing()

		secondPlayerPlatform.x = f32(rl.GetScreenWidth()) - secondPlayerPlatform.width - 10

		switch currentGameMode {
		case .None:
			if currentMenuScreen == .Main {
				drawMenu()
			} else {
				drawSettings()
			}
		case .PvP:
			drawArena()
			drawScore()

			drawBall(&ball)
			drawPlatform(&secondPlayerPlatform)
			drawPlatform(&firstPlayer)

			spawnPowerUps()
			drawPowerUps()
			updatePowerUpsTimer()
			updateCurrentPowerUpTimer()

			if !isGamePaused {
				updateBallPosition(&ball)
				updatePlayerPlatform(&firstPlayer, &firstPlayerMovementKeys)
				updatePlayerPlatform(&secondPlayerPlatform, &secondPlayerMovemnetKeys)
				if drawPauseButton() {isGamePaused = true}
			} else {
				overlayResult := drawPauseOverlay()
				if overlayResult.resume {isGamePaused = false}
				if overlayResult.menu {
					isGamePaused = false
					currentGameMode = .None
				}
			}

		case .Bot:
			drawArena()
			drawScore()

			drawBall(&ball)
			drawPlatform(&secondPlayerPlatform)
			drawPlatform(&firstPlayer)

			spawnPowerUps()
			drawPowerUps()
			updatePowerUpsTimer()
			updateCurrentPowerUpTimer()

			if !isGamePaused {
				updateBallPosition(&ball)
				updateBotPlatform(&firstPlayer, &ball)
				updatePlayerPlatform(&secondPlayerPlatform, &secondPlayerMovemnetKeys)
				if drawPauseButton() {isGamePaused = true}
			} else {
				overlayResult := drawPauseOverlay()
				if overlayResult.resume {isGamePaused = false}
				if overlayResult.menu {
					isGamePaused = false
					currentGameMode = .None
				}
			}
		}

		if !isGamePaused {
			// Check for collisions
			if rl.CheckCollisionCircleRec(
				{f32(ball.x), f32(ball.y)},
				f32(ball.radius),
				{
					secondPlayerPlatform.x,
					secondPlayerPlatform.y,
					secondPlayerPlatform.width,
					secondPlayerPlatform.height,
				},
			) {
				ball.speedX *= -1
			}

			if rl.CheckCollisionCircleRec(
				{f32(ball.x), f32(ball.y)},
				f32(ball.radius),
				{firstPlayer.x, firstPlayer.y, firstPlayer.width, firstPlayer.height},
			) {
				ball.speedX *= -1
			}

			for &powerUp, i in powerUps {
				if rl.CheckCollisionCircles(
					{f32(ball.x), f32(ball.y)},
					f32(ball.radius),
					{f32(powerUp.x), f32(powerUp.y)},
					powerUp.radius,
				) {
					if currentPowerUp.type == powerUp.type {
						currentPowerUp.timer = 0.0
					} else {
						powerUp.timer = 0.0
						currentPowerUp = powerUp
					}
					unordered_remove(&powerUps, i)
				}
			}
		}

		rl.EndDrawing()
	}
}

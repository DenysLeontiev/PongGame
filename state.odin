package main

import rl "vendor:raylib"

import "constants"
import "enums/gameMode"
import "enums/menuScreen"
import "enums/powerUpType"

ball := Ball {
	radius = 20,
	x      = constants.SCREEN_WIDTH / 2,
	y      = constants.SCREEN_HEIGHT / 2,
	speedX = 7,
	speedY = 7,
}

firstPlayer := Platform {
	width                       = 25,
	height                      = 120,
	x                           = 10,
	y                           = constants.SCREEN_HEIGHT / 2 - 120 / 2,
	speed                       = 6,
	speedAccelerationMultiplier = 2,
}

secondPlayerPlatform := Platform {
	width                       = 25,
	height                      = 120,
	x                           = constants.SCREEN_WIDTH - 25 - 10,
	y                           = constants.SCREEN_HEIGHT / 2 - 120 / 2,
	speed                       = 6,
	speedAccelerationMultiplier = 2,
}

firstPlayerMovementKeys := MovementKeys {
	up         = rl.KeyboardKey.W,
	down       = rl.KeyboardKey.S,
	accelerate = rl.KeyboardKey.LEFT_SHIFT,
}

secondPlayerMovemnetKeys := MovementKeys {
	up         = rl.KeyboardKey.UP,
	down       = rl.KeyboardKey.DOWN,
	accelerate = rl.KeyboardKey.RIGHT_SHIFT,
}

firstPlayerScore: i32 = 0
secondPlayerScore: i32 = 0

currentGameMode: gameMode.GameMode = .None
currentMenuScreen: menuScreen.MenuScreen = .Main

isGamePaused: bool = false
enablePowerups : bool = true

powerUps := [dynamic]PowerUp{}
currentPowerUp: PowerUp

nonePowerUp: PowerUp = {
	type = .None,
}

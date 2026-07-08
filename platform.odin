package main

import rl "vendor:raylib"

import "constants"

Platform :: struct {
	x, y:                        f32,
	width, height:               f32,
	speed:                       f32,
	speedAccelerationMultiplier: f32,
}

MovementKeys :: struct {
	up:         rl.KeyboardKey,
	down:       rl.KeyboardKey,
	accelerate: rl.KeyboardKey,
}

drawPlatform :: proc(platform: ^Platform) {
	rl.DrawRectangleRounded(
		rl.Rectangle{platform.x, platform.y, platform.width, platform.height},
		0.8,
		0,
		constants.WHITE,
	)
}

limitPlatformMovement :: proc(platform: ^Platform) {
	if platform.y <= 0 {
		platform.y = 0
	}

	if platform.y + platform.height >= f32(rl.GetScreenHeight()) {
		platform.y = f32(rl.GetScreenHeight()) - platform.height
	}
}

updatePlayerPlatform :: proc(platform: ^Platform, keys: ^MovementKeys) {
	speedMultiplier := rl.IsKeyDown(keys.accelerate) ? platform.speedAccelerationMultiplier : 1.0

	if rl.IsKeyDown(keys.up) {
		platform.y -= platform.speed * speedMultiplier
	} else if rl.IsKeyDown(keys.down) {
		platform.y += platform.speed * speedMultiplier
	}

	limitPlatformMovement(platform)
}

updateBotPlatform :: proc(platform: ^Platform, ball: ^Ball) {
	if platform.y + platform.height / 2 > f32(ball.y) {
		platform.y = platform.y - platform.speed
	}

	if platform.y + platform.height / 2 <= f32(ball.y) {
		platform.y = platform.y + platform.speed
	}

	limitPlatformMovement(platform)
}

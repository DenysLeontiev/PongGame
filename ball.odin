package main

import "core:math"
import "core:math/rand"

import rl "vendor:raylib"

import "constants"

BALL_SPAWN_SCALE_DURATION: f32 : 0.35
BALL_SPAWN_FREEZE_DURATION: f32 : 0.6

Ball :: struct {
	x, y:           i32,
	speedX, speedY: i32,
	radius:         i32,
	spawnTimer:     f32,
}

drawBall :: proc(ball: ^Ball) {
	t := ball.spawnTimer
	col := constants.YELLOW

	scaleT := math.clamp(t / BALL_SPAWN_SCALE_DURATION, 0, 1)
	scale := 1.0 - math.pow_f32(1.0 - scaleT, 3)

	if t < BALL_SPAWN_FREEZE_DURATION {
		ringT := t / BALL_SPAWN_FREEZE_DURATION
		ringRadius := f32(ball.radius) * (1.0 + ringT * 1.5)
		rl.DrawCircleLines(
			ball.x,
			ball.y,
			ringRadius,
			rl.Color{col.r, col.g, col.b, u8(150.0 * (1.0 - ringT))},
		)
	}

	rl.DrawCircleV({f32(ball.x), f32(ball.y)}, f32(ball.radius) * scale, col)
}

updateBallPosition :: proc(ball: ^Ball) {
	if ball.spawnTimer < BALL_SPAWN_FREEZE_DURATION {
		ball.spawnTimer += rl.GetFrameTime()
		return
	}

	speedMul: f32 = 1.0
	switch currentPowerUp.type {
	case .SpeedUp:
		speedMul = 3.0
	case .SlowDown:
		speedMul = 0.5
	case .None:
		speedMul = 1.0
	}

	ball.x += i32(f32(ball.speedX) * speedMul)
	ball.y += i32(f32(ball.speedY) * speedMul)

	if ball.y + ball.radius >= rl.GetScreenHeight() || ball.y - ball.radius < 0 {
		ball.speedY *= -1
	}

	if ball.x + ball.radius >= rl.GetScreenWidth() {
		resetBall(ball)
		firstPlayerScore += 1
	}

	if ball.x - ball.radius <= 0 {
		resetBall(ball)
		secondPlayerScore += 1
	}
}

resetBall :: proc(ball: ^Ball) {
	ball.x = rl.GetScreenWidth() / 2
	ball.y = rl.GetScreenHeight() / 2
	ball.spawnTimer = 0

	speedChoices := [2]i32{-1, 1}
	ball.speedX *= speedChoices[rand.int_max(2)]
	ball.speedY *= speedChoices[rand.int_max(2)]
}

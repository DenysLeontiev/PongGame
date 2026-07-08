package main

import "core:math"
import "core:math/rand"

import rl "vendor:raylib"

import "constants"
import "enums/powerUpType"

PowerUp :: struct {
	timer:            f32,
	effectDuration:   f32,
	lifeTimeDuration: f32,
	type:             powerUpType.PowerUpType,
	radius:           f32,
	x, y:             i32,
	color:            rl.Color,
}

spawnPowerUps :: proc() {
	if len(powerUps) < constants.MAX_POWER_UPS_ON_A_MAP {
		xPos := rand.int32_range(100, constants.SCREEN_WIDTH - 100)
		yPos := rand.int32_range(100, constants.SCREEN_HEIGHT - 100)

		randomType := powerUpType.PowerUpType(rand.int_max(2) + 1) // 1=SpeedUp, 2=SlowDown

		color: rl.Color = randomType == .SpeedUp \
			? rl.Color{80, 220, 120, 255} \
			: rl.Color{220, 80, 80, 255}

		powerUp := PowerUp {
			x                = xPos,
			y                = yPos,
			radius           = 18,
			timer            = 0,
			effectDuration   = rand.float32_range(1, constants.MAX_EFFECT_DURATION),
			lifeTimeDuration = rand.float32_range(5, constants.MAX_LIFE_TIME_DURATION),
			type             = randomType,
			color            = color,
		}

		append(&powerUps, powerUp)
	}
}

POWERUP_SPAWN_DURATION: f32 : 0.45 
POWERUP_FADE_OUT_DURATION: f32 : 0.8

drawPowerUps :: proc() {
	for powerUp in powerUps {
		t := powerUp.timer
		col := powerUp.color

		spawnT := math.clamp(t / POWERUP_SPAWN_DURATION, 0, 1)
		eased := 1.0 - math.pow_f32(1.0 - spawnT, 3)

		fadeT: f32 = 1.0
		if t > powerUp.lifeTimeDuration - POWERUP_FADE_OUT_DURATION {
			fadeT = math.clamp(
				(powerUp.lifeTimeDuration - t) / POWERUP_FADE_OUT_DURATION,
				0,
				1,
			)
		}

		alpha := u8(255.0 * eased * fadeT)
		radius := powerUp.radius

		if spawnT < 1 {
			ringRadius := radius * (2.6 - 1.6 * eased)
			rl.DrawCircleLines(
				powerUp.x,
				powerUp.y,
				ringRadius,
				rl.Color{col.r, col.g, col.b, u8(180.0 * (1.0 - spawnT))},
			)
		}

		rl.DrawCircleV(
			{f32(powerUp.x), f32(powerUp.y)},
			radius,
			rl.Color{col.r, col.g, col.b, alpha},
		)
	}
}

updatePowerUpsTimer :: proc() {
	for &powerUp, i in powerUps {
		powerUp.timer += rl.GetFrameTime()

		if powerUp.timer >= powerUp.lifeTimeDuration {
			unordered_remove(&powerUps, i)
		}
	}
}

updateCurrentPowerUpTimer :: proc() {
	currentPowerUp.timer += rl.GetFrameTime()

	if currentPowerUp.timer >= currentPowerUp.effectDuration {
		currentPowerUp.timer = 0.0
		currentPowerUp = nonePowerUp
	}
}

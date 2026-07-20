package main

import rl "vendor:raylib"

import "constants"

PauseOverlayResult :: struct {
	resume: bool,
	menu:   bool,
}

drawArena :: proc() {
	screenW := rl.GetScreenWidth()
	screenH := rl.GetScreenHeight()

	rl.ClearBackground(constants.DARK_GREEN)
	rl.DrawRectangle(screenW / 2, 0, screenW / 2, screenH, constants.GREEN)
	rl.DrawCircle(screenW / 2, screenH / 2, constants.ARENA_CENTER_RADIUS, constants.LIGHT_GREEN)
	rl.DrawLine(screenW / 2, 0, screenW / 2, screenH, constants.WHITE)
}

drawScore :: proc() {
	screenW := rl.GetScreenWidth()

	rl.DrawText(rl.TextFormat("%i", firstPlayerScore), screenW / 4 - 20, 20, 80, constants.WHITE)
	rl.DrawText(
		rl.TextFormat("%i", secondPlayerScore),
		3 * screenW / 4 - 20,
		20,
		80,
		constants.WHITE,
	)
}

drawPauseOverlay :: proc() -> (result: PauseOverlayResult) {
	overlayColor := rl.Color{0, 0, 0, 160}
	rl.DrawRectangle(0, 0, i32(rl.GetScreenWidth()), i32(rl.GetScreenHeight()), overlayColor)

	text: cstring = "PAUSED"
	fontSize: i32 = 80
	textWidth := rl.MeasureText(text, fontSize)

	rl.DrawText(
		text,
		rl.GetScreenWidth() / 2 - textWidth / 2,
		rl.GetScreenHeight() / 2 - fontSize / 2 - 40,
		fontSize,
		constants.WHITE,
	)

	btnWidth: f32 = 160
	btnHeight: f32 = 50
	centerX := f32(rl.GetScreenWidth()) / 2
	btnSpacing: f32 = 16
	btnY := f32(rl.GetScreenHeight()) / 2 + f32(fontSize) / 2 - 10

	rl.GuiSetStyle(rl.GuiControl.DEFAULT, i32(rl.GuiDefaultProperty.TEXT_SIZE), 22)

	if rl.GuiButton({centerX - btnWidth / 2, btnY, btnWidth, btnHeight}, "Resume") {
		result.resume = true
	}

	if rl.GuiButton(
		{centerX - btnWidth / 2, btnY + btnHeight + btnSpacing, btnWidth, btnHeight},
		"Menu",
	) {
		firstPlayerScore = 0
		secondPlayerScore = 0
		result.menu = true
	}

	return
}

drawPauseButton :: proc() -> (clicked: bool) {
	btnSize: f32 = 40
	margin: f32 = 16
	x := f32(rl.GetScreenWidth()) - btnSize - margin
	y := margin

	rl.GuiSetStyle(rl.GuiControl.DEFAULT, i32(rl.GuiDefaultProperty.TEXT_SIZE), 22)

	if rl.GuiButton({x, y, btnSize, btnSize}, "| |") {
		clicked = true
	}

	return
}

drawMenu :: proc() {
	rl.ClearBackground(constants.BEIGE)

	screenW := f32(rl.GetScreenWidth())
	screenH := f32(rl.GetScreenHeight())

	titleFontSize: i32 = 100
	titleText: cstring = "Pong Game"
	titleWidth := rl.MeasureText(titleText, titleFontSize)
	titleY := screenH * 0.22

	rl.DrawText(
		titleText,
		i32(screenW) / 2 - titleWidth / 2,
		i32(titleY),
		titleFontSize,
		constants.BLACK,
	)

	rl.GuiSetStyle(rl.GuiControl.DEFAULT, i32(rl.GuiDefaultProperty.TEXT_SIZE), 24)

	btnWidth: f32 = 150
	btnHeight: f32 = 60
	margin: f32 = 24
	centerX := screenW / 2
	centerY := screenH / 2

	// checkbox
	checkSize: f32 = 24
	checkText: cstring = "Power Ups"
	labelW := f32(rl.MeasureText(checkText, 24))
	gap: f32 = 8
	rowW := checkSize + gap + labelW
	checkX := centerX - rowW / 2
	checkY := centerY - btnHeight / 2 - margin - checkSize - 6

	rl.GuiCheckBox(
		{checkX, checkY, checkSize, checkSize},
		"",
		&enablePowerups,
	)
	rl.DrawText(checkText, i32(checkX + checkSize + gap), i32(checkY), 24, constants.BLACK)

	if rl.GuiButton({centerX - btnWidth - margin / 2, centerY - btnHeight / 2, btnWidth, btnHeight}, "Bot") {
		currentGameMode = .Bot
	}

	if rl.GuiButton({centerX + margin / 2, centerY - btnHeight / 2, btnWidth, btnHeight}, "PvP") {
		currentGameMode = .PvP
	}

	if rl.GuiButton(
		{centerX - btnWidth / 2, centerY + btnHeight / 2 + margin, btnWidth, btnHeight},
		"Settings",
	) {
		currentMenuScreen = .Settings
	}

	if rl.GuiButton(
		{centerX - btnWidth / 2, centerY + btnHeight / 2 + margin + btnHeight + margin, btnWidth, btnHeight},
		"Quit",
	) {
		rl.CloseWindow()
	}
}

keyName :: proc(key: rl.KeyboardKey) -> cstring {
	#partial switch key {
	case .W:
		return "W"
	case .S:
		return "S"
	case .UP:
		return "Up"
	case .DOWN:
		return "Down"
	case .LEFT_SHIFT:
		return "L-Shift"
	case .RIGHT_SHIFT:
		return "R-Shift"
	case .SPACE:
		return "Space"
	case .ENTER:
		return "Enter"
	case .ESCAPE:
		return "Esc"
	}
	return "???"
}

drawControlRow :: proc(label: cstring, key: rl.KeyboardKey, x: i32, y: i32, fontSize: i32) {
	keyText := keyName(key)

	rl.DrawText(label, x, y, fontSize, rl.DARKGRAY)

	keyW := rl.MeasureText(keyText, fontSize) + 24
	keyH := fontSize + 10
	badgeRect := rl.Rectangle{f32(x + 180), f32(y - 3), f32(keyW), f32(keyH)}
	rl.DrawRectangleRounded(badgeRect, 0.25, 0, rl.Color{220, 215, 200, 255})
	rl.DrawRectangleRoundedLines(badgeRect, 0.25, 0, rl.Color{160, 155, 140, 255})
	rl.DrawText(keyText, i32(badgeRect.x) + 12, y, fontSize, constants.BLACK)
}

drawSettings :: proc() {
	rl.ClearBackground(constants.BEIGE)

	screenW := rl.GetScreenWidth()
	screenH := rl.GetScreenHeight()

	titleText: cstring = "Controls"
	titleFontSize: i32 = 80
	titleWidth := rl.MeasureText(titleText, titleFontSize)
	rl.DrawText(
		titleText,
		screenW / 2 - titleWidth / 2,
		screenH / 6,
		titleFontSize,
		constants.BLACK,
	)

	fontSize: i32 = 26
	sectionFontSize: i32 = 36
	rowSpacing: i32 = 52
	sectionSpacing: i32 = 60

	leftX := screenW / 4 - 100
	rightX := 3 * screenW / 4 - 100
	startY := screenH / 3 + 20

	rl.DrawText("Player 1", leftX, startY, sectionFontSize, constants.BLACK)
	drawControlRow("Move Up", firstPlayerMovementKeys.up, leftX, startY + sectionSpacing, fontSize)
	drawControlRow(
		"Move Down",
		firstPlayerMovementKeys.down,
		leftX,
		startY + sectionSpacing + rowSpacing,
		fontSize,
	)
	drawControlRow(
		"Speed Boost",
		firstPlayerMovementKeys.accelerate,
		leftX,
		startY + sectionSpacing + rowSpacing * 2,
		fontSize,
	)

	rl.DrawText("Player 2", rightX, startY, sectionFontSize, constants.BLACK)
	drawControlRow(
		"Move Up",
		secondPlayerMovemnetKeys.up,
		rightX,
		startY + sectionSpacing,
		fontSize,
	)
	drawControlRow(
		"Move Down",
		secondPlayerMovemnetKeys.down,
		rightX,
		startY + sectionSpacing + rowSpacing,
		fontSize,
	)
	drawControlRow(
		"Speed Boost",
		secondPlayerMovemnetKeys.accelerate,
		rightX,
		startY + sectionSpacing + rowSpacing * 2,
		fontSize,
	)

	rl.GuiSetStyle(rl.GuiControl.DEFAULT, i32(rl.GuiDefaultProperty.TEXT_SIZE), 22)
	btnWidth: f32 = 140
	btnHeight: f32 = 50
	if rl.GuiButton(
		{f32(screenW) / 2 - btnWidth / 2, f32(screenH) - btnHeight - 40, btnWidth, btnHeight},
		"Back",
	) {
		currentMenuScreen = .Main
	}
}

extends Node2D

# DevaCore Studio — offline Ludo
const COLORS := [Color("#E94B4B"), Color("#269B62"), Color("#F4C542"), Color("#367DD8")]
const DARK := Color("#10182D")
const TRACK := [
	Vector2i(6, 1), Vector2i(6, 2), Vector2i(6, 3), Vector2i(6, 4), Vector2i(6, 5),
	Vector2i(5, 6), Vector2i(4, 6), Vector2i(3, 6), Vector2i(2, 6), Vector2i(1, 6), Vector2i(0, 6),
	Vector2i(0, 7), Vector2i(0, 8), Vector2i(1, 8), Vector2i(2, 8), Vector2i(3, 8), Vector2i(4, 8), Vector2i(5, 8),
	Vector2i(6, 9), Vector2i(6, 10), Vector2i(6, 11), Vector2i(6, 12), Vector2i(6, 13), Vector2i(6, 14),
	Vector2i(7, 14), Vector2i(8, 14), Vector2i(8, 13), Vector2i(8, 12), Vector2i(8, 11), Vector2i(8, 10), Vector2i(8, 9),
	Vector2i(9, 8), Vector2i(10, 8), Vector2i(11, 8), Vector2i(12, 8), Vector2i(13, 8), Vector2i(14, 8),
	Vector2i(14, 7), Vector2i(14, 6), Vector2i(13, 6), Vector2i(12, 6), Vector2i(11, 6), Vector2i(10, 6), Vector2i(9, 6),
	Vector2i(8, 5), Vector2i(8, 4), Vector2i(8, 3), Vector2i(8, 2), Vector2i(8, 1), Vector2i(8, 0), Vector2i(7, 0), Vector2i(6, 0)
]
const STARTS := [0, 13, 26, 39]
const SAFE_CELLS := [0, 8, 13, 21, 26, 34, 39, 47]
const HOME_LANES := [
	[Vector2i(7, 1), Vector2i(7, 2), Vector2i(7, 3), Vector2i(7, 4), Vector2i(7, 5), Vector2i(7, 6)],
	[Vector2i(1, 7), Vector2i(2, 7), Vector2i(3, 7), Vector2i(4, 7), Vector2i(5, 7), Vector2i(6, 7)],
	[Vector2i(7, 13), Vector2i(7, 12), Vector2i(7, 11), Vector2i(7, 10), Vector2i(7, 9), Vector2i(7, 8)],
	[Vector2i(13, 7), Vector2i(12, 7), Vector2i(11, 7), Vector2i(10, 7), Vector2i(9, 7), Vector2i(8, 7)]
]
const HOME_SPOTS := [
	[Vector2i(2, 2), Vector2i(4, 2), Vector2i(2, 4), Vector2i(4, 4)],
	[Vector2i(10, 2), Vector2i(12, 2), Vector2i(10, 4), Vector2i(12, 4)],
	[Vector2i(10, 10), Vector2i(12, 10), Vector2i(10, 12), Vector2i(12, 12)],
	[Vector2i(2, 10), Vector2i(4, 10), Vector2i(2, 12), Vector2i(4, 12)]
]
const BOARD_ORIGIN := Vector2(30, 230)
const CELL := 44.0
const BOARD_SIZE := 660.0
const PLAYER_NAMES := ["RED", "GREEN", "YELLOW", "BLUE"]

var pieces: Array = []
var active_players: Array[int] = [0, 1, 2, 3]
var player_count := 4
var current_player := 0
var dice := 0
var has_rolled := false
var winner := -1
var message := "ROLL THE DICE TO START"
var legal_moves: Array[int] = []
var roll_rect := Rect2(250, 1080, 220, 112)
var mode_rects: Array[Rect2] = []

func _ready() -> void:
	randomize()
	_reset_game()

func _cell_center(cell: Vector2i) -> Vector2:
	return BOARD_ORIGIN + Vector2((cell.x + 0.5) * CELL, (cell.y + 0.5) * CELL)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(720, 1280)), DARK)
	draw_circle(Vector2(360, 68), 34, Color("#1D2A47"))
	draw_string(ThemeDB.fallback_font, Vector2(0, 47), "DEVACORE STUDIO", HORIZONTAL_ALIGNMENT_CENTER, 720, 19, Color("#FF9B35"))
	draw_string(ThemeDB.fallback_font, Vector2(0, 112), "L U D O", HORIZONTAL_ALIGNMENT_CENTER, 720, 43, Color.WHITE)
	draw_string(ThemeDB.fallback_font, Vector2(0, 150), "PLAY • PASS • WIN", HORIZONTAL_ALIGNMENT_CENTER, 720, 15, Color("#AAB6D0"))
	_draw_mode_selector()
	_draw_board()
	_draw_all_pieces()
	_draw_status_and_controls()

func _draw_mode_selector() -> void:
	mode_rects.clear()
	for i in range(3):
		var count := i + 2
		var rect := Rect2(192 + i * 112, 174, 96, 38)
		mode_rects.append(rect)
		draw_rect(rect, Color("#FF7A00") if player_count == count else Color("#253451"), true, 12)
		draw_string(ThemeDB.fallback_font, Vector2(rect.position.x, 199), str(count) + " PLAYERS", HORIZONTAL_ALIGNMENT_CENTER, 96, 15, Color.WHITE)

func _draw_board() -> void:
	draw_rect(Rect2(BOARD_ORIGIN - Vector2(8, 8), Vector2(BOARD_SIZE + 16, BOARD_SIZE + 16)), Color("#D9DCE4"), true, 20)
	draw_rect(Rect2(BOARD_ORIGIN, Vector2(BOARD_SIZE, BOARD_SIZE)), Color("#FFFDF7"), true, 10)
	# Four colored home quarters.
	var zones := [Rect2(0, 0, 6, 6), Rect2(9, 0, 6, 6), Rect2(9, 9, 6, 6), Rect2(0, 9, 6, 6)]
	for p in range(4):
		var z: Rect2 = zones[p]
		var rect := Rect2(BOARD_ORIGIN + Vector2(z.position * CELL), z.size * CELL)
		draw_rect(rect, COLORS[p], true, 8)
		draw_rect(rect.grow(-17), Color("#FFFEFA"), true, 7)
		for spot in HOME_SPOTS[p]:
			var center := _cell_center(spot)
			draw_circle(center, 18, Color("#E7EAF0"))
			draw_circle(center, 14, COLORS[p])
			draw_circle(center + Vector2(-4, -5), 4, Color(1, 1, 1, 0.75))
	# Outer 52-cell track.
	for n in range(52):
		var center := _cell_center(TRACK[n])
		var rect := Rect2(center - Vector2(21, 21), Vector2(42, 42))
		draw_rect(rect, Color("#FFFFFF"), false, 2)
		draw_rect(rect.grow(-1), Color("#FFFDF8"))
		if n in SAFE_CELLS:
			draw_circle(center, 7, Color("#E6A323"))
	# Colored home lanes.
	for p in range(4):
		for cell in HOME_LANES[p]:
			var center := _cell_center(cell)
			draw_rect(Rect2(center - Vector2(21, 21), Vector2(42, 42)), COLORS[p].lightened(0.25), true)
			draw_rect(Rect2(center - Vector2(16, 16), Vector2(32, 32)), COLORS[p], true)
	# Four-way finish.
	var c := _cell_center(Vector2i(7, 7))
	var top := _cell_center(Vector2i(7, 6))
	var right := _cell_center(Vector2i(8, 7))
	var bottom := _cell_center(Vector2i(7, 8))
	var left := _cell_center(Vector2i(6, 7))
	draw_colored_polygon(PackedVector2Array([c, top - Vector2(22, 0), top + Vector2(22, 0)]), COLORS[0])
	draw_colored_polygon(PackedVector2Array([c, right - Vector2(0, 22), right + Vector2(0, 22)]), COLORS[1])
	draw_colored_polygon(PackedVector2Array([c, bottom - Vector2(22, 0), bottom + Vector2(22, 0)]), COLORS[2])
	draw_colored_polygon(PackedVector2Array([c, left - Vector2(0, 22), left + Vector2(0, 22)]), COLORS[3])
	draw_circle(c, 8, Color.WHITE)

func _draw_all_pieces() -> void:
	for p in range(4):
		for i in range(4):
			var pos := _piece_position(p, i)
			var legal := p == current_player and i in legal_moves and has_rolled
			if legal:
				draw_circle(pos, 22, Color("#FFD166"))
			draw_circle(pos + Vector2(0, 3), 17, Color("#111827"))
			draw_circle(pos, 16, COLORS[p])
		draw_circle(pos + Vector2(-5, -6), 5, Color(1, 1, 1, 0.8))
		draw_arc(pos, 16, 0, TAU, 32, COLORS[p].darkened(0.35), 2)

func _piece_position(p: int, i: int) -> Vector2:
	var step: int = pieces[p][i]
	if step == -1:
		return _cell_center(HOME_SPOTS[p][i])
	if step >= 57:
		return _cell_center(Vector2i(7, 7)) + Vector2((i % 2) * 12 - 6, int(i / 2) * 12 - 6)
	if step >= 51:
		return _cell_center(HOME_LANES[p][step - 51])
	return _cell_center(TRACK[(STARTS[p] + step) % 52])

func _draw_status_and_controls() -> void:
	var card := Rect2(38, 920, 644, 126)
	draw_rect(card, Color("#1C2945"), true, 20)
	draw_circle(Vector2(78, 965), 14, COLORS[current_player])
	draw_string(ThemeDB.fallback_font, Vector2(108, 973), "TURN: " + PLAYER_NAMES[current_player], HORIZONTAL_ALIGNMENT_LEFT, 300, 24, COLORS[current_player])
	draw_string(ThemeDB.fallback_font, Vector2(62, 1018), message, HORIZONTAL_ALIGNMENT_LEFT, 590, 18, Color("#E9EDF7"))
	var button_color := Color("#FF7A00") if not has_rolled and winner == -1 else Color("#4B5872")
	draw_rect(roll_rect, button_color, true, 22)
	draw_string(ThemeDB.fallback_font, Vector2(250, 1148), "ROLL DICE", HORIZONTAL_ALIGNMENT_CENTER, 220, 25, Color.WHITE)
	# Die face.
	var die_center := Vector2(360, 1115)
	draw_rect(Rect2(die_center - Vector2(19, 19), Vector2(38, 38)), Color.WHITE, true, 8)
	var value := dice if dice > 0 else 0
	if value > 0:
		_draw_die_dots(die_center, value)
	else:
		draw_circle(die_center, 4, Color("#253451"))
	if winner >= 0:
		draw_rect(Rect2(80, 500, 560, 130), Color("#1C2945"), true, 22)
		draw_string(ThemeDB.fallback_font, Vector2(0, 555), PLAYER_NAMES[winner] + " WINS!", HORIZONTAL_ALIGNMENT_CENTER, 720, 38, Color("#FFD166"))
		draw_string(ThemeDB.fallback_font, Vector2(0, 600), "TAP ANYWHERE TO PLAY AGAIN", HORIZONTAL_ALIGNMENT_CENTER, 720, 17, Color.WHITE)

func _draw_die_dots(center: Vector2, value: int) -> void:
	var dots := {
		1: [Vector2.ZERO],
		2: [Vector2(-8, -8), Vector2(8, 8)],
		3: [Vector2(-8, -8), Vector2.ZERO, Vector2(8, 8)],
		4: [Vector2(-8, -8), Vector2(8, -8), Vector2(-8, 8), Vector2(8, 8)],
		5: [Vector2(-8, -8), Vector2(8, -8), Vector2.ZERO, Vector2(-8, 8), Vector2(8, 8)],
		6: [Vector2(-8, -9), Vector2(8, -9), Vector2(-8, 0), Vector2(8, 0), Vector2(-8, 9), Vector2(8, 9)]
	}
	for dot in dots[value]:
		draw_circle(center + dot, 3, Color("#172033"))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		_handle_tap(event.position)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_handle_tap(event.position)

func _handle_tap(pos: Vector2) -> void:
	if winner >= 0:
		_reset_game()
		return
	if not has_rolled:
		for i in range(mode_rects.size()):
			if mode_rects[i].has_point(pos):
				player_count = i + 2
				_reset_game()
				return
		if roll_rect.has_point(pos):
			_roll_dice()
		return
	# Select the nearest legal token only; tapping an illegal token does nothing.
	var chosen := -1
	var nearest := 100000.0
	for i in legal_moves:
		var distance := _piece_position(current_player, i).distance_to(pos)
		if distance < nearest:
			nearest = distance
			chosen = i
	if chosen >= 0 and nearest < 34:
		_move_piece(chosen)

func _roll_dice() -> void:
	dice = randi_range(1, 6)
	has_rolled = true
	legal_moves.clear()
	for i in range(4):
		if _can_move(current_player, i, dice):
			legal_moves.append(i)
	if legal_moves.is_empty():
		message = "NO LEGAL MOVE — NEXT PLAYER"
		queue_redraw()
		await get_tree().create_timer(0.65).timeout
		_finish_turn(false)
		return
	message = "YOU ROLLED " + str(dice) + " — TAP A GLOWING TOKEN"
	queue_redraw()

func _can_move(p: int, i: int, roll: int) -> bool:
	var step: int = pieces[p][i]
	if step == -1:
		return roll == 6
	return step + roll <= 57

func _move_piece(i: int) -> void:
	var old_step: int = pieces[current_player][i]
	var new_step := 0 if old_step == -1 else old_step + dice
	pieces[current_player][i] = new_step
	var captured := false
	if new_step <= 50:
		var landing := (STARTS[current_player] + new_step) % 52
		if landing not in SAFE_CELLS:
			for p in range(4):
				if p == current_player:
					continue
				for j in range(4):
					var other: int = pieces[p][j]
					if other >= 0 and other <= 50 and (STARTS[p] + other) % 52 == landing:
						pieces[p][j] = -1
						captured = true
	if pieces[current_player].all(func(v): return v == 57):
		winner = current_player
		message = "ALL FOUR TOKENS REACHED HOME"
		queue_redraw()
		return
	var bonus := dice == 6 or captured
	message = "TOKEN CAPTURED! BONUS TURN" if captured else ("SIX! ROLL AGAIN" if dice == 6 else "MOVE COMPLETE")
	if bonus:
		has_rolled = false
		dice = 0
		legal_moves.clear()
	else:
		_finish_turn(false)
	queue_redraw()

func _finish_turn(_extra: bool) -> void:
	has_rolled = false
	dice = 0
	legal_moves.clear()
	var idx := active_players.find(current_player)
	if idx < 0:
		idx = 0
	current_player = active_players[(idx + 1) % active_players.size()]
	message = "ROLL THE DICE TO START"
	queue_redraw()

func _reset_game() -> void:
	active_players = [0, 2] if player_count == 2 else ([0, 1, 2] if player_count == 3 else [0, 1, 2, 3])
	pieces.clear()
	for p in range(4):
		pieces.append([-1, -1, -1, -1])
	current_player = active_players[0]
	dice = 0
	has_rolled = false
	winner = -1
	legal_moves.clear()
	message = "ROLL THE DICE TO START"
	queue_redraw()

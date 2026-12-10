extends Node2D

const COLORS := [Color("#e53935"), Color("#2e7d32"), Color("#fdd835"), Color("#1565c0")]
const NAMES := ["RED", "GREEN", "YELLOW", "BLUE"]
const STARTS := [0, 13, 26, 39]
const SAFE := [0, 8, 13, 21, 26, 34, 39, 47]
const TRACK := 52
const HOME_LEN := 6
const DICE_RECT := Rect2(265, 1035, 190, 145)
const BOARD := Rect2(30, 170, 660, 660)

var pieces: Array = []
var current_player := 0
var dice := 0
var rolled := false
var message := "TAP ROLL DICE"
var winner := -1
var player_count := 4
var active_players: Array[int] = [0, 1, 2, 3]
var selected_piece := -1
var roll_button := Rect2(220, 1010, 280, 150)

func _ready() -> void:
	active_players = [0, 1, 2, 3]
	for p in range(4):
		pieces.append([ -1, -1, -1, -1 ])
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 720, 1280), Color("#10182d"))
	draw_string(ThemeDB.fallback_font, Vector2(210, 72), "DEVACORE STUDIO", HORIZONTAL_ALIGNMENT_CENTER, 300, 25, Color("#ff9d32"))
	draw_string(ThemeDB.fallback_font, Vector2(185, 120), "L U D O", HORIZONTAL_ALIGNMENT_CENTER, 350, 46, Color.WHITE)
	for count in range(2, 5):
		var r := Rect2(225 + (count - 2) * 95, 135, 82, 30)
		draw_rect(r, Color("#ff7a00") if player_count == count else Color("#293650"), true, 8)
		draw_string(ThemeDB.fallback_font, Vector2(r.position.x + 28, 157), str(count) + "P", HORIZONTAL_ALIGNMENT_LEFT, 50, 18, Color.WHITE)
	_draw_board()
	for p in range(4):
		for i in range(4):
			_draw_piece(p, i)
	draw_rect(Rect2(50, 870, 620, 105), Color("#1d2945"), true, 20)
	draw_string(ThemeDB.fallback_font, Vector2(80, 915), "TURN: " + NAMES[current_player], HORIZONTAL_ALIGNMENT_LEFT, 250, 27, COLORS[current_player])
	draw_string(ThemeDB.fallback_font, Vector2(80, 955), message, HORIZONTAL_ALIGNMENT_LEFT, 560, 22, Color.WHITE)
	draw_rect(roll_button, Color("#ff7a00") if not rolled and winner == -1 else Color("#46516b"), true, 24)
	draw_string(ThemeDB.fallback_font, Vector2(280, 1100), "ROLL  " + (str(dice) if dice > 0 else "🎲"), HORIZONTAL_ALIGNMENT_CENTER, 160, 34, Color.WHITE)
	if winner >= 0:
		draw_string(ThemeDB.fallback_font, Vector2(175, 1220), NAMES[winner] + " WINS!", HORIZONTAL_ALIGNMENT_CENTER, 370, 35, Color("#ffd54f"))

func _draw_board() -> void:
	draw_rect(BOARD, Color("#f5f1e8"), true, 18)
	var home_rects = [Rect2(48,188,235,235), Rect2(437,188,235,235), Rect2(437,577,235,235), Rect2(48,577,235,235)]
	for p in range(4):
		draw_rect(home_rects[p], COLORS[p], true, 18)
		draw_rect(home_rects[p].grow(-36), Color("#fff8e8"), true, 12)
		for j in range(4):
			var pos = home_rects[p].position + Vector2(70 + (j % 2) * 90, 70 + int(j / 2) * 90)
			draw_circle(pos, 24, COLORS[p])
	# Central finish
	draw_colored_polygon(PackedVector2Array([Vector2(360,430),Vector2(430,495),Vector2(360,560)]), COLORS[1])
	draw_colored_polygon(PackedVector2Array([Vector2(360,430),Vector2(290,495),Vector2(360,560)]), COLORS[3])
	draw_colored_polygon(PackedVector2Array([Vector2(290,495),Vector2(360,430),Vector2(360,560)]), COLORS[0])
	draw_colored_polygon(PackedVector2Array([Vector2(430,495),Vector2(360,430),Vector2(360,560)]), COLORS[2])
	# A compact 52-cell perimeter
	for n in range(TRACK):
		var pos = _track_pos(n)
		draw_rect(Rect2(pos - Vector2(19,19), Vector2(38,38)), Color("#ffffff"), true, 5)
		if n in SAFE:
			draw_circle(pos, 8, Color("#ffb300"))

func _track_pos(n: int) -> Vector2:
	# 52 track cells: alternating seven-cell straight sections and six-cell turns.
	var pts: Array[Vector2] = []
	for x in range(7): pts.append(Vector2(260 + x * 40, 445))
	for y in range(6): pts.append(Vector2(500, 245 + y * 40))
	for x in range(7): pts.append(Vector2(420 + x * 40, 485))
	for y in range(6): pts.append(Vector2(660, 525 + y * 40))
	for x in range(7): pts.append(Vector2(420 - x * 40, 725))
	for y in range(6): pts.append(Vector2(380, 725 - y * 40))
	for x in range(7): pts.append(Vector2(340 - x * 40, 485))
	for y in range(6): pts.append(Vector2(100, 445 - y * 40))
	return pts[posmod(n, 52)]

func _draw_piece(p: int, i: int) -> void:
	var step: int = pieces[p][i]
	var pos: Vector2
	if step < 0:
		var base = [Vector2(165,305), Vector2(555,305), Vector2(555,695), Vector2(165,695)][p]
		pos = base + Vector2((i % 2) * 65 - 32, int(i / 2) * 65 - 32)
	elif step >= 57:
		pos = Vector2(360, 495) + Vector2((i % 2) * 22 - 11, int(i / 2) * 22 - 11)
	else:
		pos = _track_pos((STARTS[p] + step) % TRACK)
		if step >= 51:
			pos = Vector2(360,495) + Vector2((p - 1.5) * 24, (step - 51) * 9)
	draw_circle(pos, 23, Color("#172033"))
	draw_circle(pos, 18, COLORS[p])
	draw_circle(pos + Vector2(-5,-6), 5, Color(1,1,1,0.65))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		_handle_tap(event.position)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_handle_tap(event.position)

func _handle_tap(pos: Vector2) -> void:
	if winner >= 0:
		_reset_game()
		return
	if not rolled and pos.y >= 130 and pos.y <= 170 and pos.x >= 225 and pos.x <= 505:
		var choice := clampi(2 + int((pos.x - 225) / 95), 2, 4)
		if choice != player_count:
			player_count = choice
			_reset_game()
		return
	if roll_button.has_point(pos) and not rolled:
		dice = randi_range(1, 6)
		rolled = true
		message = "YOU ROLLED " + str(dice) + " — TAP A TOKEN"
		queue_redraw()
		return
	if rolled:
		var best := -1
		var best_dist := 999999.0
		for i in range(4):
			var pp = _piece_position(current_player, i)
			var dist = pp.distance_to(pos)
			if dist < best_dist:
				best_dist = dist
				best = i
		if best >= 0 and best_dist < 65:
			_move_piece(best)

func _piece_position(p: int, i: int) -> Vector2:
	var step: int = pieces[p][i]
	if step < 0:
		var base = [Vector2(165,305), Vector2(555,305), Vector2(555,695), Vector2(165,695)][p]
		return base + Vector2((i % 2) * 65 - 32, int(i / 2) * 65 - 32)
	if step >= 57: return Vector2(360,495)
	if step >= 51: return Vector2(360,495) + Vector2((p - 1.5) * 24, (step - 51) * 9)
	return _track_pos((STARTS[p] + step) % TRACK)

func _move_piece(i: int) -> void:
	var step: int = pieces[current_player][i]
	if step < 0:
		if dice != 6:
			message = "NEED A 6 TO START"
			_finish_turn(false)
			return
		pieces[current_player][i] = 0
	else:
		if step + dice > 57:
			message = "NEED EXACT NUMBER TO FINISH"
			_finish_turn(false)
			return
		pieces[current_player][i] = step + dice
		if pieces[current_player][i] < 51:
			var landing = (STARTS[current_player] + pieces[current_player][i]) % TRACK
			if landing not in SAFE:
				for p in range(4):
					if p == current_player: continue
					for j in range(4):
						if pieces[p][j] >= 0 and pieces[p][j] < 51 and (STARTS[p] + pieces[p][j]) % TRACK == landing:
							pieces[p][j] = -1
	if pieces[current_player].all(func(v): return v >= 57):
		winner = current_player
		message = "GAME COMPLETE"
		queue_redraw()
		return
	_finish_turn(dice == 6)

func _finish_turn(extra: bool) -> void:
	rolled = false
	dice = 0
	if not extra:
		var turn_index := active_players.find(current_player)
		if turn_index < 0:
			turn_index = 0
		current_player = active_players[(turn_index + 1) % active_players.size()]
	message = "TAP ROLL DICE"
	queue_redraw()


func _reset_game() -> void:
	active_players = [0, 2] if player_count == 2 else ([0, 1, 2] if player_count == 3 else [0, 1, 2, 3])
	pieces.clear()
	for p in range(4):
		pieces.append([-1, -1, -1, -1])
	current_player = 0
	dice = 0
	rolled = false
	winner = -1
	selected_piece = -1
	message = "TAP ROLL DICE"
	queue_redraw()

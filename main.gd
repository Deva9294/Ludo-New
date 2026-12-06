extends Control

const COLORS := [Color("#e84b4b"), Color("#39a96b"), Color("#3d83e8"), Color("#f2c94c")]
const NAMES := ["RED", "GREEN", "BLUE", "YELLOW"]
const STARTS := [0, 13, 26, 39]

func _color_index(player: int) -> int:
 if player_count == 2:
  return [0, 2][player]
 return player
const SAFE := [0, 8, 13, 21, 26, 34, 39, 47]
const TRACK := [
 Vector2i(6,1),Vector2i(6,2),Vector2i(6,3),Vector2i(6,4),Vector2i(6,5),
 Vector2i(5,6),Vector2i(4,6),Vector2i(3,6),Vector2i(2,6),Vector2i(1,6),Vector2i(0,6),
 Vector2i(0,7),Vector2i(0,8),Vector2i(1,8),Vector2i(2,8),Vector2i(3,8),Vector2i(4,8),Vector2i(5,8),
 Vector2i(6,9),Vector2i(6,10),Vector2i(6,11),Vector2i(6,12),Vector2i(6,13),Vector2i(6,14),
 Vector2i(7,14),Vector2i(8,14),Vector2i(8,13),Vector2i(8,12),Vector2i(8,11),Vector2i(8,10),Vector2i(8,9),
 Vector2i(9,8),Vector2i(10,8),Vector2i(11,8),Vector2i(12,8),Vector2i(13,8),Vector2i(14,8),
 Vector2i(14,7),Vector2i(14,6),Vector2i(13,6),Vector2i(12,6),Vector2i(11,6),Vector2i(10,6),Vector2i(9,6),
 Vector2i(8,5),Vector2i(8,4),Vector2i(8,3),Vector2i(8,2),Vector2i(8,1),Vector2i(8,0),
 Vector2i(7,0),Vector2i(6,0)
]
const HOME_LANES := [
 [Vector2i(7,1),Vector2i(7,2),Vector2i(7,3),Vector2i(7,4),Vector2i(7,5),Vector2i(7,6)],
 [Vector2i(1,7),Vector2i(2,7),Vector2i(3,7),Vector2i(4,7),Vector2i(5,7),Vector2i(6,7)],
 [Vector2i(7,13),Vector2i(7,12),Vector2i(7,11),Vector2i(7,10),Vector2i(7,9),Vector2i(7,8)],
 [Vector2i(13,7),Vector2i(12,7),Vector2i(11,7),Vector2i(10,7),Vector2i(9,7),Vector2i(8,7)]
]

var screen := "splash"
var player_count := 4
var cpu_mode := false
var current_player := 0
var dice_value := 0
var can_roll := true
var selected_token := -1
var tokens: Array = []
var finished_players: Array[int] = []
var status_text := "Roll the dice to begin"
var board_rect := Rect2()
var cell_size := 0.0
var ui_layer: Control
var title_label: Label
var info_label: Label
var dice_button: Button
var roll_again := false

func _ready() -> void:
 randomize()
 get_viewport().size_changed.connect(queue_redraw)
 _show_splash()

func _clear_ui() -> void:
 for child in get_children():
  if child != self:
   child.queue_free()

func _show_splash() -> void:
 screen = "splash"
 _clear_ui()
 queue_redraw()
 var logo := TextureRect.new()
 logo.texture = load("res://assets/devacore-logo.svg")
 logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 logo.anchor_left = 0.12
 logo.anchor_right = 0.88
 logo.anchor_top = 0.25
 logo.anchor_bottom = 0.68
 add_child(logo)
 var sub := Label.new()
 sub.text = "PRESENTS"
 sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 sub.add_theme_font_size_override("font_size", 24)
 sub.add_theme_color_override("font_color", Color("#9ba7b8"))
 sub.anchor_left = 0.1
 sub.anchor_right = 0.9
 sub.anchor_top = 0.7
 sub.anchor_bottom = 0.76
 add_child(sub)
 await get_tree().create_timer(2.2).timeout
 if screen == "splash":
  _show_menu()

func _make_button(label: String, callback: Callable, parent: Control, height := 78) -> Button:
 var b := Button.new()
 b.text = label
 b.custom_minimum_size = Vector2(0, height)
 b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 b.add_theme_font_size_override("font_size", 25)
 b.add_theme_color_override("font_color", Color.WHITE)
 var normal := StyleBoxFlat.new()
 normal.bg_color = Color("#18243a")
 normal.border_color = Color("#344866")
 normal.set_border_width_all(2)
 normal.set_corner_radius_all(18)
 normal.content_margin_left = 18
 normal.content_margin_right = 18
 b.add_theme_stylebox_override("normal", normal)
 var hover := normal.duplicate()
 hover.bg_color = Color("#263b5b")
 b.add_theme_stylebox_override("hover", hover)
 b.pressed.connect(callback)
 parent.add_child(b)
 return b

func _make_menu_shell(heading: String) -> VBoxContainer:
 _clear_ui()
 var root := VBoxContainer.new()
 root.anchor_left = 0.09
 root.anchor_right = 0.91
 root.anchor_top = 0.12
 root.anchor_bottom = 0.9
 root.add_theme_constant_override("separation", 22)
 add_child(root)
 var h := Label.new()
 h.text = heading
 h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 h.add_theme_font_size_override("font_size", 46)
 h.add_theme_color_override("font_color", Color("#f5f7fb"))
 root.add_child(h)
 return root

func _show_menu() -> void:
 screen = "menu"
 queue_redraw()
 var root := _make_menu_shell("DEVA CORE LUDO")
 var brand := Label.new()
 brand.text = "A DEVA CORE STUDIO GAME"
 brand.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 brand.add_theme_font_size_override("font_size", 18)
 brand.add_theme_color_override("font_color", Color("#f2c94c"))
 root.add_child(brand)
 var spacer := Control.new()
 spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
 root.add_child(spacer)
 _make_button("PLAY OFFLINE", Callable(self, "_show_mode_menu"), root, 90)
 _make_button("HOW TO PLAY", Callable(self, "_show_help"), root)
 _make_button("SETTINGS", Callable(self, "_show_settings"), root)
 var footer := Label.new()
 footer.text = "NO INTERNET REQUIRED  •  PLAY ANYTIME"
 footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 footer.add_theme_font_size_override("font_size", 16)
 footer.add_theme_color_override("font_color", Color("#94a3b8"))
 root.add_child(footer)

func _show_mode_menu() -> void:
 screen = "mode"
 var root := _make_menu_shell("CHOOSE YOUR GAME")
 _make_button("2 PLAYERS • LOCAL", func(): _start_game(2, false), root)
 _make_button("3 PLAYERS • LOCAL", func(): _start_game(3, false), root)
 _make_button("4 PLAYERS • LOCAL", func(): _start_game(4, false), root)
 _make_button("1 PLAYER vs CPU", func(): _start_game(2, true), root)
 _make_button("BACK", Callable(self, "_show_menu"), root)

func _show_help() -> void:
 screen = "help"
 var root := _make_menu_shell("HOW TO PLAY")
 var lines := Label.new()
 lines.text = "Roll a 6 to bring a token out.\nMove tokens clockwise around the board.\nLand on an opponent to send them home.\nStar squares are safe zones.\nReach the centre with all 4 tokens to win.\nA 6 gives you another turn."
 lines.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 lines.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 lines.add_theme_font_size_override("font_size", 25)
 lines.add_theme_color_override("font_color", Color("#dbe4f0"))
 root.add_child(lines)
 _make_button("BACK", Callable(self, "_show_menu"), root)

func _show_settings() -> void:
 screen = "settings"
 var root := _make_menu_shell("SETTINGS")
 var note := Label.new()
 note.text = "Sound and vibration controls\nwill be available in the next update."
 note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 note.add_theme_font_size_override("font_size", 22)
 note.add_theme_color_override("font_color", Color("#cbd5e1"))
 root.add_child(note)
 _make_button("BACK", Callable(self, "_show_menu"), root)

func _start_game(count: int, versus_cpu: bool) -> void:
 player_count = count
 cpu_mode = versus_cpu
 current_player = 0
 dice_value = 0
 can_roll = true
 selected_token = -1
 finished_players.clear()
 tokens.clear()
 for p in range(player_count):
  tokens.append([-1, -1, -1, -1])
 screen = "game"
 _build_game_ui()
 queue_redraw()

func _build_game_ui() -> void:
 _clear_ui()
 var top := VBoxContainer.new()
 top.anchor_left = 0.04
 top.anchor_right = 0.96
 top.anchor_top = 0.025
 top.anchor_bottom = 0.17
 top.add_theme_constant_override("separation", 4)
 add_child(top)
 title_label = Label.new()
 title_label.text = "DEVA CORE LUDO"
 title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 title_label.add_theme_font_size_override("font_size", 30)
 top.add_child(title_label)
 info_label = Label.new()
 info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 info_label.add_theme_font_size_override("font_size", 20)
 info_label.add_theme_color_override("font_color", COLORS[_color_index(current_player)])
 top.add_child(info_label)
 var bottom := VBoxContainer.new()
 bottom.anchor_left = 0.08
 bottom.anchor_right = 0.92
 bottom.anchor_top = 0.83
 bottom.anchor_bottom = 0.98
 bottom.add_theme_constant_override("separation", 10)
 add_child(bottom)
 dice_button = _make_button("🎲  ROLL DICE", Callable(self, "_roll_dice"), bottom, 82)
 _make_button("PAUSE / MENU", Callable(self, "_show_menu"), bottom, 58)
 _update_game_labels()

func _update_game_labels() -> void:
 if not is_instance_valid(info_label):
  return
 var suffix := " • CPU" if cpu_mode and current_player == 1 else ""
 info_label.text = "%s PLAYER%s%s" % [NAMES[_color_index(current_player)], "S" if player_count > 2 else "", suffix]
 info_label.add_theme_color_override("font_color", COLORS[_color_index(current_player)])
 if is_instance_valid(dice_button):
  dice_button.disabled = not can_roll or (cpu_mode and current_player == 1)
  dice_button.text = "🎲  ROLL DICE" if can_roll else "SELECT A TOKEN"

func _roll_dice() -> void:
 if screen != "game" or not can_roll:
  return
 dice_value = randi_range(1, 6)
 can_roll = false
 selected_token = -1
 status_text = "%s rolled %d" % [NAMES[_color_index(current_player)], dice_value]
 _update_game_labels()
 queue_redraw()
 if cpu_mode and current_player == 1:
  await get_tree().create_timer(0.65).timeout
  _cpu_move()
 else:
  var movable := _get_movable_tokens(current_player)
  if movable.is_empty():
   await get_tree().create_timer(0.7).timeout
   _next_turn(dice_value == 6)
  elif movable.size() == 1:
   _move_token(movable[0])
  else:
   status_text = "Tap one of your highlighted tokens"\n   queue_redraw()

func _get_movable_tokens(player: int) -> Array[int]:
 var result: Array[int] = []
 for i in range(4):
  var progress: int = tokens[player][i]
  if progress == -1:
   if dice_value == 6:
    result.append(i)
  elif progress + dice_value <= 57:
   result.append(i)
 return result

func _cpu_move() -> void:
 var options := _get_movable_tokens(current_player)
 if options.is_empty():
  _next_turn(dice_value == 6)
 else:
  var choice := options[0]
  for idx in options:
   if tokens[current_player][idx] == -1:
    choice = idx
    break
  _move_token(choice)

func _move_token(token_index: int) -> void:
 var old: int = tokens[current_player][token_index]
 var next := 0 if old == -1 else old + dice_value
 if next > 57:
  _next_turn(dice_value == 6)
  return
 tokens[current_player][token_index] = next
 if next >= 0 and next < 52:
  var absolute: int = (STARTS[_color_index(current_player)] + next) % 52
  if not SAFE.has(absolute):
   for p in range(player_count):
    if p == current_player:
     continue
    for t in range(4):
     var enemy_progress: int = tokens[p][t]
     if enemy_progress >= 0 and enemy_progress < 52 and (STARTS[_color_index(p)] + enemy_progress) % 52 == absolute:
      tokens[p][t] = -1
      status_text = "Captured %s token!" % NAMES[_color_index(p)]
 if tokens[current_player].count(57) == 4:
  finished_players.append(current_player)
  status_text = "%s WINS!" % NAMES[_color_index(current_player)]
  _show_winner()
  return
 var extra := dice_value == 6
 _next_turn(extra)

func _next_turn(extra: bool) -> void:
 if not extra:
  current_player = (current_player + 1) % player_count
 dice_value = 0
 can_roll = true
 selected_token = -1
 _update_game_labels()
 queue_redraw()
 if cpu_mode and current_player == 1:
  await get_tree().create_timer(0.55).timeout
  _roll_dice()

func _show_winner() -> void:
 can_roll = false
 _update_game_labels()
 var overlay := ColorRect.new()
 overlay.color = Color(0.02, 0.04, 0.08, 0.92)
 overlay.anchor_right = 1
 overlay.anchor_bottom = 1
 add_child(overlay)
 var box := VBoxContainer.new()
 box.anchor_left = 0.12
 box.anchor_right = 0.88
 box.anchor_top = 0.34
 box.anchor_bottom = 0.68
 box.add_theme_constant_override("separation", 22)
 overlay.add_child(box)
 var win := Label.new()
 win.text = "🏆  %s WINS!" % NAMES[_color_index(current_player)]
 win.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 win.add_theme_font_size_override("font_size", 42)
 win.add_theme_color_override("font_color", COLORS[_color_index(current_player)])
 box.add_child(win)
 _make_button("PLAY AGAIN", func(): _start_game(player_count, cpu_mode), box)
 _make_button("MAIN MENU", Callable(self, "_show_menu"), box)

func _input(event: InputEvent) -> void:
 if screen != "game" or can_roll or (cpu_mode and current_player == 1):
  return
 if event is InputEventScreenTouch and event.pressed:
  _handle_board_tap(event.position)
 elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
  _handle_board_tap(event.position)

func _handle_board_tap(pos: Vector2) -> void:
 var options := _get_movable_tokens(current_player)
 for idx in options:
  var token_pos := _token_screen_position(current_player, idx)
  if token_pos.distance_to(pos) < cell_size * 0.52:
   _move_token(idx)
   return
 status_text = "Choose one of your available tokens"
 queue_redraw()

func _token_screen_position(player: int, token: int) -> Vector2:
 var progress: int = tokens[player][token]
 var grid: Vector2i
 if progress == -1:
  var yards := [[Vector2i(2,2),Vector2i(4,2),Vector2i(2,4),Vector2i(4,4)],
   [Vector2i(2,10),Vector2i(4,10),Vector2i(2,12),Vector2i(4,12)],
   [Vector2i(10,10),Vector2i(12,10),Vector2i(10,12),Vector2i(12,12)],
   [Vector2i(10,2),Vector2i(12,2),Vector2i(10,4),Vector2i(12,4)]]
  grid = yards[_color_index(player)][token]
 elif progress < 52:
  grid = TRACK[(STARTS[_color_index(player)] + progress) % 52]
 else:
  grid = HOME_LANES[_color_index(player)][progress - 52]
 return board_rect.position + Vector2((grid.x + 0.5) * cell_size, (grid.y + 0.5) * cell_size)

func _draw() -> void:
 draw_rect(Rect2(Vector2.ZERO, size), Color("#090f1c"))
 if screen != "game":
  return
 var board_size: float = min(size.x * 0.94, size.y * 0.62)
 cell_size = board_size / 15.0
 board_rect = Rect2(Vector2((size.x - board_size) / 2.0, size.y * 0.19), Vector2(board_size, board_size))
 _draw_board()
 _draw_tokens()
 if status_text != "":
  draw_string(ThemeDB.fallback_font, Vector2(size.x * 0.08, board_rect.end.y + 35), status_text, HORIZONTAL_ALIGNMENT_CENTER, size.x * 0.84, 18, Color("#dbe4f0"))

func _draw_board() -> void:
 draw_rect(board_rect, Color("#f7f8fb"))
 var base_cells := [
  Rect2(0,0,6,6),Rect2(0,9,6,6),Rect2(9,9,6,6),Rect2(9,0,6,6)
 ]
 for p in range(4):
  var r: Rect2 = base_cells[p]
  var base := Rect2(board_rect.position + Vector2(r.position.x, r.position.y) * cell_size, r.size * cell_size)
  draw_rect(base, COLORS[p].darkened(0.08))
  draw_rect(base.grow(-cell_size * 0.7), Color("#f7f8fb"))
 for cell in TRACK:
  var rect := Rect2(board_rect.position + Vector2(cell) * cell_size, Vector2.ONE * cell_size)
  draw_rect(rect, Color("#ffffff"))
  draw_rect(rect, Color("#aab4c3"), false, 2)
 for p in range(4):
  for cell in HOME_LANES[p]:
   var rect := Rect2(board_rect.position + Vector2(cell) * cell_size, Vector2.ONE * cell_size)
   draw_rect(rect, COLORS[p].lightened(0.2))
   draw_rect(rect, Color("#ffffff"), false, 2)
 for idx in SAFE:
  var cell: Vector2i = TRACK[idx]
  var center := board_rect.position + (Vector2(cell) + Vector2(0.5,0.5)) * cell_size
  draw_circle(center, cell_size * 0.19, Color("#f2c94c"))
 var center_rect := Rect2(board_rect.position + Vector2(6,6) * cell_size, Vector2(3,3) * cell_size)
 draw_rect(center_rect, Color("#f2f4f8"))
 var c := center_rect.get_center()
 draw_colored_polygon(PackedVector2Array([center_rect.position, Vector2(center_rect.end.x,center_rect.position.y), c]), COLORS[3])
 draw_colored_polygon(PackedVector2Array([Vector2(center_rect.position.x,center_rect.end.y),center_rect.end,c]), COLORS[1])
 draw_colored_polygon(PackedVector2Array([center_rect.position,Vector2(center_rect.position.x,center_rect.end.y),c]), COLORS[0])
 draw_colored_polygon(PackedVector2Array([Vector2(center_rect.end.x,center_rect.position.y),center_rect.end,c]), COLORS[2])
 draw_rect(board_rect, Color("#d7deea"), false, 5)

func _draw_tokens() -> void:
 for p in range(player_count):
  for t in range(4):
   var pos := _token_screen_position(p, t)
   var movable := not can_roll and p == current_player and _get_movable_tokens(p).has(t)
   draw_circle(pos + Vector2(0, 5), cell_size * 0.34, Color(0,0,0,0.25))
   draw_circle(pos, cell_size * 0.31, COLORS[_color_index(p)].lightened(0.15))
   draw_circle(pos, cell_size * 0.24, COLORS[_color_index(p)])
   draw_circle(pos - Vector2(cell_size*0.07,cell_size*0.08), cell_size * 0.07, Color("#ffffff"))
   if movable:
    draw_arc(pos, cell_size * 0.42, 0, TAU, 48, Color("#ffffff"), 4.0, true)

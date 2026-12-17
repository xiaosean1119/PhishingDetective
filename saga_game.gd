extends Control
var sfx_player: AudioStreamPlayer
var sfx_streams: Dictionary = {}
var match_player: AudioStreamPlayer
var music_player: AudioStreamPlayer

## Phishing Saga: standalone Godot 4 match-three investigation game.
## Attach this script to the root Control of saga_game.tscn.

const BOARD_SIZE := 7
const BLOCKED_TILE := -2
const EMPTY_TILE := -1
const SPECIAL_NONE := 0
const SPECIAL_CLEAR_ROW := 1
const SPECIAL_CLEAR_COLUMN := 2
const SPECIAL_FIREWALL := 3
const TILE_NAMES := ["MAIL", "LOCK", "LINK", "SMS", "SAFE"]
const TILE_CARD_COLORS: Array[Color] = [
	Color("#d8f4ff"), Color("#e8ddff"), Color("#d4f6ee"),
	Color("#ffedc8"), Color("#e0f3d1")
]
const TILE_TEXTURES := [
	preload("res://assets/tiles/mail.svg"),
	preload("res://assets/tiles/lock.svg"),
	preload("res://assets/tiles/link.svg"),
	preload("res://assets/tiles/sms.svg"),
	preload("res://assets/tiles/safe.svg")
]
const UI_CASE_ICON: Texture2D = preload("res://assets/ui/case_file.svg")
const UI_LOCK_ICON: Texture2D = preload("res://assets/ui/lock.svg")
const UI_TROPHY_ICON: Texture2D = preload("res://assets/ui/trophy.svg")
const UI_STAR_FILLED: Texture2D = preload("res://assets/ui/star_filled.svg")
const UI_STAR_OUTLINE: Texture2D = preload("res://assets/ui/star_outline.svg")
const BRAND_MARK: Texture2D = preload("res://assets/ui/phishing_saga_mark.svg")
const GAME_BACKGROUND: Texture2D = preload("res://assets/cyber_campus_bg_bright.png")
const MATCH_PARTICLE_COLORS := [
	Color("#73e7ff"), Color("#b8a0ff"), Color("#9df5dc"),
	Color("#ffd07a"), Color("#7ce8c6")
]
const LEVEL_LAYOUTS := [
	[".......", ".......", ".......", ".......", ".......", ".......", "......."],
	[".......", "..#.#..", "..#.#..", ".......", "#.....#", ".#...#.", "......."],
	["..###..", ".#####.", ".......", ".......", ".......", ".#####.", "..###.."],
	[".......", ".#...#.", ".......", "...#...", ".......", ".#...#.", "......."],
	["##...##", "#.....#", "...#...", ".......", "...#...", "#.....#", "##...##"],
	[".......", ".#...#.", "..#.#..", ".......", "..#.#..", ".#...#.", "......."],
	["..#.#..", "..#.#..", ".......", "##...##", ".......", "..#.#..", "..#.#.."],
	[".......", "#.....#", "#.....#", "...#...", "#.....#", "#.....#", "......."],
	[".#...#.", ".......", "..###..", ".......", "..###..", ".......", ".#...#."]
]
const LEVEL_PUZZLE_TYPES := [
	"Classic Full Board", "Split-Lane Blockers", "Diamond Board",
	"Cross Barrier", "Corner Gate Maze", "Zigzag Barriers",
	"Narrow Channels", "Edge and Center Gates", "Twin Barrier Rows"
]
const LEVELS := [
	{"title":"Fake Bank Alert", "target":4000, "moves":15, "type":"Email", "sender":"security@paypa1-support.example", "subject":"Urgent: Your account has been locked!", "body":"We detected an unusual sign-in. Verify your identity within 24 hours or your account will be suspended.", "url":"http://short.example/p/8k2", "phishing":true, "clues":["The sender domain uses the number 1 to imitate the letter l.", "A short-looking link hides its full destination.", "The threat of account suspension creates urgency."]},
	{"title":"Suspicious Parcel Text", "target":5000, "moves":16, "type":"SMS", "sender":"+60 11-2345 6789", "subject":"Parcel delivery problem", "body":"Your parcel cannot be delivered because the address is incomplete. Update your address and pay a small redelivery fee.", "url":"http://parcel-service-notice.example/address", "phishing":true, "clues":["Official notices rarely come from an unknown personal number.", "This is not the parcel service's official domain.", "A small fee may be bait to steal payment details."]},
	{"title":"Company Bonus Notice", "target":6000, "moves":17, "type":"Email", "sender":"hr-desk@company.example", "subject":"2026 Performance Bonus Notice", "body":"The annual bonus plan is available on the company intranet. You do not need to reply with a password or verification code.", "url":"https://intranet.company.example/hr/bonus-2026", "phishing":false, "clues":["The sender uses the company's official domain.", "The link points to the company's internal HTTPS site.", "The message does not ask for a password or urgent payment."]},
	{"title":"Fake System Administrator", "target":7000, "moves":18, "type":"Email", "sender":"admin-update@mail-security-check.example", "subject":"Mailbox full: action required now!", "body":"Your mailbox is 99% full. Click the link and enter your current password and phone verification code to increase storage.", "url":"http://mail-security-check.example/login.php", "phishing":true, "clues":["An external domain is impersonating a system administrator.", "Legitimate IT staff will not ask for your password or 2FA code.", "The website uses unencrypted HTTP."]},
	{"title":"Campus Scholarship Notice", "target":8000, "moves":19, "type":"SMS", "sender":"STUDENT-AWARD", "subject":"Scholarship application update", "body":"Sign in to the university's official student portal to check your scholarship status. Contact Student Affairs if you need help.", "url":"https://portal.university.example/student", "phishing":false, "clues":["The message directs you to open the familiar official portal yourself.", "It does not ask you to send a password or code by text.", "There is no unusual payment request or threat."]},
	{"title":"Fake Cloud File Share", "target":9000, "moves":20, "type":"Email", "sender":"share-notice@cloud-docs-alert.example", "subject":"A board document was shared with you", "body":"The file will be deleted in one hour. Re-enter your email password on the sign-in page to view this confidential document.", "url":"http://cloud-docs-alert.example/view", "phishing":true, "clues":["The sender domain is not a familiar cloud provider's official domain.", "The message pressures you to click by threatening file deletion.", "It asks for your email password on an unfamiliar page."]},
	{"title":"Library Loan Reminder", "target":10000, "moves":21, "type":"Email", "sender":"library@university.example", "subject":"Library loan due date reminder", "body":"Your borrowed book is due next week. You can renew it during your next library visit. This email does not ask for account details.", "url":"No link", "phishing":false, "clues":["The sender address matches the university domain.", "This is a routine service notice with no pressure to act.", "It does not request sensitive information or payment."]},
	{"title":"Fake Campus Account Verification", "target":11000, "moves":22, "type":"SMS", "sender":"+60 11-2345 6789", "subject":"Your campus account will be disabled", "body":"We detected unusual activity. Open this link now to verify your account or it will be disabled today.", "url":"http://university-verify-login.example", "phishing":true, "clues":["An unknown personal number is sending an account security warning.", "The domain is not the university's official student portal.", "The threat of account closure pressures you to open the link."]},
	{"title":"Final Challenge: Fake Refund", "target":12000, "moves":30, "type":"Email", "sender":"finance-refund@university-billing.example", "subject":"Your tuition refund is ready", "body":"A refund is waiting for you. Before noon today, use this link to enter your bank details, portal password, and one-time verification code.", "url":"http://university-billing.example/refund", "phishing":true, "clues":["The refund notice uses a domain that is not the university's official domain.", "It asks for bank details, a password, and a verification code.", "The deadline creates urgency, and the link is not the official portal."]}
]
const SEQUENTIAL_UNLOCK_VERSION := 1
const LEVEL_OBJECTIVES: Array[Dictionary] = [
	{"type":"score"},
	{"type":"collect", "kind":3, "target":8},
	{"type":"special", "target":1},
	{"type":"collect", "kind":1, "target":8},
	{"type":"collect", "kind":4, "target":9},
	{"type":"special", "target":1},
	{"type":"collect", "kind":2, "target":10},
	{"type":"collect", "kind":0, "target":10},
	{"type":"special", "target":2}
]

var unlocked_level := 1
var best_stars: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0, 0]
var level_index := 0
var board: Array = []
var specials: Array = []
var pending_firewall_kind := -1
var pending_firewall_cells: Array[Vector2i] = []
var pending_power_combo := false
var pending_power_combo_cells: Array[Vector2i] = []
var score := 0
var moves_left := 0
var objective_progress := 0
var discovered: Array[int] = []
var selected := Vector2i(-1, -1)
var hinted_cells: Array[Vector2i] = []
var first_move_tutorial_done := false
var music_enabled := true
var sfx_enabled := true
var busy := false
var screen: VBoxContainer
var background_art: TextureRect
var transition_wash: ColorRect
var transition_sparkles: Array[Label] = []
var transition_tween: Tween
var playful_font: SystemFont
var header_title: Label
var header_back: Button
var music_button: Button
var sfx_button: Button
var score_label: Label
var objective_label: Label
var objective_icon: TextureRect
var moves_label: Label
var progress_bar: ProgressBar
var verdict_button: Button
var clue_box: VBoxContainer
var grid_box: GridContainer
var message_label: Label
var tile_icons: Array[TextureRect] = []
var tile_labels: Array[Label] = []
var board_overlay: Control
var verdict_buttons: HBoxContainer
var result_text: Label
var explanation_panel: PanelContainer
var explanation_label: Label
var star_labels: Array[Label] = []
var level_buttons: Array[Button] = []
var tile_buttons: Array[Button] = []
var drag_start := Vector2i(-1, -1)

func _ready() -> void:
	randomize()
	_load_progress()
	_build_shell()
	_setup_audio()
	_show_map()
	
func _setup_audio() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.name = "BackgroundMusic"

	var music_stream: AudioStreamOggVorbis = load("res://assets/audio/puzzle_theme.ogg") as AudioStreamOggVorbis
	if music_stream == null:
		print("ERROR: puzzle_theme.ogg could not be loaded")
	else:
		music_stream.loop = true
		music_player.stream = music_stream
		music_player.volume_db = -12.0
		music_player.stream_paused = not music_enabled
		music_player.bus = "Master"
		add_child(music_player)
		music_player.play()
		print("Music playing: ", music_player.playing)
		print("Music length: ", music_stream.get_length())

	sfx_player = AudioStreamPlayer.new()
	sfx_player.name = "GameSoundEffects"
	sfx_player.volume_db = -5.0 if sfx_enabled else -80.0
	add_child(sfx_player)
	sfx_streams["click"] = load("res://assets/audio/ui_tap.wav")
	sfx_streams["swap"] = load("res://assets/audio/tile_swap.wav")
	sfx_streams["match"] = load("res://assets/audio/tile_match.wav")
	sfx_streams["complete"] = load("res://assets/audio/level_complete.wav")

	match_player = AudioStreamPlayer.new()
	match_player.name = "MatchSound"
	match_player.volume_db = -5.0 if sfx_enabled else -80.0
	add_child(match_player)

func _load_progress() -> void:
	var config := ConfigFile.new()
	if config.load("user://progress.cfg") != OK:
		return
	var unlock_version := int(config.get_value("progress", "unlock_mode_version", 0))
	if unlock_version < SEQUENTIAL_UNLOCK_VERSION:
		unlocked_level = 1
		config.set_value("progress", "unlocked_level", unlocked_level)
		config.set_value("progress", "unlock_mode_version", SEQUENTIAL_UNLOCK_VERSION)
		var migration_error: Error = config.save("user://progress.cfg")
		if migration_error != OK:
			push_warning("Could not reset saved level unlock progress: %s" % error_string(migration_error))
	else:
		unlocked_level = clampi(int(config.get_value("progress", "unlocked_level", 1)), 1, LEVELS.size())
	var saved_stars: Variant = config.get_value("progress", "best_stars", [])
	if saved_stars is Array:
		for i in range(mini(best_stars.size(), saved_stars.size())):
			best_stars[i] = clampi(int(saved_stars[i]), 0, 3)
	music_enabled = bool(config.get_value("audio", "music_enabled", true))
	sfx_enabled = bool(config.get_value("audio", "sfx_enabled", true))

func _save_progress() -> void:
	var config := ConfigFile.new()
	config.set_value("progress", "unlocked_level", unlocked_level)
	config.set_value("progress", "unlock_mode_version", SEQUENTIAL_UNLOCK_VERSION)
	config.set_value("progress", "best_stars", best_stars)
	config.set_value("audio", "music_enabled", music_enabled)
	config.set_value("audio", "sfx_enabled", sfx_enabled)
	var error: Error = config.save("user://progress.cfg")
	if error != OK:
		push_warning("Could not save game progress: %s" % error_string(error))

func _set_music_enabled(enabled: bool) -> void:
	music_enabled = enabled
	if is_instance_valid(music_player):
		music_player.stream_paused = not enabled
	_update_audio_buttons()
	_save_progress()

func _set_sfx_enabled(enabled: bool) -> void:
	sfx_enabled = enabled
	if is_instance_valid(sfx_player):
		sfx_player.volume_db = -5.0 if enabled else -80.0
		if not enabled:
			sfx_player.stop()
	if is_instance_valid(match_player):
		match_player.volume_db = -5.0 if enabled else -80.0
		if not enabled:
			match_player.stop()
	_update_audio_buttons()
	_save_progress()

func _update_audio_buttons() -> void:
	if is_instance_valid(music_button):
		music_button.text = "♫ ON" if music_enabled else "♫ OFF"
		music_button.tooltip_text = "Background music: %s" % ("on" if music_enabled else "off")
	if is_instance_valid(sfx_button):
		sfx_button.text = "SFX ON" if sfx_enabled else "SFX OFF"
		sfx_button.tooltip_text = "Sound effects: %s" % ("on" if sfx_enabled else "off")

func _play_sfx(sound_name: String) -> void:
	if not sfx_enabled:
		return
	if not sfx_streams.has(sound_name):
		print("ERROR: sound not found: ", sound_name)
		return

	var player: AudioStreamPlayer = sfx_player
	if sound_name == "match":
		player = match_player

	if player == null:
		print("ERROR: audio player is missing")
		return

	player.stream = sfx_streams[sound_name]
	player.play()
func _build_shell() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var game_theme := Theme.new()
	var ui_font := SystemFont.new()
	ui_font.font_names = PackedStringArray(["Bahnschrift", "Segoe UI"])
	ui_font.allow_system_fallback = true
	game_theme.default_font = ui_font
	game_theme.default_font_size = 18
	theme = game_theme
	playful_font = SystemFont.new()
	playful_font.font_names = PackedStringArray(["Forte", "Cooper Black", "Segoe Print"])
	playful_font.allow_system_fallback = true
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color("#f9e7f1")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	background_art = TextureRect.new()
	background_art.name = "CyberCampusBackground"
	background_art.texture = GAME_BACKGROUND
	background_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background_art.modulate = Color(1.0, 0.88, 0.95, 1.0)
	background_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background_art)
	var tint := ColorRect.new()
	tint.color = Color(0.96, 0.48, 0.70, 0.14)
	tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tint)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 30)
	margin.add_theme_constant_override("margin_right", 30)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 22)
	add_child(margin)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 16)
	margin.add_child(outer)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 18)
	outer.add_child(top)
	var brand_mark := TextureRect.new()
	brand_mark.name = "PhishingSagaBrandMark"
	brand_mark.texture = BRAND_MARK
	brand_mark.custom_minimum_size = Vector2(46, 46)
	brand_mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	brand_mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	brand_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(brand_mark)
	header_title = Label.new()
	header_title.text = "PHISHING SAGA"
	header_title.add_theme_font_size_override("font_size", 30)
	header_title.add_theme_font_override("font", playful_font)
	header_title.add_theme_color_override("font_color", Color("#6f3159"))
	header_title.add_theme_color_override("font_shadow_color", Color(1.0, 0.91, 0.96, 0.88))
	header_title.add_theme_constant_override("shadow_offset_x", 2)
	header_title.add_theme_constant_override("shadow_offset_y", 2)
	header_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(header_title)
	music_button = Button.new()
	music_button.toggle_mode = true
	music_button.button_pressed = music_enabled
	music_button.custom_minimum_size = Vector2(82, 42)
	music_button.add_theme_font_size_override("font_size", 14)
	_style_button(music_button, Color("#7ed9c6"))
	music_button.toggled.connect(_set_music_enabled)
	top.add_child(music_button)
	sfx_button = Button.new()
	sfx_button.toggle_mode = true
	sfx_button.button_pressed = sfx_enabled
	sfx_button.custom_minimum_size = Vector2(72, 42)
	sfx_button.add_theme_font_size_override("font_size", 14)
	_style_button(sfx_button, Color("#efb98a"))
	sfx_button.toggled.connect(_set_sfx_enabled)
	top.add_child(sfx_button)
	_update_audio_buttons()
	header_back = Button.new()
	header_back.text = "Level Map"
	header_back.add_theme_font_size_override("font_size", 18)
	_style_button(header_back, Color("#ffe5f2"))
	header_back.pressed.connect(_show_map)
	top.add_child(header_back)
	var divider := HSeparator.new()
	divider.add_theme_color_override("separator", Color(0.86, 0.32, 0.61, 0.48))
	outer.add_child(divider)
	screen = VBoxContainer.new()
	screen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	screen.add_theme_constant_override("separation", 16)
	outer.add_child(screen)
	var transition_layer := CanvasLayer.new()
	transition_layer.layer = 100
	add_child(transition_layer)
	transition_wash = ColorRect.new()
	transition_wash.color = Color("#f18abc")
	transition_wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	transition_wash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	transition_wash.visible = false
	transition_layer.add_child(transition_wash)
	for i in range(3):
		var sparkle := Label.new()
		sparkle.text = "✦"
		sparkle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sparkle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		sparkle.add_theme_font_size_override("font_size", [42, 30, 36][i])
		sparkle.add_theme_color_override("font_color", Color("#fff9df"))
		sparkle.add_theme_color_override("font_shadow_color", Color("#c84691"))
		sparkle.add_theme_constant_override("shadow_offset_x", 2)
		sparkle.add_theme_constant_override("shadow_offset_y", 2)
		sparkle.size = Vector2(64, 64)
		sparkle.pivot_offset = Vector2(32, 32)
		sparkle.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sparkle.visible = false
		transition_layer.add_child(sparkle)
		transition_sparkles.append(sparkle)

func _clear_screen() -> void:
	for child in screen.get_children():
		screen.remove_child(child)
		child.queue_free()
	header_back.visible = false
	_play_screen_transition()

func _play_screen_transition() -> void:
	if transition_wash == null:
		return
	if transition_tween != null and transition_tween.is_running():
		transition_tween.kill()
	var viewport_size := get_viewport_rect().size
	transition_wash.visible = true
	transition_wash.modulate.a = 0.86
	var sparkle_positions: Array[Vector2] = [
		Vector2(viewport_size.x * 0.24, viewport_size.y * 0.38),
		Vector2(viewport_size.x * 0.76, viewport_size.y * 0.43),
		Vector2(viewport_size.x * 0.50, viewport_size.y * 0.68)
	]
	for i in range(transition_sparkles.size()):
		var sparkle: Label = transition_sparkles[i]
		sparkle.position = sparkle_positions[i] - sparkle.size * 0.5
		sparkle.scale = Vector2(0.25, 0.25)
		sparkle.modulate.a = 1.0
		sparkle.visible = true
	transition_tween = create_tween().set_parallel(true)
	transition_tween.tween_property(transition_wash, "modulate:a", 0.0, 0.38).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	for sparkle in transition_sparkles:
		transition_tween.tween_property(sparkle, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		transition_tween.tween_property(sparkle, "modulate:a", 0.0, 0.32).set_delay(0.06).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	transition_tween.chain().tween_callback(_finish_screen_transition)

func _finish_screen_transition() -> void:
	transition_wash.visible = false
	for sparkle in transition_sparkles:
		sparkle.visible = false

func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1.0, 0.92, 0.97, 0.96)
	style.border_color = Color("#ed79b7")
	style.set_border_width_all(2)
	style.set_corner_radius_all(22)
	style.set_content_margin_all(20)
	style.shadow_color = Color(0.56, 0.16, 0.39, 0.35)
	style.shadow_size = 12
	style.shadow_offset = Vector2(0, 5)
	return style

func _style_button(button: Button, accent: Color) -> void:
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#ed67ad")
	normal.border_color = accent.lightened(0.08)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(18)
	normal.set_content_margin_all(10)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#fb8dc3")
	hover.border_color = accent.lightened(0.1)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("#d84a97")
	pressed.border_color = accent
	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color("#eed9e5")
	disabled.border_color = Color("#d8afc5")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_color_override("font_color", Color("#eaf7ff"))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color.WHITE)
	button.add_theme_color_override("font_disabled_color", Color("#a27b91"))
	button.pressed.connect(_play_sfx.bind("click"))

func _style_glossy_button(button: Button) -> void:
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.add_theme_font_size_override("font_size", 23)
	button.add_theme_font_override("font", playful_font)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color("#ffe8f6"))
	button.add_theme_color_override("font_shadow_color", Color("#80104c"))
	button.add_theme_constant_override("shadow_offset_x", 1)
	button.add_theme_constant_override("shadow_offset_y", 2)
	var glossy_texture := load("res://assets/ui/glossy_pink_button.svg") as Texture2D
	if glossy_texture == null:
		_style_button(button, Color("#e83e9b"))
		return
	var normal := StyleBoxTexture.new()
	normal.texture = glossy_texture
	normal.texture_margin_left = 42.0
	normal.texture_margin_right = 42.0
	normal.texture_margin_top = 32.0
	normal.texture_margin_bottom = 32.0
	normal.set_content_margin_all(20.0)
	var hover := normal.duplicate() as StyleBoxTexture
	hover.modulate_color = Color("#ffe6f5")
	var pressed := normal.duplicate() as StyleBoxTexture
	pressed.modulate_color = Color("#db8dbb")
	var disabled := normal.duplicate() as StyleBoxTexture
	disabled.modulate_color = Color("#87909e")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("disabled", disabled)
	button.pressed.connect(_play_sfx.bind("click"))

func _show_map() -> void:
	busy = false
	_clear_screen()
	background_art.texture = load("res://assets/level_map_bg.png") as Texture2D
	background_art.modulate = Color(1.0, 0.86, 0.94, 1.0)
	header_title.text = "PHISHING SAGA  ·  Match clues. Stop the threat."
	var intro := _label("CASE ARCHIVE", 30, Color("#63304e"))
	intro.add_theme_font_override("font", playful_font)
	intro.add_theme_font_size_override("font_size", 34)
	intro.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	screen.add_child(intro)
	var desc := _label("Follow the campus trail. Each case reveals a new clue.", 19, Color("#6d4560"))
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	screen.add_child(desc)
	var archive_badge := CenterContainer.new()
	archive_badge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	archive_badge.add_child(_make_info_badge("✦  9 CASES  ·  CAMPUS INVESTIGATION  ✦", Color("#d94d9a")))
	screen.add_child(archive_badge)
	var route_area := Control.new()
	route_area.name = "LevelAdventureMap"
	route_area.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	route_area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	route_area.custom_minimum_size.y = 400
	route_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(route_area)
	var route_line := Line2D.new()
	route_line.width = 10.0
	route_line.default_color = Color("#df83ba")
	route_line.antialiased = true
	route_line.z_index = 0
	route_area.add_child(route_line)
	var anchors: Array[Vector2] = [
		Vector2(0.15, 0.78), Vector2(0.50, 0.78), Vector2(0.85, 0.78),
		Vector2(0.85, 0.50), Vector2(0.50, 0.50), Vector2(0.15, 0.50),
		Vector2(0.15, 0.20), Vector2(0.50, 0.20), Vector2(0.85, 0.20)
	]
	var map_node_buttons: Array[Button] = []
	var map_node_labels: Array[Control] = []
	level_buttons.clear()
	for i in range(LEVELS.size()):
		var data: Dictionary = LEVELS[i]
		var is_unlocked: bool = i + 1 <= unlocked_level
		var is_current: bool = i + 1 == unlocked_level
		var node_color := Color("#ffcf62") if is_current else (Color("#d94d9a") if best_stars[i] > 0 else (Color("#f49ac4") if is_unlocked else Color("#d2bdcb")))
		var case_button := _make_map_node(i, is_unlocked, is_current, node_color)
		case_button.pressed.connect(_show_case_brief.bind(i))
		route_area.add_child(case_button)
		if is_current:
			var pulse := case_button.create_tween().set_loops()
			pulse.tween_property(case_button, "scale", Vector2(1.055, 1.055), 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			pulse.tween_property(case_button, "scale", Vector2.ONE, 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		map_node_buttons.append(case_button)
		level_buttons.append(case_button)
		var title_card := _make_map_title_card(i, data, is_unlocked)
		route_area.add_child(title_card)
		map_node_labels.append(title_card)
	var route_layout := Callable(self, "_layout_level_map").bind(route_area, anchors, route_line, map_node_buttons, map_node_labels)
	route_area.resized.connect(route_layout)
	call_deferred("_layout_level_map", route_area, anchors, route_line, map_node_buttons, map_node_labels)

func _make_map_node(index: int, is_unlocked: bool, is_current: bool, accent: Color) -> Button:
	var button := Button.new()
	button.name = "CaseNode%02d" % (index + 1)
	button.custom_minimum_size = Vector2(70, 70)
	button.size = Vector2(70, 70)
	button.focus_mode = Control.FOCUS_NONE
	button.text = ""
	button.pivot_offset = Vector2(35, 35)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#f2b942") if is_current else (Color("#d94d9a") if best_stars[index] > 0 else (Color("#f49ac4") if is_unlocked else Color("#ded1dc")))
	normal.border_color = Color("#fff4c4") if is_current else (Color("#fff5fa") if is_unlocked else Color("#f7edf4"))
	normal.set_border_width_all(4)
	normal.set_corner_radius_all(38)
	normal.shadow_color = Color(accent.r, accent.g, accent.b, 0.55)
	normal.shadow_size = 11 if is_current else 7
	normal.shadow_offset = Vector2(0, 4)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = normal.bg_color.lightened(0.12)
	hover.shadow_size = 14
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = normal.bg_color.darkened(0.12)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("disabled", normal)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.disabled = not is_unlocked
	button.pressed.connect(_play_sfx.bind("click"))
	if is_unlocked:
		var number := _label("%02d" % (index + 1), 25, Color("#4c3516") if is_current else (Color.WHITE if best_stars[index] > 0 else Color("#7a315d")))
		number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		number.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		button.add_child(number)
	else:
		var lock := _ui_icon(UI_LOCK_ICON, Vector2(33, 33), Color("#8a6680"))
		var lock_center := CenterContainer.new()
		lock_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		lock_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lock_center.add_child(lock)
		button.add_child(lock_center)
	return button

func _make_map_title_card(index: int, data: Dictionary, is_unlocked: bool) -> PanelContainer:
	var card := PanelContainer.new()
	card.name = "CaseInfo%02d" % (index + 1)
	card.custom_minimum_size = Vector2(230, 46)
	card.size = Vector2(230, 46)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1.0, 0.92, 0.97, 0.94) if is_unlocked else Color(0.96, 0.91, 0.95, 0.88)
	style.border_color = Color(0.88, 0.38, 0.66, 0.8) if is_unlocked else Color(0.72, 0.59, 0.69, 0.55)
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	style.set_content_margin_all(5)
	card.add_theme_stylebox_override("panel", style)
	var content := VBoxContainer.new()
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 0)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(content)
	var title := _label(str(data.title), 14, Color("#582d49") if is_unlocked else Color("#927e8d"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.clip_text = true
	content.add_child(title)
	var details := HBoxContainer.new()
	details.alignment = BoxContainer.ALIGNMENT_CENTER
	details.add_theme_constant_override("separation", 3)
	details.mouse_filter = Control.MOUSE_FILTER_IGNORE
	details.add_child(_ui_icon(UI_TROPHY_ICON, Vector2(13, 13), Color("#cf8a2e") if is_unlocked else Color("#9a8695")))
	details.add_child(_label("%d" % int(data.target), 12, Color("#895a78") if is_unlocked else Color("#8e7d8a")))
	for star_index in range(3):
		var earned: bool = star_index < best_stars[index]
		var star_tint := Color.WHITE if earned else (Color("#b17898") if is_unlocked else Color("#ad9aa8"))
		details.add_child(_ui_icon(UI_STAR_FILLED if earned else UI_STAR_OUTLINE, Vector2(13, 13), star_tint))
	content.add_child(details)
	return card

func _layout_level_map(route_area: Control, anchors: Array[Vector2], route_line: Line2D, node_buttons: Array[Button], node_labels: Array[Control]) -> void:
	if route_area.size.x <= 0.0 or route_area.size.y <= 0.0:
		return
	var centers := PackedVector2Array()
	for anchor in anchors:
		centers.append(Vector2(anchor.x * route_area.size.x, anchor.y * route_area.size.y))
	var route_points := _smooth_map_path(centers)
	route_line.points = route_points
	for i in range(node_buttons.size()):
		var node: Button = node_buttons[i]
		node.position = centers[i] - node.size * 0.5
		var title_card: Control = node_labels[i]
		title_card.position = centers[i] + Vector2(-title_card.size.x * 0.5, 36)
func _smooth_map_path(points: PackedVector2Array) -> PackedVector2Array:
	var smooth := PackedVector2Array()
	if points.size() < 2:
		return points
	for segment in range(points.size() - 1):
		var p0: Vector2 = points[maxi(segment - 1, 0)]
		var p1: Vector2 = points[segment]
		var p2: Vector2 = points[segment + 1]
		var p3: Vector2 = points[mini(segment + 2, points.size() - 1)]
		for step in range(10):
			var t: float = float(step) / 10.0
			var t2: float = t * t
			var t3: float = t2 * t
			var point: Vector2 = 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)
			smooth.append(point)
	smooth.append(points[points.size() - 1])
	return smooth

func _show_case_brief(index: int) -> void:
	level_index = index
	_clear_screen()
	background_art.texture = GAME_BACKGROUND
	background_art.modulate = Color(0.53, 0.38, 0.52, 1.0)
	header_back.visible = false
	header_title.text = "PHISHING SAGA"
	var data: Dictionary = LEVELS[index]
	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	screen.add_child(center)
	var content := VBoxContainer.new()
	content.custom_minimum_size.x = 860
	content.add_theme_constant_override("separation", 0)
	center.add_child(content)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(860, 430)
	var frame_style := StyleBoxFlat.new()
	frame_style.bg_color = Color("#e850ac")
	frame_style.border_color = Color("#ffd4ed")
	frame_style.set_border_width_all(4)
	frame_style.set_corner_radius_all(30)
	frame_style.set_content_margin_all(10)
	frame_style.shadow_color = Color(0.31, 0.06, 0.24, 0.58)
	frame_style.shadow_size = 20
	frame_style.shadow_offset = Vector2(0, 9)
	panel.add_theme_stylebox_override("panel", frame_style)
	content.add_child(panel)
	var inner_panel := PanelContainer.new()
	var inner_style := StyleBoxFlat.new()
	inner_style.bg_color = Color("#fff0f8")
	inner_style.border_color = Color.WHITE
	inner_style.set_border_width_all(3)
	inner_style.set_corner_radius_all(23)
	inner_style.set_content_margin_all(22)
	inner_panel.add_theme_stylebox_override("panel", inner_style)
	panel.add_child(inner_panel)
	var details := VBoxContainer.new()
	details.add_theme_constant_override("separation", 9)
	inner_panel.add_child(details)
	var case_heading := HBoxContainer.new()
	case_heading.add_theme_constant_override("separation", 10)
	case_heading.add_child(_ui_icon(UI_CASE_ICON, Vector2(38, 38), Color("#dc398f")))
	var title_stack := VBoxContainer.new()
	title_stack.add_theme_constant_override("separation", 0)
	title_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_stack.add_child(_label("CASE %02d" % (index + 1), 14, Color("#b52877")))
	var case_title := _label(str(data.title), 29, Color("#4e2042"))
	case_title.add_theme_font_override("font", playful_font)
	case_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_stack.add_child(case_title)
	case_heading.add_child(title_stack)
	var close_button := Button.new()
	close_button.text = "×"
	close_button.custom_minimum_size = Vector2(46, 46)
	close_button.add_theme_font_size_override("font_size", 30)
	close_button.add_theme_color_override("font_color", Color.WHITE)
	var close_style := StyleBoxFlat.new()
	close_style.bg_color = Color("#ed5b9f")
	close_style.border_color = Color("#fff3fa")
	close_style.set_border_width_all(2)
	close_style.set_corner_radius_all(24)
	var close_hover := close_style.duplicate() as StyleBoxFlat
	close_hover.bg_color = Color("#fa82bb")
	close_button.add_theme_stylebox_override("normal", close_style)
	close_button.add_theme_stylebox_override("hover", close_hover)
	close_button.add_theme_stylebox_override("pressed", close_style)
	close_button.pressed.connect(_play_sfx.bind("click"))
	close_button.pressed.connect(_show_map)
	case_heading.add_child(close_button)
	details.add_child(case_heading)
	var metadata := HBoxContainer.new()
	metadata.add_theme_constant_override("separation", 10)
	metadata.add_child(_make_info_badge("✉  %s MESSAGE" % str(data.type).to_upper(), Color("#d94d9a")))
	metadata.add_child(_make_info_badge("✦  " + LEVEL_PUZZLE_TYPES[index].to_upper(), Color("#45a893")))
	details.add_child(metadata)
	var subject_panel := PanelContainer.new()
	var subject_style := StyleBoxFlat.new()
	subject_style.bg_color = Color("#fffafd")
	subject_style.border_color = Color("#edacd0")
	subject_style.set_border_width_all(1)
	subject_style.set_corner_radius_all(18)
	subject_style.set_content_margin_all(14)
	subject_panel.add_theme_stylebox_override("panel", subject_style)
	var subject_content := VBoxContainer.new()
	subject_content.add_theme_constant_override("separation", 4)
	subject_content.add_child(_label("MESSAGE SUBJECT", 12, Color("#b44a87")))
	subject_content.add_child(_label(str(data.subject), 21, Color("#482640")))
	subject_panel.add_child(subject_content)
	details.add_child(subject_panel)
	var body := _label(str(data.body), 19, Color("#50364b"))
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details.add_child(body)
	var goal_row := HBoxContainer.new()
	goal_row.add_theme_constant_override("separation", 9)
	goal_row.add_child(_ui_icon(UI_CASE_ICON, Vector2(24, 24), Color("#ca408f")))
	var goal_text := _label("MATCH TILES TO UNCOVER 3 CLUES", 17, Color("#8f2868"))
	goal_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	goal_row.add_child(goal_text)
	goal_row.add_child(_ui_icon(UI_TROPHY_ICON, Vector2(22, 22), Color("#c68b2b")))
	goal_row.add_child(_label("%d" % int(data.target), 16, Color("#895e25")))
	details.add_child(goal_row)
	if str(LEVEL_OBJECTIVES[index].type) != "score":
		details.add_child(_make_info_badge("BONUS GOAL  ·  " + _objective_description(index).to_upper(), Color("#45a893")))
	details.add_child(_make_special_tile_guide())
	var detail_badges := HBoxContainer.new()
	detail_badges.alignment = BoxContainer.ALIGNMENT_CENTER
	detail_badges.add_theme_constant_override("separation", 8)
	detail_badges.add_child(_make_info_badge("3 CLUES", Color("#d94d9a")))
	detail_badges.add_child(_make_info_badge("1 VERDICT", Color("#45a893")))
	detail_badges.add_child(_make_info_badge("YOUR CALL", Color("#e0a83d")))
	details.add_child(detail_badges)
	var start_button := Button.new()
	start_button.text = "PLAY!"
	start_button.custom_minimum_size.y = 68
	_style_glossy_button(start_button)
	start_button.pressed.connect(_start_level.bind(index))
	var play_center := CenterContainer.new()
	play_center.add_child(start_button)
	details.add_child(play_center)

func _start_level(index: int) -> void:
	level_index = index
	score = 0
	objective_progress = 0
	moves_left = int(LEVELS[index].moves)
	discovered.clear()
	selected = Vector2i(-1, -1)
	hinted_cells.clear()
	busy = false
	_init_board()
	if index == 0 and not first_move_tutorial_done:
		hinted_cells = _find_possible_move()
	_show_game()

func _show_game() -> void:
	_clear_screen()
	background_art.modulate = Color(1.0, 0.86, 0.94, 1.0)
	header_back.visible = true
	header_title.text = "LEVEL %d / 9  ·  %s" % [level_index + 1, LEVELS[level_index].title]
	var layout := HBoxContainer.new()
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_theme_constant_override("separation", 18)
	screen.add_child(layout)
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 320
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 10)
	layout.add_child(left)
	var stats_panel := PanelContainer.new()
	stats_panel.add_theme_stylebox_override("panel", _panel_style())
	left.add_child(stats_panel)
	var stats_box := VBoxContainer.new()
	stats_box.add_theme_constant_override("separation", 12)
	stats_panel.add_child(stats_box)
	var stats_row := HBoxContainer.new()
	stats_row.add_theme_constant_override("separation", 14)
	stats_box.add_child(stats_row)
	score_label = _label("SCORE  0", 21, Color("#a92f75"))
	score_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats_row.add_child(score_label)
	moves_label = _label("MOVES  %d" % moves_left, 18, Color("#784564"))
	moves_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	stats_row.add_child(moves_label)
	progress_bar = ProgressBar.new()
	progress_bar.min_value = 0
	progress_bar.max_value = int(LEVELS[level_index].target)
	progress_bar.show_percentage = false
	progress_bar.custom_minimum_size.y = 20
	var progress_bg := StyleBoxFlat.new()
	progress_bg.bg_color = Color("#f2dbe8")
	progress_bg.set_corner_radius_all(10)
	var progress_fill := StyleBoxFlat.new()
	progress_fill.bg_color = Color("#ed58a8")
	progress_fill.set_corner_radius_all(10)
	progress_bar.add_theme_stylebox_override("background", progress_bg)
	progress_bar.add_theme_stylebox_override("fill", progress_fill)
	stats_box.add_child(progress_bar)
	var objective_row := HBoxContainer.new()
	objective_row.add_theme_constant_override("separation", 7)
	objective_row.visible = str(LEVEL_OBJECTIVES[level_index].type) != "score"
	objective_icon = TextureRect.new()
	objective_icon.custom_minimum_size = Vector2(24, 24)
	objective_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	objective_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	objective_icon.texture = _objective_icon_texture()
	objective_icon.visible = objective_icon.texture != null
	objective_row.add_child(objective_icon)
	objective_label = _label(_objective_status_text(), 15, Color("#a92f75"))
	objective_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	objective_row.add_child(objective_label)
	stats_box.add_child(objective_row)
	var case_panel := PanelContainer.new()
	case_panel.add_theme_stylebox_override("panel", _panel_style())
	case_panel.custom_minimum_size.y = 190
	left.add_child(case_panel)
	clue_box = VBoxContainer.new()
	clue_box.add_theme_constant_override("separation", 8)
	case_panel.add_child(clue_box)
	_refresh_case_panel()
	verdict_button = Button.new()
	verdict_button.text = "MAKE YOUR VERDICT  →"
	verdict_button.custom_minimum_size.y = 52
	verdict_button.add_theme_font_size_override("font_size", 18)
	_style_button(verdict_button, Color("#ff8fc9"))
	verdict_button.disabled = true
	verdict_button.pressed.connect(_show_verdict)
	left.add_child(verdict_button)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 6)
	layout.add_child(right)
	var board_heading_row := HBoxContainer.new()
	board_heading_row.add_theme_constant_override("separation", 10)
	var board_heading := _label("SECURITY PUZZLE", 21, Color("#703755"))
	board_heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_heading_row.add_child(board_heading)
	board_heading_row.add_child(_make_info_badge("MATCH 3", Color("#45a893")))
	right.add_child(board_heading_row)
	var board_panel := PanelContainer.new()
	var board_style := _panel_style()
	board_style.bg_color = Color("#548eae", 0.98)
	board_style.border_color = Color("#d8f4ff")
	board_style.set_content_margin_all(8)
	board_panel.add_theme_stylebox_override("panel", board_style)
	board_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board_panel.clip_contents = true
	right.add_child(board_panel)
	var board_content := Control.new()
	board_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	board_content.clip_contents = true
	board_panel.add_child(board_content)
	var grid_center := CenterContainer.new()
	grid_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	grid_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_content.add_child(grid_center)
	grid_box = GridContainer.new()
	grid_box.columns = BOARD_SIZE
	grid_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	grid_box.add_theme_constant_override("h_separation", 3)
	grid_box.add_theme_constant_override("v_separation", 3)
	grid_center.add_child(grid_box)
	board_overlay = Control.new()
	board_overlay.name = "BoardAnimationOverlay"
	board_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	board_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_overlay.clip_contents = true
	board_overlay.z_index = 10
	board_content.add_child(board_overlay)
	var status_panel := PanelContainer.new()
	var status_style := StyleBoxFlat.new()
	status_style.bg_color = Color(1.0, 0.92, 0.97, 0.97)
	status_style.border_color = Color(0.90, 0.38, 0.66, 0.88)
	status_style.set_border_width_all(1)
	status_style.set_corner_radius_all(12)
	status_style.set_content_margin_all(5)
	status_panel.add_theme_stylebox_override("panel", status_style)
	var opening_hint := "Swap the glowing pair to match 3." if level_index == 0 and not first_move_tutorial_done else "Swap adjacent tiles to match 3 or more symbols."
	message_label = _label(opening_hint, 15, Color("#713851"))
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message_label.custom_minimum_size.y = 22
	message_label.add_theme_color_override("font_shadow_color", Color(1.0, 0.86, 0.94, 0.75))
	message_label.add_theme_constant_override("shadow_offset_x", 1)
	message_label.add_theme_constant_override("shadow_offset_y", 1)
	status_panel.add_child(message_label)
	right.add_child(status_panel)
	_build_tiles()
	_update_stats()

func _refresh_case_panel() -> void:
	for child in clue_box.get_children():
		clue_box.remove_child(child)
		child.queue_free()
	var data: Dictionary = LEVELS[level_index]
	clue_box.add_child(_label("🔎 CLUES FOUND  %d / 3" % discovered.size(), 21, Color("#b52d77")))
	for i in range(3):
		var clue_text := str(data.clues[i]) if i in discovered else "Match tiles to reveal this clue."
		var clue := _label(("✓  " if i in discovered else "🔒  ") + clue_text, 17, Color("#643d58") if i in discovered else Color("#a58b9c"))
		clue.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		clue_box.add_child(clue)

func _build_tiles() -> void:
	for child in grid_box.get_children():
		grid_box.remove_child(child)
		child.queue_free()
	tile_buttons.clear()
	tile_icons.clear()
	tile_labels.clear()
	var viewport_height: float = get_viewport_rect().size.y
	var tile_size: float = clampf((viewport_height - 220.0) / float(BOARD_SIZE), 42.0, 68.0)
	for r in range(BOARD_SIZE):
		for c in range(BOARD_SIZE):			
			var btn := Button.new()
			btn.custom_minimum_size = Vector2(tile_size, tile_size)
			btn.focus_mode = Control.FOCUS_NONE
			btn.mouse_filter = Control.MOUSE_FILTER_STOP
			var contents := VBoxContainer.new()
			contents.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			contents.mouse_filter = Control.MOUSE_FILTER_IGNORE
			contents.alignment = BoxContainer.ALIGNMENT_CENTER
			contents.add_theme_constant_override("separation", 0)
			btn.add_child(contents)
			var icon := TextureRect.new()
			icon.custom_minimum_size = Vector2(tile_size * 0.88, tile_size * 0.88)
			icon.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			contents.add_child(icon)
			var name_label := Label.new()
			name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			name_label.add_theme_font_size_override("font_size", 14)
			name_label.add_theme_color_override("font_color", Color("#493047"))
			name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			name_label.visible = false
			contents.add_child(name_label)
			grid_box.add_child(btn)
			tile_buttons.append(btn)
			tile_icons.append(icon)
			tile_labels.append(name_label)
	_refresh_tiles()

func _refresh_tiles() -> void:
	if tile_buttons.size() != BOARD_SIZE * BOARD_SIZE:
		return

	for r in range(BOARD_SIZE):
		for c in range(BOARD_SIZE):
			var idx: int = r * BOARD_SIZE + c
			var btn: Button = tile_buttons[idx]
			var is_selected: bool = selected == Vector2i(r, c)
			var is_hinted: bool = hinted_cells.has(Vector2i(r, c))
			var kind: int = board[r][c]
			var is_blocked: bool = kind == BLOCKED_TILE
			var special_kind: int = specials[r][c]
			btn.disabled = is_blocked
			if is_blocked:
				tile_icons[idx].texture = null
				tile_labels[idx].text = ""
				tile_labels[idx].visible = false
			else:
				tile_icons[idx].texture = TILE_TEXTURES[kind]
				tile_labels[idx].text = "↔" if special_kind == SPECIAL_CLEAR_ROW else ("↕" if special_kind == SPECIAL_CLEAR_COLUMN else ("✦" if special_kind == SPECIAL_FIREWALL else ""))
				tile_labels[idx].visible = special_kind != SPECIAL_NONE
			tile_labels[idx].add_theme_color_override("font_color", Color("#8f5b20") if special_kind != SPECIAL_NONE else Color("#493047"))

			var style := StyleBoxFlat.new()
			var card_color: Color = TILE_CARD_COLORS[kind] if not is_blocked else Color.TRANSPARENT
			if special_kind == SPECIAL_FIREWALL:
				card_color = Color("#fff0b0")
			if is_selected:
				card_color = card_color.lightened(0.12)
			elif is_hinted:
				card_color = card_color.lightened(0.08)
			style.bg_color = card_color
			style.set_corner_radius_all(12)
			var tile_border_width := 2 if not is_blocked else 0
			if is_selected or is_hinted:
				tile_border_width = 3
			style.set_border_width_all(tile_border_width)
			style.border_color = Color.TRANSPARENT if is_blocked else (Color("#ed4f9d") if is_selected else (Color("#48bca9") if is_hinted else (Color("#f0a521") if special_kind == SPECIAL_FIREWALL else card_color.darkened(0.14))))
			style.shadow_color = Color.TRANSPARENT if is_blocked else (Color("#e7a7ca") if is_selected else (Color("#76cbbd") if is_hinted else (Color("#f5bd42") if special_kind == SPECIAL_FIREWALL else card_color.darkened(0.16))))
			style.shadow_size = 0 if is_blocked else (9 if is_selected or is_hinted else 4)
			style.shadow_offset = Vector2(0, 3)

			var hover_style := style.duplicate() as StyleBoxFlat
			if not is_blocked:
				hover_style.bg_color = card_color.lightened(0.12)
				hover_style.border_color = card_color.darkened(0.08)
				hover_style.set_border_width_all(2)
				hover_style.shadow_color = card_color.darkened(0.2)
				hover_style.shadow_size = 7

			btn.add_theme_stylebox_override("normal", style)
			btn.add_theme_stylebox_override("hover", hover_style)
			btn.add_theme_stylebox_override("pressed", style)
			btn.add_theme_stylebox_override("disabled", style)
			btn.add_theme_stylebox_override("focus", style)

func _input(event: InputEvent) -> void:
	if screen == null or not is_instance_valid(grid_box) or busy:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			drag_start = _cell_at(event.position)
		else:
			var end_cell := _cell_at(event.position)
			if drag_start.x >= 0 and end_cell.x >= 0:
				if drag_start != end_cell and _adjacent(drag_start, end_cell):
					_try_swap(drag_start, end_cell)
				elif drag_start == end_cell:
					_select_cell(end_cell)
			drag_start = Vector2i(-1, -1)

func _cell_at(point: Vector2) -> Vector2i:
	for i in range(tile_buttons.size()):
		var btn: Button = tile_buttons[i]
		if btn.get_global_rect().has_point(point):
			return Vector2i(i / BOARD_SIZE, i % BOARD_SIZE)
	return Vector2i(-1, -1)

func _select_cell(cell: Vector2i) -> void:
	if board[cell.x][cell.y] == BLOCKED_TILE:
		selected = Vector2i(-1, -1)
		_refresh_tiles()
		return
	if selected.x < 0:
		_play_sfx("click")
		selected = cell
	else:
		if selected == cell:
			_play_sfx("click")
			selected = Vector2i(-1, -1)
		elif _adjacent(selected, cell):
			_try_swap(selected, cell)
		else:
			_play_sfx("click")
			selected = cell
	_refresh_tiles()

func _adjacent(a: Vector2i, b: Vector2i) -> bool:
	return absi(a.x - b.x) + absi(a.y - b.y) == 1

func _try_swap(a: Vector2i, b: Vector2i) -> void:
	if busy or moves_left <= 0:
		return
	if board[a.x][a.y] == BLOCKED_TILE or board[b.x][b.y] == BLOCKED_TILE:
		return
	_play_sfx("swap")
	hinted_cells.clear()
	busy = true
	_swap(a, b)
	var special_at_a: int = specials[a.x][a.y]
	var special_at_b: int = specials[b.x][b.y]
	var firewall_at_a: bool = special_at_a == SPECIAL_FIREWALL
	var firewall_at_b: bool = special_at_b == SPECIAL_FIREWALL
	var activates_firewall: bool = firewall_at_a or firewall_at_b
	var activates_power_combo: bool = special_at_a != SPECIAL_NONE and special_at_b != SPECIAL_NONE
	if _find_matches().is_empty() and not activates_firewall and not activates_power_combo:
		_swap(a, b)
		busy = false
		selected = Vector2i(-1, -1)
		hinted_cells = _find_possible_move()
		if hinted_cells.is_empty():
			_shuffle_playable_board()
			message_label.text = "No moves were available. The board has been shuffled."
		elif level_index == 0 and not first_move_tutorial_done:
			message_label.text = "Try the glowing pair to make a match of 3."
		else:
			message_label.text = "That swap did not match. Try the highlighted pair."
		_refresh_tiles()
		return
	if activates_firewall:
		pending_firewall_cells.clear()
		if firewall_at_a:
			pending_firewall_cells.append(a)
		if firewall_at_b:
			pending_firewall_cells.append(b)
		if firewall_at_a and firewall_at_b:
			pending_firewall_kind = -2
		elif firewall_at_a:
			pending_firewall_kind = board[b.x][b.y]
		else:
			pending_firewall_kind = board[a.x][a.y]
	if activates_power_combo:
		pending_power_combo = true
		pending_power_combo_cells.clear()
		pending_power_combo_cells.append(a)
		pending_power_combo_cells.append(b)
	selected = Vector2i(-1, -1)
	hinted_cells.clear()
	moves_left -= 1
	if level_index == 0 and not first_move_tutorial_done:
		first_move_tutorial_done = true
		message_label.text = "Great! Matches score points and uncover clues."
	elif activates_power_combo:
		message_label.text = "POWER COMBO!  ·  Special tiles combined."
	elif activates_firewall:
		message_label.text = "FIREWALL ACTIVATED  ·  Clearing matching symbols."
	else:
		message_label.text = "Match cleared! Keep searching for clues."
	_refresh_tiles()
	_resolve_matches(1)

func _swap(a: Vector2i, b: Vector2i) -> void:
	var temp: int = board[a.x][a.y]
	board[a.x][a.y] = board[b.x][b.y]
	board[b.x][b.y] = temp
	var temp_special: int = specials[a.x][a.y]
	specials[a.x][a.y] = specials[b.x][b.y]
	specials[b.x][b.y] = temp_special

func _find_matches() -> Array[Vector2i]:
	var found: Dictionary = {}
	for r in range(BOARD_SIZE):
		for c in range(BOARD_SIZE - 2):
			if board[r][c] >= 0 and board[r][c] == board[r][c + 1] and board[r][c] == board[r][c + 2]:
				var k := c
				while k < BOARD_SIZE and board[r][k] == board[r][c] and board[r][k] >= 0:
					found[Vector2i(r, k)] = true
					k += 1
	for c in range(BOARD_SIZE):
		for r in range(BOARD_SIZE - 2):
			if board[r][c] >= 0 and board[r][c] == board[r + 1][c] and board[r][c] == board[r + 2][c]:
				var run_row := r
				while run_row < BOARD_SIZE and board[run_row][c] == board[r][c] and board[run_row][c] >= 0:
					found[Vector2i(run_row, c)] = true
					run_row += 1
	var result: Array[Vector2i] = []
	for cell in found.keys():
		result.append(cell)
	return result

func _find_possible_move() -> Array[Vector2i]:
	for r in range(BOARD_SIZE):
		for c in range(BOARD_SIZE):
			if board[r][c] < 0:
				continue
			var first := Vector2i(r, c)
			if c + 1 < BOARD_SIZE and board[r][c + 1] >= 0:
				var right := Vector2i(r, c + 1)
				_swap(first, right)
				var horizontal_makes_match: bool = not _find_matches().is_empty()
				var horizontal_activates_firewall: bool = specials[first.x][first.y] == SPECIAL_FIREWALL or specials[right.x][right.y] == SPECIAL_FIREWALL
				var horizontal_special_combo: bool = specials[first.x][first.y] != SPECIAL_NONE and specials[right.x][right.y] != SPECIAL_NONE
				_swap(first, right)
				if horizontal_makes_match or horizontal_activates_firewall or horizontal_special_combo:
					var horizontal_move: Array[Vector2i] = [first, right]
					return horizontal_move
			if r + 1 < BOARD_SIZE and board[r + 1][c] >= 0:
				var below := Vector2i(r + 1, c)
				_swap(first, below)
				var vertical_makes_match: bool = not _find_matches().is_empty()
				var vertical_activates_firewall: bool = specials[first.x][first.y] == SPECIAL_FIREWALL or specials[below.x][below.y] == SPECIAL_FIREWALL
				var vertical_special_combo: bool = specials[first.x][first.y] != SPECIAL_NONE and specials[below.x][below.y] != SPECIAL_NONE
				_swap(first, below)
				if vertical_makes_match or vertical_activates_firewall or vertical_special_combo:
					var vertical_move: Array[Vector2i] = [first, below]
					return vertical_move
	var no_move: Array[Vector2i] = []
	return no_move

func _shuffle_playable_board() -> void:
	var cells: Array[Vector2i] = []
	var pieces: Array[Dictionary] = []
	for r in range(BOARD_SIZE):
		for c in range(BOARD_SIZE):
			if board[r][c] >= 0:
				cells.append(Vector2i(r, c))
				pieces.append({"kind": board[r][c], "special": specials[r][c]})
	for attempt in range(300):
		pieces.shuffle()
		for i in range(cells.size()):
			var cell: Vector2i = cells[i]
			board[cell.x][cell.y] = int(pieces[i].kind)
			specials[cell.x][cell.y] = int(pieces[i].special)
		if _find_matches().is_empty() and not _find_possible_move().is_empty():
			if tile_buttons.size() == BOARD_SIZE * BOARD_SIZE:
				_refresh_tiles()
			return
	_init_board()
	if tile_buttons.size() == BOARD_SIZE * BOARD_SIZE:
		_refresh_tiles()

func _find_special_candidate(matches: Array[Vector2i]) -> Dictionary:
	var match_lookup: Dictionary = {}
	for cell in matches:
		match_lookup[cell] = true
	var best_length := 3
	var candidate: Dictionary = {}
	for row_index in range(BOARD_SIZE):
		var scan_column := 0
		while scan_column < BOARD_SIZE:
			var horizontal_cell := Vector2i(row_index, scan_column)
			if board[row_index][scan_column] < 0 or not match_lookup.has(horizontal_cell):
				scan_column += 1
				continue
			var horizontal_kind: int = board[row_index][scan_column]
			var horizontal_start: int = scan_column
			while scan_column < BOARD_SIZE and board[row_index][scan_column] == horizontal_kind and match_lookup.has(Vector2i(row_index, scan_column)):
				scan_column += 1
			var horizontal_length: int = scan_column - horizontal_start
			if horizontal_length >= 5 and horizontal_length > best_length:
				best_length = horizontal_length
				candidate = {"cell": Vector2i(row_index, horizontal_start + int(horizontal_length / 2)), "type": SPECIAL_FIREWALL}
			elif horizontal_length >= 4 and horizontal_length > best_length:
				best_length = horizontal_length
				candidate = {"cell": Vector2i(row_index, horizontal_start + int(horizontal_length / 2)), "type": SPECIAL_CLEAR_ROW}
	for column_index in range(BOARD_SIZE):
		var scan_row := 0
		while scan_row < BOARD_SIZE:
			var vertical_cell := Vector2i(scan_row, column_index)
			if board[scan_row][column_index] < 0 or not match_lookup.has(vertical_cell):
				scan_row += 1
				continue
			var vertical_kind: int = board[scan_row][column_index]
			var vertical_start: int = scan_row
			while scan_row < BOARD_SIZE and board[scan_row][column_index] == vertical_kind and match_lookup.has(Vector2i(scan_row, column_index)):
				scan_row += 1
			var vertical_length: int = scan_row - vertical_start
			if vertical_length >= 5 and vertical_length > best_length:
				best_length = vertical_length
				candidate = {"cell": Vector2i(vertical_start + int(vertical_length / 2), column_index), "type": SPECIAL_FIREWALL}
			elif vertical_length >= 4 and vertical_length > best_length:
				best_length = vertical_length
				candidate = {"cell": Vector2i(vertical_start + int(vertical_length / 2), column_index), "type": SPECIAL_CLEAR_COLUMN}
	return candidate

func _expand_special_matches(matches: Array[Vector2i], consumed_firewall_cells: Array[Vector2i]) -> Array[Vector2i]:
	var clear_cells := matches.duplicate()
	var processed: Dictionary = {}
	var cursor := 0
	while cursor < clear_cells.size():
		var cell: Vector2i = clear_cells[cursor]
		cursor += 1
		if processed.has(cell):
			continue
		processed[cell] = true
		var special_kind: int = specials[cell.x][cell.y]
		if special_kind == SPECIAL_CLEAR_ROW:
			for c in range(BOARD_SIZE):
				if board[cell.x][c] >= 0:
					var row_cell := Vector2i(cell.x, c)
					if not clear_cells.has(row_cell):
						clear_cells.append(row_cell)
		elif special_kind == SPECIAL_CLEAR_COLUMN:
			for r in range(BOARD_SIZE):
				if board[r][cell.y] >= 0:
					var column_cell := Vector2i(r, cell.y)
					if not clear_cells.has(column_cell):
						clear_cells.append(column_cell)
		elif special_kind == SPECIAL_FIREWALL:
			if consumed_firewall_cells.has(cell):
				continue
			for r in range(BOARD_SIZE):
				for c in range(BOARD_SIZE):
					if board[r][c] == board[cell.x][cell.y]:
						var matching_cell := Vector2i(r, c)
						if not clear_cells.has(matching_cell):
							clear_cells.append(matching_cell)
	return clear_cells

func _resolve_matches(combo: int) -> void:
	var matches := _find_matches()
	var firewall_activated: bool = pending_firewall_kind != -1
	var power_combo_activated: bool = pending_power_combo
	var consumed_firewall_cells: Array[Vector2i] = []
	var activated_combo_cells: Array[Vector2i] = []
	if power_combo_activated:
		activated_combo_cells = pending_power_combo_cells.duplicate()
		pending_power_combo = false
		pending_power_combo_cells.clear()
	if firewall_activated:
		var target_kind: int = pending_firewall_kind
		pending_firewall_kind = -1
		consumed_firewall_cells = pending_firewall_cells.duplicate()
		pending_firewall_cells.clear()
		for r in range(BOARD_SIZE):
			for c in range(BOARD_SIZE):
				if board[r][c] >= 0 and (target_kind == -2 or board[r][c] == target_kind):
					var firewall_cell := Vector2i(r, c)
					if not matches.has(firewall_cell):
						matches.append(firewall_cell)
		for activated_cell in consumed_firewall_cells:
			if not matches.has(activated_cell):
				matches.append(activated_cell)
	for combo_cell in activated_combo_cells:
		if not matches.has(combo_cell):
			matches.append(combo_cell)
	if matches.is_empty():
		if _find_possible_move().is_empty():
			_shuffle_playable_board()
			hinted_cells.clear()
			message_label.text = "No swaps were available, so the tiles were shuffled. Keep looking for a match!"
		busy = false
		_refresh_case_panel()
		_update_stats()
		if moves_left <= 0 and not _can_make_verdict():
			message_label.text = "Out of moves. Return to the Level Map to retry."
		return
	var special_candidate: Dictionary = {} if firewall_activated or power_combo_activated else _find_special_candidate(matches)
	var clear_cells := _expand_special_matches(matches, consumed_firewall_cells)
	var created_special_cell := Vector2i(-1, -1)
	var created_special_kind := SPECIAL_NONE
	if not special_candidate.is_empty():
		var candidate_cell: Vector2i = special_candidate.cell
		var candidate_hit_by_special := false
		for effect_cell in clear_cells:
			if effect_cell == candidate_cell:
				continue
			var effect_kind: int = specials[effect_cell.x][effect_cell.y]
			if (effect_kind == SPECIAL_CLEAR_ROW and effect_cell.x == candidate_cell.x) or (effect_kind == SPECIAL_CLEAR_COLUMN and effect_cell.y == candidate_cell.y):
				candidate_hit_by_special = true
				break
		if specials[candidate_cell.x][candidate_cell.y] == SPECIAL_NONE and not candidate_hit_by_special:
			clear_cells.erase(candidate_cell)
			created_special_cell = candidate_cell
			created_special_kind = int(special_candidate.type)
	_track_objective_matches(clear_cells, created_special_kind != SPECIAL_NONE)
	_play_sfx("match")
	var score_cell_count: int = clear_cells.size() + (1 if created_special_kind != SPECIAL_NONE else 0)
	var gained := score_cell_count * 100 * combo
	await _animate_match_clear(clear_cells, gained, combo, firewall_activated, power_combo_activated)
	score += gained
	var matched_columns: Dictionary = {}
	var fall_moves: Array[Dictionary] = []
	var hidden_indices: Array[int] = []
	for cell in clear_cells:
		board[cell.x][cell.y] = EMPTY_TILE
		specials[cell.x][cell.y] = SPECIAL_NONE
		matched_columns[cell.y] = true
	if created_special_kind != SPECIAL_NONE:
		specials[created_special_cell.x][created_special_cell.y] = created_special_kind
	for column_key in matched_columns.keys():
		var c: int = int(column_key)
		var segment_bottom := BOARD_SIZE - 1
		for boundary_row in range(BOARD_SIZE - 1, -2, -1):
			if boundary_row >= 0 and board[boundary_row][c] != BLOCKED_TILE:
				continue
			var segment_top: int = boundary_row + 1
			if segment_top <= segment_bottom:
				var survivors: Array[Dictionary] = []
				for source_row in range(segment_bottom, segment_top - 1, -1):
					if board[source_row][c] >= 0:
						survivors.append({"from": source_row, "kind": board[source_row][c], "special": specials[source_row][c]})
				var write_row: int = segment_bottom
				for survivor in survivors:
					var destination_row: int = write_row
					board[destination_row][c] = int(survivor.kind)
					specials[destination_row][c] = int(survivor.special)
					var source_row: int = int(survivor.from)
					if source_row != destination_row:
						fall_moves.append({"from": source_row, "to": destination_row, "column": c, "kind": int(survivor.kind), "special": int(survivor.special), "spawn_distance": 0})
						var source_index: int = source_row * BOARD_SIZE + c
						var destination_index: int = destination_row * BOARD_SIZE + c
						if not hidden_indices.has(source_index):
							hidden_indices.append(source_index)
						if not hidden_indices.has(destination_index):
							hidden_indices.append(destination_index)
					write_row -= 1
				var empty_count: int = write_row - segment_top + 1
				for fill_row in range(write_row, segment_top - 1, -1):
					var new_kind := randi_range(0, TILE_NAMES.size() - 1)
					board[fill_row][c] = new_kind
					specials[fill_row][c] = SPECIAL_NONE
					var spawn_distance: int = segment_top + empty_count - fill_row
					fall_moves.append({"from": -1, "to": fill_row, "column": c, "kind": new_kind, "special": SPECIAL_NONE, "spawn_distance": spawn_distance})
					var spawn_index: int = fill_row * BOARD_SIZE + c
					if not hidden_indices.has(spawn_index):
						hidden_indices.append(spawn_index)
			segment_bottom = boundary_row - 1
	_reveal_clues()
	_update_stats()
	_refresh_tiles()
	if created_special_kind != SPECIAL_NONE:
		var special_index: int = created_special_cell.x * BOARD_SIZE + created_special_cell.y
		var special_button: Button = tile_buttons[special_index]
		special_button.scale = Vector2(0.65, 0.65)
		var reveal_tween := create_tween()
		reveal_tween.tween_property(special_button, "scale", Vector2(1.16, 1.16), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		reveal_tween.tween_property(special_button, "scale", Vector2.ONE, 0.08)
		if score < int(LEVELS[level_index].target):
			message_label.text = "FIREWALL CREATED  ·  Swap it to clear every matching symbol." if created_special_kind == SPECIAL_FIREWALL else "SPECIAL TILE CREATED  ·  Match it to clear its line."
	await _animate_fall(fall_moves, hidden_indices)
	_resolve_matches(combo + 1)

func _make_fall_ghost(kind: int, special_kind: int, tile_size: Vector2) -> Control:
	var ghost := Control.new()
	ghost.size = tile_size
	ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ghost.pivot_offset = tile_size * 0.5
	ghost.set_meta("fall_ghost", true)
	var background := Panel.new()
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tile_style := StyleBoxFlat.new()
	tile_style.bg_color = Color(1.0, 0.83, 0.32, 0.14) if special_kind != SPECIAL_NONE else Color.TRANSPARENT
	tile_style.border_color = Color("#ffe486") if special_kind != SPECIAL_NONE else Color.TRANSPARENT
	tile_style.set_border_width_all(2 if special_kind != SPECIAL_NONE else 0)
	tile_style.set_corner_radius_all(10)
	tile_style.shadow_color = Color("#efb640")
	tile_style.shadow_size = 9 if special_kind != SPECIAL_NONE else 0
	tile_style.shadow_offset = Vector2(0, 3)
	background.add_theme_stylebox_override("panel", tile_style)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ghost.add_child(background)
	var icon := Sprite2D.new()
	icon.texture = TILE_TEXTURES[kind]
	icon.centered = true
	var texture_size: Vector2 = Vector2(icon.texture.get_size())
	icon.scale = Vector2(tile_size.x * 0.88 / texture_size.x, tile_size.y * 0.88 / texture_size.y)
	icon.position = Vector2(tile_size.x * 0.5, tile_size.y * (0.40 if special_kind != SPECIAL_NONE else 0.5))
	ghost.add_child(icon)
	if special_kind != SPECIAL_NONE:
		var direction_label := Label.new()
		direction_label.text = "↔" if special_kind == SPECIAL_CLEAR_ROW else ("↕" if special_kind == SPECIAL_CLEAR_COLUMN else "✦")
		direction_label.position = Vector2(0, tile_size.y * 0.68)
		direction_label.size = Vector2(tile_size.x, tile_size.y * 0.26)
		direction_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		direction_label.add_theme_font_size_override("font_size", 14)
		direction_label.add_theme_color_override("font_color", Color("#8f5b20"))
		direction_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ghost.add_child(direction_label)
	return ghost

func _animate_fall(fall_moves: Array[Dictionary], hidden_indices: Array[int]) -> void:
	if fall_moves.is_empty():
		for idx in hidden_indices:
			tile_buttons[idx].modulate.a = 1.0
		return
	var overlay_parent := board_overlay
	var inverse_transform := overlay_parent.get_global_transform().affine_inverse()
	var step_y: float = tile_buttons[BOARD_SIZE].global_position.y - tile_buttons[0].global_position.y
	var fall_ghosts: Array[Control] = []
	var tween := create_tween().set_parallel(true)
	for idx in hidden_indices:
		tile_buttons[idx].modulate.a = 0.0
	for move in fall_moves:
		var destination_index: int = int(move.to) * BOARD_SIZE + int(move.column)
		var destination: Button = tile_buttons[destination_index]
		var ghost := _make_fall_ghost(int(move.kind), int(move.special), destination.size)
		overlay_parent.add_child(ghost)
		fall_ghosts.append(ghost)
		var target: Vector2 = inverse_transform * destination.global_position
		var distance_cells: int
		if int(move.from) >= 0:
			var source_index: int = int(move.from) * BOARD_SIZE + int(move.column)
			ghost.position = inverse_transform * tile_buttons[source_index].global_position
			distance_cells = absi(int(move.to) - int(move.from))
		else:
			var spawn_distance: int = int(move.spawn_distance)
			ghost.position = target - Vector2(0, step_y * float(spawn_distance))
			distance_cells = spawn_distance
		ghost.z_index = 15
		ghost.scale = Vector2(0.94, 1.06)
		var duration: float = maxf(0.18, float(distance_cells) * 0.075)
		var delay: float = float(BOARD_SIZE - 1 - int(move.to)) * 0.014
		tween.tween_property(ghost, "position", target, duration).set_delay(delay).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		tween.tween_property(ghost, "scale", Vector2.ONE, duration).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await tween.finished
	for idx in hidden_indices:
		tile_buttons[idx].modulate.a = 1.0
	for ghost in fall_ghosts:
		ghost.queue_free()

func _animate_match_clear(matches: Array[Vector2i], gained: int, combo: int, firewall_activated: bool = false, power_combo_activated: bool = false) -> void:
	var overlay_parent := board_overlay
	var clear_overlays: Array[Control] = []
	var source_buttons: Array[Button] = []
	var center_global := Vector2.ZERO
	for cell in matches:
		var index: int = cell.x * BOARD_SIZE + cell.y
		var source: Button = tile_buttons[index]
		var overlay := _make_fall_ghost(board[cell.x][cell.y], specials[cell.x][cell.y], source.size)
		overlay_parent.add_child(overlay)
		overlay.position = overlay_parent.get_global_transform().affine_inverse() * source.global_position
		overlay.pivot_offset = overlay.size * 0.5
		overlay.z_index = 20
		clear_overlays.append(overlay)
		source_buttons.append(source)
		source.modulate.a = 0.0
		center_global += source.global_position + source.size * 0.5
	center_global /= float(matches.size())
	var pulse := create_tween().set_parallel(true)
	pulse.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for overlay in clear_overlays:
		var pulse_scale: float = 1.32 if power_combo_activated else 1.15
		pulse.tween_property(overlay, "scale", Vector2(pulse_scale, pulse_scale), 0.08)
	await pulse.finished
	var shards := create_tween().set_parallel(true)
	shards.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var shard_directions: Array[Vector2] = [Vector2(-1, -0.8), Vector2(0, -1), Vector2(1, -0.8), Vector2(-1, 0), Vector2(1, 0), Vector2(-1, 0.8), Vector2(0, 1), Vector2(1, 0.8)]
	var shard_shape := PackedVector2Array([Vector2(0, -5), Vector2(2, -1), Vector2(5, 0), Vector2(1, 2), Vector2(0, 5), Vector2(-2, 1), Vector2(-5, 0), Vector2(-1, -2)])
	var shard_nodes: Array[Polygon2D] = []
	for cell in matches:
		var tile_index: int = cell.x * BOARD_SIZE + cell.y
		var kind: int = board[cell.x][cell.y]
		var source: Button = tile_buttons[tile_index]
		var particle_origin: Vector2 = overlay_parent.get_global_transform().affine_inverse() * (source.global_position + source.size * 0.5)
		for direction in shard_directions:
			var shard := Polygon2D.new()
			shard.polygon = shard_shape
			shard.color = MATCH_PARTICLE_COLORS[kind]
			shard.position = particle_origin
			shard.z_index = 25
			overlay_parent.add_child(shard)
			shard_nodes.append(shard)
			var travel: Vector2 = direction.normalized() * randf_range(20.0, 34.0)
			shards.tween_property(shard, "position", particle_origin + travel, 0.30)
			shards.tween_property(shard, "rotation", randf_range(-1.2, 1.2), 0.30)
			shards.tween_property(shard, "scale", Vector2.ZERO, 0.30)
			shards.tween_property(shard, "modulate:a", 0.0, 0.30)
	var vanish := create_tween().set_parallel(true)
	vanish.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	for overlay in clear_overlays:
		vanish.tween_property(overlay, "scale", Vector2(0.05, 0.05), 0.12)
		vanish.tween_property(overlay, "modulate:a", 0.0, 0.12)
	await vanish.finished
	await shards.finished
	for source in source_buttons:
		source.modulate.a = 1.0
	for overlay in clear_overlays:
		overlay.queue_free()
	for shard in shard_nodes:
		shard.queue_free()
	var popup := PanelContainer.new()
	var popup_style := StyleBoxFlat.new()
	popup_style.bg_color = Color("#e4fbff") if power_combo_activated else (Color("#fff5ce") if firewall_activated else Color("#fff0f8"))
	popup_style.border_color = Color("#25b9c9") if power_combo_activated else (Color("#e9a526") if firewall_activated else Color("#e85ba8"))
	popup_style.set_border_width_all(2)
	popup_style.set_corner_radius_all(16)
	popup_style.set_content_margin_all(9)
	popup_style.shadow_color = Color(0.70, 0.19, 0.46, 0.38)
	popup_style.shadow_size = 12
	popup_style.shadow_offset = Vector2(0, 3)
	popup.add_theme_stylebox_override("panel", popup_style)
	var popup_width: float = 400.0 if power_combo_activated or firewall_activated else 280.0
	popup.custom_minimum_size = Vector2(popup_width, 48)
	var popup_text := "✦ POWER COMBO!  +%d ✦" % gained if power_combo_activated else ("✦ FIREWALL ACTIVATED  +%d ✦" % gained if firewall_activated else ("✦ MATCH  +%d ✦" % gained if combo == 1 else "✦ COMBO ×%d  +%d ✦" % [combo, gained]))
	var popup_color: Color = Color("#147987") if power_combo_activated else (Color("#98600b") if firewall_activated else Color("#a82e72"))
	var popup_label := _label(popup_text, 22, popup_color)
	popup_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	popup.add_child(popup_label)
	popup.size = Vector2(popup_width, 48)
	popup.pivot_offset = popup.size * 0.5
	popup.scale = Vector2(0.72, 0.72)
	popup.position = overlay_parent.get_global_transform().affine_inverse() * center_global - Vector2(popup_width * 0.5, 24)
	popup.z_index = 30
	overlay_parent.add_child(popup)
	var popup_tween := create_tween().set_parallel(true)
	popup_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	popup_tween.tween_property(popup, "scale", Vector2.ONE, 0.18)
	popup_tween.tween_property(popup, "position:y", popup.position.y - 48.0, 0.55)
	popup_tween.tween_property(popup, "modulate:a", 0.0, 0.55).set_delay(0.10)
	popup_tween.tween_callback(popup.queue_free).set_delay(0.66)
	await get_tree().create_timer(0.12).timeout

func _reveal_clues() -> void:
	var target := int(LEVELS[level_index].target)
	var count: int = mini(3, int(floor(float(score) / float(target) * 3.0)))
	for i in range(count):
		if i not in discovered:
			discovered.append(i)
	_refresh_case_panel()

func _objective_description(index: int) -> String:
	var objective: Dictionary = LEVEL_OBJECTIVES[index]
	match str(objective.type):
		"collect":
			var tile_kind: int = int(objective.kind)
			return "Collect %d %s tiles" % [int(objective.target), TILE_NAMES[tile_kind]]
		"special":
			var amount: int = int(objective.target)
			return "Create %d special tile%s" % [amount, "" if amount == 1 else "s"]
		_:
			return "Reach the score target"

func _objective_status_text() -> String:
	var objective: Dictionary = LEVEL_OBJECTIVES[level_index]
	match str(objective.type):
		"collect":
			var tile_kind: int = int(objective.kind)
			return "%s TILES  ·  %d / %d" % [TILE_NAMES[tile_kind], objective_progress, int(objective.target)]
		"special":
			return "SPECIAL TILES  ·  %d / %d" % [objective_progress, int(objective.target)]
		_:
			return ""

func _objective_icon_texture() -> Texture2D:
	var objective: Dictionary = LEVEL_OBJECTIVES[level_index]
	if str(objective.type) == "collect":
		return TILE_TEXTURES[int(objective.kind)]
	return null

func _objective_complete() -> bool:
	var objective: Dictionary = LEVEL_OBJECTIVES[level_index]
	return str(objective.type) == "score" or objective_progress >= int(objective.target)

func _can_make_verdict() -> bool:
	return score >= int(LEVELS[level_index].target) and _objective_complete()

func _track_objective_matches(cells: Array[Vector2i], made_special: bool) -> void:
	var objective: Dictionary = LEVEL_OBJECTIVES[level_index]
	match str(objective.type):
		"collect":
			var wanted_kind: int = int(objective.kind)
			for cell in cells:
				if board[cell.x][cell.y] == wanted_kind:
					objective_progress = mini(objective_progress + 1, int(objective.target))
		"special":
			if made_special:
				objective_progress = mini(objective_progress + 1, int(objective.target))

func _update_stats() -> void:
	if is_instance_valid(score_label):
		score_label.text = "SCORE  %d / %d" % [score, LEVELS[level_index].target]
		moves_label.text = "MOVES LEFT  %d" % moves_left
		progress_bar.value = min(score, int(LEVELS[level_index].target))
		if is_instance_valid(objective_label) and objective_label.visible:
			objective_label.text = _objective_status_text()
		var can_verdict := _can_make_verdict()
		verdict_button.disabled = not can_verdict
		if score >= int(LEVELS[level_index].target) and not _objective_complete():
			message_label.text = "Score reached  ·  Finish the extra goal."
		elif can_verdict and message_label.text != "TARGET REACHED  ·  MAKE YOUR VERDICT":
			message_label.text = "TARGET REACHED  ·  MAKE YOUR VERDICT"

func _show_verdict() -> void:
	if busy or not _can_make_verdict():
		return
	busy = false
	_clear_screen()
	header_back.visible = true
	header_title.text = "FINAL DECISION · LEVEL %d" % (level_index + 1)
	var data: Dictionary = LEVELS[level_index]
	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	screen.add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style())
	panel.custom_minimum_size = Vector2(900, 470)
	center.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 9)
	panel.add_child(content)
	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 12)
	content.add_child(title_row)
	var verdict_title := _label("FINAL VERDICT", 34, Color("#b52d77"))
	verdict_title.add_theme_font_override("font", playful_font)
	verdict_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(verdict_title)
	var rating_row := HBoxContainer.new()
	rating_row.alignment = BoxContainer.ALIGNMENT_CENTER
	rating_row.add_theme_constant_override("separation", 6)
	title_row.add_child(rating_row)
	var rating_label := _label("RATING", 13, Color("#a64a80"))
	rating_label.add_theme_font_override("font", playful_font)
	rating_row.add_child(rating_label)
	star_labels.clear()
	for i in range(3):
		var star := _label("☆", 30, Color("#ae8ca0"))
		star.pivot_offset = Vector2(16, 16)
		rating_row.add_child(star)
		star_labels.append(star)
	content.add_child(_label(str(data.sender), 16, Color("#58354d")))
	var subject_value := _label(str(data.subject), 18, Color("#58354d"))
	subject_value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(subject_value)
	var message_card := PanelContainer.new()
	var message_style := StyleBoxFlat.new()
	message_style.bg_color = Color("#fff8fc")
	message_style.border_color = Color("#efc0da")
	message_style.set_border_width_all(1)
	message_style.set_corner_radius_all(14)
	message_style.set_content_margin_all(10)
	message_card.add_theme_stylebox_override("panel", message_style)
	var body := _label(str(data.body), 19, Color("#61465b"))
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message_card.add_child(body)
	content.add_child(message_card)
	var short_url := str(data.url).trim_prefix("https://").trim_prefix("http://")
	var url := _label(short_url, 15, Color("#a33c7b")); url.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; content.add_child(url)
	var clue_heading := _label("CLUES  ·  %d / 3" % discovered.size(), 21, Color("#a82e72"))
	clue_heading.add_theme_font_override("font", playful_font)
	content.add_child(clue_heading)
	message_label = _label("MAKE YOUR DECISION", 23, Color("#713851"))
	message_label.add_theme_font_override("font", playful_font)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(message_label)
	verdict_buttons = HBoxContainer.new()
	verdict_buttons.add_theme_constant_override("separation", 12)
	content.add_child(verdict_buttons)
	var legit := Button.new(); legit.text = "✅ LEGITIMATE"; legit.size_flags_horizontal = Control.SIZE_EXPAND_FILL; legit.custom_minimum_size.y = 58; legit.add_theme_font_size_override("font_size", 21); legit.add_theme_font_override("font", playful_font); _style_button(legit, Color("#22c98b")); legit.pressed.connect(_submit_verdict.bind(false)); verdict_buttons.add_child(legit)
	var phish := Button.new(); phish.text = "⚠ PHISHING"; phish.size_flags_horizontal = Control.SIZE_EXPAND_FILL; phish.custom_minimum_size.y = 58; phish.add_theme_font_size_override("font_size", 21); phish.add_theme_font_override("font", playful_font); _style_button(phish, Color("#f06b83")); phish.pressed.connect(_submit_verdict.bind(true)); verdict_buttons.add_child(phish)
	result_text = _label("", 19, Color("#703c5b")); result_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; content.add_child(result_text)
	explanation_panel = PanelContainer.new()
	var explanation_style := StyleBoxFlat.new()
	explanation_style.bg_color = Color("#fff3d6")
	explanation_style.border_color = Color("#efc76a")
	explanation_style.set_border_width_all(1)
	explanation_style.set_corner_radius_all(12)
	explanation_style.set_content_margin_all(8)
	explanation_panel.add_theme_stylebox_override("panel", explanation_style)
	explanation_label = _label("", 14, Color("#745322"))
	explanation_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	explanation_panel.add_child(explanation_label)
	explanation_panel.visible = false
	content.add_child(explanation_panel)

func _show_star_rating(stars_earned: int) -> void:
	for i in range(star_labels.size()):
		var star: Label = star_labels[i]
		star.text = "★" if i < stars_earned else "☆"
		star.add_theme_color_override("font_color", Color("#ffd45c") if i < stars_earned else Color("#65768b"))
		if i < stars_earned:
			star.scale = Vector2(0.4, 0.4)
			var tween := create_tween()
			tween.tween_interval(float(i) * 0.10)
			tween.tween_property(star, "scale", Vector2(1.2, 1.2), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tween.tween_property(star, "scale", Vector2.ONE, 0.10)

func _submit_verdict(player_says_phishing: bool) -> void:
	for child in verdict_buttons.get_children():
		child.disabled = true
	var data: Dictionary = LEVELS[level_index]
	var correct: bool = player_says_phishing == bool(data.phishing)
	for child in verdict_buttons.get_children():
		verdict_buttons.remove_child(child)
		child.queue_free()
	var stars_earned: int = 3 if correct else 1
	_show_star_rating(stars_earned)
	if correct:
		best_stars[level_index] = max(best_stars[level_index], stars_earned)
		unlocked_level = max(unlocked_level, mini(level_index + 2, LEVELS.size()))
		result_text.text = "🎉 Correct! Level complete. You earned %d stars." % stars_earned
		message_label.text = "Level cleared!"
		var next := Button.new()
		_style_button(next, Color("#ffb5d8"))
		next.custom_minimum_size.y = 52
		next.add_theme_font_size_override("font_size", 20)
		if level_index < LEVELS.size() - 1:
			next.text = "Next Level →"
			next.pressed.connect(_start_level.bind(level_index + 1))
		else:
			next.text = "🎊 All 9 levels complete! Return to map"
			next.pressed.connect(_show_map)
		verdict_buttons.add_child(next)
	else:
		best_stars[level_index] = max(best_stars[level_index], stars_earned)
		unlocked_level = max(unlocked_level, mini(level_index + 2, LEVELS.size()))
		result_text.text = "Not quite  ·  1 star. This message is %s." % ("phishing" if data.phishing else "legitimate")
		message_label.text = "Next level unlocked. You can retry this case or continue."
		if level_index < LEVELS.size() - 1:
			var next := Button.new()
			next.text = "NEXT LEVEL  →"
			next.custom_minimum_size.y = 52
			next.add_theme_font_size_override("font_size", 18)
			_style_button(next, Color("#ffb5d8"))
			next.pressed.connect(_start_level.bind(level_index + 1))
			verdict_buttons.add_child(next)
		var retry := Button.new(); retry.text = "Retry Level"; retry.custom_minimum_size.y = 52; retry.add_theme_font_size_override("font_size", 20); _style_button(retry, Color("#f4c95d")); retry.pressed.connect(_start_level.bind(level_index)); verdict_buttons.add_child(retry)
	explanation_label.text = "KEY SIGNS  ·  " + _verdict_explanation(level_index)
	explanation_panel.visible = true
	_save_progress()

func _verdict_explanation(index: int) -> String:
	match index:
		0: return "Lookalike sender, short-looking link, and urgent threat."
		1: return "Unknown sender, unofficial parcel domain, and a redelivery fee."
		2: return "Official sender and intranet link; no credential request."
		3: return "Lookalike admin domain asks for a password and 2FA code."
		4: return "Official student portal; no pressure or sensitive-data request."
		5: return "Unknown sharing domain, deletion threat, and password request."
		6: return "Routine university notice; no link or sensitive-data request."
		7: return "Unknown number, unofficial portal domain, and same-day threat."
		8: return "Lookalike refund domain asks for bank details, password, and code."
		_: return "Review the sender, link, and any request for sensitive information."

func _init_board() -> void:
	board.clear()
	specials.clear()
	pending_firewall_kind = -1
	pending_firewall_cells.clear()
	pending_power_combo = false
	pending_power_combo_cells.clear()
	hinted_cells.clear()
	var layout: Array = LEVEL_LAYOUTS[level_index]
	for r in range(BOARD_SIZE):
		var row: Array[int] = []
		var special_row: Array[int] = []
		for c in range(BOARD_SIZE):
			if str(layout[r]).substr(c, 1) == "#":
				row.append(BLOCKED_TILE)
				special_row.append(SPECIAL_NONE)
				continue
			var kind := randi_range(0, TILE_NAMES.size() - 1)
			while (c >= 2 and row[c - 1] >= 0 and row[c - 2] >= 0 and row[c - 1] == kind and row[c - 2] == kind) or (r >= 2 and board[r - 1][c] >= 0 and board[r - 2][c] >= 0 and board[r - 1][c] == kind and board[r - 2][c] == kind):
				kind = randi_range(0, TILE_NAMES.size() - 1)
			row.append(kind)
			special_row.append(SPECIAL_NONE)
		board.append(row)
		specials.append(special_row)
	if _find_possible_move().is_empty():
		_init_board()

func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _make_special_tile_guide() -> PanelContainer:
	var panel := PanelContainer.new()
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#e7f7ff")
	panel_style.border_color = Color("#8bd3df")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(16)
	panel_style.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", panel_style)
	var guide_content := VBoxContainer.new()
	guide_content.add_theme_constant_override("separation", 4)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 7)
	var match_label := _label("MATCH 4", 13, Color("#397f8a"))
	match_label.add_theme_font_override("font", playful_font)
	row.add_child(match_label)
	for i in range(4):
		row.add_child(_make_guide_tile(4, false))
	row.add_child(_label("→", 22, Color("#438e9b")))
	row.add_child(_make_guide_tile(4, true))
	var effect_label := _label("CLEAR A ROW\nOR COLUMN", 12, Color("#397f8a"))
	effect_label.add_theme_font_override("font", playful_font)
	row.add_child(effect_label)
	guide_content.add_child(row)
	var firewall_hint := _label("MATCH 5  →  FIREWALL: swap to clear every tile with the same symbol.", 12, Color("#98600b"))
	firewall_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	guide_content.add_child(firewall_hint)
	var combo_hint := _label("SWAP TWO SPECIAL TILES  →  POWER COMBO!", 12, Color("#147987"))
	combo_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	guide_content.add_child(combo_hint)
	panel.add_child(guide_content)
	return panel

func _make_guide_tile(kind: int, special: bool) -> Control:
	var tile := Control.new()
	var tile_size := Vector2(38, 38) if not special else Vector2(46, 46)
	tile.custom_minimum_size = tile_size
	if special:
		var glow := Panel.new()
		glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var glow_style := StyleBoxFlat.new()
		glow_style.bg_color = Color(1.0, 0.83, 0.32, 0.28)
		glow_style.border_color = Color("#fff2a5")
		glow_style.set_border_width_all(2)
		glow_style.set_corner_radius_all(24)
		glow_style.shadow_color = Color(0.96, 0.62, 0.18, 0.72)
		glow_style.shadow_size = 9
		glow_style.shadow_offset = Vector2(0, 2)
		glow.add_theme_stylebox_override("panel", glow_style)
		tile.add_child(glow)
	var icon := _ui_icon(TILE_TEXTURES[kind], tile_size - Vector2(4, 4), Color.WHITE)
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tile.add_child(icon)
	if special:
		var direction := _label("↔", 13, Color("#9a5a22"))
		direction.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		direction.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		direction.custom_minimum_size = Vector2(20, 18)
		direction.position = Vector2(tile_size.x - 19, tile_size.y - 18)
		direction.add_theme_color_override("font_shadow_color", Color.WHITE)
		direction.add_theme_constant_override("shadow_offset_x", 1)
		direction.add_theme_constant_override("shadow_offset_y", 1)
		tile.add_child(direction)
	return tile

func _make_info_badge(text: String, accent: Color) -> PanelContainer:
	var badge := PanelContainer.new()
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(accent.r, accent.g, accent.b, 0.12)
	style.border_color = Color(accent.r, accent.g, accent.b, 0.48)
	style.set_border_width_all(1)
	style.set_corner_radius_all(14)
	style.set_content_margin(SIDE_LEFT, 10)
	style.set_content_margin(SIDE_TOP, 4)
	style.set_content_margin(SIDE_RIGHT, 10)
	style.set_content_margin(SIDE_BOTTOM, 4)
	badge.add_theme_stylebox_override("panel", style)
	var label := _label(text, 12, accent.darkened(0.35))
	label.add_theme_font_override("font", playful_font)
	badge.add_child(label)
	return badge

func _ui_icon(texture: Texture2D, icon_size: Vector2, tint: Color) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = texture
	icon.custom_minimum_size = icon_size
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.modulate = tint
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon

extends Node3D

const PlayerController = preload("res://player.gd")

var chat_messages: VBoxContainer
var chat_input: LineEdit
var chat_status: Label

const VIDEOS = [
	{"title": "Big Buck Bunny · 4K", "creator": "Blender Studio", "views": "2.4M views", "url": "https://www.youtube.com/watch?v=aqz-KE-bpKQ", "color": Color("#7654e8")},
	{"title": "A journey through space", "creator": "The Void Cinema", "views": "18K views", "url": "https://www.youtube.com/watch?v=libKVRa01L8", "color": Color("#28528f")},
	{"title": "Ocean dreams", "creator": "Slow Scenes", "views": "96K views", "url": "https://www.youtube.com/watch?v=1ZYbU82GVz4", "color": Color("#287c91")}
]

func _ready() -> void:
	_build_world()
	_build_interface()

func _build_world() -> void:
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color("#090716")
	sky_material.sky_horizon_color = Color("#21133c")
	sky_material.ground_bottom_color = Color("#090716")
	sky_material.ground_horizon_color = Color("#21133c")
	sky.sky_material = sky_material
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#8b6bd1")
	env.ambient_light_energy = 0.35
	environment.environment = env
	add_child(environment)

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-55, -25, 0)
	key_light.light_color = Color("#b69aff")
	key_light.light_energy = 0.55
	add_child(key_light)

	var floor := MeshInstance3D.new()
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(70, 70)
	floor.mesh = floor_mesh
	floor.position.y = -0.08
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color("#171328")
	floor_material.metallic = 0.25
	floor_material.roughness = 0.72
	floor.material_override = floor_material
	add_child(floor)

	var floor_body := StaticBody3D.new()
	var floor_collision := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(70, 0.2, 70)
	floor_collision.shape = floor_shape
	floor_collision.position.y = -0.1
	floor_body.add_child(floor_collision)
	add_child(floor_body)

	# Glowing lobby lanes and light pylons make the space readable at a glance.
	for i in range(-4, 5):
		var line := MeshInstance3D.new()
		var line_mesh := BoxMesh.new()
		line_mesh.size = Vector3(0.035, 0.018, 48)
		line.mesh = line_mesh
		line.position = Vector3(float(i) * 2.5, 0.015, -8)
		var line_mat := StandardMaterial3D.new()
		line_mat.albedo_color = Color("#633ce0")
		line_mat.emission_enabled = true
		line_mat.emission = Color("#633ce0")
		line_mat.emission_energy_multiplier = 0.8
		line.material_override = line_mat
		add_child(line)

	for i in range(8):
		var side := -1.0 if i % 2 == 0 else 1.0
		var pillar := MeshInstance3D.new()
		var pillar_mesh := CylinderMesh.new()
		pillar_mesh.top_radius = 0.18
		pillar_mesh.bottom_radius = 0.38
		pillar_mesh.height = 4.2 + float(i % 3) * 0.6
		pillar.mesh = pillar_mesh
		pillar.position = Vector3(side * (7.5 + float(i % 2)), pillar_mesh.height / 2.0, -4.0 - float(i) * 3.2)
		var pillar_mat := StandardMaterial3D.new()
		pillar_mat.albedo_color = Color("#291b50")
		pillar_mat.emission_enabled = true
		pillar_mat.emission = Color("#743df2") if i % 2 == 0 else Color("#2aa8c9")
		pillar_mat.emission_energy_multiplier = 0.65
		pillar.material_override = pillar_mat
		add_child(pillar)

	# A bright social stage sits at the end of the lobby.
	_add_box(Vector3(0, 0.3, -15), Vector3(8.5, 0.6, 4.5), Color("#34215f"), true)
	_add_box(Vector3(0, 2.8, -17.2), Vector3(7.2, 4.2, 0.22), Color("#120e22"), false)
	_add_box(Vector3(0, 2.8, -17.05), Vector3(6.7, 3.7, 0.08), Color("#462c91"), true)
	_add_box(Vector3(0, 0.65, -12.65), Vector3(9.5, 0.12, 0.12), Color("#a17aff"), true)

	# Soft accent lights add color without expensive effects or assets.
	_add_light(Vector3(-5, 3.2, -8), Color("#8b50ff"), 2.1, 10.0)
	_add_light(Vector3(5, 3.2, -8), Color("#27b7d2"), 1.8, 9.0)
	_add_light(Vector3(0, 4, -17), Color("#8c65ff"), 2.0, 11.0)

	var player := CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PlayerController)
	var body_shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.35
	capsule.height = 1.8
	body_shape.shape = capsule
	body_shape.position.y = 0.9
	player.add_child(body_shape)
	var camera := Camera3D.new()
	camera.position.y = 1.62
	camera.current = true
	player.add_child(camera)
	player.position = Vector3(0, 0.02, 4)
	add_child(player)

func _add_box(at: Vector3, dimensions: Vector3, color: Color, glow: bool) -> void:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	node.mesh = mesh
	node.position = at
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.55
	if glow:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 0.7
	node.material_override = material
	add_child(node)

func _add_light(at: Vector3, color: Color, energy: float, distance: float) -> void:
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = color
	light.light_energy = energy
	light.omni_range = distance
	light.shadow_enabled = false
	add_child(light)

func _build_interface() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)

	var top := _panel(root, Vector2(0, 0), Vector2(0, 72), Vector2(1, 0), Vector2(0, 72), Color("#100d1c"))
	var top_row := HBoxContainer.new()
	top_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	top_row.add_theme_constant_override("separation", 14)
	top.add_child(top_row)
	var top_margin := MarginContainer.new()
	top_margin.add_theme_constant_override("margin_left", 24)
	top_margin.add_theme_constant_override("margin_right", 24)
	top_margin.add_theme_constant_override("margin_top", 12)
	top_margin.add_theme_constant_override("margin_bottom", 12)
	top_row.add_child(top_margin)
	var top_content := HBoxContainer.new()
	top_content.add_theme_constant_override("separation", 14)
	top_margin.add_child(top_content)
	var brand := Label.new()
	brand.text = "◈  VOID"
	brand.add_theme_font_size_override("font_size", 25)
	brand.add_theme_color_override("font_color", Color("#c7b1ff"))
	top_content.add_child(brand)
	var tagline := Label.new()
	tagline.text = "your corner of the universe"
	tagline.add_theme_color_override("font_color", Color("#938ba7"))
	tagline.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_content.add_child(tagline)
	var world_hint := Label.new()
	world_hint.text = "WASD to explore  ·  Space to jump"
	world_hint.add_theme_color_override("font_color", Color("#aaa2bc"))
	top_content.add_child(world_hint)

	var sidebar := _panel(root, Vector2(0, 72), Vector2(220, 0), Vector2(0, 1), Vector2(220, 0), Color("#100d1c"))
	var side_margin := MarginContainer.new()
	side_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	side_margin.add_theme_constant_override("margin_left", 16)
	side_margin.add_theme_constant_override("margin_right", 16)
	side_margin.add_theme_constant_override("margin_top", 22)
	sidebar.add_child(side_margin)
	var nav := VBoxContainer.new()
	nav.add_theme_constant_override("separation", 10)
	side_margin.add_child(nav)
	var nav_title := _label("YOUR SPACE", 12, "#777087")
	nav.add_child(nav_title)
	for item in ["⌂   Discover", "▶   Watch", "◉   Rooms", "☆   Saved"]:
		var button := Button.new()
		button.text = item
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size.y = 42
		button.add_theme_color_override("font_color", Color("#d9d3e6"))
		button.add_theme_stylebox_override("normal", _style("#1b1729", 10))
		button.add_theme_stylebox_override("hover", _style("#2a2040", 10))
		nav.add_child(button)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	nav.add_child(spacer)
	var room_title := _label("HAPPENING NOW", 12, "#777087")
	nav.add_child(room_title)
	var room_info := _label("●  Late night lounge\n    24 people hanging out", 13, "#c7bfd4")
	nav.add_child(room_info)

	var content_panel := _panel(root, Vector2(238, 92), Vector2(-330, -18), Vector2(1, 1), Vector2(-330, -18), Color("#100d1c"))
	var content_scroll := ScrollContainer.new()
	content_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content_panel.add_child(content_scroll)
	var content_margin := MarginContainer.new()
	content_margin.add_theme_constant_override("margin_left", 22)
	content_margin.add_theme_constant_override("margin_right", 22)
	content_margin.add_theme_constant_override("margin_top", 22)
	content_margin.add_theme_constant_override("margin_bottom", 24)
	content_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_scroll.add_child(content_margin)
	var feed := VBoxContainer.new()
	feed.add_theme_constant_override("separation", 14)
	content_margin.add_child(feed)
	feed.add_child(_label("Welcome to the Void", 26, "#f2edff"))
	feed.add_child(_label("A little place to watch, chat, and drift around.", 14, "#a69db8"))

	var featured := _panel(feed, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Color("#241a3b"))
	featured.custom_minimum_size = Vector2(0, 150)
	var featured_margin := MarginContainer.new()
	featured_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	featured_margin.add_theme_constant_override("margin_left", 20)
	featured_margin.add_theme_constant_override("margin_right", 20)
	featured_margin.add_theme_constant_override("margin_top", 16)
	featured_margin.add_theme_constant_override("margin_bottom", 16)
	featured.add_child(featured_margin)
	var feature_col := VBoxContainer.new()
	feature_col.add_theme_constant_override("separation", 9)
	featured_margin.add_child(feature_col)
	feature_col.add_child(_label("✦  FEATURED IN THE VOID", 12, "#b59aff"))
	feature_col.add_child(_label("Settle in. Find something good.", 21, "#ffffff"))
	feature_col.add_child(_label("Open a video to watch in your browser, then come back and chat.", 13, "#c2b9d1"))
	var featured_button := _button("▶   Play featured video", "#7654e8")
	featured_button.pressed.connect(_open_video.bind(VIDEOS[0]["url"]))
	feature_col.add_child(featured_button)

	feed.add_child(_label("Trending videos", 20, "#f2edff"))
	feed.add_child(_label("A few things the community is watching", 13, "#a69db8"))
	for video in VIDEOS:
		var card := _panel(feed, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Color("#191526"))
		card.custom_minimum_size = Vector2(0, 96)
		var card_row := HBoxContainer.new()
		card_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		card_row.add_theme_constant_override("separation", 15)
		card.add_child(card_row)
		var thumb := ColorRect.new()
		thumb.color = video["color"]
		thumb.custom_minimum_size = Vector2(130, 88)
		card_row.add_child(thumb)
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		details.add_child(_label(video["title"], 16, "#eee9f8"))
		details.add_child(_label(video["creator"] + "  ·  " + video["views"], 12, "#a69db8"))
		var play := _button("▶  Watch video", "#2d2344")
		play.pressed.connect(_open_video.bind(video["url"]))
		details.add_child(play)
		card_row.add_child(details)

	_build_chat_panel(root)

func _build_chat_panel(root: Control) -> void:
	var panel := _panel(root, Vector2(-316, 88), Vector2(-18, -18), Vector2(1, 1), Vector2(-18, -18), Color("#100d1c"))
	var margins := MarginContainer.new()
	margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margins.add_theme_constant_override("margin_left", 15)
	margins.add_theme_constant_override("margin_right", 15)
	margins.add_theme_constant_override("margin_top", 16)
	margins.add_theme_constant_override("margin_bottom", 14)
	panel.add_child(margins)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	margins.add_child(column)
	column.add_child(_label("Lounge chat", 19, "#f2edff"))
	column.add_child(_label("●  24 people here", 12, "#74d6a1"))
	var divider := HSeparator.new()
	column.add_child(divider)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	chat_messages = VBoxContainer.new()
	chat_messages.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chat_messages.add_theme_constant_override("separation", 12)
	scroll.add_child(chat_messages)
	_add_message("Nova", "Anyone found a good film for tonight?", "#bd9cff")
	_add_message("pixelpilot", "The featured pick is a classic 🐰", "#62c6d6")
	_add_message("Mira", "This lobby is such a vibe ✨", "#f0a2ce")
	var input_row := HBoxContainer.new()
	input_row.add_theme_constant_override("separation", 7)
	column.add_child(input_row)
	chat_input = LineEdit.new()
	chat_input.placeholder_text = "Say something..."
	chat_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chat_input.text_submitted.connect(_send_chat)
	input_row.add_child(chat_input)
	var send := _button("Send", "#7654e8")
	send.pressed.connect(_send_chat.bind(""))
	input_row.add_child(send)
	chat_status = _label("Prototype chat · messages stay on this device", 10, "#777087")
	column.add_child(chat_status)

func _add_message(author: String, message: String, tint: String) -> void:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	var name_label := _label(author, 12, tint)
	row.add_child(name_label)
	var body := _label(message, 13, "#d8d2e2")
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(body)
	chat_messages.add_child(row)

func _send_chat(_submitted_text: String = "") -> void:
	var text := chat_input.text.strip_edges()
	if text.is_empty():
		return
	_add_message("you", text, "#b59aff")
	chat_input.clear()
	chat_status.text = "Sent locally · connect a server for live chat"

func _open_video(url: String) -> void:
	OS.shell_open(url)
	if chat_status != null:
		chat_status.text = "Video opened in your browser · chat is still here"

func _panel(parent: Control, pos: Vector2, size: Vector2, anchor: Vector2, anchor_end: Vector2, color: Color) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.anchor_left = anchor.x
	panel.anchor_top = anchor.y
	panel.anchor_right = anchor_end.x
	panel.anchor_bottom = anchor_end.y
	panel.offset_left = pos.x
	panel.offset_top = pos.y
	panel.offset_right = size.x
	panel.offset_bottom = size.y
	panel.add_theme_stylebox_override("panel", _style(color.to_html(), 12))
	parent.add_child(panel)
	return panel

func _style(color: String, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(color)
	style.set_corner_radius_all(radius)
	style.border_color = Color("#2b2440")
	style.set_border_width_all(1)
	return style

func _label(text: String, size: int, color: String) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", Color(color))
	return label

func _button(text: String, color: String) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.y = 34
	button.add_theme_color_override("font_color", Color("#ffffff"))
	button.add_theme_stylebox_override("normal", _style(color, 8))
	button.add_theme_stylebox_override("hover", _style("#8b6af0", 8))
	return button

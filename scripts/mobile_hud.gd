extends CanvasLayer

func _ready() -> void:
    _add_status_panel()
    _add_controls()

func _add_status_panel() -> void:
    var panel := PanelContainer.new()
    panel.position = Vector2(18, 16)
    panel.custom_minimum_size = Vector2(290, 64)
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.035, 0.055, 0.07, 0.78)
    style.corner_radius_top_left = 10
    style.corner_radius_top_right = 10
    style.corner_radius_bottom_left = 10
    style.corner_radius_bottom_right = 10
    panel.add_theme_stylebox_override("panel", style)
    add_child(panel)

    var labels := VBoxContainer.new()
    labels.add_theme_constant_override("separation", 2)
    panel.add_child(labels)
    var title := Label.new()
    title.text = "PHILIPPINES LIFE  •  OPEN WORLD"
    title.add_theme_font_size_override("font_size", 17)
    title.add_theme_color_override("font_color", Color(0.96, 0.91, 0.78))
    labels.add_child(title)
    var subtitle := Label.new()
    subtitle.text = "BAYBAYIN DISTRICT  |  DRIVEABLE VEHICLES"
    subtitle.add_theme_font_size_override("font_size", 11)
    subtitle.add_theme_color_override("font_color", Color(0.72, 0.82, 0.84))
    labels.add_child(subtitle)

func _add_controls() -> void:
    _make_button("▲", Vector2(106, -150), "move_forward", false)
    _make_button("▼", Vector2(106, -48), "move_back", false)
    _make_button("◀", Vector2(54, -99), "move_left", false)
    _make_button("▶", Vector2(158, -99), "move_right", false)
    _make_button("JUMP", Vector2(-112, -76), "jump", true)
    _make_button("DRIVE / EXIT", Vector2(-120, -158), "interact", true)

func _make_button(caption: String, offset: Vector2, action: String, right_side: bool) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(76, 66) if caption != "JUMP" else Vector2(96, 66)
    button.anchor_left = 1.0 if right_side else 0.0
    button.anchor_right = 1.0 if right_side else 0.0
    button.anchor_top = 1.0
    button.anchor_bottom = 1.0
    button.position = offset - Vector2(button.custom_minimum_size.x / 2.0, button.custom_minimum_size.y / 2.0)
    button.focus_mode = Control.FOCUS_NONE
    button.add_theme_font_size_override("font_size", 19)
    button.add_theme_color_override("font_color", Color(1, 1, 1))
    var button_style := StyleBoxFlat.new()
    button_style.bg_color = Color(0.04, 0.08, 0.10, 0.72)
    button_style.border_color = Color(0.72, 0.82, 0.78, 0.72)
    button_style.set_border_width_all(1)
    button_style.corner_radius_top_left = 12
    button_style.corner_radius_top_right = 12
    button_style.corner_radius_bottom_left = 12
    button_style.corner_radius_bottom_right = 12
    button.add_theme_stylebox_override("normal", button_style)
    button.add_theme_stylebox_override("hover", button_style)
    button.add_theme_stylebox_override("pressed", button_style)
    button.button_down.connect(func(): Input.action_press(action))
    button.button_up.connect(func(): Input.action_release(action))
    add_child(button)

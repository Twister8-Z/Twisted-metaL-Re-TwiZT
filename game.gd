extends Node3D

var player: ReTwiztCar
var bots: Array[ReTwiztCar] = []
var move_axis := Vector2.ZERO
var hud_label: Label
var health_bar: ProgressBar
var status_label: Label
var mobile_ui: CanvasLayer
var camera_rig: Node3D
var game_over := false

func _ready() -> void:
    _setup_input()
    _make_environment()
    _make_arena()
    _make_player()
    _make_bots()
    _make_camera()
    _make_ui()

func _process(_delta: float) -> void:
    if is_instance_valid(player):
        health_bar.value = player.health
        hud_label.text = "RE-TWIZT  //  ARENA     RIVALS: %d" % bots.size()
        if player.health <= 0.0 and not game_over:
            game_over = true
            status_label.text = "VEHICLE DISABLED  —  TAP RESTART"
            status_label.visible = true
    else:
        if not game_over:
            game_over = true
            status_label.text = "VEHICLE DISABLED  —  TAP RESTART"
            status_label.visible = true
    bots = bots.filter(func(b): return is_instance_valid(b))

func _setup_input() -> void:
    _add_key("accelerate", KEY_W)
    _add_key("accelerate", KEY_UP)
    _add_key("reverse", KEY_S)
    _add_key("reverse", KEY_DOWN)
    _add_key("steer_left", KEY_A)
    _add_key("steer_left", KEY_LEFT)
    _add_key("steer_right", KEY_D)
    _add_key("steer_right", KEY_RIGHT)
    _add_key("boost", KEY_SHIFT)
    _add_key("fire", KEY_CTRL)
    _add_key("fire", KEY_SPACE)
    if not InputMap.has_action("handbrake"):
        InputMap.add_action("handbrake")

func _add_key(action: String, key: Key) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)
    var ev := InputEventKey.new()
    ev.physical_keycode = key
    InputMap.action_add_event(action, ev)

func _make_environment() -> void:
    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.45, 0.48, 0.55)
    env.ambient_light_energy = 0.65
    world.environment = env
    add_child(world)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -25, 0)
    sun.light_energy = 1.1
    add_child(sun)

func _make_arena() -> void:
    _add_box("Arena Floor", Vector3(0, -0.6, 0), Vector3(92, 1, 92), Color(0.12,0.13,0.15))
    _add_box("North Wall", Vector3(0, 2, -45), Vector3(92, 5, 1), Color(0.25,0.26,0.28))
    _add_box("South Wall", Vector3(0, 2, 45), Vector3(92, 5, 1), Color(0.25,0.26,0.28))
    _add_box("East Wall", Vector3(45, 2, 0), Vector3(1, 5, 92), Color(0.25,0.26,0.28))
    _add_box("West Wall", Vector3(-45, 2, 0), Vector3(1, 5, 92), Color(0.25,0.26,0.28))
    for i in range(10):
        var angle := TAU * float(i) / 10.0
        var pos := Vector3(cos(angle) * 24.0, 1.1, sin(angle) * 24.0)
        _add_box("Concrete Cover", pos, Vector3(4.5, 2.2, 3.2), Color(0.23,0.24,0.26), angle)

func _add_box(label: String, pos: Vector3, dimensions: Vector3, color: Color, yaw := 0.0) -> void:
    var body := StaticBody3D.new()
    body.name = label
    body.position = pos
    body.rotation.y = yaw
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = dimensions
    mesh.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.9
    mesh.material_override = mat
    body.add_child(mesh)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = dimensions
    collision.shape = shape
    body.add_child(collision)
    add_child(body)

func _make_player() -> void:
    player = ReTwiztCar.new()
    player.is_player = true
    player.position = Vector3(0, 0.8, 28)
    player.rotation.y = PI
    add_child(player)

func _make_bots() -> void:
    for i in range(3):
        var bot := ReTwiztCar.new()
        bot.is_player = false
        bot.max_health = 75.0
        bot.position = Vector3((i - 1) * 16.0, 0.8, -23.0)
        bot.rotation.y = 0.0
        bot.target = player
        add_child(bot)
        bots.append(bot)

func _make_camera() -> void:
    camera_rig = Node3D.new()
    add_child(camera_rig)
    var camera := Camera3D.new()
    camera.position = Vector3(0, 7.5, 12.5)
    camera.rotation_degrees = Vector3(-23, 0, 0)
    camera.current = true
    camera_rig.add_child(camera)

func _physics_process(delta: float) -> void:
    if is_instance_valid(player) and is_instance_valid(camera_rig):
        var desired := player.global_position + Vector3(0, 0, 0)
        camera_rig.global_position = camera_rig.global_position.lerp(desired, 1.0 - exp(-5.0 * delta))
        camera_rig.global_rotation.y = lerp_angle(camera_rig.global_rotation.y, player.global_rotation.y, 1.0 - exp(-4.0 * delta))

func _make_ui() -> void:
    mobile_ui = CanvasLayer.new()
    add_child(mobile_ui)
    var root_ui := Control.new()
    root_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mobile_ui.add_child(root_ui)

    hud_label = Label.new()
    hud_label.position = Vector2(24, 18)
    hud_label.add_theme_font_size_override("font_size", 24)
    hud_label.add_theme_color_override("font_color", Color.WHITE)
    root_ui.add_child(hud_label)

    health_bar = ProgressBar.new()
    health_bar.position = Vector2(24, 55)
    health_bar.size = Vector2(250, 20)
    health_bar.max_value = 100
    health_bar.value = 100
    root_ui.add_child(health_bar)

    status_label = Label.new()
    status_label.text = ""
    status_label.visible = false
    status_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    status_label.add_theme_font_size_override("font_size", 30)
    status_label.add_theme_color_override("font_color", Color(1,0.82,0.55))
    root_ui.add_child(status_label)

    var stick := preload("res://scripts/touch_stick.gd").new()
    stick.anchor_left = 0.02
    stick.anchor_right = 0.02
    stick.anchor_top = 1.0
    stick.anchor_bottom = 1.0
    stick.offset_left = 12
    stick.offset_top = -205
    stick.offset_right = 202
    stick.offset_bottom = -15
    root_ui.add_child(stick)
    stick.changed.connect(_on_stick_changed)

    _add_hold_button(root_ui, "ACCEL", Vector2(1,1), Vector2(-150,-185), Vector2(125,125), "accelerate")
    _add_hold_button(root_ui, "REVERSE", Vector2(1,1), Vector2(-290,-80), Vector2(110,85), "reverse")
    _add_hold_button(root_ui, "BOOST", Vector2(1,1), Vector2(-290,-190), Vector2(110,85), "boost")
    _add_hold_button(root_ui, "HANDBRAKE", Vector2(1,1), Vector2(-420,-80), Vector2(110,85), "handbrake")
    _add_hold_button(root_ui, "FIRE", Vector2(1,0), Vector2(-155,145), Vector2(125,110), "fire")

    var restart := Button.new()
    restart.text = "RESTART"
    restart.position = Vector2(24, 90)
    restart.size = Vector2(130, 44)
    restart.pressed.connect(_restart)
    root_ui.add_child(restart)

func _add_hold_button(parent: Control, label: String, anchor: Vector2, pos: Vector2, dimensions: Vector2, action: String) -> void:
    var button := Button.new()
    button.text = label
    button.anchor_left = anchor.x
    button.anchor_right = anchor.x
    button.anchor_top = anchor.y
    button.anchor_bottom = anchor.y
    button.offset_left = pos.x
    button.offset_top = pos.y
    button.offset_right = pos.x + dimensions.x
    button.offset_bottom = pos.y + dimensions.y
    button.add_theme_font_size_override("font_size", 17)
    button.button_down.connect(func(): _set_action(action, true))
    button.button_up.connect(func(): _set_action(action, false))
    parent.add_child(button)

func _set_action(action: String, pressed: bool) -> void:
    if action == "accelerate":
        if pressed: Input.action_press("accelerate")
        else: Input.action_release("accelerate")
    elif action == "reverse":
        if pressed: Input.action_press("reverse")
        else: Input.action_release("reverse")
    elif action == "boost":
        if pressed: Input.action_press("boost")
        else: Input.action_release("boost")
    elif action == "fire":
        if pressed: Input.action_press("fire")
        else: Input.action_release("fire")
    elif action == "handbrake":
        if pressed: Input.action_press("handbrake")
        else: Input.action_release("handbrake")

func _on_stick_changed(value: Vector2) -> void:
    Input.action_release("steer_left")
    Input.action_release("steer_right")
    if value.x < -0.15: Input.action_press("steer_left", absf(value.x))
    if value.x > 0.15: Input.action_press("steer_right", absf(value.x))

func _restart() -> void:
    get_tree().reload_current_scene()

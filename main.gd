extends Node3D

const CITY_BLOCKS := 5
const BLOCK_SIZE := 34.0
const ROAD_SIZE := 12.0
const PLAYER_SPEED := 8.0
const CAR_SPEED := 19.0

var player: CharacterBody3D
var car: CharacterBody3D
var camera: Camera3D
var driving := false
var move_input := Vector2.ZERO
var joy_origin := Vector2.ZERO
var joy_touch := -1
var mission_target := Vector3(48, 0, -48)
var mission_done := false
var hud: CanvasLayer
var status_label: Label
var mission_label: Label
var enter_button: Button
var touch_buttons := {}

func _ready() -> void:
    _build_world()
    _build_player()
    _build_car()
    _build_camera()
    _build_hud()
    _place_camera()
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _mat(color: Color, roughness := 0.9) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = roughness
    return m

func _box(parent: Node3D, size: Vector3, pos: Vector3, material: Material, collision := false) -> MeshInstance3D:
    var mesh := BoxMesh.new()
    mesh.size = size
    var instance := MeshInstance3D.new()
    instance.mesh = mesh
    instance.material_override = material
    instance.position = pos
    parent.add_child(instance)
    if collision:
        var body := StaticBody3D.new()
        var shape := CollisionShape3D.new()
        var box_shape := BoxShape3D.new()
        box_shape.size = size
        shape.shape = box_shape
        body.add_child(shape)
        body.position = pos
        parent.add_child(body)
    return instance

func _build_world() -> void:
    var ground_mat := _mat(Color(0.22, 0.34, 0.29))
    var road_mat := _mat(Color(0.105, 0.12, 0.14))
    var line_mat := _mat(Color(0.88, 0.78, 0.48))
    var building_mats := [
        _mat(Color(0.42, 0.48, 0.54)), _mat(Color(0.57, 0.48, 0.39)),
        _mat(Color(0.31, 0.40, 0.48)), _mat(Color(0.66, 0.62, 0.52)),
        _mat(Color(0.36, 0.43, 0.40))
    ]
    _box(self, Vector3(500, 1, 500), Vector3(0, -0.55, 0), ground_mat, true)
    for i in range(-CITY_BLOCKS, CITY_BLOCKS + 1):
        var p := float(i) * BLOCK_SIZE
        _box(self, Vector3(ROAD_SIZE, 0.08, 500), Vector3(p, 0.02, 0), road_mat)
        _box(self, Vector3(500, 0.08, ROAD_SIZE), Vector3(0, 0.025, p), road_mat)
        for offset in range(-220, 221, 12):
            _box(self, Vector3(0.22, 0.025, 4.2), Vector3(p, 0.08, offset), line_mat)
            _box(self, Vector3(4.2, 0.025, 0.22), Vector3(offset, 0.08, p), line_mat)
    for x in range(-CITY_BLOCKS, CITY_BLOCKS):
        for z in range(-CITY_BLOCKS, CITY_BLOCKS):
            var cx := (float(x) + 0.5) * BLOCK_SIZE
            var cz := (float(z) + 0.5) * BLOCK_SIZE
            var height := 9.0 + float(((x * 7 + z * 11) % 5 + 5) % 5) * 4.2
            var width := 18.0 + float((x + z + 20) % 3) * 2.0
            var depth := 18.0 + float((x * 2 - z + 30) % 3) * 2.0
            var idx := int(abs(x * 3 + z * 5)) % building_mats.size()
            _box(self, Vector3(width, height, depth), Vector3(cx, height * 0.5, cz), building_mats[idx], true)
            var roof_mat := _mat(Color(0.16, 0.22, 0.27))
            _box(self, Vector3(width * 0.72, 0.7, depth * 0.72), Vector3(cx, height + 0.35, cz), roof_mat)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.25
    add_child(sun)
    var env := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    environment.sky = Sky.new()
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.58, 0.67, 0.78)
    environment.ambient_light_energy = 0.65
    env.environment = environment
    add_child(env)
    _make_tree(Vector3(9, 0, 10))
    _make_tree(Vector3(-8, 0, 42))
    _make_tree(Vector3(42, 0, 9))
    _make_tree(Vector3(-42, 0, -10))

func _make_tree(pos: Vector3) -> void:
    var trunk := _mat(Color(0.28, 0.18, 0.11))
    var leaves := _mat(Color(0.12, 0.34, 0.20))
    _box(self, Vector3(0.8, 4, 0.8), pos + Vector3(0, 2, 0), trunk)
    var crown := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 2.3
    sphere.height = 4.6
    crown.mesh = sphere
    crown.material_override = leaves
    crown.position = pos + Vector3(0, 5, 0)
    add_child(crown)

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.position = Vector3(0, 1.15, 5)
    add_child(player)
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.48
    capsule.height = 1.9
    var visual := MeshInstance3D.new()
    visual.mesh = capsule
    visual.material_override = _mat(Color(0.12, 0.16, 0.22))
    visual.position.y = 0.05
    player.add_child(visual)
    var shape := CollisionShape3D.new()
    var capsule_shape := CapsuleShape3D.new()
    capsule_shape.radius = 0.48
    capsule_shape.height = 1.9
    shape.shape = capsule_shape
    player.add_child(shape)

func _build_car() -> void:
    car = CharacterBody3D.new()
    car.position = Vector3(4, 0.8, 5)
    add_child(car)
    _box(car, Vector3(2.2, 0.8, 4.4), Vector3(0, 0.1, 0), _mat(Color(0.035, 0.055, 0.075), 0.35))
    _box(car, Vector3(1.7, 0.72, 2.0), Vector3(0, 0.78, -0.2), _mat(Color(0.20, 0.32, 0.39), 0.25))
    for side in [-1.0, 1.0]:
        for front in [-1.0, 1.0]:
            var wheel := MeshInstance3D.new()
            var cylinder := CylinderMesh.new()
            cylinder.top_radius = 0.43
            cylinder.bottom_radius = 0.43
            cylinder.height = 0.28
            wheel.mesh = cylinder
            wheel.material_override = _mat(Color(0.025, 0.025, 0.03))
            wheel.rotation_degrees.z = 90
            wheel.position = Vector3(side * 1.12, -0.12, front * 1.35)
            car.add_child(wheel)

func _build_camera() -> void:
    camera = Camera3D.new()
    camera.current = true
    camera.fov = 72
    add_child(camera)

func _build_hud() -> void:
    hud = CanvasLayer.new()
    add_child(hud)
    var panel := ColorRect.new()
    panel.color = Color(0.025, 0.04, 0.055, 0.78)
    panel.position = Vector2(18, 18)
    panel.size = Vector2(330, 84)
    hud.add_child(panel)
    var title := Label.new()
    title.text = "GRAND CITY  /  FREE ROAM"
    title.position = Vector2(34, 27)
    title.add_theme_font_size_override("font_size", 20)
    title.add_theme_color_override("font_color", Color(0.95, 0.78, 0.43))
    hud.add_child(title)
    mission_label = Label.new()
    mission_label.text = "CITY EXPLORATION  •  Reach the gold marker"
    mission_label.position = Vector2(34, 58)
    mission_label.add_theme_font_size_override("font_size", 14)
    hud.add_child(mission_label)
    status_label = Label.new()
    status_label.text = "ON FOOT  •  Explore the city"
    status_label.position = Vector2(18, 112)
    status_label.add_theme_font_size_override("font_size", 16)
    hud.add_child(status_label)
    _add_button("▲", Vector2(112, -174), "forward")
    _add_button("▼", Vector2(112, -66), "back")
    _add_button("◀", Vector2(54, -120), "left")
    _add_button("▶", Vector2(170, -120), "right")
    _add_button("SPRINT", Vector2(-190, -92), "sprint")
    enter_button = _add_button("ENTER CAR", Vector2(-190, -158), "enter")
    var hint := Label.new()
    hint.text = "Use the left controls to move • Get close to the car and tap ENTER"
    hint.position = Vector2(18, -30)
    hint.add_theme_font_size_override("font_size", 13)
    hint.modulate = Color(1, 1, 1, 0.8)
    hud.add_child(hint)

func _add_button(caption: String, offset: Vector2, action: String) -> Button:
    var b := Button.new()
    b.text = caption
    b.custom_minimum_size = Vector2(92, 54)
    b.anchor_left = 1.0
    b.anchor_right = 1.0
    b.anchor_top = 1.0
    b.anchor_bottom = 1.0
    b.position = offset
    b.add_theme_font_size_override("font_size", 16)
    b.modulate = Color(1, 1, 1, 0.88)
    hud.add_child(b)
    b.button_down.connect(func(): _set_action(action, true))
    b.button_up.connect(func(): _set_action(action, false))
    touch_buttons[action] = b
    return b

func _set_action(action: String, pressed: bool) -> void:
    if action == "enter":
        if pressed:
            _toggle_vehicle()
        return
    if pressed:
        if action == "forward": move_input.y = -1
        elif action == "back": move_input.y = 1
        elif action == "left": move_input.x = -1
        elif action == "right": move_input.x = 1
        elif action == "sprint": move_input = move_input.normalized() * 1.5
    else:
        if action == "forward" or action == "back": move_input.y = 0
        if action == "left" or action == "right": move_input.x = 0
        if action == "sprint": move_input = move_input.normalized()

func _toggle_vehicle() -> void:
    if not driving and player.global_position.distance_to(car.global_position) < 5.0:
        driving = true
        player.visible = false
        status_label.text = "DRIVING  •  Tap ENTER CAR to exit"
        enter_button.text = "EXIT CAR"
    elif driving:
        driving = false
        player.global_position = car.global_position + car.global_transform.basis.x * 2.2
        player.visible = true
        status_label.text = "ON FOOT  •  Explore the city"
        enter_button.text = "ENTER CAR"

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_E:
            _toggle_vehicle()
        if event.keycode == KEY_W or event.keycode == KEY_UP: move_input.y = -1
        if event.keycode == KEY_S or event.keycode == KEY_DOWN: move_input.y = 1
        if event.keycode == KEY_A or event.keycode == KEY_LEFT: move_input.x = -1
        if event.keycode == KEY_D or event.keycode == KEY_RIGHT: move_input.x = 1
    if event is InputEventKey and not event.pressed:
        if event.keycode in [KEY_W, KEY_UP, KEY_S, KEY_DOWN]: move_input.y = 0
        if event.keycode in [KEY_A, KEY_LEFT, KEY_D, KEY_RIGHT]: move_input.x = 0

func _physics_process(delta: float) -> void:
    var input_dir := move_input.normalized()
    if driving:
        var forward := -car.global_transform.basis.z
        car.velocity.x = lerp(car.velocity.x, forward.x * input_dir.y * CAR_SPEED, delta * 2.5)
        car.velocity.z = lerp(car.velocity.z, forward.z * input_dir.y * CAR_SPEED, delta * 2.5)
        car.rotate_y(-input_dir.x * delta * 1.8)
        car.move_and_slide()
    else:
        var direction := Vector3(input_dir.x, 0, input_dir.y)
        if direction.length() > 0.05:
            player.rotation.y = lerp_angle(player.rotation.y, atan2(-direction.x, -direction.z), delta * 10.0)
        var speed := PLAYER_SPEED * (1.35 if input_dir.length() > 1.1 else 1.0)
        player.velocity.x = direction.x * speed
        player.velocity.z = direction.z * speed
        player.velocity.y -= 22.0 * delta
        player.move_and_slide()
    var focus := car.global_position if driving else player.global_position
    var desired := focus + Vector3(0, 7.0, 11.5)
    camera.global_position = camera.global_position.lerp(desired, delta * 4.5)
    camera.look_at(focus + Vector3(0, 1.1, 0), Vector3.UP)
    if not mission_done and focus.distance_to(mission_target) < 8.0:
        mission_done = true
        mission_label.text = "DESTINATION REACHED  •  City explorer +100"
        status_label.text = "MISSION COMPLETE  •  Keep exploring"
    if not driving and player.global_position.distance_to(car.global_position) < 5.0:
        if enter_button.text != "ENTER CAR": enter_button.text = "ENTER CAR"
    elif not driving:
        enter_button.text = "TOO FAR"

func _place_camera() -> void:
    camera.global_position = Vector3(0, 8, 17)
    camera.look_at(Vector3(0, 1, 0), Vector3.UP)

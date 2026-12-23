extends CharacterBody3D

@export var acceleration_rate: float = 10.0
@export var brake_rate: float = 18.0
@export var max_forward_speed: float = 17.0
@export var max_reverse_speed: float = 5.0
@export var steering_rate: float = 1.35

var current_speed: float = 0.0
var driver: CharacterBody3D
var follow_camera: Camera3D
var _wheel_nodes: Array[Node3D] = []
var _interact_armed: bool = false

func _ready() -> void:
    _build_vehicle_model()

func _physics_process(delta: float) -> void:
    if driver == null:
        return
    if not Input.is_action_pressed("interact"):
        _interact_armed = true
    elif _interact_armed and Input.is_action_just_pressed("interact"):
        _stop_driving()
        return

    var throttle := Input.get_axis("move_back", "move_forward")
    var steering := Input.get_axis("move_left", "move_right")
    if absf(throttle) > 0.01:
        var target_speed := max_forward_speed * throttle if throttle > 0.0 else max_reverse_speed * throttle
        current_speed = move_toward(current_speed, target_speed, acceleration_rate * delta)
    else:
        current_speed = move_toward(current_speed, 0.0, brake_rate * delta)

    if absf(current_speed) > 0.15:
        rotate_y(-steering * steering_rate * delta * signf(current_speed))
    velocity = -global_basis.z * current_speed
    move_and_slide()

    for wheel in _wheel_nodes:
        wheel.rotate_x(current_speed * delta * 0.45)

func start_driving(player: CharacterBody3D) -> void:
    if driver != null:
        return
    driver = player
    _interact_armed = false
    player.set_physics_process(false)
    player.visible = false
    player.velocity = Vector3.ZERO
    follow_camera = player.get_node_or_null("CameraPivot/Camera3D") as Camera3D
    if follow_camera != null:
        follow_camera.reparent(self)
        follow_camera.position = Vector3(0.0, 4.0, 8.2)
        follow_camera.rotation = Vector3(-0.34, 0.0, 0.0)
        follow_camera.current = true

func _stop_driving() -> void:
    if driver == null:
        return
    var player := driver
    driver = null
    current_speed = 0.0
    player.global_position = global_position + global_basis.x * 2.4 + Vector3.UP * 0.15
    player.velocity = Vector3.ZERO
    if follow_camera != null:
        var pivot := player.get_node_or_null("CameraPivot") as Node3D
        if pivot != null:
            follow_camera.reparent(pivot)
            follow_camera.position = Vector3(0.0, 3.2, 7.5)
            follow_camera.rotation = Vector3(-0.35, 0.0, 0.0)
            follow_camera.current = true
    player.visible = true
    player.set_physics_process(true)
    follow_camera = null

func _build_vehicle_model() -> void:
    var collision := CollisionShape3D.new()
    var hitbox := BoxShape3D.new()
    hitbox.size = Vector3(2.15, 1.55, 4.6)
    collision.shape = hitbox
    collision.position.y = 1.05
    add_child(collision)

    var body_mat := _material(Color(0.83, 0.57, 0.12), 0.62)
    var dark_mat := _material(Color(0.12, 0.15, 0.16), 0.7)
    var glass_mat := _material(Color(0.12, 0.25, 0.29), 0.25)
    var trim_mat := _material(Color(0.82, 0.82, 0.72), 0.45)
    _box("LowerBody", Vector3(0, 0.83, 0), Vector3(2.05, 0.9, 4.35), body_mat)
    _box("PassengerCabin", Vector3(0, 1.68, 0.35), Vector3(1.92, 1.1, 2.55), body_mat)
    _box("FrontWindshield", Vector3(0, 1.72, -1.0), Vector3(1.72, 0.78, 0.045), glass_mat)
    _box("FrontBumper", Vector3(0, 0.42, -2.22), Vector3(2.12, 0.22, 0.16), trim_mat)
    _box("RearBumper", Vector3(0, 0.42, 2.22), Vector3(2.12, 0.22, 0.16), trim_mat)
    _box("RoofRack", Vector3(0, 2.28, 0.3), Vector3(1.95, 0.12, 2.75), dark_mat)
    _box("FrontGrille", Vector3(0, 0.93, -2.205), Vector3(0.72, 0.24, 0.04), dark_mat)
    for side in [-1.0, 1.0]:
        _box("SideWindow", Vector3(side * 0.975, 1.76, 0.35), Vector3(0.035, 0.72, 1.95), glass_mat)
        _box("SideStep", Vector3(side * 1.12, 0.48, 0.2), Vector3(0.18, 0.14, 2.3), dark_mat)
        for z in [-1.48, 1.48]:
            var wheel := MeshInstance3D.new()
            var cylinder := CylinderMesh.new()
            cylinder.top_radius = 0.43
            cylinder.bottom_radius = 0.43
            cylinder.height = 0.25
            wheel.mesh = cylinder
            wheel.position = Vector3(side * 1.08, 0.48, z)
            wheel.rotation.z = PI / 2.0
            wheel.material_override = dark_mat
            add_child(wheel)
            _wheel_nodes.append(wheel)
    for side in [-1.0, 1.0]:
        _box("Headlight", Vector3(side * 0.72, 0.95, -2.23), Vector3(0.34, 0.22, 0.06), trim_mat)

func _box(node_name: String, pos: Vector3, size: Vector3, material: Material) -> void:
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.name = node_name
    var box_mesh := BoxMesh.new()
    box_mesh.size = size
    mesh_instance.mesh = box_mesh
    mesh_instance.position = pos
    mesh_instance.material_override = material
    add_child(mesh_instance)

func _material(color: Color, roughness: float) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness
    return material

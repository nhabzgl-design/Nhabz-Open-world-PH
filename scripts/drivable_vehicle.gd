extends CharacterBody3D

@export_enum("jeepney", "tricycle", "motorcycle", "sedan", "pickup", "bus", "multicab", "uv_express", "taxi", "police_car", "ambulance", "fire_truck", "delivery_truck") var vehicle_kind: String = "jeepney"
@export var acceleration_rate: float = 9.0
@export var brake_rate: float = 16.0
@export var max_forward_speed: float = 15.0
@export var max_reverse_speed: float = 4.5
@export var steering_rate: float = 1.25

var current_speed: float = 0.0
var driver: CharacterBody3D
var follow_camera: Camera3D
var _wheel_nodes: Array[Node3D] = []
var _interact_armed: bool = false

const VEHICLE_DATA := {
    "jeepney": {"size": Vector3(2.05, 1.8, 4.5), "color": Color(0.83, 0.57, 0.12), "speed": 15.0},
    "tricycle": {"size": Vector3(1.65, 1.55, 2.8), "color": Color(0.78, 0.20, 0.12), "speed": 10.0},
    "motorcycle": {"size": Vector3(0.85, 1.35, 2.15), "color": Color(0.10, 0.22, 0.68), "speed": 19.0},
    "sedan": {"size": Vector3(1.9, 1.35, 4.2), "color": Color(0.12, 0.30, 0.62), "speed": 19.0},
    "pickup": {"size": Vector3(2.0, 1.65, 4.8), "color": Color(0.18, 0.42, 0.27), "speed": 17.0},
    "bus": {"size": Vector3(2.45, 2.8, 8.0), "color": Color(0.82, 0.76, 0.57), "speed": 13.0},
    "multicab": {"size": Vector3(1.75, 1.8, 3.5), "color": Color(0.78, 0.72, 0.54), "speed": 14.0},
    "uv_express": {"size": Vector3(2.0, 2.15, 5.0), "color": Color(0.88, 0.88, 0.82), "speed": 16.0},
    "taxi": {"size": Vector3(1.9, 1.35, 4.2), "color": Color(0.94, 0.72, 0.10), "speed": 18.0},
    "police_car": {"size": Vector3(1.95, 1.45, 4.5), "color": Color(0.12, 0.22, 0.48), "speed": 20.0},
    "ambulance": {"size": Vector3(2.0, 2.25, 5.2), "color": Color(0.90, 0.90, 0.86), "speed": 18.0},
    "fire_truck": {"size": Vector3(2.35, 2.55, 6.8), "color": Color(0.72, 0.08, 0.06), "speed": 14.0},
    "delivery_truck": {"size": Vector3(2.25, 2.5, 6.2), "color": Color(0.82, 0.80, 0.72), "speed": 13.0}
}

func _ready() -> void:
    var data: Dictionary = VEHICLE_DATA.get(vehicle_kind, VEHICLE_DATA["jeepney"])
    max_forward_speed = float(data["speed"])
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
    var data: Dictionary = VEHICLE_DATA.get(vehicle_kind, VEHICLE_DATA["jeepney"])
    var dims: Vector3 = data["size"]
    var body_mat := _material(data["color"], 0.58)
    var dark_mat := _material(Color(0.10, 0.12, 0.13), 0.78)
    var glass_mat := _material(Color(0.10, 0.24, 0.29), 0.22)
    var trim_mat := _material(Color(0.78, 0.80, 0.76), 0.42)
    var wheel_radius := 0.36 if vehicle_kind == "motorcycle" else (0.52 if vehicle_kind == "bus" else 0.40)
    var wheel_x := dims.x * 0.53
    var front_z := -dims.z * 0.34
    var rear_z := dims.z * 0.34

    var collision := CollisionShape3D.new()
    var hitbox := BoxShape3D.new()
    hitbox.size = dims
    collision.shape = hitbox
    collision.position.y = dims.y * 0.55
    add_child(collision)

    if vehicle_kind == "motorcycle":
        _box("MotorcycleFrame", Vector3(0, 0.72, 0), Vector3(0.42, 0.42, 1.55), body_mat)
        _box("FuelTank", Vector3(0, 1.02, -0.25), Vector3(0.58, 0.42, 0.72), body_mat)
        _box("Seat", Vector3(0, 1.08, 0.48), Vector3(0.48, 0.18, 0.72), dark_mat)
        _box("Handlebar", Vector3(0, 1.28, -0.78), Vector3(0.95, 0.10, 0.12), trim_mat)
        _box("HeadLamp", Vector3(0, 1.12, -0.88), Vector3(0.34, 0.28, 0.16), trim_mat)
        _add_wheel(0, wheel_radius, front_z, dark_mat)
        _add_wheel(0, wheel_radius, rear_z, dark_mat)
    else:
        var lower_height := 0.72 if vehicle_kind != "bus" else 1.0
        _box("LowerBody", Vector3(0, lower_height, 0), Vector3(dims.x, lower_height * 1.1, dims.z), body_mat)
        var cabin_z := 0.10
        var cabin_height := dims.y * 0.53
        var cabin_length := dims.z * (0.62 if vehicle_kind in ["sedan", "pickup"] else 0.72)
        _box("Cabin", Vector3(0, lower_height + cabin_height * 0.55, cabin_z), Vector3(dims.x * 0.88, cabin_height, cabin_length), body_mat)
        _box("FrontWindshield", Vector3(0, lower_height + cabin_height * 0.56, -dims.z * 0.27), Vector3(dims.x * 0.78, cabin_height * 0.66, 0.05), glass_mat)
        for side in [-1.0, 1.0]:
            _box("SideGlass", Vector3(side * dims.x * 0.445, lower_height + cabin_height * 0.56, cabin_z), Vector3(0.045, cabin_height * 0.58, cabin_length * 0.78), glass_mat)
        _box("FrontBumper", Vector3(0, 0.38, -dims.z * 0.51), Vector3(dims.x * 1.04, 0.20, 0.14), trim_mat)
        _box("RearBumper", Vector3(0, 0.38, dims.z * 0.51), Vector3(dims.x * 1.04, 0.20, 0.14), trim_mat)
        if vehicle_kind == "pickup":
            _box("OpenCargoBed", Vector3(0, 0.92, dims.z * 0.31), Vector3(dims.x * 0.86, 0.20, dims.z * 0.30), dark_mat)
            for side in [-1.0, 1.0]:
                _box("CargoSide", Vector3(side * dims.x * 0.43, 1.20, dims.z * 0.31), Vector3(0.12, 0.55, dims.z * 0.32), body_mat)
        elif vehicle_kind == "tricycle":
            _box("Sidecar", Vector3(dims.x * 0.68, 0.75, 0.22), Vector3(0.95, 0.95, 1.55), trim_mat)
            _box("SidecarRoof", Vector3(dims.x * 0.68, 1.32, 0.22), Vector3(1.02, 0.12, 1.62), body_mat)
            _add_wheel(dims.x * 0.68, wheel_radius * 0.82, 0.22, dark_mat)
        elif vehicle_kind == "jeepney":
            _box("RoofRack", Vector3(0, dims.y * 0.92, 0.18), Vector3(dims.x * 0.96, 0.12, dims.z * 0.64), dark_mat)
            _box("FrontGrille", Vector3(0, 0.92, -dims.z * 0.51), Vector3(0.72, 0.24, 0.04), dark_mat)
        elif vehicle_kind == "bus":
            _box("DestinationBoard", Vector3(0, dims.y * 0.87, -dims.z * 0.50), Vector3(dims.x * 0.72, 0.32, 0.08), dark_mat)
        elif vehicle_kind == "multicab":
            _box("RearCargo", Vector3(0, 0.90, dims.z * 0.32), Vector3(dims.x * 0.82, 0.42, dims.z * 0.28), body_mat)
        elif vehicle_kind == "delivery_truck":
            _box("CargoBox", Vector3(0, lower_height + dims.y * 0.56, dims.z * 0.24), Vector3(dims.x * 0.90, dims.y * 0.82, dims.z * 0.48), trim_mat)
        elif vehicle_kind == "taxi":
            _box("TaxiRoofSign", Vector3(0, dims.y * 1.10, -0.05), Vector3(0.62, 0.18, 0.34), trim_mat)
        elif vehicle_kind in ["police_car", "ambulance", "fire_truck"]:
            var siren := _material(Color(0.88, 0.06, 0.04), 0.25)
            var blue_siren := _material(Color(0.04, 0.18, 0.92), 0.25)
            _box("EmergencyLightBar", Vector3(0, dims.y * 1.02, -0.05), Vector3(dims.x * 0.62, 0.18, 0.32), dark_mat)
            _box("RedBeacon", Vector3(-dims.x * 0.20, dims.y * 1.12, -0.05), Vector3(0.22, 0.16, 0.22), siren)
            _box("BlueBeacon", Vector3(dims.x * 0.20, dims.y * 1.12, -0.05), Vector3(0.22, 0.16, 0.22), blue_siren)

        var wheel_z_positions: Array[float] = [front_z, rear_z]
        for side in [-1.0, 1.0]:
            for z in wheel_z_positions:
                _add_wheel(side * wheel_x, wheel_radius, z, dark_mat)
        for side in [-1.0, 1.0]:
            _box("Headlight", Vector3(side * dims.x * 0.34, 0.88, -dims.z * 0.51), Vector3(0.30, 0.22, 0.06), trim_mat)

func _add_wheel(x: float, radius: float, z: float, material: Material) -> void:
    var wheel := MeshInstance3D.new()
    var cylinder := CylinderMesh.new()
    cylinder.top_radius = radius
    cylinder.bottom_radius = radius
    cylinder.height = 0.22
    wheel.mesh = cylinder
    wheel.position = Vector3(x, radius, z)
    wheel.rotation.z = PI / 2.0
    wheel.material_override = material
    add_child(wheel)
    _wheel_nodes.append(wheel)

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

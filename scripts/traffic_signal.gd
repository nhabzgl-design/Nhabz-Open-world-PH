extends Node3D

@export var green_duration: float = 9.0
@export var red_duration: float = 5.0

var _phase_time: float = 0.0
var _is_red: bool = false
var _red_materials: Array[StandardMaterial3D] = []
var _green_materials: Array[StandardMaterial3D] = []

func _ready() -> void:
    add_to_group("traffic_signal")
    _build_signal_heads()
    _refresh_lights()

func _process(delta: float) -> void:
    _phase_time += delta
    var phase_length := red_duration if _is_red else green_duration
    if _phase_time >= phase_length:
        _phase_time = 0.0
        _is_red = not _is_red
        _refresh_lights()

func is_red() -> bool:
    return _is_red

func _build_signal_heads() -> void:
    var pole_material := _make_material(Color(0.16, 0.18, 0.19))
    var housing_material := _make_material(Color(0.07, 0.08, 0.08))
    for side in [-1.0, 1.0]:
        var pole := MeshInstance3D.new()
        var pole_mesh := CylinderMesh.new()
        pole_mesh.top_radius = 0.09
        pole_mesh.bottom_radius = 0.13
        pole_mesh.height = 5.8
        pole.mesh = pole_mesh
        pole.position = Vector3(side * 7.7, 2.9, 0.0)
        pole.material_override = pole_material
        add_child(pole)

        var head := MeshInstance3D.new()
        var head_mesh := BoxMesh.new()
        head_mesh.size = Vector3(0.72, 1.85, 0.58)
        head.mesh = head_mesh
        head.position = Vector3(side * 7.7, 5.35, 0.0)
        head.material_override = housing_material
        add_child(head)

        _add_lamp(Vector3(side * 7.7, 5.88, -0.31), Color(0.95, 0.04, 0.025), _red_materials)
        _add_lamp(Vector3(side * 7.7, 4.82, -0.31), Color(0.04, 0.82, 0.16), _green_materials)

func _add_lamp(pos: Vector3, color: Color, target: Array[StandardMaterial3D]) -> void:
    var lamp := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 0.22
    sphere.height = 0.44
    lamp.mesh = sphere
    lamp.position = pos
    var material := _make_material(color)
    material.emission_enabled = true
    material.emission = color
    material.emission_energy_multiplier = 0.0
    lamp.material_override = material
    target.append(material)
    add_child(lamp)

func _refresh_lights() -> void:
    for material in _red_materials:
        material.emission_energy_multiplier = 2.0 if _is_red else 0.0
        material.albedo_color = Color(0.95, 0.04, 0.025) if _is_red else Color(0.18, 0.035, 0.03)
    for material in _green_materials:
        material.emission_energy_multiplier = 0.0 if _is_red else 2.0
        material.albedo_color = Color(0.025, 0.18, 0.055) if _is_red else Color(0.04, 0.82, 0.16)

func _make_material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.55
    return material

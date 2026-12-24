extends Node3D

@export var route_start: Vector3 = Vector3(-8.0, 0, -24.0)
@export var route_end: Vector3 = Vector3(8.0, 0, -24.0)
@export var shirt_color: Color = Color(0.2, 0.35, 0.6)
@export var uses_crosswalk: bool = false
@export var walk_speed: float = 1.0

var _target: Vector3
var _phase: float = 0.0
var _crossing: bool = false
var _pause_time: float = 0.0
var _limbs: Array[MeshInstance3D] = []
var _shirt_material: StandardMaterial3D

func _ready() -> void:
    _target = route_end
    if uses_crosswalk:
        add_to_group("pedestrian_crossing")
        _crossing = true
    _build_human()

func _process(delta: float) -> void:
    _phase += delta * walk_speed * 5.0
    if _pause_time > 0.0:
        _pause_time = maxf(0.0, _pause_time - delta)
        if _pause_time == 0.0 and uses_crosswalk:
            _crossing = true
        return
    var offset := _target - global_position
    if offset.length() < 0.28:
        _target = route_start if _target == route_end else route_end
        if uses_crosswalk:
            _crossing = false
            _pause_time = 2.2
        offset = _target - global_position
    var direction := offset.normalized()
    global_position += direction * walk_speed * delta
    if direction.length() > 0.01:
        rotation.y = atan2(direction.x, direction.z)
    for index in range(_limbs.size()):
        var sign := 1.0 if index % 2 == 0 else -1.0
        _limbs[index].rotation.x = sin(_phase + (0.0 if sign > 0.0 else PI)) * 0.42

func is_crossing() -> bool:
    # Traffic yields only while a crossing pedestrian is actually on the road,
    # not while the person is walking along the sidewalk or waiting at the curb.
    var on_carriageway := absf(global_position.x) <= 6.8 and absf(global_position.z + 24.0) <= 2.0
    return uses_crosswalk and _crossing and on_carriageway

func _build_human() -> void:
    var skin := _material(Color(0.66, 0.43, 0.30), 0.92)
    _shirt_material = _material(shirt_color, 0.86)
    var pants := _material(Color(0.12, 0.15, 0.19), 0.9)
    var shoes := _material(Color(0.055, 0.06, 0.065), 0.82)
    var hair := _material(Color(0.075, 0.055, 0.04), 0.98)
    _part("Torso", CapsuleMesh.new(), Vector3(0, 1.02, 0), Vector3(0.43, 0.68, 0.28), _shirt_material)
    _part("Neck", CylinderMesh.new(), Vector3(0, 1.47, 0), Vector3(0.13, 0.13, 0.13), skin)
    _part("Head", SphereMesh.new(), Vector3(0, 1.68, 0), Vector3(0.25, 0.31, 0.24), skin)
    _part("Hair", SphereMesh.new(), Vector3(0, 1.79, -0.025), Vector3(0.255, 0.19, 0.25), hair)
    _part("Face", SphereMesh.new(), Vector3(0, 1.66, 0.205), Vector3(0.16, 0.12, 0.045), skin)
    for side in [-1.0, 1.0]:
        var arm := _part("Arm", CapsuleMesh.new(), Vector3(side * 0.31, 1.02, 0), Vector3(0.105, 0.46, 0.105), skin)
        arm.rotation.z = side * -0.12
        _limbs.append(arm)
        var leg := _part("Leg", CapsuleMesh.new(), Vector3(side * 0.12, 0.43, 0), Vector3(0.13, 0.49, 0.13), pants)
        _limbs.append(leg)
        _part("Shoe", BoxMesh.new(), Vector3(side * 0.12, 0.12, 0.075), Vector3(0.17, 0.12, 0.30), shoes)

func _part(part_name: String, mesh: PrimitiveMesh, pos: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
    var part := MeshInstance3D.new()
    part.name = part_name
    part.mesh = mesh
    part.position = pos
    part.scale = size
    part.material_override = material
    add_child(part)
    return part

func _material(color: Color, roughness: float) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness
    return material

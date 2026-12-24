extends "res://scripts/drivable_vehicle.gd"

@export var route_start_z: float = -66.0
@export var route_end_z: float = 66.0
@export var travel_direction: int = -1
@export var cruise_speed: float = 8.0
@export var safe_follow_distance: float = 7.0
@export var obstacle_brake_rate: float = 22.0

var _traffic_wait: float = 0.0

func _ready() -> void:
    super._ready()
    travel_direction = -1 if travel_direction < 0 else 1
    rotation.y = 0.0 if travel_direction < 0 else PI
    current_speed = 0.0

func _physics_process(delta: float) -> void:
    if driver != null:
        super._physics_process(delta)
        return

    _traffic_wait = maxf(0.0, _traffic_wait - delta)
    var at_end := global_position.z <= route_start_z if travel_direction < 0 else global_position.z >= route_end_z
    if at_end:
        # Wrap to the far end while keeping the same lane direction.
        # This prevents an AI vehicle from driving the wrong way into oncoming traffic.
        global_position.z = route_end_z if travel_direction < 0 else route_start_z
        current_speed = 0.0
        _traffic_wait = 0.6
        return

    var blocked := _is_path_blocked()
    var red_signal := _must_stop_for_signal()
    var pedestrian_crossing := _must_yield_to_pedestrian()
    var target_speed := 0.0 if blocked or red_signal or pedestrian_crossing or _traffic_wait > 0.0 else cruise_speed
    current_speed = move_toward(current_speed, target_speed, (obstacle_brake_rate if blocked else acceleration_rate) * delta)
    velocity = -global_basis.z * current_speed
    move_and_slide()

    for wheel in _wheel_nodes:
        wheel.rotate_x(current_speed * delta * 0.45)

func _is_path_blocked() -> bool:
    var from := global_position + Vector3.UP * 0.8
    var to := from + (-global_basis.z * safe_follow_distance)
    var query := PhysicsRayQueryParameters3D.create(from, to)
    query.exclude = [get_rid()]
    query.collision_mask = 1
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    return not hit.is_empty()


func _must_stop_for_signal() -> bool:
    var signal_node := get_tree().get_first_node_in_group("traffic_signal")
    if signal_node == null or not signal_node.has_method("is_red") or not signal_node.is_red():
        return false

    # Stop before the crossroad in the vehicle's own lane.
    if travel_direction < 0:
        return global_position.z <= -30.5 and global_position.z > -39.0
    return global_position.z >= -17.5 and global_position.z < -9.0


func _must_yield_to_pedestrian() -> bool:
    var in_approach_zone := global_position.z > -18.5 and global_position.z < -9.0 if travel_direction < 0 else global_position.z < -29.5 and global_position.z > -39.0
    if not in_approach_zone:
        return false
    for pedestrian in get_tree().get_nodes_in_group("pedestrian_crossing"):
        if pedestrian.has_method("is_crossing") and pedestrian.is_crossing():
            return true
    return false

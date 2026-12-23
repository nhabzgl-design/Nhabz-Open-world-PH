extends CharacterBody3D

@export var move_speed: float = 6.2
@export var acceleration: float = 22.0
@export var jump_velocity: float = 4.6
@export var turn_speed: float = 10.0

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _physics_process(delta: float) -> void:
    if Input.is_action_just_pressed("interact"):
        var nearest: Node3D = null
        var nearest_distance := 4.5
        for candidate in get_tree().get_nodes_in_group("drivable_vehicle"):
            if candidate is Node3D:
                var distance := global_position.distance_to(candidate.global_position)
                if distance < nearest_distance:
                    nearest_distance = distance
                    nearest = candidate
        if nearest != null and nearest.has_method("start_driving"):
            nearest.start_driving(self)

    if not is_on_floor():
        velocity.y -= gravity * delta
    elif Input.is_action_just_pressed("jump"):
        velocity.y = jump_velocity

    var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var direction := Vector3(input_dir.x, 0.0, input_dir.y).normalized()
    if direction.length() > 0.01:
        velocity.x = move_toward(velocity.x, direction.x * move_speed, acceleration * delta)
        velocity.z = move_toward(velocity.z, direction.z * move_speed, acceleration * delta)
        var target := global_position + Vector3(direction.x, 0.0, direction.z)
        look_at(target, Vector3.UP)
    else:
        velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
        velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)

    move_and_slide()

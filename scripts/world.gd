extends Node3D

# Procedural art pass for the first explorable Philippine district.
# Geometry is intentionally lightweight so it can run on mobile GPUs.

var _materials: Dictionary = {}

func _ready() -> void:
    _build_environment()
    _build_land()
    _build_roads()
    _build_district()
    _build_coastline()
    _build_vegetation()
    _build_street_furniture()
    _build_npcs()
    _build_signage()
    _build_drivable_vehicle()

func _mat(key: String, color: Color, roughness: float = 0.88) -> StandardMaterial3D:
    if _materials.has(key):
        return _materials[key]
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness
    _materials[key] = material
    return material

func _build_environment() -> void:
    var world := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color(0.16, 0.34, 0.58)
    sky_material.sky_horizon_color = Color(0.68, 0.78, 0.84)
    sky_material.ground_bottom_color = Color(0.18, 0.24, 0.2)
    sky_material.ground_horizon_color = Color(0.58, 0.65, 0.62)
    sky.sky_material = sky_material
    environment.sky = sky
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.68, 0.75, 0.82)
    environment.ambient_light_energy = 0.72
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    environment.fog_enabled = true
    environment.fog_light_color = Color(0.62, 0.72, 0.76)
    environment.fog_density = 0.0018
    world.environment = environment
    add_child(world)

    var sun := DirectionalLight3D.new()
    sun.name = "AfternoonSun"
    sun.rotation_degrees = Vector3(-42, -28, 0)
    sun.light_color = Color(1.0, 0.91, 0.78)
    sun.light_energy = 1.15
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 65.0
    add_child(sun)

func _build_land() -> void:
    var ground := StaticBody3D.new()
    ground.name = "IslandGround"
    add_child(ground)
    var land_mesh := MeshInstance3D.new()
    var land := PlaneMesh.new()
    land.size = Vector2(220, 220)
    land_mesh.mesh = land
    land_mesh.material_override = _mat("grass", Color(0.24, 0.37, 0.20))
    ground.add_child(land_mesh)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(220, 0.5, 220)
    collision.shape = shape
    collision.position.y = -0.25
    ground.add_child(collision)

    # Low green ridges frame the town without expensive terrain shaders.
    _make_hill(Vector3(-76, -1.5, -54), Vector3(28, 10, 34))
    _make_hill(Vector3(78, -1.8, -46), Vector3(34, 13, 40))
    _make_hill(Vector3(-78, -2.0, 56), Vector3(38, 15, 30))
    _make_hill(Vector3(76, -2.0, 66), Vector3(34, 12, 32))

func _make_hill(pos: Vector3, scale: Vector3) -> void:
    var hill := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 1.0
    sphere.height = 2.0
    hill.mesh = sphere
    hill.position = pos
    hill.scale = scale
    hill.material_override = _mat("hill", Color(0.18, 0.31, 0.18))
    add_child(hill)

func _make_box(parent: Node3D, name: String, pos: Vector3, size: Vector3, material: Material, collision: bool = false) -> MeshInstance3D:
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.name = name
    var box := BoxMesh.new()
    box.size = size
    mesh_instance.mesh = box
    mesh_instance.position = pos
    mesh_instance.material_override = material
    parent.add_child(mesh_instance)
    if collision:
        var body := StaticBody3D.new()
        body.name = name + "Collision"
        body.position = pos
        parent.add_child(body)
        var hitbox := CollisionShape3D.new()
        var hitbox_shape := BoxShape3D.new()
        hitbox_shape.size = size
        hitbox.shape = hitbox_shape
        body.add_child(hitbox)
    return mesh_instance

func _build_roads() -> void:
    var asphalt := _mat("asphalt", Color(0.105, 0.12, 0.13))
    var concrete := _mat("concrete", Color(0.48, 0.49, 0.45))
    var paint := _mat("road_paint", Color(0.92, 0.84, 0.55), 0.65)
    _make_box(self, "MainRoad", Vector3(0, 0.035, 0), Vector3(12, 0.12, 148), asphalt)
    _make_box(self, "CrossRoad", Vector3(0, 0.04, -24), Vector3(112, 0.12, 9), asphalt)
    _make_box(self, "MarketRoad", Vector3(-34, 0.04, 18), Vector3(9, 0.12, 78), asphalt)
    _make_box(self, "CoastalRoad", Vector3(0, 0.04, -58), Vector3(112, 0.12, 8), asphalt)
    _make_box(self, "WestSidewalk", Vector3(-7.2, 0.12, 0), Vector3(1.9, 0.24, 145), concrete)
    _make_box(self, "EastSidewalk", Vector3(7.2, 0.12, 0), Vector3(1.9, 0.24, 145), concrete)
    _make_box(self, "CrossWalkWest", Vector3(-7.3, 0.16, -24), Vector3(2.0, 0.08, 9), concrete)
    _make_box(self, "CrossWalkEast", Vector3(7.3, 0.16, -24), Vector3(2.0, 0.08, 9), concrete)

    # Zebra crossing and stop bars make the pedestrian route legible from the road.
    var road_white := _mat("road_white", Color(0.92, 0.93, 0.86), 0.62)
    for z in range(-28, -19, 1):
        _make_box(self, "ZebraCrossingStripe", Vector3(0, 0.13, float(z)), Vector3(10.8, 0.025, 0.42), road_white)
    _make_box(self, "StopLineNorth", Vector3(0, 0.135, -18.7), Vector3(11.2, 0.03, 0.22), road_white)
    _make_box(self, "StopLineSouth", Vector3(0, 0.135, -29.3), Vector3(11.2, 0.03, 0.22), road_white)

    for z in range(-68, 69, 8):
        _make_box(self, "CenterLine", Vector3(0, 0.105, float(z)), Vector3(0.16, 0.025, 3.2), paint)
    for x in range(-50, 51, 8):
        _make_box(self, "CoastalCenterLine", Vector3(float(x), 0.105, -58), Vector3(3.2, 0.025, 0.16), paint)

func _build_district() -> void:
    _make_building(Vector3(-18, 0, -13), Vector3(12, 7, 11), Color(0.78, 0.66, 0.49), "Sari-Sari Store", true)
    _make_building(Vector3(20, 0, -14), Vector3(13, 10, 12), Color(0.68, 0.73, 0.76), "Municipal Hall", false)
    _make_building(Vector3(-20, 0, 27), Vector3(11, 6, 10), Color(0.72, 0.43, 0.29), "Player Home", true)
    _make_building(Vector3(20, 0, 28), Vector3(12, 6, 10), Color(0.83, 0.75, 0.58), "Carinderia", true)
    _make_building(Vector3(-51, 0, -5), Vector3(13, 8, 12), Color(0.67, 0.72, 0.69), "Barangay Hall", false)
    _make_building(Vector3(48, 0, 15), Vector3(14, 9, 12), Color(0.73, 0.68, 0.59), "Public Market", false)
    _make_building(Vector3(-50, 0, 48), Vector3(10, 5, 9), Color(0.74, 0.51, 0.37), "House", true)
    _make_building(Vector3(48, 0, 48), Vector3(10, 5, 9), Color(0.78, 0.72, 0.58), "House", true)

func _make_building(pos: Vector3, size: Vector3, color: Color, label_text: String, shop: bool) -> void:
    var building := StaticBody3D.new()
    building.name = label_text.replace(" ", "") + "Building"
    building.position = pos + Vector3(0, size.y / 2.0, 0)
    add_child(building)
    var wall_mat := _mat("wall_" + str(color), color)
    _make_box(building, "Walls", Vector3.ZERO, size, wall_mat, true)
    var roof_color := color.darkened(0.28)
    _make_box(building, "Roof", Vector3(0, size.y / 2.0 + 0.18, 0), Vector3(size.x + 0.35, 0.35, size.z + 0.35), _mat("roof_" + str(color), roof_color))
    var window_mat := _mat("window", Color(0.12, 0.25, 0.31), 0.28)
    var window_width := minf(1.45, size.x / 5.0)
    for side in [-1.0, 1.0]:
        for x_index in range(2):
            var x := (float(x_index) - 0.5) * size.x * 0.48
            _make_box(building, "Window", Vector3(x, 0.45, side * (size.z / 2.0 + 0.012)), Vector3(window_width, 1.15, 0.05), window_mat)
    if shop:
        _make_box(building, "StoreAwning", Vector3(0, 0.55, size.z / 2.0 + 0.55), Vector3(size.x * 0.88, 0.22, 1.1), _mat("awning", Color(0.68, 0.18, 0.12)))
        _make_box(building, "FrontDoor", Vector3(0, -size.y * 0.25, size.z / 2.0 + 0.03), Vector3(1.1, 2.2, 0.08), _mat("door", Color(0.24, 0.16, 0.10)))

func _build_coastline() -> void:
    var sand := MeshInstance3D.new()
    var beach := PlaneMesh.new()
    beach.size = Vector2(220, 20)
    sand.mesh = beach
    sand.position = Vector3(0, 0.015, -79)
    sand.material_override = _mat("sand", Color(0.72, 0.62, 0.43))
    add_child(sand)

    var sea := MeshInstance3D.new()
    var ocean := PlaneMesh.new()
    ocean.size = Vector2(260, 70)
    sea.mesh = ocean
    sea.position = Vector3(0, -0.12, -124)
    var water := StandardMaterial3D.new()
    water.albedo_color = Color(0.035, 0.28, 0.38, 0.88)
    water.roughness = 0.22
    water.metallic = 0.12
    water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    sea.material_override = water
    add_child(sea)

    for x in range(-100, 101, 8):
        _make_box(self, "BeachMarker", Vector3(float(x), 0.08, -69), Vector3(0.22, 0.16, 0.7), _mat("marker", Color(0.86, 0.78, 0.61)))

func _build_vegetation() -> void:
    for x in range(-88, 89, 12):
        _make_palm(Vector3(float(x), 0, -91 + float((x / 12) % 3) * 2.0))
    for i in range(24):
        var x := float((i * 29) % 150 - 75)
        var z := float((i * 43) % 130 - 65)
        if absf(x) > 10.0 and absf(z) > 8.0:
            _make_tree(Vector3(x, 0, z))

func _make_palm(pos: Vector3) -> void:
    var trunk := MeshInstance3D.new()
    var cylinder := CylinderMesh.new()
    cylinder.top_radius = 0.12
    cylinder.bottom_radius = 0.24
    cylinder.height = 5.2
    trunk.mesh = cylinder
    trunk.position = pos + Vector3(0, 2.6, 0)
    trunk.rotation_degrees.z = -7.0
    trunk.material_override = _mat("palm_trunk", Color(0.39, 0.25, 0.13))
    add_child(trunk)
    for i in range(7):
        var frond := MeshInstance3D.new()
        var leaf := BoxMesh.new()
        leaf.size = Vector3(0.22, 0.12, 3.0)
        frond.mesh = leaf
        frond.position = pos + Vector3(0, 5.05, 0)
        frond.rotation = Vector3(-0.18, float(i) * TAU / 7.0, 0.48)
        frond.material_override = _mat("palm_leaf", Color(0.12, 0.32, 0.13))
        add_child(frond)

func _make_tree(pos: Vector3) -> void:
    var trunk := MeshInstance3D.new()
    var cylinder := CylinderMesh.new()
    cylinder.top_radius = 0.16
    cylinder.bottom_radius = 0.25
    cylinder.height = 2.5
    trunk.mesh = cylinder
    trunk.position = pos + Vector3(0, 1.25, 0)
    trunk.material_override = _mat("tree_trunk", Color(0.31, 0.19, 0.11))
    add_child(trunk)
    var crown := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 1.45
    sphere.height = 2.5
    crown.mesh = sphere
    crown.position = pos + Vector3(0, 3.0, 0)
    crown.material_override = _mat("tree_crown", Color(0.11, 0.30, 0.13))
    add_child(crown)

func _build_street_furniture() -> void:
    var pole_mat := _mat("street_pole", Color(0.18, 0.20, 0.21))
    var lamp_mat := _mat("street_lamp", Color(0.88, 0.78, 0.53))
    for z in range(-52, 61, 28):
        for side in [-1.0, 1.0]:
            var p := Vector3(side * 10.0, 3.0, float(z))
            _make_box(self, "StreetLightPole", p, Vector3(0.18, 6.0, 0.18), pole_mat)
            _make_box(self, "StreetLightArm", p + Vector3(-side * 0.65, 2.65, 0), Vector3(1.5, 0.16, 0.16), pole_mat)
            _make_box(self, "StreetLight", p + Vector3(-side * 1.25, 2.52, 0), Vector3(0.55, 0.16, 0.42), lamp_mat)
    for z in range(-38, 53, 18):
        _make_box(self, "RoadsideFence", Vector3(-27, 0.7, float(z)), Vector3(0.16, 1.4, 10), _mat("fence", Color(0.42, 0.36, 0.26)))

func _build_npcs() -> void:
    # Sidewalk residents follow short walking routes.
    _spawn_pedestrian("ResidentMarket", Vector3(-10.2, 0, -12), Vector3(-10.2, 0, 8), Color(0.68, 0.22, 0.15), false, 1.15)
    _spawn_pedestrian("ResidentHall", Vector3(10.2, 0, 12), Vector3(10.2, 0, -8), Color(0.16, 0.30, 0.58), false, 1.05)
    _spawn_pedestrian("ResidentCoast", Vector3(-10.2, 0, -48), Vector3(-10.2, 0, -34), Color(0.75, 0.58, 0.18), false, 0.95)
    _spawn_pedestrian("ResidentHome", Vector3(10.2, 0, 38), Vector3(10.2, 0, 52), Color(0.20, 0.42, 0.28), false, 1.0)
    # Pedestrians use the marked crossing, alternating direction.
    _spawn_pedestrian("CrossingPedestrianA", Vector3(-8.4, 0, -24.2), Vector3(8.4, 0, -24.2), Color(0.66, 0.24, 0.17), true, 0.82)
    _spawn_pedestrian("CrossingPedestrianB", Vector3(8.4, 0, -25.0), Vector3(-8.4, 0, -25.0), Color(0.17, 0.34, 0.62), true, 0.76)

func _spawn_pedestrian(npc_name: String, start: Vector3, finish: Vector3, shirt_color: Color, crossing: bool, speed: float) -> void:
    var npc := Node3D.new()
    npc.name = npc_name
    npc.set_script(load("res://scripts/pedestrian.gd"))
    npc.set("route_start", start)
    npc.set("route_end", finish)
    npc.set("shirt_color", shirt_color)
    npc.set("uses_crosswalk", crossing)
    npc.set("walk_speed", speed)
    npc.position = start
    add_child(npc)

func _build_signage() -> void:
    var sign := Label3D.new()
    sign.text = "BARANGAY BAYBAYIN  •  PILIPINAS"
    sign.position = Vector3(0, 5.2, -35)
    sign.font_size = 44
    sign.modulate = Color(1.0, 0.9, 0.68)
    sign.outline_size = 8
    add_child(sign)
    var store_sign := Label3D.new()
    store_sign.text = "SARI-SARI STORE"
    store_sign.position = Vector3(-18, 4.1, -7.2)
    store_sign.font_size = 28
    store_sign.modulate = Color(1.0, 0.92, 0.72)
    add_child(store_sign)


func _build_drivable_vehicle() -> void:
    # First road-vehicle collection: all can be entered and driven.
    _spawn_vehicle("PhilippineJeepney", "jeepney", Vector3(14.0, 0.0, 8.0))
    _spawn_vehicle("PhilippineTricycle", "tricycle", Vector3(-14.0, 0.0, -12.0))
    _spawn_vehicle("Motorcycle", "motorcycle", Vector3(14.0, 0.0, -34.0))
    _spawn_vehicle("Sedan", "sedan", Vector3(-14.0, 0.0, -55.0))
    _spawn_vehicle("Pickup", "pickup", Vector3(14.0, 0.0, 30.0))
    _spawn_vehicle("ProvincialBus", "bus", Vector3(-14.0, 0.0, 52.0))
    _spawn_vehicle("Multicab", "multicab", Vector3(14.0, 0.0, 65.0))
    _spawn_vehicle("UVExpressVan", "uv_express", Vector3(-14.0, 0.0, -2.0))
    _build_traffic_ai()
    _build_traffic_signal()
    # Service and emergency vehicles are parked along the crossroad.
    _spawn_vehicle("PhilippineTaxi", "taxi", Vector3(-48.0, 0.0, -24.0), PI / 2.0)
    _spawn_vehicle("PolicePatrolCar", "police_car", Vector3(-24.0, 0.0, -24.0), PI / 2.0)
    _spawn_vehicle("Ambulance", "ambulance", Vector3(8.0, 0.0, -24.0), PI / 2.0)
    _spawn_vehicle("FireTruck", "fire_truck", Vector3(34.0, 0.0, -24.0), PI / 2.0)
    _spawn_vehicle("DeliveryTruck", "delivery_truck", Vector3(56.0, 0.0, -24.0), PI / 2.0)

func _spawn_vehicle(vehicle_name: String, kind: String, spawn_position: Vector3, rotation_y: float = 0.0) -> void:
    var vehicle := CharacterBody3D.new()
    vehicle.name = vehicle_name
    vehicle.set_script(load("res://scripts/drivable_vehicle.gd"))
    vehicle.set("vehicle_kind", kind)
    vehicle.position = spawn_position
    vehicle.rotation.y = rotation_y
    vehicle.add_to_group("drivable_vehicle")
    add_child(vehicle)

func _build_traffic_ai() -> void:
    # Traffic stays in two lanes on the long north-south road.
    _spawn_traffic("TrafficJeepney", "jeepney", Vector3(3.2, 0.0, -48.0), -1, 8.5)
    _spawn_traffic("TrafficSedan", "sedan", Vector3(-3.2, 0.0, 48.0), 1, 10.0)
    _spawn_traffic("TrafficTricycle", "tricycle", Vector3(3.2, 0.0, 18.0), -1, 6.0)
    _spawn_traffic("TrafficMulticab", "multicab", Vector3(-3.2, 0.0, -18.0), 1, 7.0)
    _spawn_traffic("TrafficMotorcycle", "motorcycle", Vector3(3.2, 0.0, 62.0), -1, 9.0)

func _spawn_traffic(vehicle_name: String, kind: String, spawn_position: Vector3, direction: int, speed: float) -> void:
    var vehicle := CharacterBody3D.new()
    vehicle.name = vehicle_name
    vehicle.set_script(load("res://scripts/traffic_vehicle.gd"))
    vehicle.set("vehicle_kind", kind)
    vehicle.set("travel_direction", direction)
    vehicle.set("cruise_speed", speed)
    vehicle.position = spawn_position
    vehicle.add_to_group("traffic_ai")
    add_child(vehicle)


func _build_traffic_signal() -> void:
    var signal_node := Node3D.new()
    signal_node.name = "MainRoadTrafficSignal"
    signal_node.set_script(load("res://scripts/traffic_signal.gd"))
    signal_node.position = Vector3(0, 0, -24)
    add_child(signal_node)

# PHILIPPINES LIFE: OPEN WORLD

Android-first Godot 4.x 3D open-world prototype. The current milestone is a small, explorable coastal barangay district designed as a visual and gameplay foundation.

## Current prototype

- Third-person character movement and jump
- Enter/exit and drive thirteen procedural Philippine road vehicles: jeepney, tricycle, motorcycle, sedan, pickup, provincial bus, multicab, UV Express van, taxi, police patrol car, ambulance, fire truck and delivery truck
- Vehicle-specific body shapes, colors, proportions and wheel layouts, including emergency light bars and cargo bodywork
- Five autonomous traffic vehicles moving in opposite directions on the main road, with lane placement, looping route endpoints, forward obstacle braking and red-light stopping at the main crossroad
- A timed red/green traffic signal with matching roadside signal heads
- Six lightweight procedural pedestrians: four walking along sidewalks and two using the marked zebra crossing; traffic yields only while a crossing pedestrian is physically on the carriageway
- Shared keyboard and Android touch driving controls for every vehicle
- Android touchscreen movement controls
- Procedurally built Philippine-inspired coastal barangay
- Asphalt roads, painted lane markers, sidewalks and street lights
- Sari-sari store, municipal hall, carinderia, public market and houses
- Tropical palms, roadside trees, beach, sea and distant green hills
- Afternoon sky, directional sunlight and distance fog
- Godot Compatibility renderer for broader mobile GPU support

## Open and run

1. Install Godot 4.3 or later (Godot 4.x).
2. Import this repository's `project.godot`.
3. Run `scenes/Main.tscn`.
4. On desktop, use WASD or arrow keys and Space to jump. On Android, use the on-screen buttons.

## Honest development status

This is an **early walking-and-driving prototype**, not a finished GTA-scale game and not yet an APK. The source has not yet been runtime-validated in Godot or tested on Android. The current environment uses procedural placeholder geometry and materials; the jeepney is a basic prototype vehicle, not a realistic final vehicle asset. It does not yet contain photogrammetry, licensed real-world assets, a verified Philippine GIS road/building dataset, missions, interiors, intersection turning, cross-traffic, pedestrian navigation/animation polish, multiplayer, or a complete national map. The visual pass includes a marked zebra crossing and stop bars, but the current procedural models remain simple placeholders and should not be described as photorealistic.

## Performance direction

The scene uses simple meshes and the Godot Compatibility renderer to keep the first district light. Test on the target Android device before increasing shadow distance, object density, texture resolution, or draw distance.

## Planned milestones

1. Replace procedural placeholder buildings and vegetation with optimized original/appropriately licensed assets.
2. Replace the thirteen procedural vehicle models with optimized detailed assets, then expand traffic AI to include intersections, traffic lights and road rules.
3. Build one accurately laid out Metro Manila/Rizal district using public geographic data.
4. Add NPC interactions, jobs, interiors and missions.
5. Add region streaming and expand to more Philippine locations.
6. Profile and export an Android APK.

## Privacy

Do not expose exact home GPS coordinates in public game data. Any location-based features must use explicit permission and user-controlled visibility.

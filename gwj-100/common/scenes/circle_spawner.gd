class_name CircleSpawner extends Node3D

signal added_scene(scene: Node3D)

@export var duplicated_scenes: Array[Node3D]
#@export var spawned_scene_3d: PackedScene
@export var num_scene_spawned: int = 10
@export var spawn_radius_meters: float = 10.0
#@export var spawn_parent: Node3D = self

func _ready() -> void:
	var positions := _arrange_in_circle(num_scene_spawned, spawn_radius_meters)
	for pos in positions:
		#already have position zero
		if pos == positions[0]:
			for scene in duplicated_scenes:
				scene.position = pos
				added_scene.emit(scene)
			continue
		
		for scene in duplicated_scenes:
			var dupe := scene.duplicate() as Node3D
			add_child(dupe)
			added_scene.emit(dupe)
			dupe.position = pos

func _arrange_in_circle(num_elements: int, radius: float, _center = Vector3.ZERO) -> Array[Vector3]:
	var output: Array[Vector3] = []
	var offset: float = 2.0 * PI / abs(num_elements) # could verify that n is non-zero and
	print(offset)
	offset = wrapf(offset + rotation.y, 0.0, TAU)
	print(offset)
	for i in range(num_elements):
		var pos = Vector2(
			radius * cos(i * offset), 
			radius * sin(i * offset)
			)
		output.append(Vector3(pos.x, position.y, pos.y) + _center)
	
	return output

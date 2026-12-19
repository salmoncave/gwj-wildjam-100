class_name PlanetStaticRing extends Spawner

@onready var projectile_ip: InstancePlaceholder = %Projectile

@export var num_projectiles := 10
@export var ring_radius := 10.0

var projectiles: Array[StaticProjectile]

func _ready() -> void:
	super()
	var positions := _arrange_in_circle(num_projectiles, ring_radius, position)
	for pos in positions:
		var instance := projectile_ip.create_instance() as StaticProjectile
		instance.global_position = pos
		projectiles.append(instance)
		instance.projectile_destroyed.connect(
			_on_projectile_destroyed
		)
	
	visible = false
	enabled = false

func _on_projectile_destroyed(projectile: StaticProjectile) -> void:
	if projectiles.has(projectile):
		projectiles.erase(projectile)

func _arrange_in_circle(num_elements: int, radius: float, _center = Vector3.ZERO) -> Array[Vector3]:
	var output: Array[Vector3] = []
	var offset: float = 2.0 * PI / abs(num_elements) # could verify that n is non-zero and
	for i in range(num_elements):
		var pos = Vector2(
			radius * cos(i * offset), 
			radius * sin(i * offset)
			)
		output.append(Vector3(pos.x, 0.0, pos.y) + _center)
	
	return output 

func _set_enabled(set_enabled: bool) -> void:
	for projectile in projectiles:
		if set_enabled:
			visible = true
			projectile.enable_projectile()
		else:
			projectile.disable_projectile()

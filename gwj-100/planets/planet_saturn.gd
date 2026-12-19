class_name Saturn extends Planet


@onready var planet_static_ring: PlanetStaticRing = $PlanetStaticRing
@onready var planet_static_ring_2: PlanetStaticRing = $PlanetStaticRing2



func _on_signal_bus_level_started() -> void:
	planet_static_ring.enabled = true
	planet_static_ring_2.enabled = true

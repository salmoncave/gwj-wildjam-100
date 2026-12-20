class_name ParticleSpawner extends Node

var max_individual_particles: int = 2500

var is_active: bool = true

var active_gpu_particles_3d: Array[GPUParticles3D]

#func _ready() -> void:
	#_compile_shaders_and_particles()

func spawn_gpu_particles_3d_from_scene(gpu_particles_3d_scene: PackedScene, global_spawn_position: Vector3, 
	_custom_scale: Vector3 = Vector3.ONE, _start_emitting_on_spawn: bool = true, _queue_free_on_finished: bool = true,
	_custom_shader_parameters: String = '', _custom_shader_param_value: Variant = null) -> GPUParticles3D:
	
	if active_gpu_particles_3d.size() > max_individual_particles or not is_active:
		return
	
	var instantiated_scene = gpu_particles_3d_scene.instantiate()
	if instantiated_scene is not GPUParticles3D:
		instantiated_scene.queue_free()
		push_error("Particle Manager scene type mismatch, given scene is not ParticleSystems3D")
		return
	
	add_child(instantiated_scene)
	var new_gpu_particles_3d := instantiated_scene as GPUParticles3D 
	
	new_gpu_particles_3d.global_position = global_spawn_position
	new_gpu_particles_3d.scale = _custom_scale
	
	if _custom_shader_parameters != '' and _custom_shader_param_value != null:
		new_gpu_particles_3d.draw_pass_1.material.set("shader_parameter/" + _custom_shader_parameters, _custom_shader_param_value)
	
	if _start_emitting_on_spawn:
		new_gpu_particles_3d.one_shot = true
		new_gpu_particles_3d.emitting = true

	
	if _queue_free_on_finished:
		new_gpu_particles_3d.finished.connect(func():
			new_gpu_particles_3d.queue_free())
	
	return new_gpu_particles_3d

func request_particle_removal(particle_node: GPUParticles3D) -> void:
	if active_gpu_particles_3d.has(particle_node):
		active_gpu_particles_3d.erase(particle_node)
		particle_node.queue_free.call_deferred()
	else:
		push_error("Attempted to erase a particle that was not
		spawned through ParticleSpawner")
		

func on_current_level_exited() -> void:
	if active_gpu_particles_3d.is_empty():
		return
	
	for particle in active_gpu_particles_3d:
		if particle:
			request_particle_removal.call_deferred(particle)

func _compile_shaders() -> void:
	pass

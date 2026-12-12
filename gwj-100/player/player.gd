class_name Player extends Node3D

#Should move around like you are actually revolving around the planet you are fighting
#
#Camera should stay fixed, focused on the planet at all times. Either first or third person.
@onready var mesh_instance_3d: MeshInstance3D = %MeshInstance3D

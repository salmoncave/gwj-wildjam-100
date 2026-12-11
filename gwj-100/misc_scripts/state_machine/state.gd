##State represents an the behavior that an object is to perform under certain conditions[br]
##
##
##NOTE: This is intended to be saved separately or extended, for example:[br]
##[codeblock]class_name ChildState extends State
## func enter() -> void: #Do Something[/codeblock][br]
##[b]DO NOT[/b] make changes to this base state class, it is used project-wide
@icon("res://assets/art/editor_icons/icon_state.png")
class_name State extends Node

#Unused signal warning ignore used so that godot doesn't throw warnings for not emitting this in this script[br]

##This signal is emitted by a parent [FiniteStateMachine] immediately AFTER [method enter] is called.[br]
##This is essentially the same as using [method enter], but signals allow for a connection without extending this script.[br]
##Best used with lambdas or other short "one-shot" methods on centralized objects.
@warning_ignore("unused_signal")
signal state_entered

##This signal is emitted by a parent [FiniteStateMachine] immediately AFTER [method exit] is called.[br]
##This is essentially the same as using [method exit], but signals allow for a connection without extending this script.[br]
##Best used with lambdas or other short "one-shot" methods on centralized objects.
@warning_ignore("unused_signal")
signal state_exited

##This method is called when the state is entered by the finite state machine. Calling it using the [method super] method.
##This is intended to be extended through inheritance, DO NOT put any additional functionality on this method
##All changes to this base method will affected all [State]s throughout the project.
func enter() -> void:
	pass

##This method is called when the state is exited by the finite state machine. Calling it using the [method super] method.
##This is intended to be extended through inheritance, DO NOT put any additional functionality on this method
##All changes to this base method will affected all [State]s throughout the project.
func exit() -> void:
	pass

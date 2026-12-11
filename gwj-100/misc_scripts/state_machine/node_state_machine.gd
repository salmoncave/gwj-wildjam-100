##[StateMachineComponent] is responsible for creating a reliable means of handling state-based objects[br]
##[State]s are added as child nodes in order to execute their enter() and exit() methods
class_name NodeStateMachine extends Node

##First state that the node enters, defines starting properties
@export var initial_state: State = null

##Dictionary of the states, set in [method _ready] which gets all children of FSM node
var states: Dictionary = {}
##Current state of the FSM, default is the [member initial_state]
var current_state: State = null

func _ready() -> void:
	#Get all states and assign them to the states dictionary
	for child in get_children():
		if child is State:
			states[child.name.to_lower()] = child
			#child.state_transition.connect(change_state)
	
	#Enter initial state
	if initial_state:
		initial_state.enter()
		current_state = initial_state

##Method to change from one [State] to another, takes two arguements:[br]
##- source_state ([State]): FSM will exit the source_state and run its exit functionality, also used for error handling empty states[br]
##- new_state ([State]): FSM will enter the new_state and run its enter functionality
func change_state(source_state: State, new_state: State) -> void:
	#Return early if source state doesn't match current state
	if source_state != current_state:
		return
	#Return early if new state is empty
	if !new_state:
		print("New State is Empty")
		return
	#If current state is valid, run its exit function
	if current_state:
		current_state.exit()
		current_state.state_exited.emit()
	#Enter the new state
	new_state.enter()
	new_state.state_entered.emit()
	#Assign the current state to the new state
	current_state = new_state

##Method used to forcefully change the state to a new state without providing the old one.[br]
##NOTE: This method is far [b]less[/b] reliable than than change_state, and far [b]more[/b] error prone.[br]
##Only use when absolutely necessary.
func force_state_change(new_state: State) -> void:
	change_state(current_state, new_state) 

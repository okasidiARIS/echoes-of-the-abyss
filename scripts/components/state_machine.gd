class_name StateMachine
extends Node

## Clean configurable finite state machine for The Wanderer.

signal state_changed(from_state: String, to_state: String)

var states := {}
var current_state_name := ""
var actor: Node = null

func setup(owner_actor: Node, state_dict: Dictionary, initial_state: String) -> void:
	actor = owner_actor
	states = state_dict
	current_state_name = ""
	transition_to(initial_state)

func transition_to(new_state: String, data: Dictionary = {}) -> void:
	if not states.has(new_state) or new_state == current_state_name:
		return
	var prev := current_state_name
	if states.has(prev) and states[prev].has("exit"):
		states[prev]["exit"].call(actor)
	current_state_name = new_state
	if states[new_state].has("enter"):
		states[new_state]["enter"].call(actor, data)
	state_changed.emit(prev, new_state)

func physics_update(delta: float) -> void:
	if states.has(current_state_name) and states[current_state_name].has("update"):
		states[current_state_name]["update"].call(actor, delta)

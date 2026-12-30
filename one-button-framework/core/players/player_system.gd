extends Node2D
class_name ObgPlayerSystem

@export var module_input : ObgModuleInput

signal revived(p:ObgPlayerSystem)
signal killed(p:ObgPlayerSystem)

# Extend this class and override the _button_ functions you need; the input is wired for you.
func _button_pressed() -> void: pass
func _button_released(_time_held:float) -> void: pass
func _button_quick_pressed() -> void: pass
func _button_held(_time_held:float) -> void: pass
func _button_hold_started() -> void: pass
func _button_hold_ended(_time_held:float) -> void: pass

# a notification, so that a game which overrides _enter_tree() still gets its input
func _notification(what:int) -> void:
	if what == NOTIFICATION_ENTER_TREE: _connect_input()

## Takes the assigned ModuleInput, or else a child one, or else makes one.
func _connect_input() -> void:
	if not module_input:
		for child in get_children():
			if child is ObgModuleInput: module_input = child
	if not module_input:
		module_input = ObgModuleInput.new()
		module_input.name = "ModuleInput"
		add_child(module_input)
	if module_input.pressed.is_connected(_button_pressed): return
	module_input.pressed.connect(_button_pressed)
	module_input.released.connect(_button_released)
	module_input.quick_pressed.connect(_button_quick_pressed)
	module_input.held.connect(_button_held)
	module_input.hold_started.connect(_button_hold_started)
	module_input.hold_ended.connect(_button_hold_ended)

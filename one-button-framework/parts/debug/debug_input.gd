class_name ObgDebugInput extends Node
## One keyboard key with the same signals as ObgModuleInput. Needs nothing else of the framework:
## use it to try a mechanic in a bare scene.

@export var key : Key = KEY_1
@export var hold_time := 250.0

signal pressed()
signal released(time_held:float)
signal quick_pressed()
signal held(time_held:float)
signal hold_started()
signal hold_ended(time_held:float)

var _down_at := -1
var _holding := false

func _unhandled_key_input(ev:InputEvent) -> void:
	if ev.keycode != key or ev.echo: return
	if ev.pressed:
		_down_at = Time.get_ticks_msec()
		pressed.emit()
		return
	if _down_at < 0: return
	var time_held := float(Time.get_ticks_msec() - _down_at)
	_down_at = -1
	if time_held < hold_time: quick_pressed.emit()
	released.emit(time_held)
	if _holding: hold_ended.emit(time_held)
	_holding = false

func _process(_dt:float) -> void:
	if _down_at < 0: return
	var time_held := float(Time.get_ticks_msec() - _down_at)
	if time_held < hold_time: return
	if not _holding:
		_holding = true
		hold_started.emit()
	held.emit(time_held)

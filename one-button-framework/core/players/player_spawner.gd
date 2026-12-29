extends Node
class_name ObgPlayerSpawner 

@export var player_scene : PackedScene
@export var player_data : ObgPlayerData = preload("res://one-button-framework/core/players/player_data.tres")

@export var container : Node
@export var clear_input_on_reload := false

func _enter_tree() -> void:
	player_data.reset(OneButton.config_system.player_colors)

func _ready() -> void:
	OneButton.input.button_added.connect(_on_button_added)
	OneButton.input.button_removed.connect(_on_button_removed)
	OneButton.input.buttons_changed.connect(_on_buttons_changed)
	
	# init calls
	if clear_input_on_reload: OneButton.input.clear()
	var btns_already_in_play = OneButton.input.buttons_used.duplicate()
	for btn in btns_already_in_play:
		place_player(btn)
	
	# @NOTE: delay because if we call now other objects' _ready() might not have triggered yet
	await get_tree().process_frame
	OneButton.input.buttons_changed.emit()

func _on_button_added(btn:ObgInputButton) -> void:
	place_player(btn)

func _on_button_removed(btn:ObgInputButton) -> void:
	remove_player(btn)

func place_player(btn:ObgInputButton) -> void:
	var p : ObgPlayerSystem = player_scene.instantiate()
	container.add_child(p)
	player_data.add_player(p)
	p.module_input.activate(btn)
	
	if p.has_node("ModuleStatus"):
		p.get_node("ModuleStatus").revive()

func remove_player(btn:ObgInputButton) -> void:
	var connected_player := get_player_with_button(btn)
	if not connected_player: return
	
	connected_player.module_input.deactivate()
	player_data.remove_player(connected_player)
	
	if connected_player.has_node("ModuleStatus"):
		connected_player.get_node("ModuleStatus").die()
		return
	
	connected_player.killed.emit()
	connected_player.queue_free()

func get_player_with_button(btn:ObgInputButton) -> ObgPlayerSystem:
	for p in player_data.players:
		if p.module_input.button == btn:
			return p
	return null

func _on_buttons_changed() -> void:
	for p in player_data.players:
		var btn : ObgInputButton = p.module_input.button
		if OneButton.input.is_button_possible(btn): continue
		var new_btn : ObgInputButton = OneButton.input.get_next_button_any()
		if not new_btn: continue
		p.module_input.activate(btn)

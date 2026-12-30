class_name ObgGame extends Node
## The whole system in one node: drop obg.tscn in your main scene and give it a player scene.
## It makes the player spawner, the button instructions and the state (pause, tutorial, game over) in the right order.

## Its root extends ObgPlayerSystem.
@export var player_scene : PackedScene
## Debug builds only: start at once with this many players, on the keys 1, 2, 3, ...
@export_range(0, 9) var debug_players := 0

var spawner : ObgPlayerSpawner
var state : StateSystem

var players : Array[ObgPlayerSystem]:
	get: return spawner.player_data.players

## Also for players who were already in before a restart.
signal player_added(player:ObgPlayerSystem)
signal game_started()
signal game_finished()

func _ready() -> void:
	spawner = ObgPlayerSpawner.new()
	spawner.name = "PlayerSpawner"
	spawner.player_scene = player_scene
	# deferred, so the parent's _ready() has connected by then
	spawner.player_added.connect(func(p): player_added.emit.call_deferred(p))
	add_child(spawner)
	
	add_child(load("res://one-button-framework/screens/button_instructions/button_instructions.tscn").instantiate())
	
	state = load("res://one-button-framework/core/state/state.tscn").instantiate()
	state.game_started.connect(game_started.emit)
	state.game_finished.connect(game_finished.emit)
	add_child(state)
	
	if OS.is_debug_build() and debug_players > 0: _start_debug.call_deferred()

## Ends the game with the standard game over menu.
func finish(we_won := true, data : ObgGameOverData = null) -> void:
	if not data: data = ObgGameOverData.new()
	data.we_won = we_won
	state.goto_game_over(data)

func _start_debug() -> void:
	if OneButton.input.count() == 0:
		for i in debug_players:
			for button in OneButton.input.buttons_available_all:
				if button.type == ObgInputButton.InputType.KEYBOARD and button.key == KEY_1 + i:
					OneButton.input.request_login(button)
	state.set_paused(false)

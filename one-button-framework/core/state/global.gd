extends Node

var config : ConfigData
var config_system : ObgConfigSystemData

var input : ObgInputManager
var audio : ObgAudioManager
var theme : ObgThemeManager
var tween : ObgTweenManager
var state : ObgStateManager

@warning_ignore("unused_signal")
signal pause_mode_change()

const GAME := "res://game.tres"

func _init() -> void:
	var game := load(GAME) as ObgGameConfig
	config = game.config
	config_system = game.config_system

func _ready():
	audio = ObgAudioManager.new()
	add_child(audio)
	
	state = ObgStateManager.new()
	add_child(state)
	
	theme = ObgThemeManager.new()
	add_child(theme)
	
	input = ObgInputManager.new()
	add_child(input)

	tween = ObgTweenManager.new()
	add_child(tween)

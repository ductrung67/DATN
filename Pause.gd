extends Control


onready var menu_panel = $PauseMenuPanel
onready var pause_button = $Pause


func _ready():
	menu_panel.hide()
	raise()
	$PauseMenuPanel/Volume.pressed = Global.is_muted
	var master_bus = AudioServer.get_bus_index("Master")
	$PauseMenuPanel/Volume.pressed = AudioServer.is_bus_mute(master_bus)


func _on_Pause_pressed():
	get_tree().paused = true 
	pause_button.hide() 
	menu_panel.show() 


func _on_Resume_pressed():
	get_tree().paused = false
	menu_panel.hide()
	pause_button.show() 


func _on_Exit_pressed():
	var main_game = get_parent()
	var save_data = {
		"body": main_game.snake_body,
		"dir": main_game.snake_direction,
		"apple": main_game.apple_pos,
		"has_golden": main_game.has_golden_apple,
		"golden_pos": main_game.golden_apple_pos,
		"score": main_game.current_score,
		"skin": main_game.active_skin,
		"game_mode": main_game.game_mode,
		"spawned_walls": main_game.spawned_walls
	}
	var file = File.new()
	file.open("user://savegame.dat", File.WRITE) 
	file.store_var(save_data)
	file.close()
	Global.save_shop_data()
	get_tree().paused = false
	get_tree().change_scene("res://MainMenu.tscn")


func _on_Volume_toggled(button_pressed):
	Global.is_muted = button_pressed
	var master_bus = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_mute(master_bus, button_pressed)

extends Control


func _ready():
	var file = File.new()
	if file.file_exists("user://savegame.dat"):
		$Continue.show()
	else:
		$Continue.hide()
	if has_node("Volume"):
		$Volume.pressed = Global.is_muted
	var master_bus = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_mute(master_bus, Global.is_muted)


func _on_Play_pressed():
	Global.is_continue = false  
	get_tree().change_scene("res://MainGame.tscn")


func _on_Continue_pressed():
	Global.is_continue = true   
	get_tree().change_scene("res://MainGame.tscn")


func _on_Exit_pressed():
	get_tree().quit()


func _on_Shop_pressed():
	get_tree().change_scene("res://ShopMenu.tscn")


func _on_Volume_toggled(button_pressed):
	Global.is_muted = button_pressed
	var master_bus = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_mute(master_bus, button_pressed)


func _on_Reset_pressed():
	Global.is_continue = false
	Global.skin_id = 0
	Global.total_points = 0
	Global.unlocked_skins = [0]
	var dir = Directory.new()
	if dir.file_exists("user://savegame.dat"):
		dir.remove("user://savegame.dat")
	if dir.file_exists("user://highscore.dat"):
		dir.remove("user://highscore.dat")
	if dir.file_exists("user://shop_data.dat"):
		dir.remove("user://shop_data.dat")
	if has_node("Continue"):
		$Continue.hide()
	get_tree().reload_current_scene()

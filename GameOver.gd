extends CanvasLayer


func hide():
	for node in get_children():
		if node.has_method("hide"):
			node.hide()


func show():
	for node in get_children():
		if node.has_method("show"):
			node.show()


func _on_Retry_pressed():
	get_tree().paused = false      
	Global.is_continue = false     
	get_tree().change_scene("res://MainGame.tscn") 


func _on_Exit_pressed():
	get_tree().paused = false   
	get_tree().change_scene("res://MainMenu.tscn") 

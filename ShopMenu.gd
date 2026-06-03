extends Control

onready var lbl_point = $LblPoint
onready var btn1 = $GridContainer/VBox1/Btn1
onready var btn2 = $GridContainer/VBox2/Btn2
onready var btn3 = $GridContainer/VBox3/Btn3
onready var btn4 = $GridContainer/VBox4/Btn4

func _ready():
	update_ui()


func update_ui():
	lbl_point.text = "POINTS: " + str(Global.total_points)
	setup_button(btn1, 0, 0)
	setup_button(btn2, 3, 10000)
	setup_button(btn3, 4, 15000)
	setup_button(btn4, 5, 25000)

func setup_button(btn, check_id, price):
	if Global.skin_id == check_id:
		btn.text = "EQUIPPED"
		btn.flat = true       
	elif Global.unlocked_skins.has(check_id):
		btn.text = "EQUIP"
		btn.flat = false      
	else:
		btn.text = str(price)
		btn.flat = false


func handle_action(item_id, price):
	if Global.unlocked_skins.has(item_id):
		Global.skin_id = item_id 
	else:
		if Global.total_points >= price:
			Global.total_points -= price         
			Global.unlocked_skins.append(item_id) 
			Global.skin_id = item_id
	Global.save_shop_data()             
	update_ui()


func _on_Btn1_pressed():
	handle_action(0, 0)

func _on_Btn2_pressed():
	handle_action(3, 10000)

func _on_Btn3_pressed():
	handle_action(4, 15000)

func _on_Btn4_pressed():
	handle_action(5, 25000)

func _on_BtnBack_pressed():
	get_tree().change_scene("res://MainMenu.tscn")

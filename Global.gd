extends Node

var is_continue = false
var skin_id = 0
var total_points = 0
var unlocked_skins = [0]
var is_muted = false


const SHOP_FILE = "user://shop_data.dat"


func _ready():
	load_shop_data()


func save_shop_data():
	var file = File.new()
	file.open(SHOP_FILE, File.WRITE)
	var data = {
		"total_points": total_points,
		"unlocked_skins": unlocked_skins,
		"skin_id": skin_id
	}
	file.store_var(data)
	file.close()


func load_shop_data():
	var file = File.new()
	if file.file_exists(SHOP_FILE):
		file.open(SHOP_FILE, File.READ)
		var data = file.get_var()
		file.close()
		if data.has("total_points"): total_points = data["total_points"]
		if data.has("unlocked_skins"): unlocked_skins = data["unlocked_skins"]
		if data.has("skin_id"): skin_id = data["skin_id"]


func reset_all_data():
	is_continue = false
	skin_id = 0
	total_points = 0
	unlocked_skins = [0]
	var dir = Directory.new()
	if dir.file_exists("user://savegame.dat"):
		dir.remove("user://savegame.dat")
	if dir.file_exists("user://highscore.dat"):
		dir.remove("user://highscore.dat")

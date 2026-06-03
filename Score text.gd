extends Label


var high_score = 0
var current_score_value = 0


func _ready():
	load_highscore()

func update_score(snake_length):
	var diem_so = (snake_length - 3) * 10
	text = str(diem_so)
	if diem_so > high_score:
		high_score = diem_so
		save_highscore() 


func reset_score():
	current_score_value = 0
	text = "0"


func save_highscore():
	var file = File.new()
	file.open("user://highscore.dat", File.WRITE)
	file.store_var(high_score)
	file.close()

func load_highscore():
	var file = File.new()
	if file.file_exists("user://highscore.dat"):
		file.open("user://highscore.dat", File.READ)
		high_score = file.get_var()
		file.close()
	$"../../Best/Best text".text = str(high_score)


func set_score_manually(score):
	current_score_value = score
	text = str(current_score_value)
	if current_score_value > high_score:
		high_score = current_score_value
		save_highscore()
		$"../../Best/Best text".text = str(high_score)

extends Node

onready var game_over_menu = $GameOver
onready var map0 = $Map0

const Wall = 6
const APPLE = 1
const GOLDEN_APPLE = 2
const SWIPE_THRESHOLD = 50

var touch_start_pos = Vector2.ZERO
var golden_apple_pos = Vector2(-1, -1)
var has_golden_apple = false
var current_score = 0
var apple_pos
var snake_body = [Vector2(16,9), Vector2(15,9), Vector2(14,9)]
var snake_direction = Vector2(1,0)
var last_moved_direction = Vector2(1,0)
var add_apple = false
var input_queue = []
var shake_strength = 0.0
var game_mode = 1
var spawned_walls = []
var base_speed = 0.3
var time_since_last_apple = 0.0
var active_skin = 0

func _ready():
	randomize()
	game_over_menu.hide()
	if Global.is_continue == true:
		var file = File.new()
		if file.file_exists("user://savegame.dat"):
			file.open("user://savegame.dat", File.READ)
			var save_data = file.get_var()
			file.close()
			snake_body = save_data["body"]
			snake_direction = save_data["dir"]
			last_moved_direction = snake_direction 
			apple_pos = save_data["apple"]
			current_score = save_data.get("score", 0)
			has_golden_apple = save_data.get("has_golden", false)
			golden_apple_pos = save_data.get("golden_pos", Vector2(-1, -1))
			active_skin = save_data.get("skin", Global.skin_id)
			game_mode = save_data.get("game_mode", (randi() % 2) + 1)
			if game_mode == 2 and save_data.has("spawned_walls"):
				spawned_walls = save_data["spawned_walls"]
			draw_snake()
			draw_apple()
			get_tree().call_group('ScoreGroup', 'set_score_manually', current_score)
	else:
		active_skin = Global.skin_id
		game_mode = (randi() % 2) + 1
		spawned_walls.clear()
		$SnakeTick.wait_time = base_speed
		apple_pos = place_apple()
		draw_snake()
		draw_apple()


func place_apple():
	var new_pos
	while true:
		var x = randi() % 32
		var y = (randi() % 17) + 1
		new_pos = Vector2(x, y)
		if not new_pos in snake_body and not new_pos in spawned_walls and (not has_golden_apple or new_pos != golden_apple_pos):
			break
	return new_pos

func place_golden_apple():
	var new_pos
	while true:
		var x = randi() % 32
		var y = (randi() % 17) + 1
		new_pos = Vector2(x, y)
		if not new_pos in snake_body and not new_pos in spawned_walls and new_pos != apple_pos:
			break
	golden_apple_pos = new_pos
	has_golden_apple = true

func draw_apple():
	delete_tiles(APPLE)
	delete_tiles(GOLDEN_APPLE)
	$Map0.set_cell(apple_pos.x, apple_pos.y, APPLE)
	if has_golden_apple:
		$Map0.set_cell(golden_apple_pos.x, golden_apple_pos.y, GOLDEN_APPLE)

func draw_snake():
	$Map0.clear()
	if game_mode == 2:
		for wall_pos in spawned_walls:
			$Map0.set_cell(wall_pos.x, wall_pos.y, Wall)
	var current_skin = active_skin
	for block_index in snake_body.size():
		var block = snake_body[block_index]
		if block_index == 0:
			var head_dir = relation2(snake_body[0], snake_body[1])
			if head_dir == 'right':
				$Map0.set_cell(block.x, block.y, current_skin, true, false, false, Vector2(2,0))
			elif head_dir == 'left':
				$Map0.set_cell(block.x, block.y, current_skin, false, false, false, Vector2(2,0))
			elif head_dir == 'top':
				$Map0.set_cell(block.x, block.y, current_skin, false, false, false, Vector2(3,0))
			elif head_dir == 'bottom':
				$Map0.set_cell(block.x, block.y, current_skin, false, true, false, Vector2(3,0))
		elif block_index == snake_body.size() - 1:
			var tail_dir = relation2(snake_body[-1], snake_body[-2])
			if tail_dir == 'right':
				$Map0.set_cell(block.x, block.y, current_skin, false, false, false, Vector2(0,0))
			elif tail_dir == 'left':
				$Map0.set_cell(block.x, block.y, current_skin, true, false, false, Vector2(0,0))
			elif tail_dir == 'top':
				$Map0.set_cell(block.x, block.y, current_skin, false, true, false, Vector2(0,1))
			elif tail_dir == 'bottom':
				$Map0.set_cell(block.x, block.y, current_skin, false, false, false, Vector2(0,1))
		else:
			var previous_block = snake_body[block_index + 1] - block
			var next_block = snake_body[block_index - 1] - block
			if previous_block.x == next_block.x:
				$Map0.set_cell(block.x, block.y, current_skin, false, false, false, Vector2(4,1))
			elif previous_block.y == next_block.y:
				$Map0.set_cell(block.x, block.y, current_skin, false, false, false, Vector2(4,0))
			else:
				if (previous_block.x == -1 and next_block.y == -1) or (next_block.x == -1 and previous_block.y == -1):
					$Map0.set_cell(block.x, block.y, current_skin, true, true, false, Vector2(5,0))
				elif (previous_block.x == -1 and next_block.y == 1) or (next_block.x == -1 and previous_block.y == 1):
					$Map0.set_cell(block.x, block.y, current_skin, true, false, false, Vector2(5,0))
				elif (previous_block.x == 1 and next_block.y == -1) or (next_block.x == 1 and previous_block.y == -1):
					$Map0.set_cell(block.x, block.y, current_skin, false, true, false, Vector2(5,0))
				elif (previous_block.x == 1 and next_block.y == 1) or (next_block.x == 1 and previous_block.y == 1):
					$Map0.set_cell(block.x, block.y, current_skin, false, false, false, Vector2(5,0))


func relation2(first_block: Vector2, second_block: Vector2):
	var block_relation = second_block - first_block
	if block_relation == Vector2(-1,0): return 'left'
	if block_relation == Vector2(1,0): return 'right'
	if block_relation == Vector2(0,1): return 'bottom'
	if block_relation == Vector2(0,-1): return 'top'


func move_snake():
	var new_head = snake_body[0] + snake_direction
	if new_head.x >= 32 or new_head.x < 0 or new_head.y < 1 or new_head.y >= 18:
		trigger_game_over()
		return
	if new_head in spawned_walls:
		trigger_game_over()
		return
	for i in range(0, snake_body.size() - (1 if not add_apple else 0)):
		if snake_body[i] == new_head:
			trigger_game_over()
			return
	snake_body.push_front(new_head)
	if not add_apple:
		snake_body.pop_back()
	else:
		add_apple = false


func delete_tiles(id: int):
	var cells = $Map0.get_used_cells_by_id(id)
	for cell in cells:
		$Map0.set_cell(cell.x, cell.y, -1)


func _input(event):
	if input_queue.size() >= 2:
		return
		
	var check_dir = last_moved_direction
	if input_queue.size() > 0:
		check_dir = input_queue[-1]
		
	var desired_dir = Vector2.ZERO
	if Input.is_action_just_pressed("ui_up"): desired_dir = Vector2(0, -1)
	elif Input.is_action_just_pressed("ui_down"): desired_dir = Vector2(0, 1)
	elif Input.is_action_just_pressed("ui_left"): desired_dir = Vector2(-1, 0)
	elif Input.is_action_just_pressed("ui_right"): desired_dir = Vector2(1, 0)
	if event is InputEventScreenTouch:
		if event.pressed:
			touch_start_pos = event.position
		else:
			var swipe_vector = event.position - touch_start_pos
			if swipe_vector.length() > SWIPE_THRESHOLD:
				if abs(swipe_vector.x) > abs(swipe_vector.y):
					desired_dir = Vector2(1, 0) if swipe_vector.x > 0 else Vector2(-1, 0)
				else:
					desired_dir = Vector2(0, 1) if swipe_vector.y > 0 else Vector2(0, -1)
	if desired_dir != Vector2.ZERO:
		if desired_dir == -check_dir:
			return
		if desired_dir != check_dir:
			input_queue.append(desired_dir)
		if desired_dir != check_dir or $SnakeTick.is_stopped():
			if desired_dir == Vector2(0, -1): $Up.play()
			elif desired_dir == Vector2(1, 0): $Right.play()
			elif desired_dir == Vector2(-1, 0): $Left.play()
			elif desired_dir == Vector2(0, 1): $Down.play()
		check_and_start_game()


func check_and_start_game():
	if $SnakeTick.is_stopped():
		$SnakeTick.start()


func check_apple_eaten():
	if apple_pos == snake_body[0]:
		current_score += 10
		Global.total_points += 10
		get_tree().call_group('ScoreGroup', 'set_score_manually', current_score)
		var pos_pixel = $Map0.map_to_world(apple_pos) + Vector2(16, 16)
		$RedSparks.global_position = pos_pixel
		$RedSparks.restart()
		add_apple = true
		$CrunchSound.pitch_scale = 1.0
		$CrunchSound.play()
		if game_mode == 1:
			if time_since_last_apple < 2.0:
				$SnakeTick.wait_time = max(0.05, $SnakeTick.wait_time - 0.01)
			elif time_since_last_apple < 5.0:
				$SnakeTick.wait_time = max(0.05, $SnakeTick.wait_time - 0.004)
			else:
				$SnakeTick.wait_time = min(base_speed, $SnakeTick.wait_time + 0.005)
			time_since_last_apple = 0.0
		elif game_mode == 2:
			spawn_random_wall()
		if not has_golden_apple and (randi() % 100) < 10:
			place_golden_apple()
		apple_pos = place_apple()
	elif has_golden_apple and golden_apple_pos == snake_body[0]:
		current_score += 50
		Global.total_points += 50
		get_tree().call_group('ScoreGroup', 'set_score_manually', current_score)
		add_apple = true
		has_golden_apple = false
		var pos_pixel = $Map0.map_to_world(golden_apple_pos) + Vector2(16, 16)
		$GoldenSparks.global_position = pos_pixel
		$GoldenSparks.restart()
		$CrunchSound.pitch_scale = 1.5
		$CrunchSound.play()


func reset():
	snake_body = [Vector2(5,10), Vector2(4,10), Vector2(3,10)]
	snake_direction = Vector2(1,0)
	last_moved_direction = Vector2(1,0)
	get_tree().call_group('ScoreGroup', 'reset_score')
	has_golden_apple = false
	current_score = 0
	spawned_walls.clear()


func _on_SnakeTick_timeout():
	if input_queue.size() > 0:
		snake_direction = input_queue.pop_front()
	move_snake()
	last_moved_direction = snake_direction
	check_apple_eaten()
	draw_snake()
	draw_apple()


func trigger_game_over():
	shake_strength = 15.0
	$SnakeTick.stop()
	$CrashSound.play()
	Global.save_shop_data()
	var dir = Directory.new()
	if dir.file_exists("user://savegame.dat"):
		dir.remove("user://savegame.dat")
	if has_node("Pause"):
		$Pause.queue_free()
	game_over_menu.show()


func _process(delta):
	if shake_strength > 0:
		shake_strength = lerp(shake_strength, 0.0, 5 * delta)
		$Camera2D.offset = Vector2(
			rand_range(-shake_strength, shake_strength), 
			rand_range(-shake_strength, shake_strength)
		)
	else:
		$Camera2D.offset = Vector2(0, 0)
	if game_mode == 1:
		time_since_last_apple += delta


func spawn_random_wall():
	var new_wall
	while true:
		var x = randi() % 32
		var y = (randi() % 17) + 1
		new_wall = Vector2(x, y)
		if not new_wall in snake_body and new_wall != apple_pos and new_wall != golden_apple_pos and not new_wall in spawned_walls:
			break
	spawned_walls.append(new_wall)

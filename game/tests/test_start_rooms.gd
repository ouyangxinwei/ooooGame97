extends Node
## Plays the starting rooms with simulated key presses: walk, be stopped by the block, jump it,
## enter Threshold_02, climb to its top, and go back to Threshold_01. Exits with 1 on a failure.
##   godot --headless --path game res://tests/test_start_rooms.tscn

var game: MDSWorldGame
var player: MDSPlayer
var checks := 0
var failures := 0

func _ready() -> void:
	# A script error would otherwise leave the test hanging.
	get_tree().create_timer(60.0, true, false, true).timeout.connect(func() -> void:
		printerr("  FAIL: did not finish in 60 s")
		get_tree().quit(1))
	_run.call_deferred()

func _run() -> void:
	game = (load(ProjectSettings.get_setting("application/run/main_scene")) as PackedScene).instantiate()
	game.load_on_start = false
	game.save_file = ""
	game.exploration_file = ""
	add_child(game)
	await _until(func() -> bool: return game.current_room != "" and not game.changing_room, 300)
	player = game.player as MDSPlayer
	_check(game.current_room == "Threshold_01" and player != null, "starts in Threshold_01")
	_check(await _until(func() -> bool: return player.is_on_floor(), 180), "lands on the floor")

	var x0 := _pos().x
	_key(KEY_RIGHT, true)
	await _frames(300)
	_check(_pos().x > x0 + 50.0, "walks right (%d -> %d)" % [x0, _pos().x])
	_check(game.current_room == "Threshold_01" and _pos().x < 620.0, "the block stops a player who doesn't jump (x %d)" % _pos().x)

	var y0 := _pos().y
	_key(KEY_Z, true)
	await _frames(20)
	_check(_pos().y < y0 - 40.0, "jumps (%d px up)" % (y0 - _pos().y))
	_key(KEY_Z, false)
	_check(await _until(_in_room.bind("Threshold_02"), 600), "walks through the gate into Threshold_02")
	_key(KEY_RIGHT, false)
	_check(await _until(func() -> bool: return player.is_on_floor(), 180), "lands in Threshold_02")

	_check(await _jump_right_to(510.0, 640.0, 495.0), "jumps onto the ledge (%s)" % _pos().round())
	_check(await _jump_right_to(715.0, 900.0, 430.0), "jumps from the ledge to the top (%s)" % _pos().round())

	_key(KEY_LEFT, true)
	_check(await _until(_in_room.bind("Threshold_01"), 900), "goes back to Threshold_01 (%s)" % game.current_room)
	_key(KEY_LEFT, false)
	print("test_start_rooms: %d checks, %d failed" % [checks, failures])
	game.queue_free()
	await _frames(5)
	get_tree().quit(1 if failures > 0 else 0)

## Runs right, jumping at [param from] toward [param x]; true once standing at or above
## [param feet_y].
func _jump_right_to(from: float, x: float, feet_y: float) -> bool:
	for attempt in 4:
		_key(KEY_RIGHT, true)
		await _until(func() -> bool: return _pos().x > from, 300)
		_key(KEY_Z, true)
		await _until(func() -> bool: return _pos().x > x, 60)
		_key(KEY_Z, false)
		_key(KEY_RIGHT, false)
		await _frames(5)
		await _until(func() -> bool: return player.is_on_floor(), 120)
		if _feet() <= feet_y:
			return true
		_key(KEY_LEFT, true)
		await _until(func() -> bool: return _pos().x < from - 60.0, 180)
		_key(KEY_LEFT, false)
	return false

func _pos() -> Vector2:
	return player.global_position - game.room_node.global_position

func _feet() -> float:
	return _pos().y + 30.0

func _in_room(id: String) -> bool:
	return game.current_room == id and not game.changing_room

func _key(code: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	ev.keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)

func _frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame

func _until(done: Callable, limit: int) -> bool:
	for i in limit:
		if done.call():
			return true
		await get_tree().physics_frame
	return done.call()

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print("  %s: %s" % ["ok" if ok else "FAIL", label])

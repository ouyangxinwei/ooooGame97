extends Node
## Plays the whole loop with simulated key presses: Threshold_02's shaft can't be climbed at first,
## the double jump is found in Threshold_04, the shaft is climbed on the way back, the boss of
## Canopy_02 is beaten and its reward taken. Then the save is loaded again. Exits with 1 on a failure.
##
##   godot --headless --path game res://tests/test_main_route.tscn
##
## The moves and the boss fight's play are adapted from MDS's tests/test_gameplay_demo.gd (MIT,
## Copyright (c) 2026 Arun Soundararajan; see addons/MetroidvaniaDeveloperSystem/LICENSE).

## Physics ticks and the time scale go up together: each step is still 1/60 s of game time.
const SPEED := 4
const SAVE := "user://test_main_route.json"
const KEYS := {&"move_left": KEY_LEFT, &"move_right": KEY_RIGHT, &"jump": KEY_Z, &"attack": KEY_X, &"interact": KEY_UP}

var game: MDSWorldGame
var player: MDSPlayer
var checks := 0
var failures := 0
var _held: Dictionary = {}
var _failure := ""
var _popup_seen_at := -1

func _ready() -> void:
	# A script error would otherwise leave the test hanging.
	get_tree().create_timer(200.0, true, false, true).timeout.connect(func() -> void:
		printerr("  FAIL: did not finish in 200 s")
		get_tree().quit(1))
	_run.call_deferred()

func _run() -> void:
	_test_progression()
	if FileAccess.file_exists(SAVE):
		DirAccess.remove_absolute(SAVE)
	Engine.physics_ticks_per_second *= SPEED
	Engine.time_scale = SPEED
	await _start_game(false)
	_check(game.current_room == "Threshold_01", "starts in Threshold_01")
	for leg: String in ["_to_the_shaft", "_shaft_is_too_high", "_over_the_spikes", "_get_double_jump", "_back_to_the_shaft",
			"_climb_the_shaft", "_rest", "_beat_the_boss", "_take_the_reward"]:
		var done: bool = await Callable(self, leg).call()
		_let_go_all()
		_check(done, "%s (health %d) %s" % [leg.trim_prefix("_").replace("_", " "), player.health.current, _failure])
		if not done:
			break
	if failures == 0:
		await _loads_again()
	print("test_main_route: %d checks, %d failed" % [checks, failures])
	game.queue_free()
	await get_tree().process_frame
	DirAccess.remove_absolute(SAVE)
	get_tree().quit(1 if failures > 0 else 0)

## What the Progress tab works out: everything can be reached, the canopy only with the double jump.
func _test_progression() -> void:
	var world := MDSWorld.load_world("res://world/main.mdsworld.json")
	var scanner := MDSSceneScanner.new()
	scanner.require_room_instance = false
	for id in world.get_room_ids():
		scanner.scene_database[world.get_scene_path(id)] = scanner.analyze_scene_any(world.get_scene_path(id))
	var analysis := MDSAnalysis.new(MDSGraph.from_world(world, {}), world, scanner.scene_database).run()
	_check(world.get_room_ids().size() == 6 and analysis.disconnected.is_empty() and analysis.locked.is_empty(), "all six rooms can be reached")
	_check(analysis.sphere_of.get("Threshold_04") == 0 and analysis.sphere_of.get("Canopy_01") == 1 and analysis.sphere_of.get("Canopy_02") == 1, "the canopy comes after the double jump")

func _start_game(from_save: bool) -> void:
	game = (load(ProjectSettings.get_setting("application/run/main_scene")) as PackedScene).instantiate()
	game.load_on_start = from_save
	game.save_file = SAVE
	game.exploration_file = ""
	game.fade_time = 0.0
	add_child(game)
	for i in 600:
		if game.current_room != "" and not game.changing_room:
			break
		await get_tree().physics_frame
	player = game.player as MDSPlayer
	await _wait_floor()

# --- The route ------------------------------------------------------------------------------------

func _to_the_shaft() -> bool:
	await _run_to(530.0)
	await _jump_to(664.0)
	return await _go_through(1, "Threshold_02")

func _shaft_is_too_high() -> bool:
	for double: bool in [false, true]:
		await _run_to(250.0)
		await _jump_to(390.0, double)
		if absf(_feet() - 560.0) > 12.0:
			return _fail("got off the floor without the double jump")
	return true

func _over_the_spikes() -> bool:
	if not await _go_through(1, "Threshold_03"):
		return false
	var health := player.health.current
	await _run_to(300.0)
	await _run_past(415.0, 1)
	await _jump_to(620.0)
	if player.health.current < health or _pos().x < 540.0:
		return _fail("didn't clear the spikes")
	# The pit hurts and puts the player back; it never lets them out of the room, not even while
	# they can't be hurt again.
	var deepest := 0.0
	for i in 110:
		_steer_to(490.0)
		await _step()
		deepest = maxf(deepest, _feet())
	_steer(0)
	if player.health.current >= health or deepest > 640.0:
		return _fail("the pit should hurt and hold the player (deepest %d, health %d)" % [deepest, player.health.current])
	await _wait_floor()
	for i in 5: # Still in the pit: a jump gets out of it, once the hurt has passed.
		if _feet() <= 575.0:
			break
		await _step(20)
		await _jump_to(620.0)
	if _feet() > 575.0 or not _in_room("Threshold_03"):
		return _fail("couldn't jump out of the pit")
	if _pos().x < 490.0:
		await _run_to(300.0)
		await _run_past(415.0, 1)
		await _jump_to(620.0)
	return await _go_through(1, "Threshold_04")

func _get_double_jump() -> bool:
	await _run_to(760.0, 10.0)
	return player.has_ability("double_jump") or _fail("no double jump")

func _back_to_the_shaft() -> bool:
	if not await _go_through(-1, "Threshold_03"):
		return false
	await _fight_to(680.0)
	await _run_past(565.0, -1)
	await _jump_to(360.0)
	return await _go_through(-1, "Threshold_02")

## Up to three tries: a missed jump only drops the player back to the floor.
func _climb_the_shaft() -> bool:
	for attempt in 3:
		_failure = ""
		if await _try_the_climb():
			return true
		_let_go_all()
		print("  (climb %d: %s)" % [attempt + 1, _failure])
		if not _in_room("Threshold_02"):
			return false
		await _wait_floor()
	return false

func _try_the_climb() -> bool:
	# Run to, jump to, the ledge's top.
	for step: Array in [[250.0, 390.0, 420.0], [340.0, 220.0, 280.0], [270.0, 390.0, 140.0]]:
		if not await _fight_to(step[0]):
			return _fail("couldn't get to x %d" % step[0])
		await _jump_to(step[1], true)
		if absf(_feet() - step[2]) > 12.0:
			return _fail("missed the ledge at %d (feet at %d)" % [step[2], _feet()])
	# Under the hole, straight up: the game sets the player down beside it.
	await _run_to(530.0, 3.0)
	await _jump_to(576.0)
	_steer(0)
	if game.current_room != "Canopy_01":
		return _fail("didn't get up into Canopy_01")
	await _step(30)
	await _wait_floor()
	# Over the hole, to the bench's side.
	if _in_room("Canopy_01") and _pos().x < 576.0:
		await _run_to(380.0)
		await _run_past(480.0, 1)
		await _jump_to(720.0, true)
	return _in_room("Canopy_01") or _fail("fell back down the shaft")

func _rest() -> bool:
	await _wait_floor()
	if not await _run_to(850.0, 10.0):
		return _fail("couldn't reach the bench")
	await _tap(&"interact")
	await _step(30)
	if not player.machine.is_in(&"Rest"):
		return _fail("didn't sit down")
	var healed := player.health.current == player.health.get_max()
	await _tap(&"move_right")
	await _step(10)
	return (healed and FileAccess.file_exists(SAVE)) or _fail("resting didn't heal and save")

## Up to three tries, as a player would: a lost fight starts over from the bench.
func _beat_the_boss() -> bool:
	for attempt in 3:
		_failure = ""
		if await _try_the_boss():
			print("  (boss beaten on try %d)" % (attempt + 1))
			return true
		_let_go_all()
		print("  (try %d: %s)" % [attempt + 1, _failure])
		if player.health.is_dead():
			for i in 900:
				await _step()
				if not player.health.is_dead() and _in_room("Canopy_01"):
					break
			if player.health.is_dead() or not _in_room("Canopy_01"):
				return _fail("didn't come back at the bench after dying")
			await _step(30)
			await _tap(&"move_right") # Off the bench.
		else:
			return false
	return false

func _try_the_boss() -> bool:
	if not await _go_through(1, "Canopy_02"):
		return false
	var boss := game.room_node.get_node(^"Boss") as MDSBoss
	await _run_to(330.0)
	if not (game.room_node.get_node(^"BossArena") as MDSBossArena).fighting:
		return _fail("the fight didn't start")
	return await _fight(boss)

func _take_the_reward() -> bool:
	await _step(60)
	await _run_to(1200.0, 10.0, 900)
	return player.has_ability("dash") or _fail("didn't get the dash")

func _loads_again() -> void:
	game.queue_free()
	await get_tree().process_frame
	await _start_game(true)
	_check(game.current_room == "Canopy_01" and player.has_ability("double_jump"), "the save puts the player back at the bench with the double jump (%s)" % game.current_room)

# --- Moves ----------------------------------------------------------------------------------------

func _go_through(dir: int, room: String, limit := 1800) -> bool:
	for i in limit:
		if _in_room(room):
			_steer(0)
			await _step(2)
			return await _wait_floor()
		await _strike_ahead(dir)
		_steer(dir)
		await _step()
	return _fail("never got to %s" % room)

## Like _run_to(), fighting what is in the way.
func _fight_to(x: float) -> bool:
	for i in 1200:
		if absf(x - _pos().x) < 60.0:
			break
		var dir := signi(int(x - _pos().x))
		await _strike_ahead(dir)
		_steer(dir)
		await _step()
	return await _run_to(x)

## Stops and strikes while an enemy is just ahead.
func _strike_ahead(dir: int) -> void:
	for i in 12:
		var near := false
		for n in game.room_node.find_children("*", "CharacterBody2D", true, false):
			if n is MDSEnemy and not n.is_queued_for_deletion() and not (n as MDSEnemy).health.is_dead():
				var d: Vector2 = n.global_position - player.global_position
				near = near or (d.x * dir > -10.0 and absf(d.x) < 85.0 and absf(d.y) < 60.0)
		if not near:
			return
		_steer(0)
		if player.facing != dir:
			_steer(dir)
			await _step()
			_steer(0)
		await _tap(&"attack")
		await _step(16)

func _steer(dir: int) -> void:
	if dir < 0:
		_hold(&"move_left")
	else:
		_let_go(&"move_left")
	if dir > 0:
		_hold(&"move_right")
	else:
		_let_go(&"move_right")

func _steer_to(x: float) -> float:
	var dx := x - _pos().x
	var want := clampf(dx * 6.0, -260.0, 260.0)
	var v := player.velocity.x
	var slack := minf(25.0, absf(want) * 0.5)
	if absf(dx) < 2.0 and absf(v) < 30.0:
		_steer(0)
	elif want - v > slack:
		_steer(1)
	elif v - want > slack:
		_steer(-1)
	else:
		_steer(0)
	return dx

func _feet() -> float:
	return _pos().y + player.body_size.y * 0.5

func _run_to(x: float, tol := 6.0, limit := 600) -> bool:
	var room := game.current_room
	for i in limit:
		var dx := _steer_to(x)
		if absf(dx) <= tol and absf(player.velocity.x) < 40.0 and player.is_on_floor():
			_steer(0)
			return true
		await _step()
		if game.current_room != room:
			return false
	_steer(0)
	return false

func _run_past(x: float, dir: int, limit := 400) -> bool:
	var room := game.current_room
	for i in limit:
		_steer(dir)
		if (_pos().x - x) * dir >= 0.0:
			return true
		await _step()
		if game.current_room != room:
			return false
	return false

func _wait_floor(limit := 240) -> bool:
	for i in limit:
		if player.is_on_floor() and not game.changing_room:
			return true
		await _step()
	return false

func _jump_to(x: float, double := false, limit := 180) -> bool:
	var room := game.current_room
	_press(&"jump")
	var second := not double
	var airborne := false
	for i in limit:
		_steer_to(x)
		await _step()
		if game.current_room != room:
			_let_go(&"jump")
			return true
		if not player.is_on_floor():
			airborne = true
		if not second and airborne and player.velocity.y > -60.0:
			_let_go(&"jump")
			await _step()
			_press(&"jump")
			second = true
		if airborne and player.is_on_floor():
			break
	_let_go(&"jump")
	return airborne and player.is_on_floor()

## Plays [param boss] as a careful player would: strikes while it rests, keeps out of its reach,
## and double jumps over its charges.
func _fight(boss: MDSBoss) -> bool:
	const LEFT := 190.0 ## where the arena's doors are (the player's middle stays between)
	const RIGHT := 962.0
	const REACH := 66.0 ## striking distance
	const CLEAR := 175.0 ## out of its swipe
	var origin := game.world.get_origin(game.current_room)
	var jump := 0 ## 0 none, 1 first jump, 2 second jump pressed
	var jump_frames := 0
	var jump_dir := 0
	var swipe_struck := false
	var last_state := &""
	for i in 60 * 180:
		if not is_instance_valid(boss) or boss.dying:
			_let_go_all()
			return true
		if player.health.is_dead():
			return _fail("the boss won")
		var state := boss.machine.get_state()
		var t := boss.machine.time_in_state
		if state != last_state:
			swipe_struck = false
			last_state = state
		if state == &"Swipe" and boss.attack_box.active:
			swipe_struck = true
		var bx := boss.global_position.x - origin.x
		var px := _pos().x
		var to_boss := 1 if bx >= px else -1
		var dist := absf(bx - px)
		# Room behind the player (away from the boss), and on the boss's far side.
		var room_behind := (px - LEFT) if to_boss > 0 else (RIGHT - px)
		var room_beyond := (RIGHT - bx) if to_boss > 0 else (bx - LEFT)
		# A double jump in progress (the second press at the top of the first, as soon as the kit
		# allows an air jump), steering over the boss or staying put.
		if jump > 0:
			jump_frames += 1
			# Once a charge has gone by underneath, follow it to where it stops.
			if jump_dir == 0 and state == &"Charge" and jump_frames > 10 and signf(boss.velocity.x) == to_boss:
				jump_dir = to_boss
			_steer(jump_dir)
			if jump == 1 and jump_frames > 3 and player.velocity.y > -60.0:
				_let_go(&"jump")
				await _step()
				_press(&"jump")
				jump = 2
				continue
			if jump == 2 and jump_frames > 12 and player.is_on_floor():
				_let_go(&"jump")
				jump = 0
			await _step()
			continue
		var want := px
		var hit_it := false
		var go_over := false
		match state:
			&"Idle", &"Stagger", &"Dormant":
				var left := (boss.rest_time / boss.speed() - t) if state == &"Idle" else (0.8 - t + boss.rest_time / boss.speed())
				if room_behind < CLEAR - REACH + 20.0 and room_beyond > CLEAR + 40.0:
					# Cornered: over it while it rests, to strike from the open side.
					if left > 0.9 and dist < 190.0 and dist > 110.0:
						go_over = true
					elif left > 0.9:
						want = bx - to_boss * 150.0
					else:
						want = bx - to_boss * CLEAR
				elif left > 0.38:
					hit_it = true
				else:
					want = bx - to_boss * CLEAR
			&"Swipe":
				if swipe_struck and not boss.attack_box.active:
					hit_it = true
				else:
					want = bx - to_boss * CLEAR
					go_over = not boss.attack_box.active and room_behind < 60.0 and dist < 260.0 and dist > 140.0
			&"Charge":
				# Up when it will reach the player in a little over half a second: high (on the
				# second jump) when it passes under.
				var windup := 0.45 / boss.speed()
				var rush := boss.charge_speed * boss.speed()
				var arrives := maxf(0.0, windup - t) + maxf(0.0, dist - 35.0) / rush
				if t < windup or signf(boss.velocity.x) == -to_boss:
					go_over = arrives < 0.57
					want = bx - to_boss * (35.0 + 0.6 * rush)
				else:
					want = bx - to_boss * CLEAR
			&"Slam":
				if not boss.is_on_floor() and t < 0.6:
					# Away from where it will land, or under it when there is no room.
					want = px - to_boss * 220.0 if room_behind > 170.0 else px + to_boss * 260.0
				else:
					want = bx - to_boss * CLEAR
			&"Volley":
				want = bx - to_boss * CLEAR
				go_over = t > 0.25 and t < 0.35
			_:
				want = px
		if go_over:
			jump = 1
			jump_frames = 0
			jump_dir = to_boss if state in [&"Idle", &"Stagger", &"Swipe"] else (-to_boss if state == &"Volley" and room_behind > 120.0 else 0)
			_press(&"jump")
			_steer(jump_dir)
			await _step()
			continue
		if hit_it:
			want = bx - to_boss * REACH
		want = clampf(want, LEFT, RIGHT)
		if hit_it and absf(want - px) < 14.0:
			# In reach: face it and swing (no steering away mid-swing).
			_steer(to_boss if player.facing != to_boss else 0)
			if not player.attacks.is_attacking() or player.attacks.phase == MDSAttackController.Phase.RECOVERY:
				_press(&"attack")
			else:
				_let_go(&"attack")
		else:
			_let_go(&"attack")
			if hit_it and player.attacks.is_attacking() and signi(want - px) != player.facing:
				_steer(0)
			else:
				_steer_to(want)
		await _step()
	return _fail("the fight went on too long (boss at %d)" % boss.health.current)

# --- Input ----------------------------------------------------------------------------------------

func _pos() -> Vector2:
	return player.global_position - game.world.get_origin(game.current_room)

func _in_room(id: String) -> bool:
	return game.current_room == id and not game.changing_room

## A new press, also when the key is still down.
func _press(action: StringName) -> void:
	_let_go(action)
	_hold(action)

func _hold(action: StringName) -> void:
	if not _held.has(action):
		_held[action] = true
		_key(KEYS[action], true)

func _let_go(action: StringName) -> void:
	if _held.erase(action):
		_key(KEYS[action], false)

func _let_go_all() -> void:
	for action: StringName in _held.keys():
		_let_go(action)

func _tap(action: StringName) -> void:
	_let_go(action)
	_press(action)
	await _step(2)
	_let_go(action)

func _key(code: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	ev.keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)

## Physics steps; an ability's popup pauses the game and is closed with the jump key.
func _step(n := 1) -> void:
	for i in n:
		await get_tree().physics_frame
		if Engine.time_scale == 1.0:
			Engine.time_scale = SPEED # A hit stop puts it back to 1.
		while get_tree().paused:
			_close_popup()
			await get_tree().physics_frame

func _close_popup() -> void:
	for popup in get_tree().get_nodes_in_group(&"mds_ability_popup"):
		if popup is MDSAbilityPopup and (popup as MDSAbilityPopup).is_showing():
			if _popup_seen_at < 0:
				_popup_seen_at = Time.get_ticks_msec()
			elif Time.get_ticks_msec() - _popup_seen_at > int(popup.min_time * 1000.0) + 100:
				_key(KEY_Z, true)
				_key(KEY_Z, false)
				_popup_seen_at = -1

func _fail(why: String) -> bool:
	_failure = "%s; in %s at %s" % [why, game.current_room, _pos().round()]
	return false

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print("  %s: %s" % ["ok" if ok else "FAIL", label.strip_edges()])

@tool
extends SceneTree
## Builds the first playable loop, six rooms and the game scene, with MDS's own tools (the same
## steps as examples/gameplay_demo/build_gameplay_demo.gd upstream):
##
##   Canopy_01 (bench) ---- Canopy_02 (boss, dash)
##       |  needs double_jump
##   Threshold_01 -- Threshold_02 -- Threshold_03 -- Threshold_04
##     (bench)          (shaft)        (spikes)      (double_jump)
##
## It writes world/main.mdsworld.json, rooms/*.tscn and game.tscn. The rooms are meant to be edited
## in Godot afterwards, so it stops when the world is already there; "-- --force" builds everything
## again and LOSES edits made to these files.
##
##   godot --headless --path game --script res://tools/build_world.gd

const WORLD_PATH := "res://world/main.mdsworld.json"
const ROOMS_DIR := "res://rooms"
const GAME_PATH := "res://game.tscn"
const PACK := "res://asset_packs/mossgrove/freeform/"
const KIT := "res://addons/MetroidvaniaDeveloperSystem/gameplay/"
const SEED := 97
const BOSS := "Mosskeeper"
## Draw order: the moss on the terrain's edges is at 1 and leaves in front of everything at 22.
const OBJECT_Z := 7
const PLAYER_Z := 8

## Rooms on the map, and their blockouts in room coordinates. Floors are at y 560. A jump is about
## 90 px high and a double jump about 180: Threshold_02's shaft has steps of 140.
const ROOMS := {
	"Threshold_01": {
		"area": "Threshold", "rect": Rect2(0, 0, 1152, 648),
		"rock": [Rect2(0, 560, 1152, 88), Rect2(0, 0, 1152, 72), Rect2(0, 0, 64, 648),
			Rect2(1088, 0, 64, 420), Rect2(600, 496, 128, 64)],
	},
	"Threshold_02": {
		"area": "Threshold", "rect": Rect2(1152, 0, 1152, 648),
		"rock": [Rect2(0, 560, 1152, 88), Rect2(0, 0, 512, 40), Rect2(640, 0, 512, 72),
			Rect2(0, 0, 48, 420), Rect2(1088, 0, 64, 420)],
		"ledges": [Rect2(320, 420, 150, 24), Rect2(130, 280, 160, 24), Rect2(330, 140, 210, 24)],
		"keep_clear": [Rect2(100, 40, 412, 100)],
	},
	"Threshold_03": {
		"area": "Threshold", "rect": Rect2(2304, 0, 1152, 648),
		"rock": [Rect2(0, 560, 440, 88), Rect2(400, 608, 180, 40), Rect2(540, 560, 612, 88),
			Rect2(0, 0, 1152, 100), Rect2(0, 0, 64, 420), Rect2(1088, 0, 64, 420)],
		"keep_clear": [Rect2(420, 440, 140, 120)],
	},
	"Threshold_04": {
		"area": "Threshold", "rect": Rect2(3456, 0, 1152, 648),
		"rock": [Rect2(0, 560, 1152, 88), Rect2(0, 0, 1152, 90), Rect2(0, 0, 64, 420),
			Rect2(1088, 0, 64, 648)],
	},
	"Canopy_01": {
		"area": "Canopy", "rect": Rect2(1152, -648, 1152, 648),
		"rock": [Rect2(0, 560, 512, 88), Rect2(640, 560, 512, 88), Rect2(0, 0, 1152, 80),
			Rect2(0, 0, 64, 648), Rect2(1088, 0, 64, 420)],
	},
	"Canopy_02": {
		# The arena between two doors, then a low alcove with the reward.
		"area": "Canopy", "rect": Rect2(2304, -648, 1408, 648),
		"rock": [Rect2(0, 560, 1408, 88), Rect2(0, 0, 1408, 160), Rect2(0, 0, 64, 420),
			Rect2(1344, 0, 64, 648), Rect2(120, 160, 60, 220), Rect2(970, 160, 60, 220),
			Rect2(1095, 160, 249, 276)],
		"keep_clear": [Rect2(180, 300, 790, 260), Rect2(1030, 436, 300, 124)],
	},
}

func _init() -> void:
	if FileAccess.file_exists(WORLD_PATH) and not OS.get_cmdline_user_args().has("--force"):
		printerr("%s already exists. Pass -- --force to rebuild it and lose edits." % WORLD_PATH)
		quit(1)
		return
	quit(0 if _build() else 1)

func _build() -> bool:
	for dir in [ROOMS_DIR, WORLD_PATH.get_base_dir()]:
		DirAccess.make_dir_recursive_absolute(dir)
	var world := _build_world()
	for id in world.get_room_ids():
		if not _build_room(world, id):
			return false
	return _build_game(world)

## The game scene, as Scenes > Create game scene makes it, the player drawn in front of the moss.
func _build_game(world: MDSWorld) -> bool:
	var err := MDSWorldSceneTools.create_game_scene(world, GAME_PATH, true)
	if err == OK:
		var game := (load(GAME_PATH) as PackedScene).instantiate() as MDSWorldGame
		(game.player as Node2D).z_index = PLAYER_Z
		var packed := PackedScene.new()
		packed.pack(game)
		err = ResourceSaver.save(packed, GAME_PATH)
		game.free()
	if err != OK:
		push_error("Game scene: %s" % error_string(err))
		return false
	print("Built %d rooms and %s" % [world.get_room_ids().size(), GAME_PATH])
	return true

func _build_world() -> MDSWorld:
	var w := MDSWorld.new()
	w.path = WORLD_PATH
	w.data.name = "ooooGame97"
	w.data.settings = {"default_room_size": [1152, 648], "grid": 64}
	w.data.areas["Threshold"] = {"title": "Threshold", "color": "#4d784e", "background": "forest_canopy",
		"objective": "Find a way up", "objective_done_when": "ability:double_jump"}
	w.data.areas["Canopy"] = {"title": "Canopy", "color": "#3d6b7d", "background": "deep_water",
		"objective": "Defeat the " + BOSS, "objective_done_when": "boss:" + BOSS}
	for id: String in ROOMS:
		w.add_room(id, ROOMS[id].rect, 0, ROOMS[id].area)
		w.set_room_scene(id, "%s/%s.tscn" % [ROOMS_DIR, id.to_lower()])
	w.set_room_value("Canopy_02", "boss", BOSS)
	w.set_room_value("Canopy_02", "type", "boss")
	for pair: Array in [["Threshold_01", "Threshold_02"], ["Threshold_02", "Threshold_03"],
			["Threshold_03", "Threshold_04"], ["Canopy_01", "Canopy_02"]]:
		w.get_gates(pair[0])["right1"] = {"pos": [1152, 500], "side": "right"}
		w.get_gates(pair[1])["left1"] = {"pos": [0, 500], "side": "left"}
		w.connect_gates(pair[0], "right1", pair[1], "left1")
	w.get_gates("Threshold_02")["top1"] = {"pos": [576, 0], "side": "top", "requires": ["double_jump"]}
	w.get_gates("Canopy_01")["bot1"] = {"pos": [576, 648], "side": "bot"}
	w.connect_gates("Threshold_02", "top1", "Canopy_01", "bot1")
	w.set_start_room("Threshold_01")
	w.save()
	MDSWorld._cache.erase(WORLD_PATH)
	return w

func _build_room(world: MDSWorld, id: String) -> bool:
	var path: String = world.data.rooms[id].scene # get_scene_path() is empty until the file exists.
	var root := Node2D.new()
	root.name = id
	var group := Node2D.new()
	group.name = "Freeform"
	group.z_index = MDSRoomPainter.ITEM_GROUPS["Freeform"]
	root.add_child(group)
	var style: MDSFreeformStyle = load(PACK + "styles/mossy_rock.freeform.tres")
	for kind: String in ["rock", "ledges"]:
		for r: Rect2 in ROOMS[id].get(kind, []):
			var shape := MDSFreeform.new()
			shape.name = kind.capitalize() + "1"
			shape.style = style
			shape.smooth = false
			shape.points = MDSGeometry.rect_polygon(r)
			if kind == "ledges":
				shape.set_collision_override(MDSFreeformStyle.Role.PLATFORM, true)
			group.add_child(shape, true)
	if ROOMS[id].has("keep_clear"):
		# Converted rock stays out of these.
		var keep := Node2D.new()
		keep.name = "KeepClear"
		root.add_child(keep)
		for r: Rect2 in ROOMS[id].keep_clear:
			var area := ReferenceRect.new()
			area.name = "Area1"
			area.editor_only = true
			area.position = r.position
			area.size = r.size
			area.add_to_group(&"mds_protected", true)
			keep.add_child(area, true)
	_add_objects(id, root)
	MDSWorldSceneTools.apply_gate_nodes(world, id, root, true)
	_own(root, root)
	var packed := PackedScene.new()
	packed.pack(root)
	var err := ResourceSaver.save(packed, path)
	root.free()
	if err != OK:
		push_error("%s: %s" % [id, error_string(err)])
		return false
	return _dress(world, id, path)

func _add_objects(id: String, root: Node2D) -> void:
	match id:
		"Threshold_01":
			_put(root, MDSBench.new(), "Bench", Vector2(300, 560))
		"Threshold_02":
			_put(root, _scene("walker"), "Walker", Vector2(820, 542))
		"Threshold_03":
			var spikes := MDSHazard.new()
			spikes.look = MDSHazard.Look.SPIKES
			spikes.size = Vector2(100, 24)
			_put(root, spikes, "Spikes", Vector2(490, 598))
			_put(root, _scene("walker"), "Walker", Vector2(850, 542))
		"Threshold_04":
			_put(root, _ability("double_jump"), "DoubleJump", Vector2(760, 516))
			_put(root, _tablet("Old carving", "What was too high is now within reach."), "Tablet", Vector2(960, 560))
		"Canopy_01":
			# A safe room before the boss, the bench on the boss's side of the shaft: a lost fight
			# doesn't risk the fall again.
			_put(root, MDSBench.new(), "Bench", Vector2(850, 560))
		"Canopy_02":
			_add_boss(root)
			_put(root, _ability("dash"), "Dash", Vector2(1200, 516))
			_put(root, _tablet("End of the trail", "The way beyond is not built yet. Thank you for playing."), "Tablet", Vector2(1290, 560))

func _add_boss(root: Node2D) -> void:
	var data := MDSEnemyData.new()
	data.id = BOSS.to_lower()
	data.display_name = BOSS
	data.stats = MDSCombatStats.make(18, 0, 1)
	data.currency_drop = Vector2i(40, 60)
	var boss := MDSBoss.new()
	boss.boss_name = BOSS
	boss.data = data
	boss.attack_damage = 1
	boss.volley_count = 3
	boss.rest_time = 1.2
	_put(root, boss, "Boss", Vector2(720, 512))
	var doors: Array[MDSArenaDoor] = []
	for x: float in [150.0, 1000.0]:
		var door := MDSArenaDoor.new()
		_put(root, door, "Door%d" % x, Vector2(x, 470))
		doors.append(door)
	var arena := MDSBossArena.new()
	arena.size = Vector2(704, 280)
	_put(root, arena, "BossArena", Vector2(612, 420))
	arena.boss = boss
	arena.doors = doors
	var barrier := MDSGateBarrier.new()
	barrier.requires = PackedStringArray(["boss:" + BOSS])
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(30, 124)
	shape.shape = box
	barrier.add_child(shape)
	_put(root, barrier, "RewardBarrier", Vector2(1115, 498))

func _put(root: Node2D, node: Node2D, node_name: String, at: Vector2) -> void:
	node.name = node_name
	node.position = at
	node.z_index = OBJECT_Z
	root.add_child(node)

func _scene(enemy: String) -> Node2D:
	return (load(KIT + "enemies/templates/mds_%s.tscn" % enemy) as PackedScene).instantiate()

func _ability(id: String) -> MDSAbilityPickup:
	var pickup := MDSAbilityPickup.new()
	pickup.ability = load(KIT + "data/%s.tres" % id)
	return pickup

func _tablet(title: String, text: String) -> MDSLoreTablet:
	var tablet := MDSLoreTablet.new()
	tablet.title = title
	tablet.text = text
	return tablet

## Convert to freeform, then Decorate freeform, as in the Room view.
func _dress(world: MDSWorld, id: String, path: String) -> bool:
	var painter := MDSRoomPainter.open(path, TileSet.new())
	if not painter:
		push_error("%s: can't open" % id)
		return false
	var conv := MDSFreeformConverter.new()
	conv.rock_style = load(PACK + "styles/mossy_rock.freeform.tres")
	conv.growth = 0.8
	conv.seed_value = SEED
	conv.keep_old = false
	conv.use_world_room(world, id)
	var report := conv.convert(painter)
	for warning in report.warnings:
		print("%s: %s" % [id, warning])
	if not str(report.error).is_empty():
		push_error("%s: %s" % [id, report.error])
		painter.free_instance()
		return false
	var deco := MDSFreeformDecorator.new()
	deco.stamp_set = load(PACK + "mossgrove.stamps.tres")
	deco.hanging_category = "hanging"
	deco.floor_categories = PackedStringArray(["moss", "fern"])
	deco.structure_style = load(PACK + "styles/jungle_foliage.freeform.tres")
	deco.structure_kinds.assign([MDSShapeGenerators.Kind.MOUND, MDSShapeGenerators.Kind.STALACTITES])
	deco.leaf_category = "leaf"
	deco.foreground_style = load(PACK + "styles/foreground_silhouette.freeform.tres")
	deco.seed_value = SEED
	deco.use_world_room(world, id)
	deco.decorate(painter)
	var err := painter.save()
	painter.free_instance()
	return err == OK

func _own(node: Node, root: Node) -> void:
	for c in node.get_children():
		if not c.owner:
			c.owner = root
		if c.scene_file_path.is_empty():
			_own(c, root)

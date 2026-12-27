@tool
extends SceneTree
## Builds the starting world: two connected rooms and the game scene, with MDS's own tools (the
## same steps as examples/gameplay_demo/build_gameplay_demo.gd upstream).
##   world/main.mdsworld.json, rooms/threshold_*.tscn, game.tscn
##
## Meant to run once. From then on the rooms are edited in Godot, so it stops when the world is
## already there; "-- --force" builds everything again and LOSES edits made to these files.
##
##   godot --headless --path game --script res://tools/build_start_rooms.gd

const WORLD_PATH := "res://world/main.mdsworld.json"
const ROOMS_DIR := "res://rooms"
const GAME_PATH := "res://game.tscn"
const PACK := "res://asset_packs/mossgrove/freeform/"
const AREA := "Threshold"
const ROOM_SIZE := Vector2(1152, 648)
const SEED := 97

## Blockouts in room coordinates; floors are at y 560. The default jump is about 90 px high.
const LAYOUTS := {
	"Threshold_01": {
		"rock": [Rect2(0, 560, 1152, 88), Rect2(0, 0, 1152, 72), Rect2(0, 0, 64, 648),
			Rect2(1088, 0, 64, 420), Rect2(600, 496, 128, 64)],
		"ledges": [],
	},
	"Threshold_02": {
		"rock": [Rect2(0, 560, 1152, 88), Rect2(0, 0, 1152, 72), Rect2(0, 0, 64, 420),
			Rect2(1088, 0, 64, 648), Rect2(840, 420, 248, 140)],
		"ledges": [Rect2(560, 490, 180, 24)],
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
	var err := MDSWorldSceneTools.create_game_scene(world, GAME_PATH, true)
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
	w.data.areas[AREA] = {"title": "Threshold", "color": "#4d784e", "background": "forest_canopy"}
	var x := 0.0
	for id: String in LAYOUTS:
		w.add_room(id, Rect2(Vector2(x, 0), ROOM_SIZE), 0, AREA)
		w.set_room_scene(id, "%s/%s.tscn" % [ROOMS_DIR, id.to_lower()])
		x += ROOM_SIZE.x
	w.get_gates("Threshold_01")["right1"] = {"pos": [1152, 500], "side": "right"}
	w.get_gates("Threshold_02")["left1"] = {"pos": [0, 500], "side": "left"}
	w.connect_gates("Threshold_01", "right1", "Threshold_02", "left1")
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
		for r: Rect2 in LAYOUTS[id][kind]:
			var shape := MDSFreeform.new()
			shape.name = kind.capitalize() + "1"
			shape.style = style
			shape.smooth = false
			shape.points = MDSGeometry.rect_polygon(r)
			if kind == "ledges":
				shape.set_collision_override(MDSFreeformStyle.Role.PLATFORM, true)
			group.add_child(shape, true)
	if id == "Threshold_01":
		var bench := MDSBench.new()
		bench.name = "Bench"
		bench.position = Vector2(300, 560)
		root.add_child(bench)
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
		_own(c, root)

extends Node2D

@export var player_path: NodePath
@export var chunk_length: float = 760.0
@export var generate_ahead_distance: float = 2400.0
@export var cleanup_behind_distance: float = 1200.0

var player: Node2D = null
var next_chunk_x: float = 620.0
var spawned_nodes: Array[Node2D] = []

var npc_scene = preload("res://scenes/npc.tscn")
var item_scene = preload("res://scenes/item.tscn")
var hazard_scene = preload("res://scenes/hazard.tscn")
var car_scene = preload("res://scenes/rideable_car.tscn")

const GROUND_Y: float = 530.0
var traffic_timer: float = 0.0

func _ready() -> void:
	if player_path:
		player = get_node(player_path)
	_spawn_initial_ground()

func _process(delta: float) -> void:
	if not player:
		return
	
	# Periodic traffic car spawner
	traffic_timer += delta
	if traffic_timer >= randf_range(2.5, 5.0):
		traffic_timer = 0.0
		_spawn_traffic_car()
	
	# Spawn ahead
	while next_chunk_x < player.global_position.x + generate_ahead_distance:
		_generate_chunk(next_chunk_x)
		next_chunk_x += chunk_length
	
	# Cleanup behind
	_cleanup_offscreen_entities()

func _spawn_initial_ground() -> void:
	# 1. Ground Physics Collider
	var ground = StaticBody2D.new()
	var shape = CollisionShape2D.new()
	var box = RectangleShape2D.new()
	box.size = Vector2(2000000, 100)
	shape.shape = box
	ground.position = Vector2(1000000, GROUND_Y + 50)
	ground.add_child(shape)
	add_child(ground)
	
	# 2. Ground Road ColorRect (Dark Asphalt Road)
	var road = ColorRect.new()
	road.color = Color(0.2, 0.22, 0.25) # Dark asphalt #343a40
	road.position = Vector2(-10000, GROUND_Y)
	road.size = Vector2(2000000, 250)
	road.z_index = -5
	add_child(road)
	
	# 3. Sidewalk Curb Line (Light grey curb line at Y = 525)
	var curb = ColorRect.new()
	curb.color = Color(0.8, 0.82, 0.85)
	curb.position = Vector2(-10000, GROUND_Y - 5)
	curb.size = Vector2(2000000, 5)
	curb.z_index = -4
	add_child(curb)

func _spawn_traffic_car() -> void:
	if not player or GameManager.current_state != GameManager.GameState.PLAYING:
		return
	var car = car_scene.instantiate()
	# Spawn behind player
	car.global_position = Vector2(player.global_position.x - 650.0, GROUND_Y - 35)
	car.car_type = "random"
	add_child(car)
	spawned_nodes.append(car)

func _generate_chunk(chunk_x: float) -> void:
	var rand_val = randf()
	
	# 1. Spawn NPC
	if rand_val > 0.3:
		var npc = npc_scene.instantiate()
		npc.global_position = Vector2(chunk_x + randf_range(100, 500), GROUND_Y - 40)
		add_child(npc)
		spawned_nodes.append(npc)
	
	# 2. Spawn Item (Evidence or Health)
	if rand_val > 0.4:
		var item = item_scene.instantiate()
		item.global_position = Vector2(chunk_x + randf_range(50, 400), GROUND_Y - 80)
		add_child(item)
		spawned_nodes.append(item)
	
	# 3. Spawn Hazard
	if rand_val > 0.65:
		var hazard = hazard_scene.instantiate()
		hazard.global_position = Vector2(chunk_x + randf_range(200, 600), GROUND_Y - 20)
		add_child(hazard)
		spawned_nodes.append(hazard)

func _cleanup_offscreen_entities() -> void:
	var remove_list: Array[Node2D] = []
	for node in spawned_nodes:
		if is_instance_valid(node) and node.global_position.x < player.global_position.x - cleanup_behind_distance:
			remove_list.append(node)
	
	for node in remove_list:
		spawned_nodes.erase(node)
		node.queue_free()

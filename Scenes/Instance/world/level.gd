class_name Level extends Node2D


@onready var floor_map: TileMapLayer = $Floor
@onready var enemy_block_map: TileMapLayer = $EnemyBlocks
@onready var wall_map: TileMapLayer = $Walls

const SMAAL_DOOR := preload("res://Scenes/Instance/world/small_door.tscn")

var tilesize: int


func _ready() -> void:
	assert(floor_map.tile_set.tile_size.x == floor_map.tile_set.tile_size.y)
	assert(wall_map.tile_set.tile_size.x == wall_map.tile_set.tile_size.y)
	assert(floor_map.tile_set.tile_size.x == wall_map.tile_set.tile_size.x)
	
	tilesize = floor_map.tile_set.tile_size.x
	
	calculate_enemy_blocks()
	
	for node in $Enemies.get_children():
		if not node is Enemy:
			continue
		
		var enemy: Enemy = node as Enemy
		enemy.tree_exited.connect(calculate_enemy_blocks)
	
	center_actors()


func center_actors() -> void:
	# center player
	$Player.global_position = center_pos_to_tilemap($Player.global_position)
	
	# center statues
	for node in $Statues.get_children():
		if not node is Statue:
			continue
		
		var statue: Statue = node as Statue
		statue.global_position = center_pos_to_tilemap(statue.global_position)
		var tilemap_pos = pos_to_cell(statue.global_position)
		floor_map.erase_cell(tilemap_pos)
	
	# center doors
	for node in $Doors.get_children():
		if not node is SmallDoor:
			continue
		
		var door: SmallDoor = node as SmallDoor
		door.global_position = center_pos_to_tilemap(door.global_position)
		var tilemap_pos = pos_to_cell(door.global_position)
		floor_map.erase_cell(tilemap_pos)
	
	# center enemies
	for node in $Enemies.get_children():
		if not node is Enemy:
			continue
		
		var enemy: Enemy = node as Enemy
		enemy.global_position = center_pos_to_tilemap(enemy.global_position)


# use with global positions
func pos_to_cell(glob_pos: Vector2) -> Vector2i:
	return floor_map.local_to_map(floor_map.to_local(glob_pos))


func is_cell_floor(cell: Vector2i) -> bool:
	return floor_map.get_cell_source_id(cell) != -1


func is_cell_blocked(cell: Vector2i) -> bool:
	return enemy_block_map.get_cell_source_id(cell) != -1


func cell_to_glpos(cell: Vector2i) -> Vector2:
	return floor_map.to_global(floor_map.map_to_local(cell))


func center_pos_to_tilemap(glob_pos: Vector2) -> Vector2:
	return Vector2((floor(glob_pos.x / tilesize) * tilesize) + tilesize / 2.0,
				   (floor(glob_pos.y / tilesize) * tilesize) + tilesize / 2.0)


func get_tilesize() -> int:
	return floor_map.tile_set.tile_size.x


func calculate_enemy_blocks() -> void:
	enemy_block_map.clear()
	
	var enemies: Node2D = $Enemies
	for node: Node in enemies.get_children():
		if not node is Enemy:
			continue
		
		var enemy: Enemy = node as Enemy
		if enemy.hp < 1:
			continue
		
		var enemy_cell := pos_to_cell(enemy.global_position)
		
		enemy_block_map.set_cell(enemy_cell + Vector2i.UP, 0, Vector2i(1, 5))
		enemy_block_map.set_cell(enemy_cell + Vector2i.DOWN, 0, Vector2i(1, 5))
		enemy_block_map.set_cell(enemy_cell + Vector2i.LEFT, 0, Vector2i(1, 5))
		enemy_block_map.set_cell(enemy_cell + Vector2i.RIGHT, 0, Vector2i(1, 5))


func get_close_enemy(glob_pos: Vector2) -> Enemy:
	var enemies: Node2D = $Enemies
	for node: Node in enemies.get_children():
		if not node is Enemy:
			continue
		
		var enemy: Enemy = node as Enemy
		var enemy_cell := pos_to_cell(enemy.global_position)
		var pos_cell := pos_to_cell(glob_pos)
		if int(enemy_cell.distance_to(pos_cell)) == 1:
			return enemy
	
	return null


func is_open_door(cell: Vector2i) -> bool:
	for door in $Doors.get_children():
		if door is SmallDoor:
			if pos_to_cell(door.global_position) == cell:
				return door.is_open()
	return false


func get_next_floor_tile_north(cell: Vector2i) -> Vector2i:
	for i in range(100):
		cell.y -= 1
		# print(floor_map.get_cell_source_id(cell))
		# print(cell)
		if floor_map.get_cell_source_id(cell) != -1:
			return cell
	assert(false, "No tile above door")
	return Vector2i.ZERO

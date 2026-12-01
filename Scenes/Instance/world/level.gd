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
	
	spawn_doors()


func spawn_doors() -> void:
	var door_container: Node2D = $Doors
	assert(door_container.get_child_count() == 0)
	
	for door_tile in wall_map.get_used_cells_by_id(0, Vector2i(9, 3), 0):
		var small_door: SmallDoor = SMAAL_DOOR.instantiate()
		small_door.position = cell_to_glpos(door_tile)
		small_door.scale = floor_map.scale
		door_container.add_child(small_door)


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

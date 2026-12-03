@tool
class_name Statue extends Node2D


enum TOP {
	WARDEN, SPOUT
}

enum BOTTOM {
	BIG, SMALL
}


@export var top: TOP = TOP.WARDEN:
	set(v):
		var topSprite = $Top
		if topSprite:
			if v == TOP.WARDEN:
				topSprite.animation = "warden"
			else:
				topSprite.animation = "spout"
		top = v


@export var bottom: BOTTOM = BOTTOM.BIG:
	set(v):
		var bottomSprite = $Bottom
		if bottomSprite:
			if v == BOTTOM.BIG:
				bottomSprite.animation = "big"
			else:
				bottomSprite.animation = "small"
		bottom = v


## only input small doors and big doors
@export var doors: Array[AnimatedSprite2D] = []

## when all enemies monitored are dead, then the doors open
@export var enemies: Array[Enemy] = []

var number_enemies: int


func _ready() -> void:
	for door in doors:
		assert(door is SmallDoor)
	
	# so dumm, ruft die setter auf
	top = top
	bottom = bottom
	
	for enemy in enemies:
		enemy.tree_exited.connect(on_enemy_died)
	
	number_enemies = enemies.size()


func on_enemy_died() -> void:
	number_enemies -= 1
	if number_enemies <= 0:
		$Top.play()
		$Bottom.play()
		open_doors()


func open_doors() -> void:
	for door in doors:
		if door is SmallDoor:
			door.open()

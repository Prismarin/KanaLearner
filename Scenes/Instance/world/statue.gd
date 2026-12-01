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


func _ready() -> void:
	for enemy in enemies:
		enemy.tree_exited.connect(on_enemy_died)


func on_enemy_died() -> void:
	pass

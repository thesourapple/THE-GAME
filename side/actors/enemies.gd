extends RefCounted

const EnemyType := preload("res://side/actors/enemy_type.gd")
const WALKER := preload("res://side/actors/walker.tres")
const LIMPING := preload("res://side/actors/limping.tres")
const RUNNER := preload("res://side/actors/runner.tres")
const TYPES := [WALKER,LIMPING,RUNNER]

static func by_id(id: int) -> EnemyType:
	for profile: EnemyType in TYPES:
		if profile.id==id:
			return profile
	return WALKER

static func random_id() -> int:
	return TYPES[randi_range(0,TYPES.size()-1)].id

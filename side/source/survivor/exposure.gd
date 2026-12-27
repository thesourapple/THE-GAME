extends RefCounted

# Exposures in 60 Hz ticks, followed by offsets in world units from the mark.
# Holds are intentional. Only world position travels between drawings.
const Breath := preload("res://side/source/survivor/breath.gd")
enum Action { PRY, ROLL, LOW, DOOR, PICK, TRAVEL, LADDER, STRIKE, IDLE }
const LABELS := ["Арматура", "Перекат", "Скрытный шаг", "Дверь склада", "Подбор", "Ходьба и бег", "Лестница", "Удар", "Спокойная стойка"]
const PULL := [
	["pack",22,-10], ["lever0",10,-10], ["lever1",14,0], ["lever2",8,-1],
	["lever1",13,0], ["lever2",6,-1], ["lift0",8,-5], ["lift1",24,-3],
	["lift2",10,-3.6], ["carry",33,-3]]
const TUMBLE := [
	["pack",17,0], ["bend0",7,-1.4], ["roll0",5,6], ["roll1",4,16],
	["roll2",4,26], ["roll3",3,34], ["rock0",4,41], ["rock1",4,48],
	["rock2",5,54], ["rock3",7,56.5], ["bend0",6,55], ["pack",19,55]]
const STEALTH := [
	["pack",17,0], ["bend0",6,-0.6], ["rock3",5,-1.2], ["bend1",16,0],
	["crawl0",10,3], ["crawl1",8,11], ["crawl2",10,19], ["crawl3",8,27],
	["crawl0",10,35], ["crawl1",8,43], ["bend1",13,46], ["rock3",5,47],
	["bend0",6,46], ["pack",20,46]]
# The warehouse door swings out toward the player. Allow a step back for the leaf.
const OPEN := [
	["pack",16,-18], ["door0",7,-18], ["door1",10,-17], ["door1",6,-17],
	["door0",5,-23], ["door0",6,-30], ["pack",8,-34], ["walk0",8,-28],
	["walk1",7,-18], ["walk2",8,-8], ["walk3",7,2], ["walk0",8,12], ["pack",22,18]]
const TAKE := [
	["pack",15,0], ["bend0",6,-0.5], ["rock3",5,-1], ["bend1",5,-0.5],
	["bend2",12,0], ["bend1",5,0], ["bend3",14,-0.8], ["door0",8,0], ["pack",18,0]]
const STRIDES := [
	["pack",14,0], ["walk0",9,6], ["walk1",8,16], ["walk2",9,26], ["walk3",8,36],
	["walk0",8,46], ["walk1",7,56], ["walk2",7,66], ["walk3",6,76],
	["run0",6,88,-2.4], ["run1",5,101], ["run2",6,114,-2.4], ["run3",5,127],
	["run0",6,140,-2.4], ["run1",5,153], ["run2",6,166,-2.4], ["run3",5,179],
	["walk0",8,190], ["walk1",8,199], ["pack",16,203]]
const CLIMB := [
	["rung1",14,0,-6], ["rung0",10,0,-6], ["rung3",8,0,-12],
	["rung2",9,0,-18], ["rung1",8,0,-24], ["rung0",9,0,-30],
	["rung3",8,0,-36], ["rung2",9,0,-36], ["rung1",22,0,-42]]
const HIT := [
	["carry",14,0], ["draw",7,-0.6], ["iron",11,0], ["windup",14,-2.4],
	["smear",4,2.4], ["strike",11,3.6], ["iron",15,-0.6], ["draw",8,0], ["carry",17,0]]
const CLIPS := [PULL,TUMBLE,STEALTH,OPEN,TAKE,STRIDES,CLIMB,HIT,Breath.CYCLE]

static func length(clip: Array) -> int:
	var total := 0
	for key in clip: total += key[1]
	return total

static func locate(clip: Array, tick: int) -> int:
	for i in clip.size():
		tick -= clip[i][1]
		if tick < 0: return i
	return clip.size()-1

static func start(clip: Array, index: int) -> int:
	var result := 0
	for i in index: result += clip[i][1]
	return result

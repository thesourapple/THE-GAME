extends RefCounted

# Equipment for the character study. The active slot is independent of item ownership.
# Contact is emitted exactly once even when a long physics tick crosses the smear.
signal contact(slot: int)
enum Slot { EMPTY, MELEE, SIDEARM }
const SWING := [
	["windup", 0.17],
	["smear", 0.0667],
	["strike", 0.21]
]
const DRAW_TIME := 0.14
const MAGAZINE := 6
const REACH := 36.0
const DAMAGE := 35
var has_pack := false
var rebar := false
var pistol := false
var rounds := 0
var equipped := Slot.EMPTY
var _goal := Slot.EMPTY
var _transfer := 0.0
var _beat := -1
var _left := 0.0
var _kick := 0.0

func take(id: String) -> bool:
	if busy():
		return false
	match id:
		"pack":
			if has_pack: return false
			has_pack = true
		"rebar":
			if not has_pack or rebar: return false
			rebar = true
		"gun":
			if pistol: return false
			pistol = true
			rounds = MAGAZINE
		_: return false
	return true

func busy() -> bool:
	return _transfer > 0.0 or _beat >= 0 or _kick > 0.0

func select(slot: Slot) -> bool:
	if busy() or (slot == Slot.MELEE and not rebar) or (slot == Slot.SIDEARM and not pistol):
		return false
	_goal = Slot.EMPTY if equipped == slot else slot
	if _goal == equipped: return false
	_transfer = DRAW_TIME
	return true

func primary() -> bool:
	if busy(): return false
	match equipped:
		Slot.MELEE:
			_beat = 0
			_left = SWING[0][1]
		Slot.SIDEARM:
			if rounds == 0: return false
			rounds -= 1
			_kick = 0.21
			contact.emit(Slot.SIDEARM)
		_: return false
	return true

func tick(dt: float) -> void:
	if _transfer > 0.0:
		_transfer = maxf(0.0, _transfer - dt)
		if _transfer <= 0.0: equipped = _goal
	_kick = maxf(0.0, _kick - dt)
	if _beat < 0: return
	_left -= dt
	while _left <= 0:
		_beat += 1
		if _beat == SWING.size():
			_beat = -1
			break
		_left += SWING[_beat][1]
		if _beat == 1: contact.emit(Slot.MELEE)

func frame() -> String:
	if _beat >= 0: return SWING[_beat][0]
	if _transfer > 0:
		if equipped == Slot.MELEE or _goal == Slot.MELEE: return "draw"
		return "carry" if rebar else ("pack" if has_pack else "arrival")
	if equipped == Slot.SIDEARM: return "aim"
	if equipped == Slot.MELEE: return "iron"
	return "carry" if rebar else ("pack" if has_pack else "arrival")

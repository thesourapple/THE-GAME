extends RefCounted

const SIZE := Vector2i(8,4)
# Label, footprint, stack, description. A loaded clip stays in the pistol.
const GOODS := {
	"knife":["Армейский нож",Vector2i(2,1),1,"E   Ближний бой. Подкрадись к отвлечённому врагу со спины."],
	"gun":["Пистолет",Vector2i(2,2),1,"ЛКМ   Огонь. ПКМ   Прицел. R   Сменить магазин."],
	"ammo":["Патроны",Vector2i(1,1),24,"Патроны к пистолету. До 24 штук в одной пачке."],
	"can":["Консервы",Vector2i(1,1),2,"Восстанавливают 15 здоровья."],
	"water":["Вода",Vector2i(1,2),1,"Восстанавливает 10 здоровья."],
	"kit":["Аптечка",Vector2i(2,2),1,"Восстанавливает 40 здоровья. Редкий запас."],
	"tools":["Набор ключей",Vector2i(3,2),1,"Нужен для снятия и установки деталей. Остаётся у тебя после ремонта."],
	"jack":["Домкрат",Vector2i(2,2),1,"Приподнимает мотоцикл для ремонта колеса."],
	"fuel":["Бензин",Vector2i(2,3),1,"Одной канистры хватит, чтобы уехать на одной машине."],
	"filter":["Топливный фильтр",Vector2i(1,2),1,"Подходит к пикапу в мастерской."],
	"battery":["Аккумулятор",Vector2i(3,2),1,"Подходит к пикапу и универсалу. Клеммы целы."],
	"plugs":["Комплект свечей",Vector2i(2,1),1,"Подходит к универсалу на стоянке."],
	"tube":["Ремкомплект",Vector2i(2,2),1,"Камера и заплаты для мотоцикла."],
	"brake":["Трос тормоза",Vector2i(2,1),1,"Новый трос для мотоцикла."]
}
const HEAL := {"can":15,"water":10,"kit":40}
var items := []
var capacity := SIZE

func _init(cells := SIZE) -> void:
	capacity = cells

func amount(key: String) -> int:
	var total := 0
	for it in items:
		if it.id==key:
			total += it.n
	return total

func has(key: String) -> bool:
	return amount(key)>0

func used() -> int:
	var cells := 0
	for it in items:
		cells += dims(it).x*dims(it).y
	return cells

static func dimensions(id: String,rot := false) -> Vector2i:
	var size: Vector2i = GOODS[id][1]
	return Vector2i(size.y,size.x) if rot else size

static func dims(it: Dictionary) -> Vector2i:
	return dimensions(it.id,it.rot)

func at(cell: Vector2i) -> int:
	for i in items.size():
		if Rect2i(items[i].at,dims(items[i])).has_point(cell):
			return i
	return -1

func fits(cell: Vector2i, size: Vector2i, ignore := -1) -> bool:
	var rect := Rect2i(cell,size)
	if not Rect2i(Vector2i.ZERO,capacity).encloses(rect):
		return false
	for i in items.size():
		if i!=ignore and rect.intersects(Rect2i(items[i].at,dims(items[i]))):
			return false
	return true

func move(i: int, cell: Vector2i, rot: bool) -> bool:
	if i<0 or i>=items.size() or not fits(cell,dimensions(items[i].id,rot),i):
		return false
	items[i].at = cell
	items[i].rot = rot
	return true

func place(key: String, n: int) -> bool:
	for rot in [false,true]:
		var d := dimensions(key,rot)
		for y in capacity.y-d.y+1:
			for x in capacity.x-d.x+1:
				var cell := Vector2i(x,y)
				if fits(cell,d):
					items.append({"id":key,"at":cell,"rot":rot,"n":n})
					return true
	return false

# Take a whole pickup or leave it untouched. Never lose the rest of a
# partly merged stack if the last cells are occupied.
func add(key: String, n := 1) -> bool:
	if not GOODS.has(key) or n<=0:
		return false
	var old := items.duplicate(true)
	var cap: int = GOODS[key][2]
	for it in items:
		if it.id==key:
			var fill := mini(n,cap-it.n)
			it.n += fill
			n -= fill
			if n==0:
				return true
	while n>0:
		if not place(key,mini(n,cap)):
			items = old
			return false
		n -= mini(n,cap)
	return true

func remove_at(i: int,n := 1) -> void:
	items[i].n -= n
	if items[i].n<=0:
		items.remove_at(i)

func spend(key: String,n := 1) -> bool:
	if n<=0 or amount(key)<n:
		return false
	for i in range(items.size()-1,-1,-1):
		if items[i].id==key:
			var take := mini(items[i].n,n)
			remove_at(i,take)
			n -= take
			if n==0:
				return true
	return false

func sort_pack() -> bool:
	var old := items
	var ordered := old.duplicate()
	ordered.sort_custom(func(a,b): return dims(a).x*dims(a).y > dims(b).x*dims(b).y)
	items = []
	for it in ordered:
		if not add(it.id,it.n):
			items = old
			return false
	return true

func valid() -> bool:
	for i in items.size():
		var it = items[i]
		if not (it is Dictionary and it.has_all(["id","n","rot","at"]) and GOODS.has(it.id)):
			return false
		if typeof(it.at)!=TYPE_VECTOR2I or typeof(it.rot)!=TYPE_BOOL or typeof(it.n)!=TYPE_INT:
			return false
		if it.n<1 or it.n>GOODS[it.id][2] or not fits(it.at,dims(it),i):
			return false
	return true

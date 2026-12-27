extends SceneTree

const Room25D := preload("res://side/rooms/room_25d.gd")
const RoomStage := preload("res://side/rooms/room_stage.gd")
const Layout := preload("res://side/rooms/layout.gd")
const Station := preload("res://side/rooms/station.gd")
const Partition := preload("res://side/partition.gd")
const Figure := preload("res://side/figure.gd")
const Enemies := preload("res://side/actors/enemies.gd")
const Speaker := preload("res://side/actors/npc.gd")
const Operator := preload("res://side/actors/radio_operator.gd")
const Route := preload("res://side/roadside.gd")
const Repair := preload("res://side/repair.gd")

# A layout independent of the highway, including the default light,
# a window, a counter, a local pickup and a foreground prop.
class Kitchen extends Room25D:
	const ART := preload("res://side/bay_trim.png")
	func _init() -> void:
		super("kitchen",214,126,96)
		openings = [Rect2(34,62,78,38)]
		anchors = {"sink":Vector2(86,135)}
		front_sprite(ART,Rect2(0,88,60,40),Vector2(87,158),1.25,true,Rect2(),1.0)
		left_wall.mount(ART,Rect2(136,76,21,34),Rect2(68,14,36,23),2.0)
		right_wall.mount(ART,Rect2(130,0,42,22),Rect2(64,40,42,18))

	func furnish() -> void:
		block(40,135,-6,89,35,26,Color("#805a41"))
		panel(ART,Rect2(241,130,41,24),Vector3(166,158,-20),1.0)

class Bedroom extends Room25D:
	func _init(key: String) -> void:
		super(key,178)
		anchors = {"bed":Vector2(71,BOTTOM)}

var checks := 0
var failures := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ",message)

func _initialize() -> void:
	run.call_deferred()

func check_edges(stage: RoomStage) -> void:
	var plan := stage.plan
	for i in range(1,plan.rooms.size()):
		var room := plan.rooms[i]
		var before := plan.rooms[i-1]
		var wall: Partition = stage.passages.walls[room.id]
		check(wall.from_left==before.right_wall and wall.from_right==room.left_wall,
				"partition binds to both neighbouring surfaces")
		var x := room.left
		var a: Vector2 = stage.paints[before.id].get_shader_parameter("room_span")
		var b: Vector2 = stage.paints[room.id].get_shader_parameter("room_span")
		check(a.y==x and b.x==x,"floor meshes meet at "+room.id)
		for dx: float in [-171.25,-40.0,-7.0,-0.15,0.0,0.15,7.0,40.0,171.75]:
			var eye := Vector2(x+dx,Partition.HORIZON)
			stage.align_camera(eye.x)
			var span := wall.jamb-wall.hinge
			if absf(dx)>Partition.HALF_WIDTH:
				var face := wall.visible_face()
				check(face==(before.right_wall if dx<0 else room.left_wall),"fixtures stay in their own room")
				for item in face.fixtures:
					var corners := wall.panel_corners(item.bounds,item.thickness)
					var jamb := wall.face_point(wall.jamb)
					var cut := wall.face_point(wall.cut)
					check(corners[0].x>minf(jamb.x,cut.x) and corners[1].x<maxf(jamb.x,cut.x) and corners[1].x>corners[0].x,
							"fixture stays on the solid part of the wall")
					if DisplayServer.get_name()!="headless":
						for k in 4:
							var z := item.bounds.position.x if (k in [0,3])==(dx<0) else item.bounds.end.x
							var h := item.bounds.end.y if k<2 else item.bounds.position.y
							var vertex := Vector3(x+signf(dx)*(Partition.HALF_WIDTH+item.thickness),h-Room25D.BOTTOM,z)
							var pixel := stage.eye.unproject_position(vertex)
							var actual := (pixel-Vector2(stage.size)*0.5)*(216.0/stage.size.y)+eye
							check(actual.distance_to(corners[k])<0.002,"fixture corner follows the 3D surface")
			check(wall.hinge.lerp(wall.jamb,0.5).is_equal_approx(Vector2(x,Room25D.BOTTOM)),
					"walk lane bisects "+room.id)
			check(wall.hinge.y<wall.center.y-4 and wall.jamb.y>wall.center.y+4,"footprint clears both jambs")
			check(wall.leaf_tip(0).is_equal_approx(wall.jamb),"closed leaf reaches jamb")
			check(Partition.half_extent(wall.cut)*2>=18,"solid end even directly above the threshold")
			if dx==0:
				check(span.x==0 and wall.cut.x==x,"square view at threshold")
			else:
				check((wall.cut.x-x)*dx<0,"wall faces the viewer from either side")
			var lock: float = stage.paints[room.id].get_shader_parameter("floor_lock")
			for z: float in [-room.depth,Partition.REAR_Z,-25.0,0.0,35.0,Partition.JAMB_Z,75.0,Partition.CUT_Z]:
				var scale_by := stage.FOCAL/(stage.FOCAL-z)
				var projected := eye+(wall.center-eye)*scale_by
				var t := (projected.y-wall.hinge.y)/span.y
				check(projected.distance_to(wall.hinge+span*t)<0.001,"straight plane through both jambs at "+room.id)
				check(absf(Partition.half_extent(projected)-Partition.HALF_WIDTH*scale_by)<0.001,
						"wall thickness follows camera projection")
				if DisplayServer.get_name()!="headless":
					# Measure where the real 3D viewport draws the seam, in game coordinates.
					var pixel := stage.eye.unproject_position(Vector3(x,-Room25D.BOTTOM,z))
					var actual := (pixel-Vector2(stage.size)*0.5)*(216.0/stage.size.y)+eye
					check(actual.distance_to(projected)<0.002,"3D camera matches door projection at "+room.id)
				# Project a fixed tile from different camera positions.
				var tile := room.world_x(80)
				var on_screen := eye.x+(tile-lock*z-eye.x)*scale_by
				var reference := room.left+room.width*0.5
				var expected := reference+(tile-reference)*scale_by
				check(absf(on_screen-expected)<0.001,"camera must not drag floor detail at "+room.id)
			var radius := Vector2(19,3.42)
			for sign_x in [-1,1]:
				var side: float = sign_x*10.0
				var patch := stage.passages.contact_patch(x+side,radius)
				var fits := patch.size()>2
				for p in patch:
					fits = fits and (p.x+side-p.y*wall.pitch)*sign_x>=-0.001
				check(fits,"closed "+room.id+" clips contact shadow from either side")
			plan.hinges[room.id] = 1.0
			check(stage.passages.contact_patch(x,radius).is_empty(),"shadow crosses open "+room.id)
			plan.hinges[room.id] = 0.0
		if i+1<plan.rooms.size():
			stage.align_camera(x+room.width*0.5)
			var opposite: Partition = stage.passages.walls[plan.rooms[i+1].id]
			check(wall.pitch<0 and opposite.pitch>0,"both sides visible from the centre of "+room.id)

func check_relocation() -> void:
	var twins := Layout.new()
	twins.append(Bedroom.new("west"),"west.")
	twins.append(Bedroom.new("east"),"east.")
	check(twins.anchors["east.bed"]-twins.anchors["west.bed"]==Vector2(178,0),"reuse a furnished room")
	twins.advance(0.1,71)
	check(twins.explored.has("west") and not twins.explored.has("east"),"independent visit state")
	var plan := Layout.new()
	plan.append(Room25D.new("porch",154))
	plan.append(Station.Shop.new())
	plan.append(Station.Stock.new())
	plan.append(Station.Workshop.new())
	var route := Route.new()
	check(plan.destination("stock",true).id=="shop" and plan.destination("stock",false).id=="stock","shop gate destinations")
	check(plan.destination("bay",true).id=="stock" and plan.destination("bay",false).id=="bay","workshop gate destinations")
	route.reset(true,plan.anchors)
	var repair := Repair.new(plan.anchors)
	check(plan.gates.stock==632 and plan.gates.bay==901,"doors follow layout")
	check(route.items.gun[0].x==406 and route.items.tools[0].x==947,"props follow their rooms")
	check(route.items.water[0].x==705,"random loot follows worktop")
	check(repair.targets.release.x==1057 and plan.anchors.ladder.x==1006,"lift and controls follow bay")
	check(route.items.fuel[0].x==1423,"outdoor item stays put")

func check_people() -> void:
	var first := Figure.new()
	var second := Figure.new()
	for actor in [first,second]:
		actor.configure_enemy(Enemies.RUNNER)
		actor.place(40,170)
	first.hp = 0
	first.awake = true
	check(second.hp>0 and not second.awake and second.kind==2,"no shared injury or alert state")
	check(second.skin==Enemies.RUNNER.texture and second.enemy.speed>Enemies.WALKER.speed,"runner profile")
	first.kind = 1
	check(first.enemy==Enemies.LIMPING and second.enemy==Enemies.RUNNER,"load stable enemy ID")
	check(Enemies.by_id(999)==Enemies.WALKER,"fallback for unknown type")
	first.free()
	second.free()
	var neighbor := Speaker.new("Сосед",0)
	var radio := Operator.new()
	radio.response = "Приём"
	check(neighbor.choices(null).size()==1 and neighbor.line(null)=="" and radio.line(null)=="Приём",
			"speaker owns response and choices")

func check_art_grid() -> void:
	const Grid := preload("res://side/world_grid.gd")
	const Finish := preload("res://side/rooms/station_finish.gd")
	const Truck := preload("res://side/station_pickup.png")
	var station := Station.new()
	var example := Room25D.new("scale",220)
	example.front_sprite(Truck,Rect2(Vector2.ZERO,Truck.get_size()),Vector2.ZERO)
	check(example.foreground[0].bounds(0,0).size.is_equal_approx(Vector2(150,60)),"native pickup footprint")
	check(is_equal_approx(Partition.HEIGHT,Grid.size_of(Finish.DOOR).y),"entry and passage height")
	var stand := Image.load_from_file(ProjectSettings.globalize_path("res://side/source/survivor/Survivor-112.png"))
	var pose := stand.get_region(Rect2i(336,0,112,112)).get_used_rect()
	check(pose.size.y==Grid.STANDING_PX and pose.end.y==104,"hero reference and floor")
	var ratio := pose.size.y*Grid.UNIT/Partition.HEIGHT
	check(ratio>=0.82 and ratio<=0.86,"door clearance")
	for room in station.rooms:
		check(room.door_skin==Finish.ATLAS and room.left_wall.skin==Finish.ATLAS and room.right_wall.skin==Finish.ATLAS,"station finish")
	check(example.door_skin==null and example.right_wall.skin==null,"independent buildings")

func run() -> void:
	check_art_grid()
	var stage := RoomStage.new()
	var plan := stage.plan
	plan.append(Room25D.new("hall",161))
	var kitchen := Kitchen.new()
	plan.append(kitchen)
	plan.append(Room25D.new("living",246))
	plan.append(Bedroom.new("bedroom"))
	root.add_child(stage)
	check(plan.width==799 and plan.gates.size()==3 and plan.at(162)==kitchen,"four-room house")
	check(plan.anchors.sink==Vector2(247,135) and kitchen.world_x(86)==247,"local sink")
	check(kitchen.foreground[0].bounds(kitchen.left,248)==Rect2(248,158,60,40),"foreground parallax")
	check(stage.paints.size()==4 and stage.get_node("kitchen").mesh.get_surface_count()==1,"reusable geometry")
	check(plan.rooms[1].left_wall.fixtures.size()==1 and plan.rooms[0].right_wall.fixtures.is_empty(),
			"mount has no duplicate on opposite side")
	check_edges(stage)
	check(plan.blocked(80,250) and plan.limits(80,12,9)==Vector2(12,152),"closed doorway")
	plan.opened.kitchen = true
	plan.advance(0.12,80)
	check(plan.closed("kitchen") and plan.darkness("kitchen",80)>0,"intermediate door state")
	plan.advance(0.35,80)
	check(not plan.blocked(80,250) and plan.limits(80,12,9).y==366,"open doorway")
	check(plan.darkness("kitchen",80)==0 and plan.darkness("living",80)>0.9,"closed next room")
	plan.restore({"living":true},{"hall":true,"obsolete":true},250,true)
	check(plan.passed.kitchen and not plan.passed.living and plan.hinges.living==1,"restore without animation")
	check(plan.explored.size()==1 and plan.darkness("hall",250)==0,"ignore removed room on load")
	check_relocation()
	check_people()
	if DisplayServer.get_name()!="headless":
		stage.align_camera(243)
		await RenderingServer.frame_post_draw
		check(not stage.get_texture().get_image().is_empty(),"render default house")
	stage.free()
	print("Rooms: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)

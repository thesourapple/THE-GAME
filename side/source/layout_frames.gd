extends SceneTree
# Offline only. Export contact keys in game pixels for the pixel artist.
# Keep the feet, barrel, knife tip and world interaction targets on the same
# timeline as the gameplay. No part of this script runs in Highway.tscn.
const Pose := preload("res://side/locomotion.gd")
const Knife := preload("res://side/knife.gd")
const Impact := preload("res://side/impact.gd")
const Collapse := preload("res://side/collapse.gd")
const Gait := preload("res://side/gait.gd")
const Ladder := preload("res://side/ladder_pose.gd")
var poses := {}
var pose := Pose.new()
var face := 1
var position := Vector2.ZERO
var travel := 0.0

func local_point(v: Vector2) -> Vector2:
	return Vector2(v.x,-v.y)

func point(v: Vector2) -> Array:
	return [snappedf(v.x,0.01),-snappedf(v.y,0.01)]

func save(key: String, extras := {}) -> void:
	var frame := {"h":point(pose.hip), "c":point(pose.chest), "n":point(pose.head),
		"tilt":pose.tilt, "leg":[], "arm":[], "gun":pose.gun, "blade":pose.blade,
		"angle":-pose.weapon_angle}
	for i in 2:
		var leg: Array = pose.legs[i]
		var arm: Array = pose.arms[i]
		frame.leg.append([point(leg[0]),point(leg[1]),point(leg[2]),-leg[3]])
		frame.arm.append([point(arm[0]),point(arm[1]),point(arm[2])])
	frame.merge(extras,true)
	if not poses.has(key):
		poses[key] = []
	poses[key].append(frame)

func base(u := 0.0, moving := 0.0, run := 0.0, low := 0.0, air := 0.0, yaw := 1.0) -> void:
	pose.stand(u,moving,air,false,0)
	pose.locomote(u,moving,run,low,1,yaw)
	pose.free_hands(u,moving,run,low)

func travel_keys() -> void:
	# Index 0 is the low carry. 1..27 cover the full aiming arc. Carry
	# stays relaxed when the cursor is just resting over scenery.
	for mode in ["idle","walk","run","low","sneak"]:
		var moving := float(mode in ["walk","run","sneak"])
		var run := float(mode=="run")
		var low := float(mode in ["low","sneak"])
		var steps := (16 if run else 24) if moving else 2
		for angle in range(-1,28):
			var tag: String = mode+str(angle)
			for step in steps:
				var u := float(step)/steps
				base(u,moving,run,low,0.0 if moving else (1.0 if step else -1.0))
				if angle>0:
					pose.weapon((angle-14)*0.105,1,1,0,-1)
				save(tag,{"carry":angle==0,"u":u})
	for low in 2:
		for a in range(1,28):
			for i in 2:
				base(0,0,0,low)
				pose.weapon((a-14)*0.105,1,1,1.38 if i==0 else 0.54,-1)
				save("kick%d_%d"%[low,a])
		for i in 16:
			base(0,0,0,low)
			pose.weapon(0,1,1,0,i/15.0)
			save("load"+str(low))
		for i in 28:
			base(0,0,0,low)
			var t := Knife.DURATION*i/27.0
			Knife.animate(pose,t,low)
			pose.gun = false
			save("cut"+str(low))
		for armed in 2:
			for i in 21:
				base(0,0,0,low)
				var t := i*Gait.ROLL_TIME/20.0
				pose.tumble(maxf(0.08,t),Vector2(70,30))
				var recover := smoothstep(0.46,0.63-0.04*low,t) if t>=0.46 else pow(1-smoothstep(0,0.08,t),2)
				if recover>0:
					var tucked := pose
					pose = Pose.new()
					base(0,0,0,low)
					tucked.hip = tucked.hip.lerp(pose.hip,recover)
					tucked.chest = tucked.chest.lerp(pose.chest,recover)
					tucked.head = tucked.head.lerp(pose.head,recover)
					tucked.tilt = lerp_angle(tucked.tilt,pose.tilt,recover)
					for k in 2:
						for j in 3:
							tucked.legs[k][j] = tucked.legs[k][j].lerp(pose.legs[k][j],recover)
							tucked.arms[k][j] = tucked.arms[k][j].lerp(pose.arms[k][j],recover)
					pose = tucked
				pose.gun = false
				save("roll%d_%d"%[low,armed],{"carry":armed==1 and (i==20 or i==0)})
	for armed in 2:
		for i in 7:
			base(0,0,0,i/6.0)
			save("duck"+str(armed),{"carry":armed==1})
		for i in 4:
			base(0,0,0,0,0,i/4.0)
			save("turn"+str(armed),{"carry":armed==1,"yaw":i/4.0})
	for i in 18:
		base()
		pose.fall(i/17.0)
		save("dead")
	for i in 5:
		pose.stand(0,0,0,false,i/4.0)
		pose.free_hands(0,0,0,0)
		save("stun")

func action_keys() -> void:
	for i in 25:
		var time := lerpf(4.62,6.48,i/24.0)
		var door := smoothstep(4.62,5.14,time)*(1-smoothstep(5.91,6.40,time))
		var seat := smoothstep(4.88,5.65,time)
		var x := 110-4*sin(PI*seat)+9*smoothstep(5.65,6.48,time)
		base(0.5+0.46*smoothstep(5.10,6.46,time),0.52*sin(PI*smoothstep(5.12,6.48,time)),0,0.84*(1-smoothstep(5.2,5.95,time)))
		pose.exit_wagon(time,Vector2(132-28*cos(1.22*door)-x,25-9*sin(1.22*door)))
		save("wagon")
	for i in 17:
		var f := i/16.0
		base()
		pose.vault(f,lerpf(20,-22,smoothstep(0,1,f)),25-25*sin(PI*f))
		save("vault")
		base()
		pose.step_off(f)
		save("drop")
	for i in 9:
		var t := i/8.0
		for level in 4:
			base()
			pose.collect(Vector2(12,5+10*level),t,false)
			save("collect"+str(level))
		for height in 5:
			for ahead in 3:
				base()
				pose.reach_for_handle(t,Vector2(4+6*ahead,18+7*height))
				save("reach%d_%d"%[height,ahead])
	for action in ["chain","pour","fit_filter","terminal"]:
		for i in 19:
			var f := i/18.0
			base()
			pose.service(Vector2(13,33),minf(1,6*f),f,action)
			save(action)
	# Both landings use exactly the same height as the standing frame.
	for top in 2:
		for i in 9:
			poses.get_or_add("pivot"+str(top),[]).append({"rise":58*top,"turn":i/8.0})
	for rise in 59:
		var grips := []
		for side in [-1,1]:
			var hand := Ladder.contact(rise,side,true)
			var sole := Ladder.contact(rise,side,false)
			grips.append([[hand.x,hand.y],[sole.x,sole.y]])
		poses.get_or_add("climb",[]).append({"rise":rise,"contacts":grips})

func undead(kind: int,u := 0.0,moving := 0.0,breath := 0.0,wind := -1.0) -> void:
	pose.stand(u,moving,breath,true,0)
	pose.variant(kind,TAU*u+breath*0.30,breath,wind,moving)

func infected_keys(kind: int) -> void:
	for i in 8:
		undead(kind,0,0,sin(TAU*i/8))
		save("idle")
		pose.kneel(1,sin(TAU*i/8))
		pose.feed(i*TAU/8/5.4)
		save("feed")
	for i in 24:
		undead(kind,i/24.0,1)
		save("walk",{"u":i/24.0})
		undead(kind,0,0,0,i/23.0)
		save("strike")
	for i in 12:
		undead(kind)
		pose.kneel(i/11.0,0)
		save("kneel")
		pose.fall(i/11.0)
		save("prone")
	for i in 19:
		undead(kind)
		pose.fall(i/18.0)
		save("dead")
	for side in [-1,1]:
		for zone in [Impact.Zone.HEAD,Impact.Zone.TORSO,Impact.Zone.ARM,Impact.Zone.LEG]:
			var hit := Impact.new(zone,pose.head,Vector2(side,0),1,1)
			undead(kind)
			hit.capture(pose,1)
			for i in 10:
				undead(kind)
				hit.recoil(pose,1,0.03)
				save("hit%d_%d"%[side,zone])
			# Record the appropriate fall direction, even for a head hit
			# where the stagger can carry the actor against the impulse.
			undead(kind)
			travel = side*42.0
			var fall := Collapse.new(self,hit,Vector2(-80,80))
			if fall.side!=side:
				fall.side = side
			for i in 23:
				fall.advance(pose,1.0/25)
				save("fall%d_%d"%[side,zone])
	for i in 16:
		undead(kind)
		pose.kneel(1,0)
		var hit := Impact.new(Impact.Zone.HEAD,pose.head,Vector2.RIGHT,1,1)
		travel = 0.0
		var fall := Collapse.new(self,hit,Vector2(-80,80))
		fall.advance(pose,(i+1)/25.0)
		save("fold")

func _initialize() -> void:
	travel_keys()
	action_keys()
	var book := {"hero":poses}
	for kind in 3:
		poses = {}
		infected_keys(kind)
		book[["walker","limper","runner"][kind]] = poses
	var output := FileAccess.open("res://.godot/road_contacts.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(book))
	output.close()
	for name in book:
		var count := 0
		for frames in book[name].values():
			count += frames.size()
		print(name, " ",count)
	quit()

extends SceneTree
func _initialize():
	var scene=load("res://Clearing.tscn").instantiate()
	scene.load_pilot_sheet()
	var n=0
	for action in scene.survivor_frames:
		for r in scene.survivor_frames[action].size():
			var a=scene.survivor_frames[action][r]
			var b=scene.original_frames[action][r]
			if action=='idle' and r==4: b=scene.original_frames.two_hands[3]
			if action=='walk' and r==3: b=scene.original_frames.two_hands_walk[3]
			assert(a.size()==b.size())
			for i in a.size():
				var src=b[i].get_image()
				var dst=a[i].get_image()
				assert(src.get_size()==dst.get_size())
				for y in src.get_height():
					for x in src.get_width():
						assert(src.get_pixel(x,y).a==dst.get_pixel(x,y).a)
				n+=1
	print("Identical silhouettes: ",n)
	scene.free()
	quit()


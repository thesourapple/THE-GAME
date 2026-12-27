extends SubViewportContainer

# Keep the HUD and game coordinates fixed. Match both world viewports
# to the next whole pixel multiple that covers the visible window.
const GRID := preload("res://side/world_grid.gd").WORLD
const FULL := 5

var window_size := Vector2i.ZERO

func _ready() -> void:
	_process(0.0)

func _process(_delta: float) -> void:
	# In viewport stretch mode the root viewport keeps its size even
	# when the OS window changes size, so its size_changed may not fire.
	var current := get_window().size
	if current==window_size or current.x<=0 or current.y<=0:
		return
	window_size = current
	var visible_scale := minf(float(window_size.x)/GRID.x,float(window_size.y)/GRID.y)
	var factor := clampi(ceili(visible_scale),3,FULL)
	var pixels: SubViewport = $Pixels
	if pixels.size==GRID*factor and size==Vector2(pixels.size):
		return
	pixels.size = GRID*factor
	size = Vector2(pixels.size)
	scale = Vector2.ONE*FULL/factor

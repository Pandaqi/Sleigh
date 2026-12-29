extends Node3D
class_name MapGenerator

var map_size : Vector2i
var num_buildings := OneButton.config.num_buildings
var building_positions : Array[Vector2i] = []
var building_sizes : Array[Vector3] = []
var building_types : Array[Gift.Type] = []

var num_gifts_factor := OneButton.config.num_gifts_factor
var gift_positions : Array[Vector3] = []
var gift_types : Array[Gift.Type] = []

var num_attempts := 0
var failed := false
var grid : MapGrid


func generate() -> void:
	num_attempts += 1
	failed = false
	
	map_size = Vector2i(OneButton.config.map_size_base * OneButton.config.map_size_factor)
	
	# in 2D, the city is flat and we should ensure all buildings are just on one line
	if OneButton.config.in_mode_2d():
		map_size.x = roundi(map_size.x * OneButton.config.map_size_scale_2d)
		map_size.y = 1
		num_buildings = mini(num_buildings, map_size.x)
	
	grid = MapGrid.new()
	grid.size = map_size
	grid.create()
	
	var possible_types = Gift.Type.values()
	if num_buildings < possible_types.size():
		possible_types = possible_types.slice(0, num_buildings)
	
	var all_types_buildings := []
	while all_types_buildings.size() < num_buildings:
		all_types_buildings += possible_types
	all_types_buildings.shuffle()
	
	for i in range(num_buildings):
		var size := get_random_building_size()
		var positions := grid.get_valid_cells_for(size, GridCell.ContentType.BUILDING)
		
		# if it's just too big to place, shrink and use that
		if positions.size() <= 0:
			size = Vector3.ONE
			positions = grid.get_valid_cells_for(size, GridCell.ContentType.BUILDING)
		
		# if still no space, we're done here
		if positions.size() <= 0: break
		
		var pos : Vector2i = positions.pick_random().pos
		
		# now make the buildings higher at the back (generally)
		var height := get_height_from_ratio(grid.get_front_back_ratio(pos))
		if OneButton.config.in_mode_2d(): height = get_random_height()
		size.y = height
		
		# add all this to the array
		building_positions.append(pos)
		building_sizes.append(size)
		building_types.append(all_types_buildings.pop_back())
		
		# mark all filled buildings
		var all_cells_filled := grid.get_square_around(pos, Vector2i(size.x, size.z))
		for cell in all_cells_filled:
			cell.set_content(GridCell.ContentType.BUILDING)
			cell.set_height(size.y)
			cell.set_building(i)
		
		# forbid anything in straight line in front of us
		var cells_in_front := grid.get_cells_along_line(pos, Vector2.UP)
		for cell in cells_in_front:
			cell.forbid_content(GridCell.ContentType.BUILDING)
	
	var num_gifts := num_buildings * num_gifts_factor
	var all_types = []
	while all_types.size() < num_gifts:
		all_types += possible_types
	all_types.shuffle()
	
	var positions_possible_gifts := grid.get_all_cells_for_content(GridCell.ContentType.GIFT)
	
	# in 2D mode, we just allow gifts anywhere, and place them ABOVE buildings if needed => looks better + otherwise we have too little space
	if OneButton.config.in_mode_2d():
		positions_possible_gifts = grid.get_cells()
	
	positions_possible_gifts.shuffle()
	
	for i in range(num_gifts):
		var pos : Vector2i = positions_possible_gifts.pop_back().pos
		var type : Gift.Type = all_types.pop_back()
		
		# ensure gifts are ABOVE buildings, if one's in that cell (otherwise height is just 0)
		var min_height := grid.get_cell_at(pos).height
		var height := maxf(get_random_height(), min_height + 0.5)
		
		gift_positions.append(Vector3(pos.x, height, pos.y))
		gift_types.append(type)
		grid.get_cell_at(pos).set_content(GridCell.ContentType.GIFT)

func get_random_height() -> float:
	return get_height_from_ratio(randf())

func get_size() -> Vector2i:
	return map_size

func get_bounds() -> Vector3:
	return Vector3(map_size.x, OneButton.config.building_height_max, map_size.y)

func get_height_from_ratio(ratio:float) -> float:
	return ceilf(lerpf(OneButton.config.building_height_min, OneButton.config.building_height_max, ratio))

func get_random_building_size() -> Vector3:
	var x : float = randi_range(1,3)
	var y : float = get_random_height()
	var z : float = randi_range(1,3)
	if OneButton.config.in_mode_2d(): z = 1
	return Vector3(x, y, z)

func count_buildings() -> int:
	return building_positions.size()

func count_gifts() -> int:
	return gift_positions.size()

func get_best_sleigh_position() -> Vector3:
	# check from front row to back, and place us on the first building we find
	for y in range(grid.size.y-1, -1, -1):
		var row : Array[GridCell] = grid.get_row(y)
		for cell in row:
			if cell.building < 0: continue
			var height := building_sizes[cell.building].y
			var margin_above := 1.0
			return Vector3(cell.pos.x, height + margin_above, cell.pos.y)
	return Vector3.ZERO

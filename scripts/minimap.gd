extends Control
# A small map of the whole track, seen from above.
# Red arrow = our car, blue dot = the next checkpoint.

const MARGIN := 16.0
const ROAD_WIDTH := 4.0
const ARROW_SIZE := 12.0
const ROAD_COLOR := Color(0.95, 0.95, 0.95, 0.9)
const CAR_COLOR := Color(1, 0.3, 0.2)
const RING_COLOR :=  Color(0.2, 0.95, 1)

var points = PackedVector2Array()
var low := Vector2.ZERO
var map_scale := 1.0
var shift := Vector2.ZERO

@onready var path = $"../../Track/TrackPath"
@onready var car = $"../../Car"
@onready var checkpoints = $"../../Checkpoints"


func _ready():
	var track = path.curve.get_baked_points()
	# find the smallest and biggest x and z of the track
	low = Vector2(INF, INF)
	var high = Vector2(-INF, -INF)
	for p in track:
		low = low.min(Vector2(p.x, p.z))
		high = high.max(Vector2(p.x, p.z))
	# scale the track so it fits insite the box
	var room = size - Vector2.ONE * MARGIN * 2
	var track_size = high - low
	map_scale = min(room.x / track_size.x, room.y / track_size.y)
	# centre the map inside the box
	shift = (room - track_size * map_scale) / 2
	for p in track:
		points.append(to_map(p))
	points.append(points[0])
	
	
func to_map(world):
	var flat = Vector2(world.x, world.z) - low
	var edge = Vector2.ONE * MARGIN + shift
	return flat * map_scale + edge
	
	
func _process(_delta):
	queue_redraw()


func _draw():
	draw_polyline(points, ROAD_COLOR, ROAD_WIDTH, true)
	var ring = checkpoints.spots[checkpoints.next].origin
	draw_circle(to_map(ring), 6.0, RING_COLOR)
	draw_car_arrow()
	
	
func draw_car_arrow():
	# a triangle that points where the car is facing
	var here = to_map(car.global_position)
	var forward = -car.global_basis.z
	var dir = Vector2(forward.x, forward.z).normalized()
	var tip = here + dir * ARROW_SIZE
	var back = ARROW_SIZE * 0.7
	var left = here + dir.rotated(2.4) * back
	var right = here + dir.rotated(-2.4) * back
	var arrow = PackedVector2Array([tip, left, right])
	draw_colored_polygon(arrow, CAR_COLOR)
	arrow.append(tip)
	draw_polyline(arrow, Color.WHITE, 2.0, true)
	
	
	

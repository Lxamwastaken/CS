extends MeshInstance3D
## Foot-space measurements in metres. The visitor tests these same boundaries.
const LANDING := 1.52
# Preserve the old 6.35 m crossing at 0.56 s while extending the outer half.
const WAVE_TIME := 1.12
const WAVE_REACH := 12.70
const BAND := 0.18
const LANE_OFFSET := 1.51
const LANE_HALF := 0.78
const LANE_LENGTH := 8.6
const INK := Color("23192a")
const BELL := Color("19b9b8")
const OCHRE := Color("ee7729")
const ASH := Color("ffde99")
const STRIKE := Color("ffb441")
const SEGMENTS := 42

var _geometry := ImmediateMesh.new()
var _pigment := StandardMaterial3D.new()
@onready var _course := get_tree().get_first_node_in_group(&"course") as HighRoad

static func wave_radius(seconds: float) -> float:
	return WAVE_REACH * clampf(seconds / WAVE_TIME, 0.0, 1.0)

static func in_lane(p: Vector3) -> bool:
	return p.z <= 0.0 and p.z >= -LANE_LENGTH and absf(absf(p.x) - LANE_OFFSET) <= LANE_HALF

func _ready() -> void:
	mesh = _geometry
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pigment.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_pigment.vertex_color_use_as_albedo = true
	_pigment.vertex_color_is_srgb = true
	_pigment.cull_mode = BaseMaterial3D.CULL_DISABLED
	_pigment.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

func _tri(a: Vector3, b: Vector3, c: Vector3, paint: Color) -> void:
	if _course:
		a = _course.drape(global_transform, a)
		b = _course.drape(global_transform, b)
		c = _course.drape(global_transform, c)
	_geometry.surface_set_color(paint)
	_geometry.surface_add_vertex(a)
	_geometry.surface_add_vertex(b)
	_geometry.surface_add_vertex(c)

func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, paint: Color) -> void:
	_tri(a, b, c, paint)
	_tri(c, d, a, paint)

func _ring(inside: float, outside: float, paint: Color, y: float, broken := false) -> void:
	var edge := Vector3.FORWARD
	var segments := SEGMENTS * 3 if _course and outside > 5.0 else SEGMENTS
	for j in segments:
		var angle := TAU * (j + 1) / segments
		var next := Vector3(sin(angle), 0, -cos(angle))
		if not broken or j % 14 != 0:
			var lift := Vector3.UP * y
			_quad(edge*inside+lift, edge*outside+lift, next*outside+lift, next*inside+lift, paint)
		edge = next

func _strip(x1: float, x2: float, z1: float, z2: float, paint: Color, y: float) -> void:
	var steps := maxi(1, ceili((z2 - z1) * 2.0)) if _course else 1
	for i in steps:
		var a := -lerpf(z1, z2, float(i) / steps)
		var b := -lerpf(z1, z2, float(i + 1) / steps)
		_quad(Vector3(x1,y,a),Vector3(x2,y,a),Vector3(x2,y,b),Vector3(x1,y,b),paint)

func _pounce(progress: float, landed: bool) -> void:
	_ring(0.0, LANDING, Color(0.47,0.08,0.03,0.37), 0.0)
	_ring(LANDING-0.19, LANDING+0.045, INK, 0.006)
	_ring(LANDING-0.13, LANDING, STRIKE if landed else OCHRE, 0.014, true)
	var radius := lerpf(1.98, 0.21, progress)
	for i in 3:
		var a := TAU*i/3.0
		var dir := Vector3(sin(a),0,-cos(a))
		var side := dir.cross(Vector3.UP)*0.196
		var base := dir*radius + Vector3.UP*0.027
		_tri(base-side,base+side,base-dir*0.57,INK)
		base.y += 0.008
		_tri(base-side*0.68,base+side*0.68,base-dir*0.38,ASH)
	if landed:
		_ring(0.05,1.35,Color(1.0,0.67,0.2,0.74),0.041)

func _toll(seconds: float, progress: float) -> void:
	_ring(WAVE_REACH-0.105,WAVE_REACH,Color(0.06,0.18,0.22,0.62),0.0,true)
	if seconds < 0.0:
		var r := lerpf(2.4,0.48,progress)
		_ring(r-0.20,r+0.09,INK,0.015)
		_ring(r-0.13,r,BELL,0.022,true)
	else:
		var r := wave_radius(seconds)
		_ring(maxf(0.0,r-BAND-0.040),r+BAND+0.040,INK,0.006)

func _fork(progress: float, closed: bool) -> void:
	for side in [-1.0,1.0]:
		var x: float = LANE_OFFSET * side
		var inner := x-LANE_HALF
		var outer := x+LANE_HALF
		_strip(inner,outer,0,LANE_LENGTH,Color(0.47,0.08,0.03,0.33),0.0)
		for edge: float in [inner,outer]:
			_strip(edge-0.092,edge+0.092,0,LANE_LENGTH,INK,0.011)
			_strip(edge-0.045,edge+0.045,0,LANE_LENGTH*progress,OCHRE,0.022)
		_strip(inner,outer,LANE_LENGTH-0.13,LANE_LENGTH,INK,0.016)
		for j in 5:
			var z := -0.42-1.64*j
			var gap := (1.0-progress)*0.52
			for d in [-1.0,1.0]:
				var root_x: float = x+d*LANE_HALF
				_tri(Vector3(root_x,0.027,z),Vector3(root_x,0.027,z-.51),Vector3(x+d*gap,0.027,z-.34),INK)
		if closed:
			_strip(inner,outer,0,LANE_LENGTH,Color(1.0,0.71,0.21,0.82),0.033)

func draw_warning(species: int, age: float, beat: float) -> void:
	var seconds := age-beat
	var progress := clampf(age/beat,0.0,1.0)
	if seconds > (WAVE_TIME if species == 1 else 0.13):
		hide()
		return
	_geometry.clear_surfaces()
	_geometry.surface_begin(Mesh.PRIMITIVE_TRIANGLES,_pigment)
	match species:
		0: _pounce(progress,seconds >= 0)
		1: _toll(seconds,progress)
		2: _fork(progress,seconds >= 0)
	_geometry.surface_end()

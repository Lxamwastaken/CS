extends MeshInstance3D
## One local mesh per active attack. Its origin and basis match the warning.
## No colliders, timers, random draws, or player movement live here.
const Mark := preload("res://Pursuit/warning_mark.gd")
const INK := Color("221a29")
const SLATE := Color("473945")
const CLAY := Color("a16243")
const CUT := Color("dfab72")
const BONE := Color("fff2bf")
const LIGHT := Color("fffce3")
const FIRE := Color("ffa32e")
const RUST := Color("df451e")
const IRON := Color("1e2a31")
const VERDIGRIS := Color("365059")
const BRASS := Color("ce8951")
const DEEP := Color("122538")
const POOL := Color("086374")
const SURF := Color("16beb8")
const FOAM := Color("92fff2")
const U := Vector3.UP
const R := Vector3.RIGHT
const F := Vector3.FORWARD
const SETTLE := 0.60
const TRAIL_FRAMES := 10

var vertices := PackedVector3Array()
var paints := PackedColorArray()
var _buffers := []
var _batch := ArrayMesh.new()
var _kind := 0
var _time := -1.0
var _contact := Vector3.ZERO
var _touched := false
var _when := 0.0
var _rig: Skeleton3D
var _paws: Array[int] = []
var _sweeps: Array[PackedVector3Array] = []
var _eye_axis := R
@onready var _course := get_tree().get_first_node_in_group(&"course") as HighRoad

func _ready() -> void:
	name = "Impact"
	add_to_group(&"pursuit_impact")
	mesh = _batch
	_buffers.resize(Mesh.ARRAY_MAX)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	material_override = paint
	set_physics_process(false)

func bind_attack(kind: int, anchor: Transform3D, model: Node3D) -> void:
	_kind = kind
	top_level = true
	global_transform = anchor
	if kind == 0:
		_rig = model.find_child("Skeleton3D", true, false) as Skeleton3D
		if _rig:
			for bone in ["EndFore_L", "EndFore_R"]:
				var idx := _rig.find_bone(bone)
				if idx >= 0:
					_paws.append(idx)
					_sweeps.append(PackedVector3Array())

func connect_hit(foot: Vector3, since_impact: float) -> void:
	_contact = to_local(foot)
	_touched = true
	_when = since_impact
	var cam := get_viewport().get_camera_3d()
	if cam:
		_eye_axis = global_basis.inverse() * cam.global_basis.x

func present(t: float) -> void:
	_time = t
	vertices.clear()
	paints.clear()
	if _kind == 0:
		_claws(t)
	# Paw trails and contact sparks already follow their actors in world space.
	var first_floor_vertex := vertices.size()
	match _kind:
		0: _slipjaw(t)
		1: _tollman(t)
		2: _pallbearer(t)
	if _course:
		for i in range(first_floor_vertex, vertices.size()):
			vertices[i] = _course.drape(global_transform, vertices[i])
	if _touched and t - _when < 0.19:
		_contact_sparks(t - _when)
	_batch.clear_surfaces()
	visible = not vertices.is_empty()
	if visible:
		_buffers[Mesh.ARRAY_VERTEX] = vertices
		_buffers[Mesh.ARRAY_COLOR] = paints
		_batch.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _buffers)
		_buffers[Mesh.ARRAY_VERTEX] = null
		_buffers[Mesh.ARRAY_COLOR] = null

func settle() -> void:
	# Small chips can finish after the enemy enters recovery.
	set_physics_process(true)

func _physics_process(delta: float) -> void:
	if _time + delta >= SETTLE:
		hide()
		queue_free()
	else:
		present(_time + delta)

func _tri(a: Vector3, b: Vector3, c: Vector3, dye: Color) -> void:
	vertices.append(a)
	vertices.append(b)
	vertices.append(c)
	paints.append(dye)
	paints.append(dye)
	paints.append(dye)

func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, dye: Color) -> void:
	_tri(a, b, c, dye)
	_tri(c, d, a, dye)

func _dir(a: float) -> Vector3:
	return Vector3(sin(a), 0.0, -cos(a))

# Lob a small, three-tone piece of broken paving. The shadow stays at its foot.
func _chip(p: Vector3, velocity: Vector3, size: float, t: float, spin: float) -> void:
	if t < 0.0:
		return
	var h := 0.025 + velocity.y * t - 11.8 * t * t
	if h <= 0.0:
		return
	var centre := p + Vector3(velocity.x * t, h, velocity.z * t)
	var s := size * minf(1.0,h * 8.0)
	var across := _dir(spin * 0.37 + t * spin) * s
	var along := across.cross(U)
	var tilt := spin * 0.8 + 11.0 * t
	var a := centre + across
	var b := centre - across * 0.87 + along * 0.3
	var c := centre + along * cos(tilt) - U * s * sin(tilt)
	var d := centre + U * s * cos(tilt) + along * sin(tilt)
	_tri(a,b,c,SLATE)
	_tri(b,c,d,INK)
	_tri(a,b,d,CUT)
	_tri(a,c,d,CLAY)
	var shadow := Vector3(centre.x,0.017,centre.z)
	_tri(shadow+across, shadow-across, shadow+along*0.83, SLATE)

# A pointed, folded stroke with an offset highlight. No billboard texture.
func _flick(start: Vector3, reach: Vector3, width: Vector3, edge: Color, core: Color) -> void:
	var tip := start + reach
	var fold := start + reach * 0.23
	var ridge := fold - width * 0.34 + reach.cross(width)*0.17
	_tri(start,fold-width,ridge,edge)
	_tri(fold-width,tip,ridge,edge)
	_tri(start,ridge,fold+width,core)
	_tri(fold+width,ridge,tip,core)

func _contact_sparks(t: float) -> void:
	var soft := _kind == 1
	var phase := clampf(t/0.19,0.0,1.0)
	var amount := 1.0 - phase * phase
	var centre := _contact + U * (0.35 if soft else 0.96)
	for i in 7:
		var angle := i*TAU/7.0 + 0.38
		var out := _eye_axis * cos(angle) + U * sin(angle)
		var wide := _eye_axis * sin(angle) - U * cos(angle)
		var length := (1.46 if i%2 == 0 else 0.87) * (0.44 if soft else 1.0)
		var start := centre + out*(0.18 + 0.96*phase)*length
		_flick(start, out*length*amount, wide*0.125*length*amount, SURF if soft else RUST, LIGHT)


func _claws(t: float) -> void:
	if t < -0.50 or t > 0.09 or not is_instance_valid(_rig):
		return
	for k in _paws.size():
		var tip := to_local(_rig.global_transform * _rig.get_bone_global_pose(_paws[k]).origin)
		var trail := _sweeps[k]
		if t <= 0.0:
			trail.append(tip)
		if trail.size() > TRAIL_FRAMES or (t > 0.0 and not trail.is_empty()):
			trail.remove_at(0)
		_sweeps[k] = trail
		var side := -1.0 if k == 0 else 1.0
		var normal := R * side + U * 0.44
		for i in range(1,trail.size()):
			var a := trail[i-1]
			var b := trail[i]
			var s0 := float(i-1)/TRAIL_FRAMES
			var s1 := float(i)/TRAIL_FRAMES
			var w := normal * clampf(1.0-t*11.0,0.0,1.0) * 0.155
			_quad(a-w*s0,b-w*s1,b+w*s1,a+w*s0,RUST)
			_quad(a+w*s0,a+w*s0*1.56,b+w*s1*1.56,b+w*s1,BONE)
			var gap := U * 0.10 - normal * 0.17
			_quad(a+gap,b+gap,b+gap+w*s1*0.46,a+gap+w*s0*0.46,FIRE)

func _slipjaw(t: float) -> void:
	if t < 0.0 or t >= SETTLE:
		return
	var kick := 1.0 - smoothstep(0.048,0.252,t)
	var spread := 0.55 + 0.45 * smoothstep(0.0,0.10,t)
	var scar := 1.0 - smoothstep(0.28,SETTLE,t)
	# An uneven, imploded footprint, split into plates and forked cracks.
	for i in 11:
		var angle := TAU * i/11.0
		var dir := _dir(angle)
		var side := dir.cross(U)
		var length := (1.17 + float((i*3)%7)*0.057) * spread
		var root := dir*0.23 + U*0.030
		var bend := dir*length*0.62 + side*0.15 + U*0.032
		var tip := dir*length + U*0.030
		var rim := dir*(length-0.25) + U*(0.048 + kick*(0.27+0.09*(i%4)))
		_tri(root, bend+side*0.21*scar, bend-side*0.25*scar, INK)
		_tri(bend+side*0.21*scar, rim, bend-side*0.25*scar, SLATE)
		_tri(bend-side*0.25*scar, rim, tip, INK)
		_tri(bend+side*0.21*scar, rim, tip, FIRE if t < 0.15 else CLAY)
		var split := rim + side*0.23*scar + dir*0.18*scar
		_tri(split, tip, rim, CLAY)
		_tri(rim,bend+side*0.21*scar,split,BONE if t<0.105 else CUT)
		_tri(tip, bend, bend-side*0.14*scar, INK)
		_tri(tip, tip+side*0.33*scar-dir*0.16, tip-dir*0.14, INK)
		if kick > 0.0:
			var stride := (1.05+0.13*(i%4))*kick
			var lift := (0.50 + 0.29*((i*3)%6))*kick
			var start := dir*(0.41+0.39*spread) + U*0.10
			_flick(start, dir*stride+U*lift, side*0.21*kick, RUST, BONE)
			_flick(start+side*0.21, dir*stride*0.7+U*lift*0.22, side*0.095*kick, INK, FIRE)
		_chip(dir*0.60,dir*(2.15+0.54*(i%4))+U*(4.10+0.72*((i*3)%5)),0.145+0.036*(i%3),t,angle*4.2+2.1)
		_chip(dir*0.35,dir*4.05+side*1.04+U*(2.55+0.53*(i%4)),0.096,t-0.035,angle*7.9)

func _tollman(t: float) -> void:
	# A low, breaking wave. The front edge is shared with the swept damage band.
	if t < 0.0 or t > Mark.WAVE_TIME:
		return
	var r := Mark.wave_radius(t)
	var amplitude := minf(1.0, 0.40+r*0.48)
	var count := 84
	var edge := r + Mark.BAND
	var heel := maxf(0.0,r - Mark.BAND)
	var crest := maxf(0.0,r+0.038)
	if t < 0.29:
		var burst := 1.0-smoothstep(0.04,0.29,t)
		for i in 10:
			var dir := _dir(i*TAU/10.0+0.09)
			var foot := dir*(0.50+t*2.08)+U*0.055
			_flick(foot, (dir*0.72 + U*(0.68+0.26*(i%3)))*burst, dir.cross(U)*0.127*burst, POOL, LIGHT)
	for i in count:
		var a := TAU*i/count
		var b := TAU*(i+1)/count
		var d0 := _dir(a)
		var d1 := _dir(b)
		var h0 := amplitude * (0.257 + 0.073*sin(9.0*a-t*6.2) + 0.036*cos(19.0*a+t*7.0))
		var h1 := amplitude * (0.257 + 0.073*sin(9.0*b-t*6.2) + 0.036*cos(19.0*b+t*7.0))
		var lip0 := d0*crest + U*h0
		var lip1 := d1*crest + U*h1
		var base0 := d0*edge + U*0.014
		var base1 := d1*edge + U*0.014
		var rear0 := d0*heel + U*0.014
		var rear1 := d1*heel + U*0.014
		var cut0 := base0.lerp(lip0,0.42)
		var cut1 := base1.lerp(lip1,0.42)
		_quad(base0,base1,cut1,cut0,DEEP)
		_quad(cut0,cut1,lip1,lip0,SURF if i%6 != 0 else POOL)
		_quad(rear0,rear1,lip1,lip0,POOL)
		var foam0 := d0*maxf(0.0,crest-0.125) + U*(h0+0.031)
		var foam1 := d1*maxf(0.0,crest-0.125) + U*(h1+0.031)
		_quad(lip0,lip1,foam1,foam0,FOAM if i%7 < 4 else LIGHT)
		_quad(foam0,foam1,foam1-U*0.058,foam0-U*0.058,DEEP)
		if i%3 == 0 and r > 0.62:
			var mid := (d0+d1)*0.5
			var sweep := 0.27 + 0.17*sin(t*12.0+i*0.75)
			var tail := mid*maxf(0.0,heel-sweep) + U*0.025
			_tri(rear0,rear1,tail,SURF if i%2 == 0 else POOL)
			var kick := 0.14+0.11*sin(t*9.0+i)
			var tip := (foam0+foam1)*0.5 - mid*0.145 + U*kick
			_tri(foam0,foam1,tip,FOAM)
			var chip := tip + mid.cross(U)*0.077 - mid*0.122 + U*0.031
			_tri(chip,chip+mid.cross(U)*0.126,chip+U*0.077-mid*0.068,POOL)


# Six splintering seams per lane. The inner edge never enters the walkable gap.
func _pallbearer(t: float) -> void:
	if t < -0.22 or t >= SETTLE:
		return
	var load_up := smoothstep(-0.22,0.0,t)
	var rise := (0.43+0.57*smoothstep(0.0,0.065,t))*(1.0-smoothstep(0.115,0.355,t))
	var scar := 1.0-smoothstep(0.28,SETTLE,t)
	var spark := 1.0-smoothstep(0.065,0.235,t)
	var pitch := Mark.LANE_LENGTH / 6.0
	for side: float in [-1.0,1.0]:
		var out := R * side
		for i in 6:
			var reach := (i+0.50)*pitch
			var p := out*Mark.LANE_OFFSET + F*reach + U*0.054
			var step := out*0.16 if (i%2)==0 else -out*0.16
			var a := p - F*pitch*0.5 - step
			var b := p + F*pitch*0.5 + step
			var width := out * (0.030+0.092*load_up) * scar
			_quad(a-width,b-width,b+width,a+width,FIRE if t < 0.2 else INK)
			_tri(a+U*0.009,b+U*0.009,a+width*1.20+U*0.009,LIGHT if t < 0.12 else RUST)
			if t < 0.0:
				continue
			var index := (i * 3 + (2 if side < 0.0 else 0)) % 7
			var high := 0.82+index*0.165
			var side_edge := out*Mark.LANE_HALF*0.935*scar
			_tri(a,b,p-side_edge,INK)
			_tri(a,b,p+side_edge,SLATE)
			if rise > 0.0:
				# A broken lid, bevelled across its peak. The inner edge is hot
				# along the fracture, the outside catches the green patina.
				var half := pitch * (0.32+0.018*(index%6))
				var near := p-F*half
				var far := p+F*half
				var heel := near-out*0.47
				var foot := near+out*0.33
				var back := far+out*0.42
				var inner := far-out*0.41
				var lean := out*(0.21+0.066*index)
				var rake := F*(-0.22+0.062*index)
				var tip := p+lean + U*(rise*high) + rake
				var lip := p+lean-out*0.36+U*(rise*high*0.82)+rake-F*0.21
				var claw := tip-F*(0.23+0.019*index)-U*rise*0.18
				var tail := tip+F*0.19-U*rise*0.25-out*0.20
				_quad(foot,back,tip,claw,IRON)
				_quad(inner,back,tip,tail,INK)
				_quad(heel,inner,tail,lip,SLATE)
				_tri(heel,foot,claw,INK)
				_tri(heel,lip,claw,VERDIGRIS if index%3 else SLATE)
				_tri(claw,lip,tip,BONE)
				_tri(tail,lip,tip,BRASS)
				var line := out*0.014
				_quad(claw+line,tip+line,tip.lerp(back,0.18)+line,claw.lerp(foot,0.18)+line,BRASS)
				var fire := FIRE if t < 0.165 else RUST
				_tri(heel-out*0.015,inner-out*0.020,tail-out*0.04,fire)
				_tri(heel-out*0.034,heel.lerp(inner,0.56)-out*0.040,tail-out*0.055,BONE if t < 0.13 else RUST)
				var seam := lip.lerp(heel,0.38)-F*0.10
				_tri(heel-F*0.016,claw-F*0.031,seam,BRASS)
				_tri(heel+out*0.22-F*0.03,claw-F*0.065,seam,FIRE)
			if spark > 0.0:
				_flick(p+out*0.37,U*(high+0.47)*spark+out*0.19,F*0.24*spark,RUST,LIGHT)
				_flick(p-out*0.33,U*high*0.65*spark-out*0.15,F*0.16*spark,FIRE,BONE)
			var v := F*(0.62 if i < 3 else -0.62) + U*(3.8+0.37*index)
			_chip(p-out*0.29,v-out*0.36,0.122,t,5.0+i*3.1)
			_chip(p+out*0.28,v*0.79+out*0.51,0.085,t-0.037,12.0+i)

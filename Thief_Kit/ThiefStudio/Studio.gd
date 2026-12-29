extends Node3D
## Standalone audition scene. The two files inside Thief/ are independent of this scene.
const MODEL = preload("res://Thief/Thief.tscn")
const RELAY = preload("res://Thief/VesselAttack.tscn")
const CLIPS = ["Idle","Walk","Run","RunBack","Strafe_L","Strafe_R","Jump","Fall","Land","Dash","Cast","Slash","Heavy","Equip","Awaken","Hit","Death"]
const GEAR = ["AncientDagger","TempleHook","TitansGrip","Sunstone","TempleChains","GodsEye","DivineFeather","BrokenCrown","FracturedHalo"]
const NAMES = ["Ancient Dagger","Temple Hook","Titan’s Grip","Sunstone","Temple Chains","God’s Eye","Divine Feather","Broken Crown","Fractured Halo"]
const ACCENT = Color("ff835e")
const PAPER = Color("fcf0d9")
const MUTED = Color("acc7ba")
const DEEP = Color("13201f")
const LIVE = "Run + attack"
class DummyAttack extends Node3D:
	var attack_range := 8.0
	var targets := 1

var player := CharacterBody3D.new()
var pivot := Node3D.new()
var foe := Node3D.new()
var cam := Camera3D.new()
var canvas := CanvasLayer.new()
var timer := Timer.new()
var adapter
var thief
var current := "Idle"
var selected: Array[String] = []
var controls := {}
var gear_buttons := {}
var reset_wait := 0.0
var yaw := -0.62
var pitch := 0.245
var spin := false
var paused := false
var tag: Label
var angle_button: Button
var pause_button: Button
var status: Label

func _ready() -> void:
	build_stage()
	player.name="Player"
	add_child(player)
	pivot.name="Pivot"
	player.add_child(pivot)
	var attack := DummyAttack.new()
	attack.name = "AutoAttack"
	player.add_child(attack)
	timer.name="Timer"
	timer.wait_time=0.86
	attack.add_child(timer)
	adapter=RELAY.instantiate()
	attack.add_child(adapter)
	foe.position=Vector3(0.15,0.19,-2.1)
	add_child(foe)
	foe.add_to_group("enemies")
	timer.timeout.connect(func(): adapter.fire([foe],1))
	add_child(canvas)
	ui()
	choose("Idle")
	camera_pose()

func light_at(pos: Vector3, colour: String, power: float, shadows: bool) -> void:
	var lamp := DirectionalLight3D.new()
	lamp.light_color=Color(colour)
	lamp.light_energy=power
	lamp.shadow_enabled=shadows
	add_child(lamp)
	lamp.position=pos
	lamp.look_at(Vector3.ZERO)

func disc(r: float, y: float, h: float, colour: String) -> void:
	var d := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.height=h
	cyl.top_radius=r
	cyl.bottom_radius=r
	cyl.radial_segments=32
	var mat := StandardMaterial3D.new()
	mat.albedo_color=Color(colour)
	mat.roughness=1.0
	cyl.material=mat
	d.mesh=cyl
	d.position.y=y-h*0.5
	add_child(d)

func build_stage() -> void:
	var world := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode=Environment.BG_COLOR
	e.background_color=Color("203632")
	e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color=Color("f1f2ff")
	e.ambient_light_energy=0.66
	world.environment=e
	add_child(world)
	add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=3.23
	cam.current=true
	light_at(Vector3(3,5,-4),"ffe1b5",1.34,true)
	light_at(Vector3(-3,2,3),"c7f8e1",0.88,false)
	disc(1.36,-0.055,0.13,"45534b")
	disc(1.30,-0.035,0.05,"bd9459")
	disc(1.27,-0.01,0.046,"838270")
	disc(1.18,-0.008,0.003,"99957a")
	disc(1.164,-0.004,0.005,"838270")

func camera_pose() -> void:
	var target := Vector3(0,0.99,0)
	cam.position=target+Vector3(sin(yaw)*cos(pitch),sin(pitch),-cos(yaw)*cos(pitch))*8.0
	cam.look_at(target)

func rect(x:int, y:int, w:int, h:int, c:Color) -> void:
	var box := ColorRect.new()
	box.mouse_filter=Control.MOUSE_FILTER_IGNORE
	box.color=c
	box.position=Vector2(x,y)
	box.size=Vector2(w,h)
	canvas.add_child(box)

func label(txt:String,x:int,y:int,fs:int,c:Color) -> Label:
	var l := Label.new()
	l.text=txt
	l.position=Vector2(x,y)
	l.add_theme_color_override("font_color",c)
	l.add_theme_font_size_override("font_size",fs)
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	canvas.add_child(l)
	return l

func style(c:Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color=c
	s.set_corner_radius_all(4)
	s.content_margin_left=13
	s.content_margin_right=12
	return s

func tint(b:Button,selected_now:bool) -> void:
	b.add_theme_stylebox_override("normal",style(ACCENT if selected_now else Color("203330")))
	b.add_theme_stylebox_override("hover",style(Color("ffc19c") if selected_now else Color("344c47")))
	b.add_theme_color_override("font_color",DEEP if selected_now else PAPER)
	b.add_theme_color_override("font_hover_color",DEEP if selected_now else PAPER)

func button(txt:String,x:int,y:int,w:int,h:int,fn:Callable) -> Button:
	var b := Button.new()
	b.text=txt
	b.focus_mode=Control.FOCUS_NONE
	b.alignment=HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size",16)
	b.position=Vector2(x,y)
	b.size=Vector2(w,h)
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	b.pressed.connect(fn)
	tint(b,false)
	canvas.add_child(b)
	return b

func ui() -> void:
	rect(0,0,250,800,DEEP)
	rect(1030,0,250,800,DEEP)
	rect(0,0,250,4,ACCENT)
	label("MOTION",26,24,17,ACCENT)
	for i in CLIPS.size():
		var key: String=CLIPS[i]
		controls[key]=button(key,24,65+36*i,202,31,choose.bind(key))
	controls[LIVE]=button(LIVE,24,704,202,45,choose.bind(LIVE))
	label("Live attack test",28,759,14,MUTED)
	label("CAPSULE SURVIVORS     /     01",286,25,15,MUTED)
	tag=label("THIEF",284,47,34,PAPER)
	status=label("",286,101,16,MUTED)
	label("RELICS",1054,24,17,ACCENT)
	label("MAIN HAND",1054,68,14,MUTED)
	label("SUPPORT",1054,259,14,MUTED)
	label("HEAD",1054,500,14,MUTED)
	for i in GEAR.size():
		var top := 99+i*47 if i<3 else (290+(i-3)*47 if i<7 else 531+(i-7)*47)
		gear_buttons[GEAR[i]]=button(NAMES[i],1053,top,204,39,toggle.bind(GEAR[i]))
	button("Clear relics",1053,690,204,42,clear_gear)
	label("Select again to remove",1057,747,14,MUTED)
	angle_button=button("Turntable",284,729,130,42,toggle_spin)
	pause_button=button("Pause",424,729,106,42,toggle_pause)
	button("Reset view",540,729,140,42,reset_camera)
	label("Drag to orbit     /     Scroll to zoom",704,740,16,MUTED)

func toggle_spin() -> void:
	spin=not spin
	tint(angle_button,spin)

func reset_camera() -> void:
	yaw=-0.62
	pitch=0.245
	cam.size=3.23
	spin=false
	tint(angle_button,false)
	camera_pose()

func toggle_pause() -> void:
	paused=not paused
	pause_button.text="Resume" if paused else "Pause"
	thief.process_mode=Node.PROCESS_MODE_DISABLED if paused else Node.PROCESS_MODE_INHERIT
	timer.paused=paused

func choose(key:String) -> void:
	if paused:
		toggle_pause()
	reset_wait=0.0
	var live := key==LIVE
	timer.stop()
	if not is_instance_valid(thief) or live!=(current==LIVE):
		if is_instance_valid(thief):
			pivot.remove_child(thief)
			thief.queue_free()
		thief=MODEL.instantiate()
		thief.follow_body=live
		pivot.add_child(thief)
		for item in selected:
			thief.equip(item,true,false)
		thief.ap.animation_finished.connect(finished)
	current=key
	if live:
		player.velocity=Vector3.FORWARD*4.8
		timer.start()
	else:
		thief.ap.stop()
		thief.ap.play(key)
		thief.ap.advance(0.0)
	for k in controls:
		tint(controls[k],key==k)
	tag.text="Thief    /    "+current
	info()

func info() -> void:
	if current==LIVE:
		status.text="Running with " + str(thief._attack_name()).to_lower() + "    /    Visual test"
	else:
		var a: Animation = thief.ap.get_animation(current)
		status.text="%.2f s    /    "%a.length + ("Loop" if a.loop_mode else "One shot, repeating")

func toggle(key:String) -> void:
	if key in selected:
		selected.erase(key)
		thief.equip(key,false,false)
	else:
		for group in [GEAR.slice(0,3),GEAR.slice(7,9)]:
			if key in group:
				for old in group:
					selected.erase(old)
		selected.append(key)
		thief.equip(key,true,false)
	update_buttons()

func clear_gear() -> void:
	for key in selected:
		thief.equip(key,false,false)
	selected.clear()
	update_buttons()

func update_buttons() -> void:
	for key in gear_buttons:
		tint(gear_buttons[key],key in selected)
	info()

func finished(_key: StringName) -> void:
	if current!=LIVE:
		reset_wait=0.64 if current=="Death" else 0.38

func _process(delta:float) -> void:
	if spin:
		yaw+=delta*0.86
		camera_pose()
	if paused:
		return
	if reset_wait>0:
		reset_wait-=delta
		if reset_wait<=0:
			thief.ap.stop()
			thief.ap.play(current)

func _unhandled_input(event:InputEvent) -> void:
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		spin=false
		tint(angle_button,false)
		yaw+=event.relative.x*0.009
		pitch=clampf(pitch+event.relative.y*0.006,-0.06,1.22)
		camera_pose()
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			cam.size=clampf(cam.size*(0.91 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1.1),1.45,5.2)
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_SPACE:
		toggle_pause()

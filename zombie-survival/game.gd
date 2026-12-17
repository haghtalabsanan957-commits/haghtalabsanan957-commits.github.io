extends Node3D

var player: CharacterBody3D
var cam: Camera3D
var hp := 100.0
var ammo := 12
var reserve := 72
var score := 0
var kills := 0
var wave := 1
var spawned := 0
var wave_size := 7
var spawn_clock := 1.0
var fire_clock := 0.0
var ended := false
var reloading := false
var move := Vector2.ZERO
var yaw := 0.0
var pitch := 0.0
var ui: CanvasLayer
var healthbar: ProgressBar
var stats: Label
var notice: Label
var zombies: Array[CharacterBody3D] = []
var rng := RandomNumberGenerator.new()

func _ready():
    rng.randomize()
    _world()
    _player()
    _hud()
    _message("بقا آغاز شد — موج اول!")

func _world():
    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    var sky := ProceduralSkyMaterial.new()
    sky.sky_top_color = Color(0.025,0.045,0.08)
    sky.sky_horizon_color = Color(0.24,0.18,0.14)
    env.sky.sky_material = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.42,0.43,0.46)
    env.ambient_light_energy = 0.65
    env.fog_enabled = true
    env.fog_light_color = Color(0.16,0.17,0.18)
    env.fog_density = 0.007
    world.environment = env
    add_child(world)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48,-32,0)
    sun.light_energy = 0.75
    sun.shadow_enabled = true
    add_child(sun)
    _block(Vector3(0,-0.4,0),Vector3(90,0.8,90),Color(0.18,0.19,0.18),true)
    # Ruined buildings frame a broad street and combat yard.
    for i in range(13):
        var side := -1.0 if i % 2 == 0 else 1.0
        var z := -36.0 + i * 6.0
        var x := side * rng.randf_range(14,21)
        var h := rng.randf_range(6,14)
        _block(Vector3(x,h/2,z),Vector3(rng.randf_range(6,10),h,rng.randf_range(6,10)),Color(0.22,0.22,0.21),true)
        for row in range(2,int(h/2.5)):
            _block(Vector3(x-side*5.05,row*2.0,z),Vector3(0.04,0.8,2.4),Color(0.045,0.06,0.07),false)
    for i in range(26):
        var x := rng.randf_range(-11,11)
        var z := rng.randf_range(-38,38)
        if abs(x)<3 and abs(z)<8: continue
        _block(Vector3(x,0.5,z),Vector3(rng.randf_range(0.5,2),1,rng.randf_range(0.5,2)),Color(0.25,0.20,0.16),true)
    for z in range(-36,37,12):
        for x in [-8.0,8.0]:
            _block(Vector3(x,3,float(z)),Vector3(0.12,6,0.12),Color(0.10,0.10,0.10),false)
            var lamp := OmniLight3D.new()
            lamp.position=Vector3(x,6,float(z))
            lamp.light_color=Color(1.0,0.52,0.25)
            lamp.light_energy=1.1
            lamp.omni_range=10
            add_child(lamp)
    for z in range(-40,41,8):
        _block(Vector3(0,0.02,float(z)),Vector3(0.16,0.025,3.0),Color(0.65,0.52,0.32),false)

func _block(pos:Vector3,size:Vector3,color:Color,solid:bool):
    var parent: Node3D
    if solid:
        parent=StaticBody3D.new()
    else:
        parent=Node3D.new()
    parent.position=pos
    var mesh:=BoxMesh.new()
    mesh.size=size
    var visual:=MeshInstance3D.new()
    visual.mesh=mesh
    var mat:=StandardMaterial3D.new()
    mat.albedo_color=color
    mat.roughness=0.92
    visual.material_override=mat
    parent.add_child(visual)
    if solid:
        var shape:=BoxShape3D.new()
        shape.size=size
        var col:=CollisionShape3D.new()
        col.shape=shape
        parent.add_child(col)
    add_child(parent)

func _player():
    player=CharacterBody3D.new()
    player.position=Vector3(0,0.1,14)
    var shape:=CapsuleShape3D.new()
    shape.radius=0.38
    shape.height=1.8
    var col:=CollisionShape3D.new()
    col.shape=shape
    col.position.y=0.9
    player.add_child(col)
    cam=Camera3D.new()
    cam.position.y=1.58
    cam.fov=78
    player.add_child(cam)
    cam.current=true
    var weapon:=MeshInstance3D.new()
    var gun:=BoxMesh.new()
    gun.size=Vector3(0.16,0.16,0.58)
    weapon.mesh=gun
    weapon.position=Vector3(0.28,-0.22,-0.48)
    var metal:=StandardMaterial3D.new()
    metal.albedo_color=Color(0.07,0.085,0.095)
    weapon.material_override=metal
    cam.add_child(weapon)
    add_child(player)

func _hud():
    ui=CanvasLayer.new()
    add_child(ui)
    var root:=Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ui.add_child(root)
    healthbar=ProgressBar.new()
    healthbar.position=Vector2(22,22)
    healthbar.size=Vector2(210,22)
    healthbar.max_value=100
    healthbar.value=100
    healthbar.show_percentage=false
    root.add_child(healthbar)
    stats=_label(root,"موج ۱  |  امتیاز ۰  |  کشتار ۰",Vector2(22,52),18)
    var ammo_label=_label(root,"۱۲ / ۷۲",Vector2(-165,24),22)
    ammo_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
    notice=_label(root,"",Vector2(0,90),24)
    notice.set_anchors_preset(Control.PRESET_CENTER_TOP)
    _button(root,"▲",Vector2(82,-190),Vector2(64,64),"up")
    _button(root,"▼",Vector2(82,-112),Vector2(64,64),"down")
    _button(root,"◀",Vector2(12,-150),Vector2(64,64),"left")
    _button(root,"▶",Vector2(152,-150),Vector2(64,64),"right")
    _button(root,"FIRE",Vector2(-116,-110),Vector2(94,82),"fire",true)
    _button(root,"RELOAD",Vector2(-112,-205),Vector2(90,52),"reload",true)
    _button(root,"HEAL",Vector2(-112,-270),Vector2(90,48),"heal",true)

func _label(root:Control,text:String,pos:Vector2,size:int)->Label:
    var l:=Label.new()
    l.text=text
    l.position=pos
    l.add_theme_font_size_override("font_size",size)
    l.add_theme_color_override("font_color",Color(0.95,0.92,0.84))
    root.add_child(l)
    return l

func _button(root:Control,text:String,pos:Vector2,size:Vector2,action:String,right:=false):
    var b:=Button.new()
    b.text=text
    b.size=size
    b.position=pos
    b.add_theme_font_size_override("font_size",17)
    b.modulate=Color(1,1,1,0.82)
    b.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT if right else Control.PRESET_BOTTOM_LEFT)
    root.add_child(b)
    if action in ["up","down","left","right"]:
        b.button_down.connect(func(): _move_button(action,true))
        b.button_up.connect(func(): _move_button(action,false))
    elif action=="fire":
        b.button_down.connect(_shoot)
    elif action=="reload":
        b.pressed.connect(_reload)
    elif action=="heal":
        b.pressed.connect(_heal)

func _move_button(which:String,on:bool):
    if which=="up": move.y=-1 if on else 0
    if which=="down": move.y=1 if on else 0
    if which=="left": move.x=-1 if on else 0
    if which=="right": move.x=1 if on else 0

func _input(event):
    if ended: return
    if event is InputEventScreenDrag and event.position.x > get_viewport().get_visible_rect().size.x*0.28:
        yaw-=event.relative.x*0.003
        pitch=clamp(pitch-event.relative.y*0.003,-1.2,1.1)
        player.rotation.y=yaw
        cam.rotation.x=pitch
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
        yaw-=event.relative.x*0.003
        pitch=clamp(pitch-event.relative.y*0.003,-1.2,1.1)
        player.rotation.y=yaw
        cam.rotation.x=pitch
    elif event is InputEventKey and event.pressed:
        if event.keycode==KEY_R: _reload()
        if event.keycode==KEY_SPACE: _shoot()

func _physics_process(delta):
    if ended: return
    var v:=move
    if Input.is_key_pressed(KEY_W): v.y=-1
    if Input.is_key_pressed(KEY_S): v.y=1
    if Input.is_key_pressed(KEY_A): v.x=-1
    if Input.is_key_pressed(KEY_D): v.x=1
    v=v.normalized()
    var dir=(player.global_transform.basis*Vector3(v.x,0,v.y)).normalized()
    player.velocity.x=dir.x*6.0
    player.velocity.z=dir.z*6.0
    if not player.is_on_floor(): player.velocity.y-=22*delta
    else: player.velocity.y=-0.1
    player.move_and_slide()

func _process(delta):
    if ended: return
    fire_clock=maxf(0,fire_clock-delta)
    for z in get_tree().get_nodes_in_group("zombies"):
        if is_instance_valid(z): _zombie_ai(z,delta)
    spawn_clock-=delta
    if spawned<wave_size and spawn_clock<=0:
        _spawn_zombie()
        spawned+=1
        spawn_clock=maxf(0.7,1.9-wave*0.06)
    if spawned>=wave_size and get_tree().get_nodes_in_group("zombies").is_empty():
        wave+=1
        wave_size=mini(7+wave*2,32)
        spawned=0
        spawn_clock=2
        _message("موج %d — دشمنان بیشتر و سریع‌تر!" % wave)
        _update_hud()

func _spawn_zombie():
    var z:=CharacterBody3D.new()
    z.add_to_group("zombies")
    z.set_meta("hp",100.0)
    z.set_meta("attack",0.0)
    var angle:=rng.randf_range(0,TAU)
    var dist:=rng.randf_range(22,34)
    z.position=Vector3(cos(angle)*dist,0.1,sin(angle)*dist)
    var shape:=CapsuleShape3D.new()
    shape.radius=0.4
    shape.height=1.8
    var col:=CollisionShape3D.new()
    col.shape=shape
    col.position.y=0.9
    z.add_child(col)
    var body:=MeshInstance3D.new()
    var capsule:=CapsuleMesh.new()
    capsule.radius=0.39
    capsule.height=1.25
    body.mesh=capsule
    body.position.y=0.82
    var skin:=StandardMaterial3D.new()
    skin.albedo_color=Color(0.25,0.39,0.24)
    body.material_override=skin
    z.add_child(body)
    var head:=MeshInstance3D.new()
    var sphere:=SphereMesh.new()
    sphere.radius=0.25
    sphere.height=0.5
    head.mesh=sphere
    head.position.y=1.62
    head.material_override=skin
    z.add_child(head)
    var eye:=MeshInstance3D.new()
    var eye_mesh:=SphereMesh.new()
    eye_mesh.radius=0.05
    eye.mesh=eye_mesh
    eye.position=Vector3(0.1,1.65,-0.21)
    var red:=StandardMaterial3D.new()
    red.albedo_color=Color(0.8,0.04,0.02)
    red.emission_enabled=true
    red.emission=Color(0.3,0.01,0)
    eye.material_override=red
    z.add_child(eye)
    z.set_meta("speed",minf(3.4,2.0+wave*0.09+rng.randf_range(-0.15,0.2)))
    add_child(z)

func _shoot():
    if ended or reloading or fire_clock>0: return
    if ammo<=0:
        _message("خشاب خالی است — بارگذاری کن")
        return
    ammo-=1
    fire_clock=0.22
    var from=cam.global_position
    var to=from-cam.global_transform.basis.z*90
    var query=PhysicsRayQueryParameters3D.create(from,to)
    query.exclude=[player.get_rid()]
    query.collision_mask=1
    var hit=get_world_3d().direct_space_state.intersect_ray(query)
    if not hit.is_empty():
        var target=hit.collider
        if target and target.is_in_group("zombies"):
            var hp=float(target.get_meta("hp"))-38
            target.set_meta("hp",hp)
            if hp<=0:
                target.queue_free()
                kills+=1
                score+=100+wave*15
                if rng.randf()<0.12: hp=minf(100,hp+15)
    _update_hud()

func _reload():
    if reloading or ammo>=12 or reserve<=0: return
    reloading=true
    _message("در حال تعویض خشاب...")
    await get_tree().create_timer(1.2).timeout
    var n=mini(12-ammo,reserve)
    ammo+=n
    reserve-=n
    reloading=false
    _update_hud()

func _heal():
    if hp>=100: _message("سلامتی کامل است")
    elif score>=250:
        score-=250
        hp=minf(100,hp+35)
        _message("کیت درمانی استفاده شد")
    else: _message("درمان به ۲۵۰ امتیاز نیاز دارد")
    _update_hud()

func _update_hud():
    healthbar.value=hp
    stats.text="موج %d  |  امتیاز %d  |  کشتار %d  |  مهمات %d/%d" % [wave,score,kills,ammo,reserve]

func _message(text:String):
    if not is_instance_valid(notice): return
    notice.text=text
    notice.modulate.a=1
    await get_tree().create_timer(2.4).timeout
    if is_instance_valid(notice): notice.modulate.a=0

func _game_over():
    ended=true
    var panel:=ColorRect.new()
    panel.color=Color(0.01,0.015,0.02,0.9)
    panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ui.add_child(panel)
    var label:=Label.new()
    label.text="پایان بقا\nامتیاز %d — کشتار %d" % [score,kills]
    label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
    label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    label.add_theme_font_size_override("font_size",32)
    panel.add_child(label)
    var again:=Button.new()
    again.text="شروع دوباره"
    again.set_anchors_preset(Control.PRESET_CENTER)
    again.position=Vector2(-90,90)
    again.size=Vector2(180,56)
    panel.add_child(again)
    again.pressed.connect(func(): get_tree().reload_current_scene())

func _zombie_ai(z:CharacterBody3D,delta:float):
    var d=player.global_position-z.global_position
    d.y=0
    var distance=d.length()
    var timer=float(z.get_meta("attack"))-delta
    if distance>1.35:
        var dir=d.normalized()
        z.velocity.x=dir.x*float(z.get_meta("speed"))
        z.velocity.z=dir.z*float(z.get_meta("speed"))
        z.look_at(Vector3(player.global_position.x,z.global_position.y,player.global_position.z),Vector3.UP)
    else:
        z.velocity.x=move_toward(z.velocity.x,0,10*delta)
        z.velocity.z=move_toward(z.velocity.z,0,10*delta)
        if timer<=0:
            hp=maxf(0,hp-9)
            timer=0.9
            _update_hud()
            if hp<=0: _game_over()
    z.set_meta("attack",timer)
    if not z.is_on_floor(): z.velocity.y-=20*delta
    else: z.velocity.y=-0.1
    z.move_and_slide()

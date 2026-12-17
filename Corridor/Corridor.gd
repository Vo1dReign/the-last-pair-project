extends Node3D

@onready var player: CharacterBody3D = $Player
@onready var eye: Camera3D = $Player/Eye

var retro_enabled := true

func _ready() -> void:
    var env: Environment = $WorldEnvironment.environment
    for x in range(2, 76, 4):
        var light := OmniLight3D.new()
        light.position = Vector3(x, 3.75, 0)
        light.omni_range = 5.4
        light.light_energy = 0.68
        light.shadow_enabled = true
        light.light_color = Color(1, 0.90, 0.78)
        add_child(light)
    barrier(Vector3(38,-0.12,0),Vector3(76,0.24,6.36))
    for pos in [Vector2(17.5,-2.95),Vector2(46.4,2.95),Vector2(72.8,-2.95)]:
        barrier(Vector3(pos.x,1.50,pos.y),Vector3(0.89,0.96,0.28))
    for pos in [Vector2(11.3,2.95),Vector2(40.1,-2.95),Vector2(58.9,2.95)]:
        barrier(Vector3(pos.x,0.76,pos.y),Vector3(0.30,0.67,0.26))
    for pos in [Vector2(8.1,-2.78),Vector2(67.7,2.78)]:
        barrier(Vector3(pos.x,0.77,pos.y),Vector3(0.46,1.54,0.55))
        var diode := OmniLight3D.new()
        diode.position = Vector3(pos.x,0.95,pos.y-signf(pos.y)*0.27)
        diode.omni_range = 0.52
        diode.light_energy = 0.12
        diode.light_color = Color(0.57,0.9,0.80)
        add_child(diode)
    for x in [9.5,28.5,47.5,66.5]:
        var probe := ReflectionProbe.new()
        probe.position = Vector3(x,1.65,0)
        probe.size = Vector3(20,4.6,8.8)
        probe.box_projection = true
        probe.interior = true
        probe.intensity = 1.08
        add_child(probe)
    for part in $Architecture.find_children("*", "MeshInstance3D", true, false):
        for surface in part.mesh.get_surface_count():
            var material = part.mesh.surface_get_material(surface)
            if material is StandardMaterial3D and material.resource_name.begins_with("Porcelain - diagonal"):
                material.roughness = 0.31
                material.metallic_specular = 0.84
        var solid := false
        for prefix in ["Hall wall","Partition","Door leaf","Glass","Vestibule cheek","Vestibule back","End wall","End parapet","Facade pier","Parapet","Wall pilaster","Lobby crosswall","Portal jamb","Lift surround","Cab leaf","Room finish","Stair landing","Stair return","Flight tread","Stair centre curb","Stair back plinth"]:
            if str(part.name).begins_with(prefix):
                solid = true
                break
        if solid:
            part.create_trimesh_collision()
    for pos in [Vector3(25.5,3.6,-7),Vector3(25.5,3.55,-9.3),Vector3(9.5,3.57,-9),Vector3(7,3.57,4.35),Vector3(29.5,3.57,4.35),Vector3(65.5,3.57,4.35)]:
        var fill := OmniLight3D.new()
        fill.position = pos
        fill.omni_range = 6.5
        fill.light_energy = 0.48
        add_child(fill)
    plaques([2.5,2.5,11,7,5,10,3,9,9,8,9], ["WC","WC","431","432","Лифты","433","","434","435","436","437"], -1)
    plaques([4,4,2,12,5,5,10,8,3,10,5,8], ["438","","439","440","441","","442","443","444","445","","446"], 1)
    set_retro(true)
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    if "--preview" in OS.get_cmdline_user_args():
        player.position = Vector3(17.6,0.87,0.64)
        player.rotation.y = -1.39
        eye.rotation.x = -0.07
        var err := OK
        for enabled in [false,true]:
            set_retro(enabled)
            err = await capture("Night - retro" if enabled else "Night - native")
            if err != OK:
                break
        if err == OK:
            set_retro(false)
            env.ssr_enabled = false
            for child in get_children():
                if child is ReflectionProbe:
                    child.visible = false
            err = await capture("Night - reflection control")
            env.ssr_enabled = true
            for child in get_children():
                if child is ReflectionProbe:
                    child.visible = true
        if err == OK:
            player.position = Vector3(8.25,0.87,-0.30)
            player.rotation.y = 0.43
            eye.rotation.x = -0.08
            err = await capture("Night - cooler")
        if err == OK:
            player.position = Vector3(27.0,0.87,-4.3)
            player.rotation.y = 0.04
            eye.rotation.x = -0.07
            err = await capture("Night - lift glass")
        get_tree().quit(err)

func set_retro(enabled: bool) -> void:
    retro_enabled = enabled
    $Tape.visible = enabled

func capture(title: String) -> int:
    await get_tree().create_timer(1.1).timeout
    await RenderingServer.frame_post_draw
    var path := ProjectSettings.globalize_path("res://../%s.png" % title)
    return get_viewport().get_texture().get_image().save_png(path)

func plaques(widths: Array, names: Array, side: int) -> void:
    var start := 0.0
    var offsets := [0,0.36,3.2,2.38,0,3.75,-0.48,-3.32,3.28,0,-0.9] if side == -1 else [-0.92,0,0,4.83,0,0,-3.82,2.87,0.44,3.73,0,-2.82]
    for i in widths.size():
        if names[i] != "":
            var label := Label3D.new()
            label.text = names[i]
            label.font_size = 84
            label.pixel_size = 0.0015
            label.modulate = Color(0.95,0.93,0.87)
            label.outline_size = 0
            label.position = Vector3(start + widths[i]*0.5 + offsets[i],2.52,side*3.09)
            if names[i] == "Лифты" or "лестница" in str(names[i]):
                label.position.y = 3.84
            label.rotation.y = PI if side == 1 else 0.0
            var plate := MeshInstance3D.new()
            var plate_mesh := BoxMesh.new()
            plate_mesh.size = Vector3(0.48,0.205,0.022)
            var enamel := StandardMaterial3D.new()
            enamel.albedo_color = Color(0.16,0.20,0.22)
            enamel.roughness = 0.48
            plate_mesh.material = enamel
            plate.mesh = plate_mesh
            plate.position = label.position
            plate.position.z -= side*0.013
            label.position.z -= side*0.029
            add_child(plate)
            add_child(label)
        start += widths[i]

func barrier(center: Vector3, size: Vector3) -> void:
    var body := StaticBody3D.new()
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.position = center
    body.add_child(collision)
    add_child(body)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.keycode == KEY_F7 and event.pressed and not event.echo:
        set_retro(not retro_enabled)
        get_viewport().set_input_as_handled()
        return
    if event.is_action_pressed("ui_cancel"):
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    if event is InputEventMouseButton and event.pressed:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        player.rotate_y(-event.relative.x * 0.002)
        eye.rotation.x = clampf(eye.rotation.x-event.relative.y*0.002,-1.45,1.45)

func _physics_process(delta: float) -> void:
    var axis := Input.get_vector("ui_left","ui_right","ui_up","ui_down")
    axis += Vector2(int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)),int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W)))
    var move := player.transform.basis * Vector3(axis.x,0,axis.y).limit_length(1)
    player.velocity.x = move.x * 4.2
    player.velocity.z = move.z * 4.2
    player.velocity.y -= 18.0 * delta
    player.move_and_slide()

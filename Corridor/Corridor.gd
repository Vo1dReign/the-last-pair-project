extends Node3D

@onready var player: CharacterBody3D = $Player
@onready var eye: Camera3D = $Player/Eye

func _ready() -> void:
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.32, 0.34, 0.35)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.94, 0.95, 1)
    env.ambient_light_energy = 0.56
    $WorldEnvironment.environment = env
    for x in range(2, 64, 4):
        var light := OmniLight3D.new()
        light.position = Vector3(x, 3.03, 0)
        light.omni_range = 5.4
        light.light_energy = 0.86
        light.light_color = Color(1, 0.95, 0.86)
        add_child(light)
    barrier(Vector3(32,-0.12,0),Vector3(64,0.24,4.96))
    for part in $Architecture.find_children("*", "MeshInstance3D", true, false):
        var solid := false
        for prefix in ["Hall wall","Partition","Door leaf","Glass","Vestibule cheek","Vestibule back","End wall","End parapet","Facade pier","Parapet","Wall pilaster","Lobby crosswall","Portal jamb","Lift surround","Cab leaf","Room finish","Stair landing","Stair return","Flight tread","Stair centre curb","Stair back plinth"]:
            if str(part.name).begins_with(prefix):
                solid = true
                break
        if solid:
            part.create_trimesh_collision()
    for pos in [Vector3(21.5,2.88,-4.5),Vector3(21.5,2.83,-6.8),Vector3(9.5,2.85,-6.5),Vector3(7,2.85,3.65),Vector3(25.5,2.85,3.65),Vector3(55.5,2.85,3.65)]:
        var fill := OmniLight3D.new()
        fill.position = pos
        fill.omni_range = 6.5
        fill.light_energy = 0.82
        add_child(fill)
    plaques([2.5,2.5,9,5,5,8,3,7,7,8,7], ["WC","WC","Компьютерный","Преподавательская","Лифты","Компьютерный","admin","Компьютерный","Компьютерный","Лекционная","Компьютерный"], -1)
    plaques([4,4,2,8,5,5,8,6,3,8,5,6], ["admin","Западная лестница","","Компьютерный","Преподавательская","Центральная лестница","Лекционная","Компьютерный","admin","Лекционная","Восточная лестница","Компьютерный"], 1)
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    if "--preview" in OS.get_cmdline_user_args():
        player.position = Vector3(22.65,0.87,-2.45)
        player.rotation.y = 0
        await get_tree().create_timer(0.7).timeout
        await RenderingServer.frame_post_draw
        var first := get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../Lift lobby display.png"))
        print('Preview result ', first)
        get_tree().quit(first)

func plaques(widths: Array, names: Array, side: int) -> void:
    var start := 0.0
    var offsets := [0,0.36,2.2,1.38,0,2.75,-0.48,-2.32,2.28,0,0.1] if side == -1 else [-0.92,0,0,2.83,0,0,-2.82,1.87,0.44,2.73,0,-1.82]
    for i in widths.size():
        if names[i] != "":
            var label := Label3D.new()
            label.text = names[i]
            label.font_size = 52
            label.pixel_size = 0.0015
            label.modulate = Color(0.16,0.14,0.11)
            label.outline_size = 0
            label.position = Vector3(start + widths[i]*0.5 + offsets[i],2.52,side*2.39)
            if names[i] == "Лифты" or "лестница" in str(names[i]):
                label.position.y = 3.12
            label.rotation.y = PI if side == 1 else 0.0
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







extends Node2D
# Common base: background, lighting, walls, player, interactables, "[E]" prompt, F1 debug.

const PlayerScript = preload("res://scripts/player.gd")
const NpcScript = preload("res://scripts/npc.gd")

var player
var world
var fx_layer
var prompt
var interacts = []
var walls = []
var locked = false
var leaving = false
var debug_on = false
var interact_radius = 110.0

func add_bg(path, pos):
    var s = Sprite.new()
    s.texture = Util.tex(path)
    s.centered = false
    s.position = pos
    s.z_index = -100
    add_child(s)

# Ambient (andhera) -- lights isko roshan karti hain
func setup_lighting(ambient):
    var cm = CanvasModulate.new()
    cm.color = ambient
    add_child(cm)

# YSort world (characters), fx layer (modulate se bachi hui cheezein), prompt
func setup_world():
    world = YSort.new()
    add_child(world)
    fx_layer = CanvasLayer.new()
    fx_layer.layer = 5
    add_child(fx_layer)
    prompt = Label.new()
    prompt.rect_size = Vector2(240, 30)
    prompt.align = Label.ALIGN_CENTER
    prompt.add_font_override("font", Util.font(20, 3))
    prompt.add_color_override("font_color", Color(1.0, 0.9, 0.6))
    prompt.visible = false
    fx_layer.add_child(prompt)

func add_wall(rect):
    walls.append(rect)
    var body = StaticBody2D.new()
    var cs = CollisionShape2D.new()
    var shp = RectangleShape2D.new()
    shp.extents = rect.size / 2.0
    cs.shape = shp
    body.position = rect.position + rect.size / 2.0
    body.add_child(cs)
    add_child(body)
    return body

# Sirf shadow-caster (collision nahi)
# mask = 1: sabhi lights ka shadow. mask = 2: sirf un lights ka jinka shadow_item_cull_mask 2 include kare
# (lamp jaisi light ko desk ka shadow na dikhe: lamp_light.shadow_item_cull_mask = 1)
func add_occluder(rect, mask = 1):
    var oc = Util.rect_occluder(rect, mask)
    add_child(oc)
    return oc

func add_light(pos, color, energy, radius, shadow = true):
    var l = Util.make_light(color, energy, radius, shadow)
    l.position = pos
    add_child(l)
    return l

func spawn_player(pos, outfit = ""):
    player = PlayerScript.new()
    player.outfit = outfit if outfit != "" else GameState.outfit
    player.position = pos
    world.add_child(player)
    var gl = Util.make_light(Color(1.0, 0.85, 0.65), 0.45, 230.0, false)
    gl.position = Vector2(0, -70)
    player.add_child(gl)

func spawn_npc(prefix, pos):
    var n = NpcScript.new()
    n.prefix = prefix
    n.position = pos
    world.add_child(n)
    return n

# cb = method ka naam (string)
func add_interact(id, pos, label, cb):
    interacts.append({"id": id, "pos": pos, "label": label, "cb": cb})

func leave(path):
    leaving = true
    locked = true
    GameState.goto(path)

func leave_white(path):
    leaving = true
    locked = true
    GameState.goto_white(path)

func leave_battle(path):
    leaving = true
    locked = true
    GameState.goto_battle(path)

func unlock():
    if not leaving:
        locked = false

func debug_text(_p):
    return ""

func _process(_delta):
    if player == null:
        return
    player.can_move = not locked
    var best = -1
    var bd = interact_radius
    var ready_for_input = (not locked) and (not Dialog.busy) and (OS.get_ticks_msec() - Dialog.last_close_msec > 250)
    if ready_for_input:
        for i in range(interacts.size()):
            var dd = player.position.distance_to(interacts[i]["pos"])
            if dd < bd:
                bd = dd
                best = i
    if best >= 0:
        prompt.visible = true
        prompt.text = "[E] " + str(interacts[best]["label"])
        prompt.rect_position = player.position + Vector2(-120.0, -200.0)
        if Input.is_action_just_pressed("interact"):
            Music.sfx("interact", -4.0)
            _run(best)
    else:
        prompt.visible = false
    if debug_on:
        update()

func _run(i):
    locked = true
    prompt.visible = false
    var r = call(interacts[i]["cb"])
    if r is GDScriptFunctionState:
        yield(r, "completed")
    unlock()

func _unhandled_input(event):
    if event is InputEventKey and event.pressed and not event.echo and event.scancode == KEY_F1:
        debug_on = not debug_on
        update()
    if debug_on and event is InputEventMouseButton and event.pressed:
        var p = get_global_mouse_position()
        print("click: ", p, "  ", debug_text(p))

func _draw():
    if not debug_on:
        return
    for r in walls:
        draw_rect(r, Color(1, 0, 0, 0.25))
    for it in interacts:
        draw_circle(it["pos"], 8.0, Color(1, 1, 0, 0.9))
        draw_arc(it["pos"], interact_radius, 0.0, TAU, 32, Color(1, 1, 0, 0.3), 1.0)
    if player != null:
        draw_circle(player.position, 4.0, Color(0, 1, 0, 1))
        draw_string(Util.font(16), player.position + Vector2(10, -150), str(player.position.round()), Color(0, 1, 0))

extends "res://scripts/level_base.gd"
# KOU KA GHAR: lohe ka gate khulta hai (animation) -> garden path -> main door ki ghanti
#   -> darwaza khulta hai (animation) -> Kou (bina shirt) -> baat -> Kou haath pakad ke andar le jaata hai -> end card
# Background: assets/bg/anime_gate.png.  Gate: gate_gap / gate_leaf_l / gate_leaf_r.png.  Darwaza: door_inside / door_leaf.png
# Saara text: scripts/story_text.gd

const ST = preload("res://scripts/story_text.gd")
const PetalScript = preload("res://scripts/petals.gd")
const SnapFx = preload("res://scripts/fx_snap.gd")
const EmojiScript = preload("res://scripts/emoji_pop.gd")

const SC = 0.85                       # characters ka size is scene mein
const GATE_POS = Vector2(554, 474)    # gate image ka top-left (screen)
const GATE_HALF = 96                  # left leaf ki chaudai (px); right leaf = 194 - 96
const DOOR_POS = Vector2(603, 129)    # main door ka top-left (screen)

var kou
var mini
var bar_top
var bar_bot
var gate_gap
var gate_l
var gate_r
var gate_block
var door_inside
var door_leaf
var emoji
var gate_open = false
var rung = false

# original image coords (2080x1136) -> is scene ki screen coords (zoomed crop)
func ap(x, y):
    return Vector2((x - 520.0) * 1.2308, (y - 480.0) * 1.2308)

func debug_text(p):
    return "orig image coords: (" + str(int(p.x / 1.2308 + 520.0)) + ", " + str(int(p.y / 1.2308 + 480.0)) + ")"

func _sprite(path, pos, z):
    var s = Sprite.new()
    s.texture = Util.tex(path)
    s.centered = false
    s.position = pos
    s.z_index = z
    add_child(s)
    return s

func _ready():
    WorldFx.set_saturation_instant(GameState.rang)
    Hud.show_hud(true)
    Music.play("anime", 2.5)
    add_bg("res://assets/bg/anime_gate.png", Vector2.ZERO)
    # gate + darwaza ke animated hisse (bg ke upar)
    gate_gap = _sprite("res://assets/bg/gate_gap.png", GATE_POS, -99)
    gate_l = _sprite("res://assets/bg/gate_leaf_l.png", GATE_POS, -98)
    gate_r = _sprite("res://assets/bg/gate_leaf_r.png", GATE_POS + Vector2(194, 0), -98)
    gate_r.offset = Vector2(-98, 0)                       # right leaf ka hinge uska daayan kinara
    door_inside = _sprite("res://assets/bg/door_inside.png", DOOR_POS, -99)
    door_leaf = _sprite("res://assets/bg/door_leaf.png", DOOR_POS, -98)
    setup_lighting(Color(0.86, 0.84, 0.98))
    setup_world()
    # chalne ki patti: footpath -> gate -> garden path -> darwaza
    add_wall(Rect2(-300, -300, 1900, 570))      # upar (darwaze ke saamne tak)
    add_wall(Rect2(-300, -300, 840, 780))       # garden: left
    add_wall(Rect2(760, -300, 700, 780))        # garden: right
    add_wall(Rect2(-300, 480, 860, 145))        # boundary wall + pillar (left)
    add_wall(Rect2(745, 480, 700, 145))         # boundary wall + pillar (right)
    add_wall(Rect2(-300, 600, 550, 300))        # footpath: left end
    add_wall(Rect2(1030, 600, 500, 300))        # footpath: right end
    add_wall(Rect2(-300, 668, 1900, 200))       # neeche (bars ke upar)
    gate_block = add_wall(Rect2(560, 545, 185, 80))   # band gate (khulne par hata dete hain)
    # lights
    add_light(ap(948, 775), Color(1.0, 0.82, 0.5), 1.1, 320.0, true)
    add_light(ap(1145, 775), Color(1.0, 0.82, 0.5), 1.1, 320.0, true)
    add_light(ap(850, 715), Color(1.0, 0.82, 0.5), 0.9, 260.0, false)
    add_light(ap(1280, 630), Color(1.0, 0.78, 0.45), 0.9, 420.0, false)
    add_light(ap(830, 590), Color(1.0, 0.78, 0.45), 0.8, 320.0, false)
    var pillar_l = ap(930, 860)
    add_occluder(Rect2(pillar_l.x, pillar_l.y, 56, 160))
    var pillar_r = ap(1125, 860)
    add_occluder(Rect2(pillar_r.x, pillar_r.y, 56, 160))
    # sakura
    var petals = PetalScript.new()
    petals.count = 130
    petals.wind = 70.0
    fx_layer.add_child(petals)
    # cinematic bars
    var cl = CanvasLayer.new()
    cl.layer = 50
    add_child(cl)
    bar_top = ColorRect.new()
    bar_top.color = Color(0, 0, 0, 1)
    bar_top.rect_size = Vector2(1280, 56)
    bar_top.rect_position = Vector2(0, -56)
    cl.add_child(bar_top)
    bar_bot = ColorRect.new()
    bar_bot.color = Color(0, 0, 0, 1)
    bar_bot.rect_size = Vector2(1280, 56)
    bar_bot.rect_position = Vector2(0, 720)
    cl.add_child(bar_bot)
    spawn_player(Vector2(650, 656))               # outfit: GameState.outfit (almira wala naya outfit)
    player.face("north")
    player.scale = Vector2(SC, SC)
    mini = spawn_npc("fire_mini", Vector2(570, 662))
    mini.scale = Vector2(SC, SC)
    mini.face("north")
    add_interact("bell", Vector2(712, 312), "Ghanti bajao", "_bell")
    locked = true
    _scene()

func _process(delta):
    ._process(delta)
    if mini != null and player != null:
        mini.follow(player.position + Vector2(-80, 6), delta)

func _scene():
    yield(get_tree().create_timer(0.7), "timeout")
    var tw = create_tween()
    tw.set_parallel(true)
    tw.tween_property(bar_top, "rect_position:y", 0.0, 0.9)
    tw.tween_property(bar_bot, "rect_position:y", 664.0, 0.9)
    yield(tw, "finished")
    yield(Dialog.run(ST.ANIME_ARRIVE), "completed")
    # lohe ka gate khulta hai
    yield(Dialog.narr(ST.GATE_OPEN[0][1]), "completed")
    yield(_open_gate(), "completed")
    yield(Dialog.say(ST.GATE_OPEN[1][0], ST.GATE_OPEN[1][1]), "completed")
    yield(Dialog.narr(ST.GATE_HINT), "completed")
    unlock()

func _open_gate():
    Music.sfx("gate", -3.0)
    var tw = create_tween()
    tw.set_parallel(true)
    tw.tween_property(gate_l, "scale:x", 0.16, 2.0)
    tw.tween_property(gate_r, "scale:x", 0.16, 2.0)
    yield(tw, "finished")
    gate_open = true
    if gate_block != null and is_instance_valid(gate_block):
        gate_block.queue_free()

# darwaze ke paas E: ghanti
func _bell():
    if rung or not gate_open:
        return
    rung = true
    var pt = create_tween()
    pt.tween_property(player, "position", Vector2(735, 322), 0.35)      # ghanti ke paas fix jagah
    yield(pt, "finished")
    player.face("north")
    Music.sfx("bell", -2.0)
    yield(Dialog.run(ST.BELL), "completed")
    yield(get_tree().create_timer(0.6), "timeout")
    # main door khulta hai
    Music.sfx("door", -3.0)
    var tw = create_tween()
    tw.tween_property(door_leaf, "scale:x", 0.12, 1.2)
    yield(tw, "finished")
    # Kou darwaze par (bina shirt, kandhe par towel)
    kou = spawn_npc("kou", ap(1054, 722))
    kou.scale = Vector2(SC, SC)
    kou.face("south")
    kou.modulate = Color(1, 1, 1, 0)
    var fin = create_tween()
    fin.tween_property(kou, "modulate:a", 1.0, 0.5)
    yield(fin, "finished")
    yield(kou.walk_to(Vector2(650, 328), 0.9), "completed")
    kou.face_toward(player.position)
    player.face("west")
    yield(Dialog.run(ST.KOU_OPENS), "completed")
    # shocked emoji
    emoji = EmojiScript.new()
    emoji.position = player.position + Vector2(0, -150)
    fx_layer.add_child(emoji)
    Music.sfx("pop", -2.0)
    yield(get_tree().create_timer(0.5), "timeout")
    yield(Dialog.run(ST.KOU_TALK_1), "completed")
    # Kou haath pakadta hai
    yield(Dialog.run(ST.KOU_GRAB), "completed")
    yield(kou.walk_to(player.position + Vector2(-44, 2), 0.5), "completed")
    var fx = SnapFx.new()
    fx.position = (kou.position + player.position) / 2.0 + Vector2(0, -60)
    fx_layer.add_child(fx)
    Music.sfx("sparkle", -4.0)
    yield(Dialog.run(ST.KOU_TALK_2), "completed")
    emoji.dismiss()
    # haath pakad ke andar
    player.walk_to(Vector2(657, 314), 1.2)
    yield(kou.walk_to(Vector2(657, 270), 1.2), "completed")
    yield(get_tree().create_timer(0.15), "timeout")
    player.face("north")
    var out = create_tween()
    out.set_parallel(true)
    out.tween_property(kou, "modulate:a", 0.0, 0.5)
    out.tween_property(player, "modulate:a", 0.0, 0.5)
    yield(out, "finished")
    Music.sfx("door", -3.0)
    var close = create_tween()
    close.tween_property(door_leaf, "scale:x", 1.0, 0.9)
    yield(close, "finished")
    yield(Dialog.run(ST.KOU_END), "completed")
    # title card
    var tl = CanvasLayer.new()
    tl.layer = 70
    add_child(tl)
    var card = Util.label(ST.ANIME_TITLE, Vector2(140, 300), 56, Color(1.0, 0.92, 0.96), 1000.0, 90.0)
    card.modulate = Color(1, 1, 1, 0)
    tl.add_child(card)
    var ct = create_tween()
    ct.tween_property(card, "modulate:a", 1.0, 1.0)
    ct.tween_interval(1.6)
    ct.tween_property(card, "modulate:a", 0.0, 0.8)
    yield(ct, "finished")
    GameState.change_dil(12.0)
    leave("res://scenes/house.tscn")

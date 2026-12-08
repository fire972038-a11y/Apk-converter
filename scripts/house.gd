extends "res://scripts/level_base.gd"
# KOU KA GHAR (ANDAR): Kou haath pakad ke andar laata hai -> "main nahakar aata hoon" -> Riya ghar dekhti hai
#   -> lakdi ka khamba (Kou ki height ke nishaan) -> Kou jacket pehankar aata hai -> dono bahar -> end_card
# Background: assets/bg/house_inside.png.  Saara text: scripts/story_text.gd (HOUSE_*, KOU_BACK)
# hp(x, y) = background image ke ORIGINAL coords (1366x768 wali) -> screen.  F1 dabake coords dekh sakte ho.

const SU = preload("res://scripts/sprite_util.gd")
const ST = preload("res://scripts/story_text.gd")
const EmojiScript = preload("res://scripts/emoji_pop.gd")

const S = 0.9375          # bg scale
const OFFX = 32.0         # bg ka left offset
const SC = 0.82           # characters ka size is scene mein

var kou
var mini
var pillar_seen = false
var kou_back = false
var emoji
var hinted = false
var idle_t = 0.0

func hp(x, y):
    return Vector2((x - 38.0) * S + OFFX, y * S)

func hr(x1, y1, x2, y2):
    var a = hp(x1, y1)
    var b = hp(x2, y2)
    return Rect2(a, b - a)

func debug_text(p):
    return "orig image coords: (" + str(int((p.x - OFFX) / S + 38.0)) + ", " + str(int(p.y / S)) + ")"

func _ready():
    WorldFx.set_saturation_instant(GameState.rang)
    Hud.show_hud(true)
    Music.play("morning", 2.0)
    interact_radius = 90.0
    add_bg("res://assets/bg/house_inside.png", Vector2.ZERO)
    setup_lighting(Color(0.78, 0.74, 0.80))
    setup_world()
    # collision (original image coords)
    add_wall(hr(-300, -300, 1700, 22))        # upar
    add_wall(hr(-300, 748, 1700, 900))        # neeche
    add_wall(hr(-300, -300, 62, 900))         # left
    add_wall(hr(1312, -300, 1700, 900))       # right
    add_wall(hr(62, 22, 256, 652))            # seedhiyan
    add_wall(hr(408, 22, 452, 535))           # corridor / kitchen ki deewar + alcove
    add_wall(hr(452, 22, 882, 318))           # kitchen counters
    add_wall(hr(452, 275, 516, 470))          # fridge
    add_wall(hr(645, 288, 732, 468))          # island (microwave, rice cooker)
    add_wall(hr(825, 345, 882, 472))          # dustbins
    add_wall(hr(882, 22, 928, 512))           # deewar + lakdi ka khamba
    add_wall(hr(882, 660, 928, 750))          # neeche ki deewar
    add_wall(hr(578, 455, 800, 698))          # dining table + kursiyan
    add_wall(hr(928, 22, 1312, 258))          # tatami ki cupboards
    add_wall(hr(1050, 683, 1192, 750))        # TV
    add_wall(hr(343, 640, 366, 750))          # genkan: left
    add_wall(hr(515, 645, 540, 750))          # genkan: right
    # shadow casters
    add_occluder(hr(645, 288, 732, 468))
    add_occluder(hr(578, 455, 800, 698))
    add_occluder(hr(452, 275, 516, 470))
    add_occluder(hr(825, 345, 882, 472))
    add_occluder(hr(882, 322, 928, 512))
    # lights (realtime)
    add_light(hp(640, 370), Color(1.0, 0.86, 0.62), 1.1, 560.0, true)       # kitchen ceiling
    add_light(hp(590, 138), Color(0.85, 0.92, 1.0), 0.9, 360.0, false)      # sink ki khidki
    add_light(hp(1120, 470), Color(1.0, 0.88, 0.65), 0.9, 520.0, true)      # tatami
    add_light(hp(330, 330), Color(1.0, 0.8, 0.55), 0.8, 380.0, false)       # corridor
    add_light(hp(440, 700), Color(1.0, 0.85, 0.6), 0.8, 260.0, false)       # genkan
    add_light(hp(150, 330), Color(1.0, 0.78, 0.5), 0.5, 300.0, false)       # seedhiyon ki patti
    # characters
    spawn_player(hp(452, 800))
    player.scale = Vector2(SC, SC)
    player.face("north")
    kou = spawn_npc("kou", hp(408, 800))
    kou.scale = Vector2(SC, SC)
    kou.face("north")
    mini = spawn_npc("fire_mini", hp(505, 804))
    mini.scale = Vector2(SC, SC)
    mini.face("north")
    # interactions
    add_interact("kitchen", hp(600, 338), "Kitchen dekho", "_kitchen")
    add_interact("fridge", hp(484, 500), "Fridge dekho", "_fridge")
    add_interact("island", hp(772, 395), "Shelf dekho", "_island")
    add_interact("table", hp(552, 570), "Dining table", "_table")
    add_interact("tatami", hp(1100, 470), "Tatami ka kamra", "_tatami")
    add_interact("stairs", hp(200, 705), "Seedhiyan", "_stairs")
    add_interact("pillar", hp(905, 556), "Lakdi ka khamba", "_pillar")
    add_interact("door", hp(440, 702), "Bahar ka darwaza", "_door")
    locked = true
    _scene()

func _process(delta):
    ._process(delta)
    if mini != null and player != null:
        mini.follow(player.position + Vector2(-70, 6), delta)
    if not locked and not Dialog.busy and not pillar_seen and not hinted:
        idle_t += delta
        if idle_t > 26.0:
            hinted = true
            _hint()

# actor (player ya NPC) ko original-coords ke points par chalao
func _walk_path(actor, pts, speed, delay = 0.0):
    yield(get_tree().create_timer(max(delay, 0.01)), "timeout")
    for p in pts:
        var target = hp(p.x, p.y)
        var d = actor.position.distance_to(target)
        yield(actor.walk_to(target, max(d / speed, 0.05)), "completed")

func _scene():
    yield(get_tree().create_timer(0.7), "timeout")
    # dono haath pakde hue darwaze se andar aate hain (Kou aage, Riya thodi peeche)
    Music.sfx("door", -4.0)
    kou.walk_to(hp(408, 735), 1.1)
    yield(player.walk_to(hp(452, 735), 1.1), "completed")
    player.face("north")
    yield(get_tree().create_timer(0.2), "timeout")
    var arr = ST.HOUSE_ARRIVE
    yield(Dialog.run(arr.slice(0, 0)), "completed")          # narration
    # Riya ke sar par shocked emoji ("Ye kya kar rahe ho?!")
    emoji = EmojiScript.new()
    emoji.position = player.position + Vector2(0, -130)
    fx_layer.add_child(emoji)
    Music.sfx("pop", -2.0)
    yield(get_tree().create_timer(0.4), "timeout")
    yield(Dialog.run(arr.slice(1, 4)), "completed")          # Riya / Kou / Riya / Kou
    emoji.dismiss()
    yield(Dialog.run(arr.slice(5, 5)), "completed")          # Kou ne haath chhoda...
    # Kou nahane jaata hai: genkan -> kitchen floor -> corridor -> upar
    var pts = [Vector2(408, 690), Vector2(440, 612), Vector2(330, 612), Vector2(330, 230)]
    yield(_walk_path(kou, pts, 300.0), "completed")
    var gone = create_tween()
    gone.tween_property(kou, "modulate:a", 0.0, 0.4)
    yield(gone, "finished")
    kou.queue_free()
    kou = null
    Music.sfx("shower", -6.0)
    yield(Dialog.run(ST.HOUSE_ALONE), "completed")
    unlock()

func _hint():
    locked = true
    yield(Dialog.run(ST.HOUSE_HINT), "completed")
    unlock()

func _kitchen():
    yield(Dialog.run(ST.HOUSE_KITCHEN), "completed")

func _fridge():
    yield(Dialog.run(ST.HOUSE_FRIDGE), "completed")

func _island():
    yield(Dialog.run(ST.HOUSE_ISLAND), "completed")

func _table():
    yield(Dialog.run(ST.HOUSE_TABLE), "completed")

func _tatami():
    yield(Dialog.run(ST.HOUSE_TATAMI), "completed")

func _stairs():
    yield(Dialog.run(ST.HOUSE_STAIRS), "completed")

func _door():
    yield(Dialog.run(ST.HOUSE_DOOR_WAIT), "completed")

# lakdi ka khamba (Kou ki height ke nishaan) -> Kou waapas aata hai
func _pillar():
    yield(Dialog.run(ST.HOUSE_PILLAR), "completed")
    if pillar_seen:
        return
    pillar_seen = true
    kou_back = true
    yield(_kou_returns(), "completed")

func _kou_returns():
    var k2 = spawn_npc("kou_jacket", hp(330, 230))      # nahane ke baad wala jacket outfit
    k2.scale = Vector2(SC, SC)
    k2.face("south")
    k2.modulate = Color(1, 1, 1, 0)
    var fin = create_tween()
    fin.tween_property(k2, "modulate:a", 1.0, 0.4)
    yield(fin, "finished")
    var to_riya = [Vector2(330, 612), Vector2(480, 614), Vector2(555, 640), Vector2(555, 722), Vector2(836, 722), Vector2(836, 590), Vector2(830, 562)]
    yield(_walk_path(k2, to_riya, 330.0), "completed")
    k2.face_toward(player.position)
    player.face("west")
    yield(Dialog.run(ST.KOU_BACK), "completed")
    yield(Dialog.run(ST.HOUSE_EXIT), "completed")
    # dono bahar: Kou aage, Riya peeche
    var out = [Vector2(850, 590), Vector2(850, 722), Vector2(555, 722), Vector2(555, 640), Vector2(480, 614), Vector2(440, 662), Vector2(440, 768)]
    _walk_path(player, out, 300.0, 0.5)
    yield(_walk_path(k2, out, 300.0), "completed")
    yield(get_tree().create_timer(1.0), "timeout")
    GameState.change_dil(8.0)
    GameState.flags["metro_phase"] = 1
    leave("res://scenes/metro.tscn")

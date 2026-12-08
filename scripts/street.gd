extends "res://scripts/level_base.gd"
# Ghar ke bahar: Riya apne ghar se nikalkar sadak par Kou ke ghar tak chalti hai.
# Background: assets/bg/street_kou.png (1280x720).  Gate par pahunchte hi anime.tscn shuru.
# Saara text: scripts/story_text.gd

const ST = preload("res://scripts/story_text.gd")
const PetalScript = preload("res://scripts/petals.gd")
const SX = 0.6338                     # original image (2080x1136) -> screen scale
const STREET_SCALE = 0.62             # Riya / chhota Fire ka size is scene mein (1.0 = poora)

var mini
var triggered = false

# original image coords -> screen coords
func sp(x, y):
    return Vector2(x * SX - 19.0, y * SX)

func debug_text(p):
    return "orig image coords: (" + str(int((p.x + 19.0) / SX)) + ", " + str(int(p.y / SX)) + ")"

func _ready():
    WorldFx.set_saturation_instant(GameState.rang)
    Hud.show_hud(true)
    Music.play("street")
    add_bg("res://assets/bg/street_kou.png", Vector2.ZERO)
    setup_lighting(Color(0.80, 0.82, 0.97))
    setup_world()
    # chalne ki patti: footpath + sadak ka kinara
    add_wall(Rect2(-300, -300, 1900, 912))
    add_wall(Rect2(-300, 0, 300, 800))
    add_wall(Rect2(1280, 0, 300, 800))
    add_wall(Rect2(-300, 722, 1900, 200))
    # shadow casters
    var p1 = sp(228, 520)
    add_occluder(Rect2(p1.x, p1.y, 8, 313))                 # street lamp pole
    var p2 = sp(930, 860)
    add_occluder(Rect2(p2.x, p2.y, 28, 95))                 # gate pillar
    var p3 = sp(1125, 860)
    add_occluder(Rect2(p3.x, p3.y, 28, 95))                 # gate pillar
    var p4 = sp(780, 918)
    add_occluder(Rect2(p4.x, p4.y, 89, 52))                 # name board
    # lights (realtime)
    add_light(sp(300, 525), Color(1.0, 0.85, 0.55), 1.2, 420.0, true)       # left street lamp
    add_light(sp(1690, 225), Color(1.0, 0.85, 0.55), 1.0, 380.0, false)     # right lamps
    add_light(sp(1850, 225), Color(1.0, 0.85, 0.55), 1.0, 380.0, false)
    add_light(sp(850, 715), Color(1.0, 0.8, 0.5), 0.9, 170.0, false)        # garden lamps
    add_light(sp(948, 775), Color(1.0, 0.8, 0.5), 0.9, 170.0, false)
    add_light(sp(1145, 775), Color(1.0, 0.8, 0.5), 0.9, 170.0, false)
    add_light(sp(850, 335), Color(1.0, 0.78, 0.45), 0.7, 260.0, false)      # lit windows
    add_light(sp(1245, 430), Color(1.0, 0.78, 0.45), 0.7, 220.0, false)
    add_light(sp(1280, 630), Color(1.0, 0.78, 0.45), 0.8, 300.0, false)
    # sakura petals
    var petals = PetalScript.new()
    petals.count = 60
    fx_layer.add_child(petals)
    spawn_player(sp(110, 1035))
    player.face("east")
    player.scale = Vector2(STREET_SCALE, STREET_SCALE)      # wide shot: ghar ke hisaab se chhoti
    player.speed = 118.0
    mini = spawn_npc("fire_mini", player.position + Vector2(80, -10))
    mini.scale = Vector2(STREET_SCALE, STREET_SCALE)
    mini.face("west")
    add_interact("lamp", sp(260, 1030), "Street lamp dekho", "_lamp")
    add_interact("bike", sp(480, 1030), "Cycle dekho", "_bike")
    add_interact("tree", sp(580, 1030), "Sakura ka ped", "_tree")
    add_interact("sign", sp(850, 1030), "Naam-patti padho", "_sign")
    _intro()

func _intro():
    locked = true
    yield(get_tree().create_timer(0.9), "timeout")
    yield(Dialog.run(ST.STREET_INTRO), "completed")
    unlock()

func _process(delta):
    ._process(delta)
    if mini != null and player != null:
        var off = -70.0
        if player.position.x < 160.0:
            off = 70.0
        mini.follow(player.position + Vector2(off, 4), delta)
    if triggered or player == null or locked or Dialog.busy:
        return
    if player.position.x >= 615.0:
        triggered = true
        _arrive()

func _arrive():
    locked = true
    player.face("east")
    yield(Dialog.run(ST.STREET_GATE), "completed")
    leave("res://scenes/anime.tscn")

func _lamp():
    yield(Dialog.run(ST.STREET_LAMP), "completed")

func _bike():
    yield(Dialog.run(ST.STREET_BIKE), "completed")

func _tree():
    yield(Dialog.run(ST.STREET_TREE), "completed")

func _sign():
    yield(Dialog.run(ST.STREET_SIGN), "completed")

extends "res://scripts/room_base.gd"
# Act 0 (RAAT): kamra explore -> khidki par aag badhti hai -> SAFED FLASH -> Fire prakat
#   -> wish -> "Ao Haru Ride" ki duniya -> Fire ki chutki -> flash -> subah (room_morning.tscn)
# Saara text: scripts/story_text.gd

const FlameScript = preload("res://scripts/flame_glow.gd")
const SnapFx = preload("res://scripts/fx_snap.gd")
const ST = preload("res://scripts/story_text.gd")

var fire
var flame
var seen = {}
var flame_ready = false
var fire_done = false

func _ready():
    WorldFx.set_saturation_instant(GameState.rang)
    Hud.show_hud(true)
    Music.play("room")
    build_room(Color(0.20, 0.23, 0.40))
    # lights (realtime shadows)
    add_lamp_light(1.6, 520.0, true)                                      # desk lamp (lamp par hi)
    add_light(rc(700, 118), Color(0.55, 0.68, 1.0), 1.3, 640.0, true)    # moonlight
    add_light(rc(1000, 560), Color(0.4, 0.5, 0.9), 0.35, 520.0, false)   # soft fill
    spawn_player(rc(560, 470), "tara")                                    # shuru mein laal dress
    add_interact("diary", rc(480, 322), "Diary padho", "_diary")
    add_interact("clock", rc(480, 425), "Ghadi dekho", "_clock")
    add_interact("photos", rc(810, 268), "Photos dekho", "_photos")
    add_interact("guitar", rc(915, 334), "Guitar chhuo", "_guitar")
    add_interact("bag", rc(872, 650), "School bag", "_bag")
    add_interact("bed", rc(680, 560), "Bistar", "_bed")
    add_interact("window", rc(700, 176), "Khidki", "_window")
    add_interact("door", lp(905, 410), "Darwaza", "_door")
    _intro()

func _intro():
    locked = true
    yield(get_tree().create_timer(0.8), "timeout")
    yield(Dialog.run(ST.NIGHT_INTRO), "completed")
    unlock()

func _memory(id):
    seen[id] = true
    yield(_check_flame(), "completed")

func _check_flame():
    yield(get_tree(), "idle_frame")
    if flame_ready or seen.size() < 3:
        return
    flame_ready = true
    yield(get_tree().create_timer(0.6), "timeout")
    flame = FlameScript.new()
    flame.position = rc(700, 150)
    fx_layer.add_child(flame)
    flame.light = add_light(rc(700, 158), Color(1.0, 0.55, 0.2), 1.3, 400.0, true)
    Music.sfx("whoosh", -8.0)
    yield(Dialog.run(ST.FLAME_APPEARS), "completed")

func _diary():
    yield(Dialog.run(ST.DIARY), "completed")
    yield(_memory("diary"), "completed")

func _clock():
    yield(Dialog.run(ST.CLOCK), "completed")
    yield(_memory("clock"), "completed")

func _photos():
    yield(Dialog.run(ST.PHOTOS), "completed")
    yield(_memory("photos"), "completed")

func _guitar():
    yield(Dialog.run(ST.GUITAR), "completed")
    yield(_memory("guitar"), "completed")

func _bag():
    yield(Dialog.run(ST.BAG), "completed")

func _door():
    yield(Dialog.run(ST.DOOR_NIGHT), "completed")

func _bed():
    yield(Dialog.run(ST.BED), "completed")
    if not flame_ready:
        yield(Dialog.run(ST.BED_HINT), "completed")

func _window():
    if not flame_ready:
        yield(Dialog.run(ST.WINDOW_FIRST), "completed")
        return
    if fire_done:
        return
    fire_done = true
    yield(_fire_entry(), "completed")

func _fire_entry():
    player.face("north")
    yield(Dialog.run(ST.WINDOW_FLAME), "completed")
    # 1) aag animate hoti hai aur badhti hai
    Music.sfx("ignite", -4.0)
    flame.start_grow(2.6)
    yield(get_tree().create_timer(2.6), "timeout")
    # 2) achanak ANDHA KAR DENE WALI safed roshni
    Music.sfx("flash", -2.0)
    yield(WorldFx.flash_in(0.14), "completed")
    WorldFx.bloom_punch(1.8, 2.8)
    flame.vanish()
    Music.play("fire", 2.0)
    # 3) flash ke beech mein Fire prakat
    fire = spawn_npc("fire", rc(700, 300))
    fire.face("south")
    fire.modulate = Color(3.0, 3.0, 3.0, 1.0)
    var glow = create_tween()
    glow.tween_property(fire, "modulate", Color(1, 1, 1, 1), 2.2)
    yield(Util.shake(self, 7.0, 0.45), "completed")
    yield(get_tree().create_timer(0.5), "timeout")
    yield(WorldFx.flash_out(1.7), "completed")
    fire.face_toward(player.position)
    yield(Dialog.run(ST.FIRE_TALK), "completed")
    var c = yield(Dialog.choice("Riya", "Riya ki wish kya hai?", ST.WISH_OPTIONS), "completed")
    GameState.wish_text = ST.WISH_OPTIONS[c]
    yield(Dialog.run(ST.AFTER_WISH), "completed")
    # 4) chutki -> flash -> subah
    var fx = SnapFx.new()
    fx.position = fire.position + Vector2(34, -64)
    fx_layer.add_child(fx)
    Music.sfx("snap", -1.0)
    yield(get_tree().create_timer(0.45), "timeout")
    Music.sfx("flash", -3.0)
    leave_white("res://scenes/room_morning.tscn")

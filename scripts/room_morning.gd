extends "res://scripts/room_base.gd"
# Act 0 (SUBAH): Riya bistar mein sovi hui -> alarm -> uthti hai ("sapna tha?") -> chhota Fire udta hua aata hai
#   -> shocked emoji -> almira se outfit change -> darwaza -> street.tscn
# Saara text: scripts/story_text.gd

const SU = preload("res://scripts/sprite_util.gd")
const EmojiScript = preload("res://scripts/emoji_pop.gd")
const ST = preload("res://scripts/story_text.gd")

var mini
var sleeper
var blanket
var emoji
var outfit_done = false
var t = 0.0

func _ready():
    WorldFx.set_saturation_instant(GameState.rang)
    Hud.show_hud(true)
    build_room(Color(0.84, 0.82, 0.92))
    add_light(rc(700, 118), Color(1.0, 0.9, 0.72), 1.7, 780.0, true)     # subah ki dhoop (khidki)
    add_lamp_light(0.5, 380.0, false)                                       # desk lamp
    spawn_player(lp(390, 440), "tara")
    player.visible = false
    add_interact("wardrobe", rc(1056, 330), "Almira kholo", "_wardrobe")
    add_interact("door", lp(905, 410), "Darwaza", "_door")
    _sleep_setup()
    locked = true
    _wake()

# Bistar par soyi Riya: pyjama sprite ko 90 degree ghumaya + blanket (bg ka hi hissa upar se)
func _sleep_setup():
    sleeper = SU.make_sprite("tara")
    sleeper.animation = "south"
    sleeper.frame = 2
    sleeper.rotation_degrees = -90.0
    sleeper.position = lp(215, 588)
    sleeper.z_index = 5
    add_child(sleeper)
    blanket = Sprite.new()
    blanket.texture = Util.tex("res://assets/bg/room_day.png")
    blanket.centered = false
    blanket.region_enabled = true
    blanket.region_rect = Rect2(142, 478, 276, 217)
    blanket.position = lp(142, 478)
    blanket.z_index = 6
    add_child(blanket)

func _process(delta):
    ._process(delta)
    t += delta
    if blanket != null and is_instance_valid(blanket):
        blanket.position.y = OFF.y + 478.0 + sin(t * 1.6) * 1.2     # saans lena

func _wake():
    yield(get_tree().create_timer(1.4), "timeout")
    Music.sfx("alarm", -6.0)
    yield(Dialog.run(ST.ALARM), "completed")
    # uthti hai
    var tw = create_tween()
    tw.set_parallel(true)
    tw.tween_property(sleeper, "rotation_degrees", 0.0, 0.7)
    tw.tween_property(sleeper, "position", lp(390, 440), 0.7)
    tw.tween_property(blanket, "modulate:a", 0.0, 0.6)
    yield(tw, "finished")
    player.position = sleeper.position
    player.visible = true
    player.face("south")
    sleeper.queue_free()
    blanket.queue_free()
    Music.play("morning", 2.0)
    yield(get_tree().create_timer(0.4), "timeout")
    yield(Dialog.run(ST.WAKE), "completed")
    yield(_mini_fire(), "completed")
    unlock()

func _mini_fire():
    # chhota Fire khidki/darwaze ki taraf se udta hua aata hai
    mini = spawn_npc("fire_mini", Vector2(1420, 330))
    mini.face("west")
    Music.sfx("flutter", -5.0)
    yield(mini.fly_to(Vector2(760, 380), 1.9), "completed")
    mini.face_toward(player.position)
    yield(Dialog.run(ST.MINI_FIRE_1), "completed")
    # sar ke upar shocked emoji
    emoji = EmojiScript.new()
    emoji.position = player.position + Vector2(0, -190)
    fx_layer.add_child(emoji)
    Music.sfx("pop", -2.0)
    yield(get_tree().create_timer(0.5), "timeout")
    yield(Dialog.run(ST.MINI_FIRE_2), "completed")
    emoji.dismiss()

func _wardrobe():
    if outfit_done:
        yield(Dialog.run(ST.WARDROBE_DONE), "completed")
        return
    yield(Dialog.run(ST.WARDROBE_OPEN), "completed")
    Music.sfx("chime", -3.0)
    Music.sfx("sparkle", -6.0)
    yield(WorldFx.flash_in(0.12), "completed")
    player.set_outfit("tara_futaba")   # <- almira se naya outfit (sprite: tara_futaba_*.png)
    player.face("south")
    yield(get_tree().create_timer(0.25), "timeout")
    yield(WorldFx.flash_out(0.8), "completed")
    outfit_done = true
    yield(Dialog.run(ST.WARDROBE_CHANGED), "completed")

func _door():
    if not outfit_done:
        yield(Dialog.run(ST.DOOR_LOCKED), "completed")
        return
    yield(Dialog.run(ST.DOOR_OPEN), "completed")
    Music.sfx("door", -3.0)
    leave("res://scenes/street.tscn")

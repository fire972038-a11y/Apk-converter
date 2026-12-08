extends "res://scripts/level_base.gd"
# Lantern Festival: wish likho, lantern udao, Fire ka pehla sawaal.

var fire
var wished = false

func _ready():
    WorldFx.set_saturation_instant(GameState.rang)
    Hud.show_hud(true)
    Music.play("lantern")
    add_bg("res://assets/bg/lantern_night.png", Vector2.ZERO)
    setup_lighting(Color(0.60, 0.60, 0.86))
    setup_world()
    add_wall(Rect2(-100, -100, 1500, 640))
    add_wall(Rect2(-100, 0, 100, 800))
    add_wall(Rect2(1280, 0, 100, 800))
    add_wall(Rect2(-100, 708, 1500, 100))
    add_occluder(Rect2(560, 470, 160, 50))      # stall
    add_light(Vector2(640, 525), Color(1.0, 0.72, 0.4), 1.2, 440.0, true)     # stall lamp
    add_light(Vector2(240, 88), Color(0.6, 0.7, 1.0), 0.6, 900.0, false)      # moon
    add_light(Vector2(1000, 120), Color(1.0, 0.6, 0.3), 0.7, 520.0, false)    # sky lanterns
    spawn_player(Vector2(300, 620))
    fire = spawn_npc("fire_mini", Vector2(900, 600))
    fire.face("west")
    add_interact("stall", Vector2(640, 600), "Lantern lo", "_stall")
    add_interact("fire", Vector2(900, 600), "Chhote Fire se baat karo", "_fire_talk")
    _intro()

func _intro():
    locked = true
    yield(get_tree().create_timer(0.8), "timeout")
    yield(Dialog.narr("Lantern Festival. Nadi ke upar hazaaron roshniyaan, aur sab kuch dheema."), "completed")
    yield(Dialog.say("Chhota Fire", "Yahan har koi ek wish likhta hai. Stall se lantern lo, aur apni wish likho."), "completed")
    yield(Dialog.say("Chhota Fire", "Dhyan rahe: jo likhogi, wo yaad rahegi. Sach likhna."), "completed")
    unlock()

func _fire_talk():
    fire.face_toward(player.position)
    if wished:
        yield(Dialog.say("Chhota Fire", "Wish toh ud gayi. Ab hum bas dekhte hain."), "completed")
    else:
        yield(Dialog.say("Chhota Fire", "Stall wahan hai, beech mein. Lantern lo, wish likho."), "completed")

func _stall():
    if wished:
        yield(Dialog.narr("Ek hi wish. Baaki lantern doosron ke liye."), "completed")
        return
    wished = true
    yield(Dialog.narr("Stall wala chup-chaap ek chhota sa lantern aur kalam thama deta hai."), "completed")
    var text = yield(Dialog.ask_text("Apni wish likho (ek chhoti si line):", "kuch achha ho"), "completed")
    GameState.wish_text = text
    yield(Dialog.narr("Tum lantern ko haath mein uthaati ho. Woh halka sa garam hai."), "completed")
    Music.sfx("wish", -4.0)
    _launch(text)
    yield(get_tree().create_timer(1.5), "timeout")
    GameState.fade_rang(0.15)
    GameState.change_dil(25.0)
    yield(get_tree().create_timer(1.5), "timeout")
    yield(Dialog.narr("Lantern upar uthta hai. Aur duniya ka rang thoda feeka ho jaata hai."), "completed")
    yield(fire.walk_to(player.position + Vector2(100, 0), 1.6), "completed")
    fire.face_toward(player.position)
    yield(Dialog.say("Chhota Fire", "Wish ud gayi. Ab ek sawaal, sach-sach batana."), "completed")
    var c = yield(Dialog.choice("Chhota Fire", "Maan lo yeh wish poori ho gayi. Uske baad tum kya karogi?", [
        "Phir sab pehle jaisa theek ho jaayega.",
        "Pata nahi... shayad kuch aur maangungi.",
        "Shayad tab bhi kuch kami rahegi. Main use sambhaalna seekhungi."]), "completed")
    if c == 0:
        GameState.intezaar += 5.0
        yield(Dialog.say("Chhota Fire", "Zyaadatar log yahi sochte hain. Dekhte hain."), "completed")
    elif c == 1:
        GameState.intezaar += 2.0
        yield(Dialog.say("Chhota Fire", "Imaandaar jawab. Mujhe pasand aaya."), "completed")
    else:
        GameState.add_sukoon(2)
        yield(Dialog.say("Chhota Fire", "Hmm. Yeh jawab main yaad rakhunga."), "completed")
    yield(Dialog.say("Chhota Fire", "Ek baat dekhi? Wish udi, aur tumhari duniya ka rang thoda halka hua."), "completed")
    yield(Dialog.say("Riya", "Haan... kyun?"), "completed")
    yield(Dialog.say("Chhota Fire", "Agle hisse mein pata chalega. Chalo."), "completed")
    leave("res://scenes/end_card.tscn")

func _launch(text):
    # visual fx layer mein (full-bright), light main canvas mein
    var l = Node2D.new()
    l.position = Vector2(640, 540)
    var glow = Polygon2D.new()
    glow.polygon = PoolVector2Array([Vector2(-36, -42), Vector2(36, -42), Vector2(28, 38), Vector2(-28, 38)])
    glow.color = Color(1.0, 0.6, 0.2, 0.25)
    l.add_child(glow)
    var body = Polygon2D.new()
    body.polygon = PoolVector2Array([Vector2(-16, -24), Vector2(16, -24), Vector2(12, 22), Vector2(-12, 22)])
    body.color = Color(1.0, 0.72, 0.3)
    l.add_child(body)
    var lbl = Util.label(text, Vector2(-80, 30), 14, Color(1, 1, 1), 160.0, 60.0)
    l.add_child(lbl)
    fx_layer.add_child(l)
    var ll = add_light(Vector2(640, 540), Color(1.0, 0.7, 0.35), 1.3, 300.0, false)
    var tw = create_tween()
    tw.set_parallel(true)
    tw.tween_property(l, "position:y", -140.0, 11.0).set_ease(Tween.EASE_IN)
    tw.tween_property(l, "position:x", 720.0, 11.0)
    tw.tween_property(ll, "position:y", -140.0, 11.0).set_ease(Tween.EASE_IN)
    tw.tween_property(ll, "position:x", 720.0, 11.0)
    tw.tween_property(lbl, "modulate:a", 0.0, 6.0)

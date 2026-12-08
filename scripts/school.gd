extends "res://scripts/level_base.gd"
# Anime ki duniya ka school: notice board, cycle (Cycle Ride), Fire.
# Flow: ride -> barsaat (rain) scene -> lantern festival

const ST = preload("res://scripts/story_text.gd")

var fire

func _ready():
    WorldFx.set_saturation_instant(GameState.rang)
    Hud.show_hud(true)
    Music.play("school")
    add_bg("res://assets/bg/school_night.png", Vector2.ZERO)
    setup_lighting(Color(0.62, 0.66, 0.92))
    setup_world()
    add_wall(Rect2(-100, -100, 1500, 426))
    add_wall(Rect2(-100, 0, 100, 800))
    add_wall(Rect2(1280, 0, 100, 800))
    add_wall(Rect2(-100, 708, 1500, 100))
    add_wall(Rect2(130, 500, 130, 90))      # notice board
    add_wall(Rect2(955, 525, 150, 60))      # cycle stand
    add_occluder(Rect2(130, 500, 130, 90))
    add_occluder(Rect2(955, 525, 150, 60))
    # lamp posts
    add_light(Vector2(480, 320), Color(1.0, 0.8, 0.5), 1.1, 320.0, true)
    add_light(Vector2(800, 320), Color(1.0, 0.8, 0.5), 1.1, 320.0, true)
    add_light(Vector2(440, 576), Color(1.0, 0.8, 0.5), 1.1, 320.0, true)
    add_light(Vector2(840, 576), Color(1.0, 0.8, 0.5), 1.1, 320.0, true)
    # window glow from the building
    add_light(Vector2(640, 250), Color(1.0, 0.75, 0.4), 0.8, 380.0, false)
    var start = Vector2(640, 650)
    if GameState.flags.get("from_ride", false):
        start = Vector2(1030, 655)
    spawn_player(start)
    fire = spawn_npc("fire_mini", Vector2(640, 470))
    fire.face("south")
    add_interact("board", Vector2(205, 620), "Notice board padho", "_board")
    add_interact("bike", Vector2(1030, 625), "Cycle lo", "_bike")
    add_interact("door", Vector2(640, 345), "Darwaza", "_door")
    add_interact("fire", Vector2(640, 500), "Chhote Fire se baat karo", "_fire_talk")
    if GameState.flags.get("rain_done", false):
        _after_rain()
    elif GameState.flags.get("cycle_done", false):
        _after_ride()
    elif not GameState.flags.get("school_intro", false):
        GameState.flags["school_intro"] = true
        _intro()

func _intro():
    locked = true
    yield(get_tree().create_timer(0.8), "timeout")
    yield(Dialog.run(ST.SCHOOL_INTRO), "completed")
    unlock()

func _board():
    yield(Dialog.narr("Board par ek purana poster: 'Lantern Festival, is Shukrawar.'"), "completed")
    yield(Dialog.narr("Uske neeche ek naam likha tha, par ab bas dhundhla nishaan bacha hai: 'K... o...'"), "completed")
    yield(Dialog.say("Chhota Fire", "Naam mit jaate hain. Par unki jagah bachi rehti hai."), "completed")

func _door():
    yield(Dialog.narr("Darwaza band hai. Sapnon ke school ka andar wala hissa abhi nahi khulta."), "completed")

func _bike():
    yield(Dialog.say("Riya", "Meri cycle... Kou ke saath roz isi se jaati thi."), "completed")
    yield(Dialog.say("Chhota Fire", "Toh chalo. Hawa lagni chahiye."), "completed")
    GameState.flags["from_ride"] = true
    leave("res://scenes/cycle_ride.tscn")

func _fire_talk():
    fire.face_toward(player.position)
    if GameState.flags.get("rain_done", false):
        yield(_lantern_offer(), "completed")
    elif GameState.flags.get("cycle_done", false):
        yield(_rain_offer(), "completed")
    else:
        yield(Dialog.say("Chhota Fire", "Cycle wali sadak mera favourite hai. Jao, cycle le lo."), "completed")
        yield(Dialog.say("Chhota Fire", "Taare batorna. Aur puddles se bachna, warna joote geele."), "completed")

func _after_ride():
    locked = true
    yield(get_tree().create_timer(0.8), "timeout")
    yield(Dialog.say("Chhota Fire", "Hawa ke saath cycle... kaisa laga?"), "completed")
    yield(Dialog.say("Riya", "Achha. Bahut dino baad kuch halka laga."), "completed")
    yield(_rain_offer(), "completed")
    unlock()

func _after_rain():
    locked = true
    yield(get_tree().create_timer(0.8), "timeout")
    yield(Dialog.say("Chhota Fire", "Ab chalo. Lantern Festival shuru hone wala hai."), "completed")
    yield(_lantern_offer(), "completed")
    unlock()

func _rain_offer():
    yield(Dialog.say("Chhota Fire", "Ek jagah aur hai. Wahan hamesha barsaat hoti hai."), "completed")
    var c = yield(Dialog.choice("Chhota Fire", "Chalein?", ["Haan, chalein.", "Thodi der aur yahin ruko."]), "completed")
    if c == 1:
        yield(Dialog.say("Chhota Fire", "Theek hai. Jab tayyar ho, mere paas aa jaana."), "completed")
        return
    Music.sfx("whoosh", -8.0)
    leave("res://scenes/rain.tscn")

func _lantern_offer():
    var c = yield(Dialog.choice("Chhota Fire", "Festival chalein?", ["Haan, chalein.", "Thodi der aur yahin ruko."]), "completed")
    if c == 1:
        yield(Dialog.say("Chhota Fire", "Theek hai. Jab tayyar ho, mere paas aa jaana."), "completed")
        return
    leave("res://scenes/lantern.tscn")

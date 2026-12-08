extends "res://scripts/level_base.gd"
# KOU KA GHAR (dobara): Riya daudti hui aati hai -> kitchen ke table par bag -> bahar -> runner (Kou, ulta, hard)
# Background / hp() coords house.gd jaise hi hain.

const SU = preload("res://scripts/sprite_util.gd")
const S = 0.9375
const OFFX = 32.0
const SC = 0.82

var kou
var bag
var has_bag = false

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
    Hud.show_hud(false)
    Music.play("morning", 1.5)
    interact_radius = 90.0
    add_bg("res://assets/bg/house_inside.png", Vector2.ZERO)
    setup_lighting(Color(0.78, 0.74, 0.80))
    setup_world()
    add_wall(hr(-300, -300, 1700, 22))
    add_wall(hr(-300, 748, 1700, 900))
    add_wall(hr(-300, -300, 62, 900))
    add_wall(hr(1312, -300, 1700, 900))
    add_wall(hr(62, 22, 256, 652))
    add_wall(hr(408, 22, 452, 535))
    add_wall(hr(452, 22, 882, 318))
    add_wall(hr(452, 275, 516, 470))
    add_wall(hr(645, 288, 732, 468))
    add_wall(hr(825, 345, 882, 472))
    add_wall(hr(882, 22, 928, 512))
    add_wall(hr(882, 660, 928, 750))
    add_wall(hr(578, 455, 800, 698))
    add_wall(hr(928, 22, 1312, 258))
    add_wall(hr(1050, 683, 1192, 750))
    add_wall(hr(343, 640, 366, 750))
    add_wall(hr(515, 645, 540, 750))
    add_occluder(hr(645, 288, 732, 468))
    add_occluder(hr(578, 455, 800, 698))
    add_occluder(hr(452, 275, 516, 470))
    add_occluder(hr(825, 345, 882, 472))
    add_light(hp(640, 370), Color(1.0, 0.86, 0.62), 1.1, 560.0, true)
    add_light(hp(590, 138), Color(0.85, 0.92, 1.0), 0.9, 360.0, false)
    add_light(hp(1120, 470), Color(1.0, 0.88, 0.65), 0.9, 520.0, true)
    add_light(hp(330, 330), Color(1.0, 0.8, 0.55), 0.8, 380.0, false)
    add_light(hp(440, 700), Color(1.0, 0.85, 0.6), 0.8, 260.0, false)
    # table par bag
    bag = Sprite.new()
    bag.texture = Util.tex("res://assets/runner/bag_table.png")
    bag.position = hp(690, 548)
    bag.scale = Vector2(1.25, 1.25)
    bag.z_index = -50
    add_child(bag)
    spawn_player(hp(452, 830), "tara_futaba")
    player.scale = Vector2(SC, SC)
    player.face("north")
    kou = spawn_npc("kou_jacket", hp(408, 850))
    kou.scale = Vector2(SC, SC)
    kou.face("north")
    add_interact("table", hp(552, 560), "Dining table", "_table")
    add_interact("pillar", hp(905, 556), "Lakdi ka khamba", "_pillar")
    add_interact("door", hp(440, 702), "Bahar ka darwaza", "_door")
    locked = true
    _scene()

func _scene():
    yield(get_tree().create_timer(0.8), "timeout")
    Music.sfx("door", -3.0)
    yield(player.walk_to(hp(452, 735), 0.9), "completed")
    player.face("north")
    yield(Dialog.narr("Riya daudti hui ghar mein ghusti hai. Saans phooli hui, baal bikhre hue."), "completed")
    yield(Dialog.say("Riya", "(haanf haanf) Bag... bag kahan hai?!"), "completed")
    Music.sfx("door", -6.0)
    kou.walk_to(hp(408, 735), 1.2)
    yield(get_tree().create_timer(1.3), "timeout")
    kou.face("north")
    yield(Dialog.say("Kou", "(haanf) T-tum... itni tez... daudti ho?!"), "completed")
    yield(Dialog.say("Riya", "Baatein baad mein! Kitchen mein dekho, dining table par hogi!"), "completed")
    unlock()

func _table():
    if has_bag:
        yield(Dialog.say("Riya", "Table ab khaali hai."), "completed")
        return
    yield(Dialog.narr("Dining table par ek jaana-pehchana bag rakha hai."), "completed")
    has_bag = true
    bag.visible = false
    Music.sfx("star", -3.0)
    yield(Dialog.say("Riya", "Mil gaya!"), "completed")
    yield(Dialog.say("Kou", "Shukar hai. Ab jaldi chalo, train nikal jaayegi."), "completed")
    yield(Dialog.narr("(Bahar ke darwaze se niklo.)"), "completed")

func _pillar():
    yield(Dialog.narr("Wahi lakdi ka khamba, Kou ki height ke nishaan. Abhi dekhne ka time nahi hai."), "completed")

func _door():
    if not has_bag:
        yield(Dialog.say("Kou", "Bag ke bina kahan jaa rahi ho?!"), "completed")
        return
    yield(Dialog.say("Kou", "Ab meri baari. Dekhta hoon station tak kaun pehle pahunchta hai."), "completed")
    yield(Dialog.say("Riya", "Kou, peeche dekho... wo kutta phir aa gaya!"), "completed")
    GameState.flags["runner_mode"] = "kou"
    leave("res://scenes/runner.tscn")

extends "res://scripts/level_base.gd"
# METRO STATION.  Do phases (GameState.flags["metro_phase"]):
#  1: north (upar) se aao -> left ticket machine -> "bag ghar par bhool gayi" -> battle transition -> RUNNER (Riya)
#  2: wapas (west se) -> west ticket machine -> electronic gate -> seedhi ke paas train aati hai -> Riya Kou ka haath pakadti hai
#     -> QUICK TIME EVENT (slow-motion, 3 levels) -> train ke andar -> end_card
# bg: assets/bg/metro_station.png.  mc(x, y) = background ki ORIGINAL (1376x768) coords -> screen.  F1 = debug coords.

const QteScript = preload("res://scripts/qte.gd")
const EmojiScript = preload("res://scripts/emoji_pop.gd")
const SC = 0.9302          # 1280 / 1376
const CS = 0.55            # characters ka size is scene mein (station ke logon jitna)

var phase = 1
var kou
var qte
var has_ticket = false
var gate_open = false
var gate_wall = null
var event_done = false

func mc(x, y):
    return Vector2(x * SC, y * SC + 3.0)

func mr(x1, y1, x2, y2):
    var a = mc(x1, y1)
    var b = mc(x2, y2)
    return Rect2(a, b - a)

func debug_text(p):
    return "orig image coords: (" + str(int(p.x / SC)) + ", " + str(int((p.y - 3.0) / SC)) + ")"

func _ready():
    phase = GameState.flags.get("metro_phase", 1)
    WorldFx.set_saturation_instant(GameState.rang)
    Hud.show_hud(false)
    Music.play("metro", 1.5)
    interact_radius = 80.0
    add_bg("res://assets/bg/metro_station.png", Vector2.ZERO)
    setup_lighting(Color(0.86, 0.88, 1.0))
    setup_world()
    # ---- collision (original image coords) ----
    add_wall(mr(-200, -200, 378, 115))         # upar ki deewar (left)
    add_wall(mr(548, -200, 660, 115))
    add_wall(mr(655, -200, 1217, 196))         # control room
    add_wall(mr(1217, -200, 1700, 365))        # black void (right)
    add_wall(mr(28, 100, 282, 152))            # ticket machines
    add_wall(mr(-200, -200, 14, 900))          # west edge
    add_wall(mr(0, 212, 288, 268))             # left railing
    add_wall(mr(0, 268, 305, 900))             # left stairs ka area
    add_wall(mr(305, 158, 498, 275))           # electronic gates (left)
    add_wall(mr(547, 158, 752, 275))           # electronic gates (right)
    gate_wall = add_wall(mr(498, 158, 547, 275))   # beech ka gate (ticket ke baad khulta hai)
    add_wall(mr(300, 335, 418, 460))           # stairs ke left ka andhera
    add_wall(mr(405, 335, 423, 900))           # beech ki seedhi ki railing
    add_wall(mr(545, 350, 980, 900))           # concourse ka south edge
    add_wall(mr(960, 300, 1217, 900))          # right stairs
    add_wall(mr(423, 352, 545, 420))           # seedhi ke upar rok (QTE se pehle)
    # ---- halki roshni ----
    add_light(mc(130, 20), Color(0.9, 0.95, 1.0), 0.45, 260.0, false)
    add_light(mc(760, 30), Color(0.9, 0.95, 1.0), 0.45, 260.0, false)
    add_light(mc(1130, 40), Color(0.9, 0.95, 1.0), 0.4, 240.0, false)
    add_light(mc(520, 60), Color(1.0, 0.95, 0.8), 0.5, 280.0, false)
    # ---- characters ----
    if phase == 1:
        spawn_player(mc(462, 70), "tara_futaba")
        kou = spawn_npc("kou_jacket", mc(430, 40))
    else:
        spawn_player(mc(70, 184), "tara_futaba")
        kou = spawn_npc("kou_jacket", mc(40, 170))
    player.scale = Vector2(CS, CS)
    player.face("south" if phase == 1 else "east")
    kou.scale = Vector2(CS, CS)
    kou.face("south" if phase == 1 else "east")
    # ---- interactions ----
    if phase == 1:
        add_interact("machine", mc(170, 176), "Ticket machine", "_machine1")
    else:
        add_interact("machine", mc(232, 176), "Ticket machine (west)", "_machine2")
        add_interact("gate", mc(522, 140), "Electronic gate", "_gate")
    # ---- QTE overlay ----
    var cl = CanvasLayer.new()
    cl.layer = 7
    add_child(cl)
    qte = QteScript.new()
    cl.add_child(qte)
    locked = true
    if phase == 1:
        _intro1()
    else:
        _intro2()

func _exit_tree():
    Engine.time_scale = 1.0

func _process(delta):
    ._process(delta)
    if kou != null and player != null and not event_done:
        kou.follow(player.position + Vector2(-26, 4), delta)
    if prompt != null and player != null:
        prompt.rect_position = player.position + Vector2(-120.0, -112.0)
    if phase == 2 and gate_open and not event_done and not locked and player != null:
        if player.position.distance_to(mc(482, 326)) < 48.0:
            event_done = true
            _train_event()

# ---------------- PHASE 1 ----------------
func _intro1():
    yield(get_tree().create_timer(0.7), "timeout")
    yield(Dialog.narr("Metro station. Subah ki bheed ke beech Riya aur Kou ticket ki taraf badhte hain."), "completed")
    yield(Dialog.say("Riya", "Pehle ticket le lete hain. Wo left wali machine."), "completed")
    yield(Dialog.say("Kou", "Haan, tum chalo. Main peeche hi hoon."), "completed")
    yield(Dialog.narr("(Left upar wali ticket machine tak jao.)"), "completed")
    unlock()

func _machine1():
    yield(Dialog.narr("Riya machine ke saamne rukti hai. Screen par 'Destination chuniye' chamakta hai."), "completed")
    Music.sfx("beep", -4.0)
    yield(Dialog.say("Riya", "Do ticket... Ek minute. Paise nikalti hoon... mera bag?"), "completed")
    yield(Dialog.say("Riya", "Mera bag kahan hai?!"), "completed")
    yield(Dialog.say("Riya", "Are nahi! Bag toh tumhare ghar par hi bhool gayi!"), "completed")
    var em = EmojiScript.new()
    em.position = kou.position + Vector2(0, -105)
    fx_layer.add_child(em)
    Music.sfx("pop", -2.0)
    _shake(10.0, 0.6)
    yield(Dialog.say("Kou", "KYAAAAA?!!"), "completed")
    em.dismiss()
    yield(Dialog.say("Riya", "Jaldi! Train nikal jaayegi, abhi daud ke le aate hain!"), "completed")
    GameState.flags["runner_mode"] = "riya"
    leave_battle("res://scenes/runner.tscn")

# ---------------- PHASE 2 ----------------
func _intro2():
    yield(get_tree().create_timer(0.7), "timeout")
    yield(Dialog.narr("Wapas station. Dono ki saans phooli hui hai, par bag ab Riya ke paas hai."), "completed")
    yield(Dialog.say("Kou", "(haanf haanf) Ab... ticket lo... jaldi..."), "completed")
    yield(Dialog.say("Riya", "West wali machine! Chalo!"), "completed")
    unlock()

func _machine2():
    if has_ticket:
        yield(Dialog.say("Riya", "Ticket mil chuke hain. Gate ki taraf chalo!"), "completed")
        return
    Music.sfx("beep", -4.0)
    yield(Dialog.narr("Beep. Machine se do ticket bahar aate hain."), "completed")
    has_ticket = true
    Music.sfx("success", -4.0)
    yield(Dialog.say("Riya", "Mil gaye! Beech wale electronic gate se chalo!"), "completed")

func _gate():
    if not has_ticket:
        yield(Dialog.say("Kou", "Gate band hai. Pehle ticket lo!"), "completed")
        return
    if gate_open:
        return
    Music.sfx("beep", -3.0)
    Music.sfx("gate", -3.0)
    gate_open = true
    if gate_wall != null:
        gate_wall.queue_free()
        gate_wall = null
    yield(Dialog.narr("Ticket scan hota hai. Beep! Gate khul jaata hai."), "completed")
    yield(Dialog.say("Riya", "Seedhiyon ki taraf, jaldi jaldi!"), "completed")

func _train_event():
    locked = true
    Music.sfx("train", -2.0)
    _shake(8.0, 2.0)
    yield(Dialog.narr("Station mein announcement gunjta hai: 'Platform par train aa rahi hai...'"), "completed")
    yield(Dialog.say("Riya", "Train! Wo aa gayi!"), "completed")
    yield(Dialog.say("Kou", "Itni jaldi?! Ab toh nikal jaayegi!"), "completed")
    yield(Dialog.narr("Riya ne bina soche Kou ka haath pakda aur seedhiyon ki taraf bhaagi."), "completed")
    yield(_qte_sequence(), "completed")

func _qte_sequence():
    yield(get_tree(), "idle_frame")
    Music.play("qte", 0.6)
    Engine.time_scale = 0.33
    var pts = [mc(482, 520), mc(548, 600), mc(600, 668)]
    player.scripted = true
    var i = 0
    while i < 3:
        qte.start_round(i)
        var ok = yield(qte, "result")
        if ok:
            qte.hide_bar()
            kou.walk_to(pts[i] + Vector2(-22, -6), 0.9)
            yield(player.walk_to(pts[i], 0.9), "completed")
            i += 1
        else:
            _shake(6.0, 0.3)
            yield(get_tree().create_timer(0.35), "timeout")
    qte.hide_bar()
    Engine.time_scale = 1.0
    Music.sfx("door", -2.0)
    yield(WorldFx.flash_in(0.2), "completed")
    player.visible = false
    kou.visible = false
    yield(WorldFx.flash_out(0.8), "completed")
    yield(Dialog.narr("Darwaze band hone se theek pehle dono train ke andar kood jaate hain. Train chal padti hai."), "completed")
    yield(Dialog.say("Riya", "(haanf haanf) Pakad li... train pakad li!"), "completed")
    yield(Dialog.say("Kou", "Tumhare saath rehna dil ke liye bahut kharab hai... par chalo."), "completed")
    leave("res://scenes/end_card.tscn")

func _shake(amount, dur):
    var tw = create_tween()
    var steps = int(dur / 0.05)
    for i in range(steps):
        tw.tween_property(self, "position", Vector2(rand_range(-amount, amount), rand_range(-amount, amount)), 0.05)
    tw.tween_property(self, "position", Vector2.ZERO, 0.05)

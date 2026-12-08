extends Node2D
# RUNNER MINI-GAME (level design: assets/runner/*, level_design html se).
#   Mode "riya": station -> Kou ka ghar (normal).   Mode "kou": Kou ka ghar -> station (ulta, hard).
# Controls: Space / Up / W / E = jump | Down / S = slide.   Mode GameState.flags["runner_mode"] se aata hai.

const FxScript = preload("res://scripts/runner_fx.gd")
const W = 1280.0
const K = 3.0               # screen px per level px
const MAXC = 4373.0         # camera ki max position (level px)
const GY = 606.0            # zameen (screen y)
const DOOR_X = 4604.0       # Kou ke ghar ka darwaza (level x)
const R = "res://assets/runner/"

const LAYERS = {
    "SKY": [[0, 0]], "CL": [[0, 0], [1, 2400]], "MT": [[0, 0]], "TW": [[0, 0], [1, 2400]],
    "MD": [[0, 0], [1, 2400], [2, 4800], [3, 7200]],
    "NB": [[0, 0], [1, 2400], [2, 4800], [3, 7200], [4, 9600], [5, 12000]],
    "CN": [[0, 0], [1, 2400], [2, 4800], [3, 7200], [4, 9600], [5, 12000]],
    "NF": [[0, 0], [1, 2400], [2, 4800], [3, 7200], [4, 9600], [5, 12000]],
    "GR": [[0, 0], [1, 2400], [2, 4800], [3, 7200], [4, 9600], [5, 12000]],
}

# ---- LEVEL SETTINGS (yahin se obstacles / speed / lives badlo) ----
# obstacle types: cone, bin, puddle (jump) | sign, branch (SLIDE) | ball, dog (jump, aage se aate hain)
const MODES = {
    "riya": {
        "who": "riya", "dir": 1, "speed": 150.0, "lives": 3, "chase": [[1500.0, 2450.0]], "gap": 330.0, "hit_gap": 90.0, "regen": 14.0,
        "obs": [[520, "cone"], [760, "puddle"], [990, "bin"], [1190, "sign"], [1430, "cone"], [1470, "cone"], [1680, "ball"],
                [1880, "dog"], [2080, "cone"], [2260, "branch"], [2450, "puddle"], [2530, "cone"], [2740, "bin"], [2930, "dog"],
                [3120, "ball"], [3320, "sign"], [3520, "cone"], [3560, "cone"], [3780, "puddle"], [3990, "cone"], [4200, "bin"]],
    },
    "kou": {
        "who": "kou", "dir": -1, "speed": 185.0, "lives": 2, "chase": [[4200.0, 900.0]], "gap": 270.0, "hit_gap": 120.0, "regen": 9.0,
        "obs": [[4300, "cone"], [4130, "sign"], [3960, "dog"], [3810, "bin"], [3770, "cone"], [3600, "branch"], [3440, "ball"],
                [3290, "puddle"], [3250, "cone"], [3090, "dog"], [2930, "sign"], [2790, "cone"], [2750, "cone"], [2600, "bin"],
                [2450, "branch"], [2330, "ball"], [2190, "dog"], [2040, "sign"], [1900, "puddle"], [1860, "cone"], [1710, "bin"],
                [1560, "dog"], [1420, "branch"], [1280, "ball"], [1140, "cone"], [1100, "cone"], [960, "sign"], [820, "dog"],
                [660, "puddle"], [620, "cone"], [480, "bin"]],
    },
}

var mode = "riya"
var cfg
var dir = 1
var csx = 360.0              # character ka screen x
var cam = 0.0
var t = 0.0
var state = "intro"          # intro, run, end, dead, done
var lives = 3
var max_lives = 3
var jump_h = 0.0
var jump_v = 0.0
var slide_t = 0.0
var stumble_t = 0.0
var inv_t = 0.0
var shake = 0.0
var checkpoint = 0.0
var obstacles = []
var parallax = []
var actor
var dog
var obs_layer
var fx
var chase_on = false
var chase_gap = 300.0
var rnd = RandomNumberGenerator.new()

func _ready():
    rnd.randomize()
    mode = GameState.flags.get("runner_mode", "riya")
    cfg = MODES[mode]
    dir = cfg["dir"]
    lives = cfg["lives"]
    max_lives = cfg["lives"]
    cam = 0.0 if dir == 1 else MAXC
    csx = 360.0 if dir == 1 else 920.0
    checkpoint = cam
    WorldFx.set_saturation_instant(GameState.rang)
    Hud.show_hud(false)
    Music.play("ride", 1.0)
    _add_layer("SKY", -1.0, -50)
    _add_layer("CL", -1.0, -49)
    _add_layer("CL", -2.0, -49)
    _add_layer("MT", 0.06, -48)
    _add_layer("TW", 0.2, -47)
    _add_layer("MD", 0.5, -46)
    _add_layer("NB", 1.0, -45)
    _add_layer("CN", 1.0, -44)
    _add_layer("NF", 1.0, -43)
    _add_layer("GR", 1.0, -42)
    obs_layer = Node2D.new()
    obs_layer.z_index = 5
    add_child(obs_layer)
    for o in cfg["obs"]:
        _make_obs(o[1], float(o[0]))
    dog = _make_dog(true)
    dog.visible = false
    actor = _make_actor(cfg["who"])
    actor.z_index = 10
    add_child(actor)
    var cl = CanvasLayer.new()
    cl.layer = 6
    add_child(cl)
    fx = FxScript.new()
    fx.r = self
    cl.add_child(fx)
    _intro()

# ---------------- building ----------------
func _add_layer(lname, par, z):
    var c = Node2D.new()
    c.z_index = z
    add_child(c)
    for m in LAYERS[lname]:
        var s = Sprite.new()
        s.centered = false
        s.texture = Util.tex(R + "%s_%d.png" % [lname, m[0]])
        s.position = Vector2(m[1], 0)
        c.add_child(s)
    parallax.append([lname, c, par])

func _make_actor(who):
    var spr = AnimatedSprite.new()
    var sf = SpriteFrames.new()
    if sf.has_animation("default"):
        sf.remove_animation("default")
    var defs = {"run": [4, 12.0, true], "idle": [4, 5.0, true], "jump": [1, 1.0, false], "fall": [1, 1.0, false], "slide": [1, 1.0, false]}
    for an in defs.keys():
        sf.add_animation(an)
        sf.set_animation_speed(an, defs[an][1])
        sf.set_animation_loop(an, defs[an][2])
        for i in range(defs[an][0]):
            sf.add_frame(an, Util.tex(R + "%s_%s_%d.png" % [who, an, i]))
    spr.frames = sf
    spr.centered = false
    spr.offset = Vector2(-75, -176)
    spr.flip_h = (dir == -1)
    spr.animation = "idle"
    spr.play("idle")
    spr.position = Vector2(csx, GY)
    return spr

func _make_dog(chaser):
    var spr = AnimatedSprite.new()
    var sf = SpriteFrames.new()
    if sf.has_animation("default"):
        sf.remove_animation("default")
    sf.add_animation("run")
    sf.set_animation_speed("run", 12.0)
    for i in range(4):
        sf.add_frame("run", Util.tex(R + "obs_dog_%d.png" % i))
    spr.frames = sf
    spr.centered = false
    spr.offset = Vector2(-54, -72)
    spr.z_index = 8
    spr.play("run")
    add_child(spr)
    return spr

func _make_obs(type, x):
    var o = {"type": type, "x": x, "x0": x, "hit": false, "vel": 0.0, "hb": Rect2(0, 0, 1, 1), "dy": 0.0}
    var n = Node2D.new()
    if type == "cone":
        n.add_child(_spr("obs_cone", Vector2(-24, -60)))
        o["hb"] = Rect2(-15, -50, 30, 48)
    elif type == "bin":
        n.add_child(_spr("obs_bin", Vector2(-27, -72)))
        o["hb"] = Rect2(-20, -66, 40, 64)
    elif type == "puddle":
        n.add_child(_spr("obs_puddle", Vector2(-51, -24)))
        o["hb"] = Rect2(-42, -10, 84, 14)
        o["dy"] = 6.0
    elif type == "ball":
        var a = AnimatedSprite.new()
        var sf = SpriteFrames.new()
        sf.remove_animation("default")
        sf.add_animation("roll")
        sf.set_animation_speed("roll", 8.0)
        sf.add_frame("roll", Util.tex(R + "obs_ball_0.png"))
        sf.add_frame("roll", Util.tex(R + "obs_ball_1.png"))
        a.frames = sf
        a.centered = false
        a.offset = Vector2(-21, -42)
        a.play("roll")
        n.add_child(a)
        o["hb"] = Rect2(-15, -34, 30, 32)
        o["vel"] = 55.0
    elif type == "dog":
        var d = _make_dog(false)
        remove_child(d)
        d.flip_h = (dir == 1)       # runner ki taraf muh karke
        n.add_child(d)
        o["hb"] = Rect2(-40, -60, 80, 56)
        o["vel"] = 70.0
    elif type == "sign":
        n.add_child(_spr("obs_sign", Vector2(-72, -140)))
        for sx in [-62.0, 62.0]:
            var ln = Line2D.new()
            ln.width = 4.0
            ln.default_color = Color(0.35, 0.27, 0.2)
            ln.points = PoolVector2Array([Vector2(sx, -138), Vector2(sx, -GY)])
            n.add_child(ln)
        o["hb"] = Rect2(-62, -GY, 124, GY - 92)
    elif type == "branch":
        n.add_child(_spr("obs_branch", Vector2(-75, -152)))
        var ln2 = Line2D.new()
        ln2.width = 6.0
        ln2.default_color = Color(0.37, 0.26, 0.2)
        ln2.points = PoolVector2Array([Vector2(-46, -142), Vector2(-46, -GY)])
        n.add_child(ln2)
        o["hb"] = Rect2(-64, -GY, 128, GY - 92)
    o["node"] = n
    obs_layer.add_child(n)
    obstacles.append(o)

func _spr(tex_name, off):
    var s = Sprite.new()
    s.centered = false
    s.texture = Util.tex(R + tex_name + ".png")
    s.offset = off
    return s

# ---------------- flow ----------------
func _intro():
    yield(get_tree().create_timer(0.7), "timeout")
    if mode == "riya":
        yield(Dialog.say("Riya", "Bag kitchen ke table par hi hogi! Mere peeche aao, jaldi!"), "completed")
        yield(Dialog.say("Kou", "(piche se) Ruko yaar! Itni tez kaun daudta hai?!"), "completed")
    else:
        yield(Dialog.say("Kou", "Bag mil gaya. Ab meri baari, pakad ke rakhna!"), "completed")
        yield(Dialog.say("Riya", "Kou! Peeche dekho, wo kutta phir aa gaya!"), "completed")
    for s in ["3", "2", "1", "DAUDO!"]:
        fx.big = s
        fx.big_t = 0.9
        Music.sfx("beep", -4.0)
        yield(get_tree().create_timer(0.7), "timeout")
    state = "run"
    actor.play("run")
    fx.hint_t = 6.0

func _process(delta):
    t += delta
    if state == "run":
        _run_step(delta)
    elif state == "end":
        _end_step(delta)
    elif state == "intro" or state == "dead":
        pass
    _update_layers()
    _update_obstacles(delta)
    _update_chase(delta)
    shake = max(0.0, shake - delta * 2.5)
    position = Vector2(rnd.randf_range(-1, 1), rnd.randf_range(-1, 1)) * shake * 10.0

func _run_step(delta):
    var spd = cfg["speed"]
    if stumble_t > 0.0:
        spd *= 0.35 + 0.65 * (1.0 - stumble_t / 0.7)
        stumble_t -= delta
    cam += dir * spd * delta
    inv_t = max(0.0, inv_t - delta)
    # --- jump / slide input ---
    var on_ground = jump_h <= 0.0 and jump_v <= 0.0
    if stumble_t <= 0.0:
        if (Input.is_action_just_pressed("interact") or Input.is_action_just_pressed("move_up")) and on_ground:
            jump_v = 1100.0
            slide_t = 0.0
            Music.sfx("jump", -4.0)
        elif Input.is_action_just_pressed("move_down") and on_ground:
            slide_t = 0.65
            Music.sfx("slide", -2.0)
    if jump_v != 0.0 or jump_h > 0.0:
        jump_h += jump_v * delta
        jump_v -= 3200.0 * delta
        if jump_h <= 0.0:
            jump_h = 0.0
            jump_v = 0.0
            Music.sfx("land", -6.0)
    if slide_t > 0.0:
        slide_t -= delta
    # --- animation ---
    var want = "run"
    if stumble_t > 0.0:
        want = "fall"
    elif jump_h > 0.0:
        want = "jump"
    elif slide_t > 0.0:
        want = "slide"
    if actor.animation != want:
        actor.play(want)
    # slide mein character jhuk ke (squash) sign/branch ke neeche se nikalta hai
    actor.scale = Vector2(1.08, 0.62) if want == "slide" else Vector2(1.0, 1.0)
    actor.speed_scale = clamp(spd / cfg["speed"], 0.5, 1.2)
    actor.position = Vector2(csx, GY - jump_h)
    actor.modulate = Color(1, 1, 1, 0.45 if (inv_t > 0.0 and int(t * 14.0) % 2 == 0) else 1.0)
    # --- checkpoint ---
    if (dir == 1 and cam >= 2190.0) or (dir == -1 and cam <= 2190.0):
        if checkpoint != 2190.0:
            checkpoint = 2190.0
            fx.msg = "Checkpoint!"
            fx.msg_t = 1.4
    # --- collisions ---
    var h = 112.0
    if slide_t > 0.0 and jump_h <= 0.0:
        h = 64.0
    var feet = GY - jump_h
    var pr = Rect2(csx - 22.0, feet - h, 44.0, h)
    if inv_t <= 0.0 and stumble_t <= 0.0:
        for o in obstacles:
            if o["hit"]:
                continue
            var sx = (o["x"] - cam) * K
            if abs(sx - csx) > 160.0:
                continue
            var hb = o["hb"]
            var ob = Rect2(sx + hb.position.x, GY + hb.position.y, hb.size.x, hb.size.y)
            if ob.intersects(pr):
                _hit(o)
                break
    # --- end of level ---
    if (dir == 1 and cam >= MAXC) or (dir == -1 and cam <= 0.0):
        cam = clamp(cam, 0.0, MAXC)
        state = "end"
        actor.play("run")

func _end_step(delta):
    # camera ruk gaya; character door tak / station ki taraf daud ke jata hai
    jump_h = 0.0
    actor.scale = Vector2(1.0, 1.0)
    actor.position = Vector2(csx, GY)
    actor.modulate = Color(1, 1, 1, 1)
    csx += dir * 330.0 * delta
    var door_sx = (DOOR_X - cam) * K
    if dir == 1 and csx >= door_sx:
        state = "done"
        _finish()
    elif dir == -1 and csx <= 300.0:
        state = "done"
        _finish()

func _hit(o):
    o["hit"] = true
    lives -= 1
    stumble_t = 0.7
    inv_t = 1.7
    shake = 0.5
    slide_t = 0.0
    jump_v = 0.0
    jump_h = 0.0
    Music.sfx("hit", -2.0)
    if chase_on:
        chase_gap -= cfg["hit_gap"]
        fx.msg = "Kutta qareeb aa gaya!"
        fx.msg_t = 1.2
        Music.sfx("bark2", -4.0)
    if lives <= 0 or (chase_on and chase_gap <= 55.0):
        _fail()

func _fail():
    if state == "dead":
        return
    state = "dead"
    actor.play("fall")
    fx.msg = "Pakde gaye! Phir se try karo..." if chase_on else "Gir gaye! Phir se try karo..."
    fx.msg_t = 2.0
    Music.sfx("fail", -2.0)
    yield(get_tree().create_timer(1.5), "timeout")
    yield(WorldFx.fade_out(0.35), "completed")
    cam = checkpoint
    lives = max_lives
    stumble_t = 0.0
    jump_h = 0.0
    jump_v = 0.0
    slide_t = 0.0
    inv_t = 2.0
    chase_gap = cfg["gap"]
    dog.visible = false
    chase_on = false
    for o in obstacles:
        o["hit"] = false
        o["x"] = o["x0"]
    actor.play("run")
    yield(WorldFx.fade_in(0.35), "completed")
    state = "run"

func _finish():
    actor.stop()
    actor.animation = "idle"
    actor.play("idle")
    dog.visible = false
    if dir == 1:
        Music.sfx("door", -2.0)
    else:
        Music.sfx("whoosh", -4.0)
    GameState.flags["runner_" + mode + "_done"] = true
    yield(get_tree().create_timer(0.5), "timeout")
    if mode == "riya":
        GameState.goto("res://scenes/house_bag.tscn")
    else:
        GameState.flags["metro_phase"] = 2
        GameState.goto("res://scenes/metro.tscn")

# ---------------- per-frame updates ----------------
func _update_layers():
    var cs = cam * K
    for p in parallax:
        var lname = p[0]
        var c = p[1]
        var par = p[2]
        if lname == "SKY":
            continue
        if lname == "CL":
            var co = fposmod(cam * 0.1 + t * 4.8, 1400.0) * K
            c.position.x = -round(co) + (4200.0 if par == -2.0 else 0.0)
        elif lname == "CN":
            c.position.x = -round(cs) + sin(t * 2.4) * 3.0
        else:
            c.position.x = -round(cs * par)

func _update_obstacles(delta):
    for o in obstacles:
        var sx = (o["x"] - cam) * K
        if o["vel"] > 0.0 and state == "run" and sx < W + 150.0 and sx > -300.0:
            o["x"] = o["x"] - dir * o["vel"] * delta
            sx = (o["x"] - cam) * K
        var n = o["node"]
        n.position = Vector2(sx, GY + o["dy"])
        n.visible = (sx > -250.0 and sx < W + 250.0)

func _update_chase(delta):
    var wx = cam + csx / K
    var on = false
    if state == "run":
        for seg in cfg["chase"]:
            var a = min(seg[0], seg[1])
            var b = max(seg[0], seg[1])
            if wx >= a and wx <= b:
                on = true
    if on and not chase_on:
        chase_on = true
        chase_gap = cfg["gap"]
        dog.visible = true
        fx.msg = "Kutta piche pad gaya! Bhaago!"
        fx.msg_t = 2.4
        Music.sfx("bark", -2.0)
    elif (not on) and chase_on:
        chase_on = false
    if chase_on:
        chase_gap = min(cfg["gap"], chase_gap + cfg["regen"] * delta)
        dog.flip_h = (dir == -1)
        dog.position = Vector2(csx - dir * chase_gap, GY)
        if state == "run" and chase_gap <= 55.0:
            _fail()
    elif dog.visible:
        chase_gap += 280.0 * delta
        dog.position = Vector2(csx - dir * chase_gap, GY)
        if chase_gap > 1500.0:
            dog.visible = false

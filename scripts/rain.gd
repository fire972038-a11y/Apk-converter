extends "res://scripts/level_base.gd"
# Chhatri ke neeche (Ao Haru Ride jaisa barsaat ka bus-stop moment).
# Yaad dekho -> "kuch mat dabao" -> 8 second baad Ghada khud bharta hai.

const RainFx = preload("res://scripts/rain_fx.gd")
const Fig = preload("res://scripts/memory_fig.gd")
const JarScript = preload("res://scripts/jar.gd")

var fire
var rain
var fig
var jar
var hint
var state = "free"      # free, memory, wait, done
var idle_t = 0.0
var tries = 0
var bench_used = false

func _ready():
    WorldFx.set_saturation_instant(GameState.rang)
    Hud.show_hud(true)
    Music.play("rain")
    add_bg("res://assets/bg/rain_stop.png", Vector2.ZERO)
    setup_lighting(Color(0.52, 0.56, 0.80))
    setup_world()
    add_wall(Rect2(-100, -100, 1500, 496))
    add_wall(Rect2(-100, 0, 100, 800))
    add_wall(Rect2(1280, 0, 100, 800))
    add_wall(Rect2(-100, 548, 1500, 300))
    add_occluder(Rect2(336, 408, 280, 16))      # bench
    add_occluder(Rect2(720, 392, 32, 56))       # dustbin
    add_light(Vector2(224, 196), Color(1.0, 0.82, 0.5), 1.3, 460.0, true)
    add_light(Vector2(856, 196), Color(1.0, 0.82, 0.5), 1.3, 460.0, true)
    add_light(Vector2(1160, 196), Color(1.0, 0.82, 0.5), 1.1, 420.0, true)
    spawn_player(Vector2(900, 480))
    fire = spawn_npc("fire_mini", Vector2(300, 480))
    fire.face("east")
    rain = RainFx.new()
    fx_layer.add_child(rain)
    fig = Fig.new()
    fig.position = Vector2(700, 470)
    fig.modulate = Color(1, 1, 1, 0)
    fx_layer.add_child(fig)
    jar = JarScript.new()
    jar.rect_scale = Vector2(2.6, 2.6)
    jar.rect_position = Vector2(560, 70)
    jar.modulate = Color(1, 1, 1, 0)
    jar.mouse_filter = Control.MOUSE_FILTER_IGNORE
    fx_layer.add_child(jar)
    hint = Util.label("", Vector2(140, 440), 22, Color(1, 1, 1, 0.9), 1000.0, 40.0)
    hint.modulate = Color(1, 1, 1, 0)
    fx_layer.add_child(hint)
    add_interact("bench", Vector2(470, 450), "Bench ke paas jao", "_bench")
    add_interact("fire", Vector2(300, 480), "Chhote Fire se baat karo", "_fire_talk")
    _intro()

func _intro():
    locked = true
    yield(get_tree().create_timer(0.8), "timeout")
    yield(Dialog.narr("Barsaat. Wahi bus stop. Wahi bench."), "completed")
    yield(Dialog.say("Riya", "Yahin pehli baar Kou ne apni chhatri aadhi ki thi."), "completed")
    yield(Dialog.narr("(Bench ke paas jaake E dabao.)"), "completed")
    unlock()

func _fire_talk():
    fire.face_toward(player.position)
    yield(Dialog.say("Chhota Fire", "Is jagah ki baarish alag hoti hai. Dhyan se suno, bas."), "completed")

func _show_hint(text, secs):
    hint.text = text
    var tw = create_tween()
    tw.tween_property(hint, "modulate:a", 1.0, 0.4)
    tw.tween_interval(secs)
    tw.tween_property(hint, "modulate:a", 0.0, 0.8)

func _bench():
    if bench_used:
        yield(Dialog.narr("Bench geeli hai. Par yaad sookhi hui."), "completed")
        return
    bench_used = true
    state = "memory"
    var tw = create_tween()
    tw.tween_property(fig, "modulate:a", 0.85, 1.4)
    yield(Dialog.narr("Bench ke paas ek dhundhli si chhatri khadi hai. Koi aadha bheega khada hai."), "completed")
    yield(Dialog.say("Kou", "Itni tez baarish mein bhi bus ka intezaar? Chhatri aadhi le lo."), "completed")
    yield(Dialog.say("Riya", "Maine toh bola tha mujhe bheegna pasand hai."), "completed")
    yield(Dialog.say("Kou", "Phir bhi. Aadhi toh le hi lo."), "completed")
    yield(Dialog.narr("Us din chhatri aadhi thi. Aur duniya poori."), "completed")
    fire.face_toward(player.position)
    yield(Dialog.say("Chhota Fire", "Ab ek cheez karo, Riya. Kuch mat karo."), "completed")
    yield(Dialog.say("Riya", "Kuch nahi?"), "completed")
    yield(Dialog.say("Chhota Fire", "Haath mat badhao. Bas dekho."), "completed")
    var tw2 = create_tween()
    tw2.tween_property(jar, "modulate:a", 1.0, 1.0)
    yield(get_tree().create_timer(0.7), "timeout")
    idle_t = 0.0
    state = "wait"
    _show_hint("(kuch mat dabao)", 2.5)
    # leave locked: mechanic chal raha hai

func _process(delta):
    ._process(delta)
    if state == "wait":
        idle_t += delta
        var f = clamp((idle_t - 2.0) / 6.0, 0.0, 1.0)
        jar.fill = f
        rain.intensity = lerp(1.0, 0.35, f)
        if idle_t >= 8.0:
            state = "done"
            _finish()

func _input(event):
    if state != "wait":
        return
    var pressed = false
    if event is InputEventKey and event.pressed and not event.echo:
        pressed = true
    if event is InputEventMouseButton and event.pressed:
        pressed = true
    if pressed:
        tries += 1
        idle_t = 0.0
        jar.fill = 0.0
        Music.sfx("drop", -4.0)
        _show_hint("Pakadne se ghada khaali ho jaata hai. Haath peeche...", 2.0)

func _finish():
    yield(get_tree().create_timer(0.8), "timeout")
    Music.sfx("wish", -6.0)
    GameState.change_dil(30.0)
    GameState.fade_rang(-0.1)
    if tries <= 1:
        GameState.add_sukoon(2)
    else:
        GameState.add_sukoon(1)
    GameState.flags["rain_done"] = true
    yield(Dialog.narr("Ghada khud bhar gaya. Tumne kisi ko pakda nahi, bas rukne diya."), "completed")
    yield(Dialog.say("Chhota Fire", "Pakadna nahi, paana."), "completed")
    yield(Dialog.say("Riya", "Aaj pehli baar kuch na karke achha laga."), "completed")
    var tw = create_tween()
    tw.tween_property(fig, "modulate:a", 0.0, 1.5)
    yield(get_tree().create_timer(1.2), "timeout")
    leave("res://scenes/school.tscn")

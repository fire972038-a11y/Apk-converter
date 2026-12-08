extends Node
# Autoload "GameState": Dil ka Ghada, Intezaar, hidden Sukoon, duniya ka Rang

signal changed

var dil = 0.0          # Dil ka Ghada 0..100
var intezaar = 0.0
var sukoon = 0         # hidden
var rang = 1.0         # 1.0 = full colour
var wish_text = ""
var flags = {}
var outfit = "tara"          # abhi Riya ne kaun sa outfit pehna hai (sprite prefix)
var hero_name = "Riya"       # naam badalna ho to yahin (aur story_text.gd mein)

func _ready():
    _add_action("move_left", [KEY_LEFT, KEY_A])
    _add_action("move_right", [KEY_RIGHT, KEY_D])
    _add_action("move_up", [KEY_UP, KEY_W])
    _add_action("move_down", [KEY_DOWN, KEY_S])
    _add_action("interact", [KEY_E, KEY_SPACE, KEY_ENTER])
    _add_action("run", [KEY_SHIFT])

func _add_action(action, keys):
    if not InputMap.has_action(action):
        InputMap.add_action(action)
    for k in keys:
        var ev = InputEventKey.new()
        ev.scancode = k
        InputMap.action_add_event(action, ev)

func reset():
    dil = 0.0
    intezaar = 0.0
    sukoon = 0
    rang = 1.0
    wish_text = ""
    flags = {}
    outfit = "tara"
    WorldFx.set_saturation_instant(1.0)
    emit_signal("changed")

func change_dil(amount):
    dil = clamp(dil + amount, 0.0, 100.0)
    emit_signal("changed")

func add_sukoon(n):
    sukoon += n

# amount > 0: rang feeka, amount < 0: rang wapas
func fade_rang(amount):
    rang = clamp(rang - amount, 0.2, 1.0)
    WorldFx.set_saturation(rang)

func goto(path):
    yield(WorldFx.fade_out(0.6), "completed")
    get_tree().change_scene(path)
    yield(get_tree(), "idle_frame")
    yield(get_tree(), "idle_frame")
    yield(WorldFx.fade_in(0.6), "completed")

# white flash ke saath scene badlo (Fire ki chutki / jaadu wale moments ke liye)
func goto_white(path):
    yield(WorldFx.flash_in(0.35), "completed")
    get_tree().change_scene(path)
    yield(get_tree(), "idle_frame")
    yield(get_tree(), "idle_frame")
    yield(WorldFx.flash_out(1.6), "completed")

# RPG battle jaisa transition ke saath scene badlo (mini-game shuru hone se pehle)
func goto_battle(path):
    yield(WorldFx.battle_in(), "completed")
    get_tree().change_scene(path)
    yield(get_tree(), "idle_frame")
    yield(get_tree(), "idle_frame")
    yield(WorldFx.fade_in(0.5), "completed")

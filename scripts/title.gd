extends Node2D
# Title screen + content note

var t = 0.0
var stars = []

func _ready():
    Hud.show_hud(false)
    Music.play("title")
    WorldFx.set_saturation_instant(1.0)
    var rnd = RandomNumberGenerator.new()
    rnd.seed = 11
    for i in range(90):
        stars.append(Vector3(rnd.randf() * 1280.0, rnd.randf() * 720.0, rnd.randf() * 6.28))
    add_child(Util.label("Ek Wish Ke Baad", Vector2(140, 110), 72, Color(1.0, 0.82, 0.5), 1000.0, 100.0))
    add_child(Util.label("pehla playable slice", Vector2(140, 215), 26, Color(0.85, 0.8, 0.9)))
    add_child(Util.label("Chalo: Arrow keys / WASD     Daudo: Shift     Baat karo, cheezein chhuo: E / Space     F1 debug, F2 post-fx, F3 shadows, M mute", Vector2(140, 590), 17, Color(0.7, 0.72, 0.85), 1000.0, 40.0))
    add_child(Util.label("Content note: is kahani mein akelapan aur udaasi ke pal hain. Aap kabhi bhi ruk sakte hain.", Vector2(140, 640), 16, Color(0.9, 0.7, 0.6), 1000.0, 70.0))
    var start = Button.new()
    start.text = "Shuru karo"
    start.rect_position = Vector2(490, 330)
    start.rect_size = Vector2(300, 60)
    start.add_font_override("font", Util.font(26))
    start.connect("pressed", self, "_on_start")
    add_child(start)
    var quit = Button.new()
    quit.text = "Bahar niklo"
    quit.rect_position = Vector2(490, 410)
    quit.rect_size = Vector2(300, 50)
    quit.add_font_override("font", Util.font(22))
    quit.connect("pressed", self, "_on_quit")
    add_child(quit)
    start.grab_focus()

func _on_start():
    GameState.reset()
    GameState.goto("res://scenes/room.tscn")

func _on_quit():
    get_tree().quit()

func _process(delta):
    t += delta
    update()

func _draw():
    draw_rect(Rect2(0, 0, 1280, 720), Color(0.04, 0.04, 0.10))
    for s in stars:
        var a = 0.35 + 0.65 * abs(sin(t * 1.2 + s.z))
        draw_rect(Rect2(s.x, s.y, 3, 3), Color(1.0, 0.95, 0.8, a))
    for r in [150.0, 100.0, 60.0]:
        draw_circle(Vector2(640, 560), r, Color(1.0, 0.55, 0.15, 0.05))

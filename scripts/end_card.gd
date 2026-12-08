extends Node2D
# Slice ka end card. Hidden Sukoon/Intezaar yahan dikhaye nahi jaate.

func _ready():
    WorldFx.set_saturation_instant(GameState.rang)
    Hud.show_hud(true)
    Music.play("end")
    var bg = ColorRect.new()
    bg.color = Color(0.03, 0.03, 0.08)
    bg.rect_size = Vector2(1280, 720)
    add_child(bg)
    add_child(Util.label("Pehla slice yahin tak.", Vector2(140, 110), 54, Color(1.0, 0.82, 0.5), 1000.0, 80.0))
    add_child(Util.label("Tumhari likhi wish:", Vector2(140, 230), 24, Color(0.8, 0.8, 0.9)))
    add_child(Util.label("\"%s\"" % GameState.wish_text, Vector2(140, 270), 34, Color(1.0, 0.9, 0.7), 1000.0, 100.0))
    add_child(Util.label("Yeh wish aage chalke wapas aayegi.", Vector2(140, 370), 22, Color(0.75, 0.75, 0.9)))
    add_child(Util.label("Dil ka Ghada: %d%%     Duniya ka rang: %d%%" % [int(GameState.dil), int(GameState.rang * 100.0)], Vector2(140, 430), 26, Color(0.9, 0.85, 0.8)))
    add_child(Util.label("Aage (baad mein): training centre, school, cycle ride, barsaat, lantern.", Vector2(140, 490), 22, Color(0.7, 0.72, 0.85)))
    var b = Button.new()
    b.text = "Title par wapas"
    b.rect_position = Vector2(490, 570)
    b.rect_size = Vector2(300, 56)
    b.add_font_override("font", Util.font(24))
    b.connect("pressed", self, "_on_back")
    add_child(b)
    b.grab_focus()

func _on_back():
    GameState.goto("res://scenes/title.tscn")

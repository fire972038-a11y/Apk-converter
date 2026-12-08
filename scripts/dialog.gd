extends CanvasLayer
# Autoload "Dialog".  Godot 3 style:
#   yield(Dialog.say("Riya", "..."), "completed")
#   yield(Dialog.narr("..."), "completed")
#   var c = yield(Dialog.choice("Fire", "?", ["a", "b"]), "completed")
#   var s = yield(Dialog.ask_text("..."), "completed")
#   yield(Dialog.run(StoryText.DIARY), "completed")     # lines = [["Naam", "text"], ["", "narration"]]

signal advanced
signal picked(index)
signal submitted(text)

const PORTRAITS = {
    "Riya": "res://assets/ui/portrait_riya.png",
    "Fire": "res://assets/ui/portrait_fire.png",
    "Chhota Fire": "res://assets/ui/portrait_fire_mini.png",
    "Kou": "res://assets/ui/portrait_kou.png",
}

var busy = false
var last_close_msec = 0

var _root
var _panel
var _portrait
var _name_label
var _text
var _hint
var _line
var _ok
var _choice_box

var _typing = false
var _chars = 0.0
var _total = 0
var _mode = "say"
var _active = false
var _pending_close = false
var _last_blip = 0

func _ready():
    layer = 60
    _build()
    _root.visible = false

func _build():
    _root = Control.new()
    _root.rect_size = Vector2(1280, 720)
    _root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(_root)

    _panel = Panel.new()
    _panel.rect_position = Vector2(60, 505)
    _panel.rect_size = Vector2(1160, 195)
    _panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var sb = StyleBoxFlat.new()
    sb.bg_color = Color(0.05, 0.04, 0.10, 0.93)
    sb.border_color = Color(0.95, 0.62, 0.30)
    sb.set_border_width_all(3)
    sb.set_corner_radius_all(10)
    _panel.add_stylebox_override("panel", sb)
    _root.add_child(_panel)

    _portrait = TextureRect.new()
    _portrait.rect_position = Vector2(18, 17)
    _portrait.rect_size = Vector2(160, 160)
    _portrait.expand = true
    _portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    _panel.add_child(_portrait)

    _name_label = Label.new()
    _name_label.rect_position = Vector2(200, 10)
    _name_label.rect_size = Vector2(500, 36)
    _name_label.add_font_override("font", Util.font(26))
    _name_label.add_color_override("font_color", Color(1.0, 0.78, 0.45))
    _panel.add_child(_name_label)

    _text = Label.new()
    _text.rect_position = Vector2(200, 50)
    _text.rect_size = Vector2(940, 120)
    _text.autowrap = true
    _text.add_font_override("font", Util.font(24))
    _panel.add_child(_text)

    _hint = Label.new()
    _hint.text = "[E]"
    _hint.rect_position = Vector2(1090, 158)
    _hint.add_font_override("font", Util.font(18))
    _hint.add_color_override("font_color", Color(1.0, 0.8, 0.5))
    _panel.add_child(_hint)

    _line = LineEdit.new()
    _line.rect_position = Vector2(200, 128)
    _line.rect_size = Vector2(700, 46)
    _line.max_length = 70
    _line.placeholder_text = "yahan likho, phir Enter dabao"
    _line.add_font_override("font", Util.font(22))
    _line.visible = false
    _line.connect("text_entered", self, "_on_text_entered")
    _panel.add_child(_line)

    _ok = Button.new()
    _ok.text = "Theek hai"
    _ok.rect_position = Vector2(920, 128)
    _ok.rect_size = Vector2(200, 46)
    _ok.add_font_override("font", Util.font(22))
    _ok.visible = false
    _ok.connect("pressed", self, "_on_ok")
    _panel.add_child(_ok)

    _choice_box = VBoxContainer.new()
    _choice_box.rect_position = Vector2(380, 300)
    _choice_box.visible = false
    _root.add_child(_choice_box)

func _on_text_entered(t):
    emit_signal("submitted", t)

func _on_ok():
    emit_signal("submitted", _line.text)

func _on_pick(i):
    emit_signal("picked", i)

func _open():
    busy = true
    _pending_close = false
    _root.visible = true
    _text.rect_size = Vector2(940, 120)
    _line.visible = false
    _ok.visible = false
    _choice_box.visible = false

func _set_speaker(speaker):
    _name_label.text = speaker
    var tx = 40.0
    if PORTRAITS.has(speaker):
        _portrait.texture = Util.tex(PORTRAITS[speaker])
        _portrait.visible = true
        tx = 200.0
    else:
        _portrait.visible = false
    _text.rect_position = Vector2(tx, 50)
    _text.rect_size = Vector2(1120.0 - tx, 120)
    _name_label.rect_position = Vector2(tx, 10)

func narr(text):
    yield(say("", text), "completed")

func say(speaker, text):
    _open()
    _mode = "say"
    _set_speaker(speaker)
    _text.text = text
    _text.visible_characters = 0
    _total = text.length()
    _chars = 0.0
    _last_blip = 0
    _typing = true
    _hint.visible = false
    _active = true
    yield(self, "advanced")
    _pending_close = true

func choice(speaker, text, options):
    _open()
    _mode = "choice"
    _set_speaker(speaker)
    _text.text = text
    _text.visible_characters = -1
    _typing = false
    _hint.visible = false
    for c in _choice_box.get_children():
        _choice_box.remove_child(c)
        c.queue_free()
    for i in range(options.size()):
        var b = Button.new()
        b.text = str(options[i])
        b.rect_min_size = Vector2(520, 46)
        b.add_font_override("font", Util.font(22))
        b.connect("pressed", self, "_on_pick", [i])
        _choice_box.add_child(b)
    _choice_box.rect_position = Vector2(380.0, 490.0 - float(options.size()) * 54.0)
    _choice_box.visible = true
    yield(get_tree(), "idle_frame")
    if _choice_box.get_child_count() > 0:
        _choice_box.get_child(0).grab_focus()
    var result = yield(self, "picked")
    Music.sfx("interact", -6.0)
    _choice_box.visible = false
    for c in _choice_box.get_children():
        _choice_box.remove_child(c)
        c.queue_free()
    _mode = "say"
    _pending_close = true
    return result

func ask_text(prompt_text, fallback = "..."):
    _open()
    _mode = "ask"
    _set_speaker("")
    _text.rect_size = Vector2(1120, 70)
    _text.text = prompt_text
    _text.visible_characters = -1
    _typing = false
    _hint.visible = false
    _line.text = ""
    _line.visible = true
    _ok.visible = true
    yield(get_tree(), "idle_frame")
    _line.grab_focus()
    var res = yield(self, "submitted")
    _line.visible = false
    _ok.visible = false
    _mode = "say"
    _pending_close = true
    res = str(res).strip_edges()
    if res == "":
        res = fallback
    return res

func _process(delta):
    if _typing:
        _chars += delta * 48.0
        var n = int(_chars)
        if n >= _total:
            n = _total
            _typing = false
            _hint.visible = (_mode == "say")
        elif n - _last_blip >= 3:
            _last_blip = n
            Music.sfx("blip", -14.0)
        _text.visible_characters = n
    if _mode == "say" and _active:
        if Input.is_action_just_pressed("interact"):
            if _typing:
                _chars = float(_total)
            else:
                _active = false
                emit_signal("advanced")
    if _pending_close:
        _pending_close = false
        _root.visible = false
        busy = false
        last_close_msec = OS.get_ticks_msec()

# Kai lines ek saath chalao.  lines = [["Naam", "text"], ["", "narration"], ...]
func run(lines):
    yield(get_tree(), "idle_frame")
    for l in lines:
        if str(l[0]) == "":
            yield(narr(l[1]), "completed")
        else:
            yield(say(l[0], l[1]), "completed")

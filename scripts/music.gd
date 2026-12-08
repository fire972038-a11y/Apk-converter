extends Node
# Autoload "Music": BGM (crossfade) + SFX.
#   Music.play("room")        -> res://assets/audio/room.(ogg|mp3|wav)
#   Music.sfx("interact")     -> res://assets/audio/sfx/interact.(ogg|mp3|wav)
# Apni file usi naam se rakh do (ogg > mp3 > wav ki priority), code nahi badalna.
# M = mute

const EXTS = ["ogg", "mp3", "wav"]

var base_db = -6.0
var _players = []
var _front = 0
var _cur = ""
var _sfx = []
var _sfx_i = 0
var _sfx_cache = {}

func _ready():
    for i in range(2):
        var p = AudioStreamPlayer.new()
        p.volume_db = -60.0
        add_child(p)
        _players.append(p)
    for i in range(8):
        var s = AudioStreamPlayer.new()
        add_child(s)
        _sfx.append(s)

func _unhandled_input(event):
    if event is InputEventKey and event.pressed and not event.echo and event.scancode == KEY_M:
        AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0))

func _find(base_path):
    for e in EXTS:
        var p = base_path + "." + e
        if ResourceLoader.exists(p):
            return p
    return ""

func _make_loop(s):
    if s is AudioStreamSample:
        s.loop_mode = AudioStreamSample.LOOP_FORWARD
        s.loop_begin = 0
        var bytes = 2
        if s.format == AudioStreamSample.FORMAT_8_BITS:
            bytes = 1
        if s.stereo:
            bytes *= 2
        s.loop_end = int(s.data.size() / bytes)
    elif s is AudioStreamOGGVorbis:
        s.loop = true
    elif s is AudioStreamMP3:
        s.loop = true

func play(key, fade = 1.5):
    if key == _cur:
        return
    _cur = key
    var old = _players[_front]
    _front = 1 - _front
    var nw = _players[_front]
    var path = _find("res://assets/audio/" + key)
    var tw = create_tween()
    tw.set_parallel(true)
    tw.tween_property(old, "volume_db", -60.0, fade)
    if path != "":
        var st = load(path)
        _make_loop(st)
        nw.stream = st
        nw.volume_db = -60.0
        nw.play()
        tw.tween_property(nw, "volume_db", base_db, fade)
    tw.chain().tween_callback(old, "stop")

func sfx(sfx_name, vol_db = 0.0, pitch = 1.0):
    var path = _find("res://assets/audio/sfx/" + sfx_name)
    if path == "":
        return
    if not _sfx_cache.has(path):
        _sfx_cache[path] = load(path)
    var p = _sfx[_sfx_i]
    _sfx_i = (_sfx_i + 1) % _sfx.size()
    p.stream = _sfx_cache[path]
    p.volume_db = vol_db
    p.pitch_scale = pitch
    p.play()

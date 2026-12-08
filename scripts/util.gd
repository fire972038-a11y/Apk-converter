extends Node
# Autoload "Util": textures (pixel-art, no blur), fonts, labels, lights, occluders

var _tex_cache = {}
var _font_cache = {}
var _light_tex = null

# PNG ko nearest-filter (blur nahi) ImageTexture bana ke deta hai
func tex(path):
    if _tex_cache.has(path):
        return _tex_cache[path]
    var src = load(path)
    var img = src.get_data()
    var t = ImageTexture.new()
    t.create_from_image(img, 0)
    _tex_cache[path] = t
    return t

func font(size, outline = 0):
    var key = str(size) + "_" + str(outline)
    if _font_cache.has(key):
        return _font_cache[key]
    var f = DynamicFont.new()
    f.font_data = load("res://assets/fonts/ui.ttf")
    f.size = size
    f.use_filter = true
    if outline > 0:
        f.outline_size = outline
        f.outline_color = Color(0, 0, 0, 1)
    _font_cache[key] = f
    return f

func label(text, pos, size, color, w = 1000.0, h = 50.0, center = true):
    var l = Label.new()
    l.text = text
    l.rect_position = pos
    l.rect_size = Vector2(w, h)
    l.autowrap = true
    if center:
        l.align = Label.ALIGN_CENTER
    l.add_font_override("font", font(size))
    l.add_color_override("font_color", color)
    return l

func light_tex():
    if _light_tex != null:
        return _light_tex
    var n = 128
    var img = Image.new()
    img.create(n, n, false, Image.FORMAT_RGBA8)
    img.lock()
    for y in range(n):
        for x in range(n):
            var d = Vector2(float(x) - n / 2.0 + 0.5, float(y) - n / 2.0 + 0.5).length() / (n / 2.0)
            var a = clamp(1.0 - d, 0.0, 1.0)
            a = pow(a, 1.6)
            img.set_pixel(x, y, Color(a, a, a, 1.0))
    img.unlock()
    var t = ImageTexture.new()
    t.create_from_image(img, ImageTexture.FLAG_FILTER)
    _light_tex = t
    return t

# Realtime light (shadow ke saath). radius pixels mein.
func make_light(color, energy, radius, shadow):
    var l = Light2D.new()
    l.texture = light_tex()
    l.texture_scale = radius * 2.0 / 128.0
    l.color = color
    l.energy = energy
    l.shadow_enabled = shadow
    if shadow:
        l.shadow_filter = Light2D.SHADOW_FILTER_PCF5
        l.shadow_filter_smooth = 3.0
        l.shadow_color = Color(0, 0, 0, 0.78)
    l.shadow_item_cull_mask = 3       # occluder light_mask 1 aur 2 dono ka shadow
    l.set_meta("shadow", shadow)
    l.add_to_group("dyn_light")
    return l

# Rect shape ka shadow-caster
func rect_occluder(rect, mask = 1):
    var oc = LightOccluder2D.new()
    oc.light_mask = mask
    var poly = OccluderPolygon2D.new()
    poly.polygon = PoolVector2Array([Vector2(0, 0), Vector2(rect.size.x, 0), rect.size, Vector2(0, rect.size.y)])
    oc.occluder = poly
    oc.position = rect.position
    return oc

# Character ke pair ka chhota shadow-caster
func foot_occluder(rx = 16.0, ry = 6.0):
    var oc = LightOccluder2D.new()
    var poly = OccluderPolygon2D.new()
    var pts = PoolVector2Array()
    for i in range(12):
        var a = float(i) / 12.0 * TAU
        pts.append(Vector2(cos(a) * rx, sin(a) * ry - 4.0))
    poly.polygon = pts
    oc.occluder = poly
    return oc

# Screen / node hilao (explosion, flash ke saath).  yield(Util.shake(node, 6.0, 0.5), "completed")
func shake(node, strength = 6.0, dur = 0.5):
    var origin = node.position
    var t = 0.0
    while t < dur:
        var k = 1.0 - t / dur
        node.position = origin + Vector2(rand_range(-strength, strength), rand_range(-strength, strength)) * k
        yield(get_tree().create_timer(0.03), "timeout")
        t += 0.03
    node.position = origin

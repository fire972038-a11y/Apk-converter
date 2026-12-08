extends CanvasLayer
# Autoload "WorldFx": POST-PROCESSING (bloom, vignette, grain, chromatic aberration,
# colour grading) + duniya ka rang (saturation) + fade.
# F2 = post-processing on/off,  F3 = realtime shadows on/off

const SHADER_CODE = """
shader_type canvas_item;
uniform float saturation = 1.0;
uniform float vignette = 0.45;
uniform float grain = 0.03;
uniform float aberration = 0.0012;
uniform float bloom = 0.35;
uniform float bloom_threshold = 0.6;
uniform vec3 tint = vec3(1.02, 0.99, 1.04);

float rand(vec2 co) {
    return fract(sin(dot(co, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
    vec2 uv = SCREEN_UV;
    vec2 dir = uv - vec2(0.5);
    float r = texture(SCREEN_TEXTURE, uv + dir * aberration * 6.0).r;
    float g = texture(SCREEN_TEXTURE, uv).g;
    float b = texture(SCREEN_TEXTURE, uv - dir * aberration * 6.0).b;
    vec3 col = vec3(r, g, b);
    vec3 acc = vec3(0.0);
    for (int i = -2; i <= 2; i++) {
        for (int j = -2; j <= 2; j++) {
            vec3 s = texture(SCREEN_TEXTURE, uv + vec2(float(i), float(j)) * SCREEN_PIXEL_SIZE * 6.0).rgb;
            acc += max(s - vec3(bloom_threshold), vec3(0.0));
        }
    }
    col += acc / 25.0 * bloom * 3.0;
    float gray = dot(col, vec3(0.299, 0.587, 0.114));
    col = mix(vec3(gray), col, saturation);
    col *= tint;
    col *= 1.0 - vignette * smoothstep(0.35, 0.95, length(dir) * 1.414);
    col += (rand(uv * 1000.0 + vec2(TIME)) - 0.5) * grain;
    COLOR = vec4(col, 1.0);
}
"""

# Yahan se look tweak karo (post-processing ke default values)
var look = {
    "vignette": 0.45,
    "grain": 0.03,
    "aberration": 0.0012,
    "bloom": 0.35,
    "bloom_threshold": 0.6,
}
var look_tint = Vector3(1.02, 0.99, 1.04)

var post_on = true
var shadows_on = true
var _mat
var _rect
var _fade_layer
var _fade

# RPG "battle aane wala" transition: flash + ghoomta/zoom hota mosaic + iris band
const BATTLE_SHADER = """
shader_type canvas_item;
uniform float progress = 0.0;
void fragment() {
    vec2 uv = SCREEN_UV - vec2(0.5);
    vec2 asp = vec2(1.7778, 1.0);
    float r = length(uv * asp);
    float ang = progress * progress * 7.0 * (1.0 - clamp(r * 1.2, 0.0, 1.0) * 0.6);
    float sn = sin(ang);
    float cs = cos(ang);
    uv = vec2(cs * uv.x - sn * uv.y, sn * uv.x + cs * uv.y);
    uv = uv / (1.0 + progress * 2.2);
    float blocks = mix(540.0, 26.0, progress);
    vec2 g = vec2(blocks * 1.7778, blocks);
    vec2 q = (floor((uv + vec2(0.5)) * g) + vec2(0.5)) / g;
    q = clamp(q, vec2(0.001), vec2(0.999));
    vec3 col = texture(SCREEN_TEXTURE, q).rgb;
    float inv = step(0.5, fract(progress * 5.0)) * 0.4 * (1.0 - progress);
    col = mix(col, vec3(1.0) - col, inv);
    float iris = smoothstep((1.0 - progress) * 1.05, (1.0 - progress) * 1.05 + 0.08, r);
    col = col * (1.0 - iris);
    COLOR = vec4(col, 1.0);
}
"""
var _battle_layer
var _battle
var _battle_mat
var _flash_layer
var _flash

func _ready():
    layer = 20
    var sh = Shader.new()
    sh.code = SHADER_CODE
    _mat = ShaderMaterial.new()
    _mat.shader = sh
    _rect = ColorRect.new()
    _rect.rect_size = Vector2(1280, 720)
    _rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _rect.material = _mat
    add_child(_rect)
    _fade_layer = CanvasLayer.new()
    _fade_layer.layer = 100
    add_child(_fade_layer)
    _fade = ColorRect.new()
    _fade.rect_size = Vector2(1280, 720)
    _fade.color = Color(0, 0, 0, 0)
    _fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _fade_layer.add_child(_fade)
    _flash_layer = CanvasLayer.new()
    _flash_layer.layer = 110
    add_child(_flash_layer)
    _flash = ColorRect.new()
    _flash.rect_size = Vector2(1280, 720)
    _flash.color = Color(1, 1, 1, 0)
    _flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _flash_layer.add_child(_flash)
    _battle_layer = CanvasLayer.new()
    _battle_layer.layer = 105
    add_child(_battle_layer)
    var bsh = Shader.new()
    bsh.code = BATTLE_SHADER
    _battle_mat = ShaderMaterial.new()
    _battle_mat.shader = bsh
    _battle = ColorRect.new()
    _battle.rect_size = Vector2(1280, 720)
    _battle.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _battle.material = _battle_mat
    _battle.visible = false
    _battle_layer.add_child(_battle)
    _apply_look()

func _apply_look():
    for k in look.keys():
        _mat.set_shader_param(k, look[k] if post_on else 0.0)
    _mat.set_shader_param("tint", look_tint if post_on else Vector3(1, 1, 1))

func _unhandled_input(event):
    if event is InputEventKey and event.pressed and not event.echo:
        if event.scancode == KEY_F2:
            post_on = not post_on
            _apply_look()
        elif event.scancode == KEY_F3:
            shadows_on = not shadows_on
            for l in get_tree().get_nodes_in_group("dyn_light"):
                l.shadow_enabled = shadows_on and l.get_meta("shadow")

func set_saturation(v):
    var tw = create_tween()
    tw.tween_property(_mat, "shader_param/saturation", v, 2.0)

func set_saturation_instant(v):
    _mat.set_shader_param("saturation", v)

func fade_out(t = 0.6):
    var tw = create_tween()
    tw.tween_property(_fade, "color:a", 1.0, t)
    yield(tw, "finished")

func fade_in(t = 0.6):
    var tw = create_tween()
    tw.tween_property(_fade, "color:a", 0.0, t)
    yield(tw, "finished")

# ---- WHITE FLASH ("blindness"): flash_in -> kuch badlo -> flash_out
func flash_in(t = 0.15, col = Color(1, 1, 1, 1)):
    _flash.color = Color(col.r, col.g, col.b, _flash.color.a)
    var tw = create_tween()
    tw.tween_property(_flash, "color:a", 1.0, t)
    yield(tw, "finished")

func flash_out(t = 1.2):
    var tw = create_tween()
    tw.tween_property(_flash, "color:a", 0.0, t)
    yield(tw, "finished")

# bloom achanak tez, phir dheere normal (flash ke saath achha lagta hai)
func bloom_punch(amount = 1.4, t = 1.5):
    if not post_on:
        return
    _mat.set_shader_param("bloom", amount)
    var tw = create_tween()
    tw.tween_property(_mat, "shader_param/bloom", look["bloom"], t)
    yield(tw, "finished")

# RPG BATTLE TRANSITION: teen flash -> ghoomta hua mosaic -> kaala screen (fade_in se wapas)
func battle_in():
    Music.sfx("flash", -2.0)
    for i in range(3):
        yield(flash_in(0.05), "completed")
        yield(flash_out(0.07), "completed")
    _battle.visible = true
    _battle_mat.set_shader_param("progress", 0.0)
    Music.sfx("whoosh", -2.0)
    var tw = create_tween()
    tw.tween_property(_battle_mat, "shader_param/progress", 1.0, 1.15)
    yield(tw, "finished")
    _fade.color = Color(0, 0, 0, 1)
    _battle.visible = false

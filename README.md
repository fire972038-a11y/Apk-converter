# Ek Wish Ke Baad — Godot 3.5.3 (v2)

## Kholna
Godot **3.5.3** -> Project Manager -> **Import** -> `project.godot` chuno -> Import & Edit -> **F5**.
(Pehli baar khulne par Godot saari nayi images/audio import karta hai, thoda ruko.)
Purani GPU ho aur chale nahi: Project Settings -> Rendering -> Quality -> Driver -> GLES2 (glow/bloom ke liye GLES3 chahiye).

## Keys
- Chalna: Arrow / WASD | Interact + dialogue: E / Space / Enter | Cycle jump: Space / Up
- **F1** debug overlay (walls, interact points, coords; mouse click par coords Output mein) | **F2** post-fx on/off | **F3** realtime shadows on/off | **M** mute

## Flow (v4)
Title -> **Raat ka kamra** (laal dress; lamp ki roshni lamp se) -> 3 cheezein dekho -> khidki par aag -> **aag badhti hai -> safed FLASH -> Fire prakat** -> wish -> chutki + flash
-> **Subah** (Riya bistar se uthti hai) -> chhota Fire -> shocked emoji -> **almira se naya outfit** -> darwaza
-> **Raasta** (Kou ke ghar tak) -> **Kou ka ghar**: lohe ka gate khulta hai -> ghanti -> darwaza khulta hai -> Kou (bina shirt) -> "nange khade ho, training centre" -> Kou haath pakad ke andar le jaata hai
-> **Ghar ke andar** (`house.tscn`): "bahar ke logon ko disturb hoga, main nahakar aata hoon" -> Riya ghar dekhti hai (kitchen, fridge, table, tatami ...) -> **lakdi ka khamba** (2021/2022/2023/Kou, Kou ki height ke nishaan) -> Kou **jacket outfit** mein aata hai -> dono bahar -> end card
(School / Cycle Ride / Barsaat / Lantern scenes project mein hain, abhi flow se juday nahi: baad mein jodenge.)

Scenes: `scenes/title, room, room_morning, street, anime, house, end_card .tscn` (+ school, cycle_ride, rain, lantern)

## EDIT KAISE KAREIN

### 0) Ghar ke andar wala scene (`house.gd`) kaise badlein
- `hp(x, y)` = background image ke **original** coords (1366x768) -> screen. F1 dabake click karo to coords Output mein milte hain.
- Walls / lights / interact points sab `_ready()` mein original coords mein likhe hain. Naya object: `add_interact("naam", hp(x, y), "Label", "_func")` aur `func _func(): yield(Dialog.run(ST.TEXT), "completed")`.
- Kou ka chalna: `_walk_path(actor, [Vector2(x,y), ...], speed)`. Player ke liye bhi `player.walk_to()` hai (cutscene walk, animation chalti hai).
- Kitni der baad chhota Fire khamba ka hint de: `_process` mein `26.0` seconds.

### 1) Story / dialogue  (sabse aasaan)
- Naye scenes (room, subah, raasta, anime, school intro) ka **saara text ek hi file mein**: `scripts/story_text.gd`.
- Har line: `["Naam", "text"]`.  Naam khaali `""` ho to narration. Bas text badlo, kuch aur nahi.
- Purane scenes (cycle_ride, rain, lantern) ke dialogues unki `.gd` file mein hain: `yield(Dialog.say("Naam", "text"), "completed")`.
- **Naam**: protagonist ka naam **Riya** hai. Badalna ho to `story_text.gd` mein `"Riya"` replace karo aur `scripts/dialog.gd` ke `PORTRAITS` mein key badlo.
- Dialogue ke saath chehra (portrait): `assets/ui/portrait_riya.png, portrait_fire.png, portrait_fire_mini.png, portrait_kou.png` (160x160). Naya naam chahiye to `dialog.gd` -> `PORTRAITS` mein ek line jodo.

### 2) Sprite badalna
Files: `assets/sprites/<prefix>_<south|north|east|west>.png` — har file **ek row, 8 frames** (width = sheet width / 8, koi bhi size). Pair frame ke neeche (~97% height) aur beech mein.
| prefix | kaun |
|---|---|
| `tara` | Riya ka **laal dress** (shuruaat, almira se pehle) |
| `tara_futaba` | Riya ka **naya outfit** (almira ke baad): peach hoodie, bag, towel (naye walk GIFs se) |
| `fire` | Fire (bada, room wale scenes) |
| `fire_mini` | chhota udta Fire (subah ke baad ke saare scenes) |
| `kou` | Kou (bina shirt, kandhe par towel) — naya walk GIF version |
| `kou_jacket` | Kou nahane ke **baad** (teal jacket, bag) — `house.gd` mein khamba ke baad aata hai |
| `kou_uniform` | Kou ka purana placeholder (baad ke scenes ke liye) |
- Size: `scripts/sprite_util.gd` -> `EXTRA_SCALE` (chhota Fire abhi `0.72`). Kisi scene mein alag size: `street.gd` -> `STREET_SCALE`, `anime.gd` -> `SC`.
- Naya character: `spawn_npc("naya", Vector2(x, y))` + `naya_south/north/east/west.png`.
- **Fire ka apna model** daalna ho: `fire_south/north/east/west.png` (aur `fire_mini_*`) usi naam se replace + `assets/ui/portrait_fire.png`. Code nahi badalna.
- Outfit change kaise hota hai: `room_morning.gd` -> `_wardrobe()` -> `player.set_outfit("tara_futaba")`. Naya outfit `GameState.outfit` mein yaad rehta hai, to aage ke saare scenes mein wahi dikhta hai.
- Chhota Fire udna: `npc.gd` (hover `sin`), `fly_to()` / `follow()`.

### 3) Background badalna
| File | Size | Kahan use |
|---|---|---|
| `assets/bg/room_day.png` | 960x700 | kamra (raat + subah) |
| `assets/bg/door_shoji.png` | 44x206 | kamre ka darwaza (jagah: `room_base.gd` -> `DOOR_POS`) |
| `assets/bg/street_kou.png` | 1280x720 | bahar ka raasta (Kou ka ghar) |
| `assets/bg/house_inside.png` | 1280x720 | Kou ke ghar ke **andar** ka top-down background (`house.gd`) |
| `assets/bg/anime_gate.png` | 1280x720 | Kou ke ghar ka close-up |
| `gate_gap.png, gate_leaf_l.png, gate_leaf_r.png` | 194x166 | lohe ka gate: peeche ka path + 2 patte (animation: `anime.gd` -> `_open_gate`, `GATE_POS`) |
| `door_inside.png, door_leaf.png` | 108x166 | main door: andar ka andhera + darwaze ka patta (`_bell`, `DOOR_POS`) |
| `school_night.png, rain_stop.png, lantern_night.png` | 1280x720 | purane scenes |
- Image badalne ke baad **F1** dabao, jagah par click karo -> Output mein coords milte hain. Phir us scene ki `.gd` mein walls / lights / `add_interact` ke coords adjust karo.
- Street/anime mein `sp(x, y)` / `ap(x, y)` = original image coords -> screen.

### 4) Music (BGM) aur Sound effects
- `assets/audio/` mein `title, room, fire, morning, street, anime, school, ride, rain, lantern, end`. **.ogg > .mp3 > .wav** priority, loop automatic. Apni file usi naam se rakh do.
- Naya track: `Music.play("naam")` -> `assets/audio/naam.ogg`.  Volume: `music.gd` -> `base_db`.
- SFX `assets/audio/sfx/`: `blip, interact, star, jump, hit, step, wish, drop, whoosh` + **naye**: `snap` (chutki), `flash`, `ignite` (aag), `door`, `chime` (outfit), `pop` (emoji), `flutter` (Fire udna), `alarm`, `sparkle`, `gate` (lohe ka gate), `bell` (ghanti), `shower` (nahane ki awaaz).
- Naya SFX kahin bhi: `Music.sfx("naam", -4.0)`.

### 5) Light, shadow, post-processing, flash
- **Desk lamp ki roshni**: `room_base.gd` -> `LAMP_POS` (bg ke andar lamp ke coords) aur `add_lamp_light()`. Desk ka occluder layer 2 par hai, taaki lamp ki roshni desk se na ruke.
- Har scene ke `_ready()` mein: `setup_lighting(Color)` = ambient, `add_light(pos, color, energy, radius, shadow)` = realtime light, `add_occluder(Rect2)` = shadow daalne wali cheez.
- Post-process look: `world_fx.gd` -> `look = {...}` (vignette, grain, aberration, bloom).
- **Flash** (safed andha-pan): `yield(WorldFx.flash_in(0.15), "completed")` -> kuch badlo -> `yield(WorldFx.flash_out(1.5), "completed")`. Scene badalte waqt: `leave_white("res://scenes/x.tscn")`.
- `WorldFx.bloom_punch(1.8, 2.5)` = bloom achanak tez. `yield(Util.shake(node, 7.0, 0.4), "completed")` = hilna.
- Aag badhna: `flame_glow.gd` (`start_grow`, `vanish`). Chutki ring: `fx_snap.gd`. Emoji: `emoji_pop.gd`. Sakura: `petals.gd` (`count`, `wind`).

### 6) Scene ka flow badalna
- Ek scene se doosre par: `leave("res://scenes/xyz.tscn")`  (fade) ya `leave_white(...)` (flash).
- Naya scene: `scenes/` mein `.tscn` (Node2D + script) banao, script `extends "res://scripts/level_base.gd"`.

### Running game ko live dekhna
Game chalate waqt Scene dock mein **Remote** tab -> saare nodes (lights, characters) live edit.

## Font
`assets/fonts/ui.ttf` (Poppins, OFL). Koi bhi .ttf usi naam se rakh do.


## v5 update (naye walk-sprites + ghar ka background)
- **Kou (towel/bina shirt)**: `assets/sprites/kou_{south,north,east,west}.png`  <- `down/up/kou_right/left_walk.gif` se
- **Kou (nahane ke baad, jacket)**: `kou_jacket_*.png`  <- `jacket_kou_*_walk.gif` se
- **Riya (Futaba outfit)**: `tara_futaba_*.png`  <- `futaba_*_walk.gif` se
- Har sheet = 8 frames, 10 fps (GIF ke 100ms jaisa). Size purane sheets ke barabar rakha hai, isliye scenes mein size nahi badla.
- **Ghar ka background** `assets/bg/house_inside.png`: magenta border aur Gemini sparkle watermark hata diya. Coordinates same hain, `house.gd` ka `hp()` nahi badla.
- **house.gd**: ab Kou aur Riya darwaze se haath pakde andar chalte hue aate hain, aur "Ye kya kar rahe ho?!" par Riya ke sar par shocked emoji aata hai.

### GIF se naya sheet banana
Har direction ka GIF = 8 frames. Background ek rang ka ho to hata ke `<naam>_south/north/east/west.png` (ek row, 8 frame) bana lo, aur `scripts/sprite_util.gd` mein `EXTRA_SCALE` mein naam daal do.


## v6 update: Metro + Runner mini-game + QTE
**Flow (house ke baad):** Kou ka ghar -> **Metro (phase 1)**: north se aao, left ticket machine -> "bag ghar par bhool gayi" + Kou ka "KYAAA!!"
-> **RPG battle transition** -> **RUNNER (Riya)**: station se Kou ke ghar tak, normal -> **Ghar (kitchen table par bag)** ->
**RUNNER (Kou)**: ulta wapas, tez aur hard (2 lives) -> **Metro (phase 2)**: west ticket machine -> electronic gate -> seedhi ke paas train
-> Riya Kou ka haath pakadti hai -> **QTE** (slow-motion, 3 levels) -> train ke andar -> end card.

**Naye files:** `scripts/runner.gd` (+ `runner_fx.gd`), `metro.gd`, `qte.gd`, `house_bag.gd`; scenes `runner/metro/house_bag.tscn`;
assets `assets/runner/*` (level ke layers tiles, Kou/Riya runner frames, obstacles), `assets/bg/metro_station.png`.

**Runner controls:** Space / Up / W / E = jump | Down / S = slide (jhukna).  Cone, bin, puddle, gend, kutta = jump.  Sign / branch (upar se latakte) = slide.
Kutta peeche padta hai (chase zone): hit hone par kutta qareeb aata hai, bahut qareeb aaya to pakde gaye -> checkpoint (seam, x=2400) se dobara.

**Edit kaise:** `scripts/runner.gd` ke upar `MODES` dictionary: `speed`, `lives`, `chase` (kutta kahan se kahan), `obs` (obstacle ka x aur type).
Naya obstacle type: `_make_obs()` mein jodo. QTE ki speed / zone: `scripts/qte.gd` ke `SPEEDS`, `ZONES`, `MARKERS`.
Metro ki walls/interact points: `scripts/metro.gd` (F1 dabake click karo, coords Output mein aate hain).
Transition: `GameState.goto_battle(path)` ya `leave_battle(path)`; look `world_fx.gd` ke `BATTLE_SHADER` mein.
Debug shortcut (test ke liye): Godot mein scene seedha chalao -> `runner.tscn` (mode `riya`), `metro.tscn`, `house_bag.tscn`. Mode badalne ke liye `GameState.flags["runner_mode"]="kou"`.

# Character Workflow — Real Fish → Godot Skeleton2D Rig

Pipeline to turn real fish video into consistent, rig-driven Godot characters.

Core principle: **separate structure from style**. Build skeleton from real motion. Generate ONE colored hero image. Slice into parts. Animate via `Skeleton2D` bone transforms (+ `Polygon2D` mesh deform for smooth body bend).

**No sprite sheets.** Scale-free, tiny memory, animations editable live in Godot editor.

---

## Stage 1 — Reference Video

**Goal:** real motion data for one species.

- Find side-view footage of target fish (aquarium tanks ideal — clean background, perpendicular camera).
- Required clips: idle swim, turn left, turn right, U-turn, accel/dart, deceleration.
- 30fps+ preferred. 5–10 seconds per action enough.
- Save to `references/video/<species>/<action>.mp4`.

**Reject:** top-down angles, heavy occlusion, motion blur, fisheye lens.

---

## Stage 2 — Frame Extraction & Filter

**Goal:** clean pose stills, side-profile only.

```bash
ffmpeg -i references/video/<species>/swim.mp4 -vf fps=10 references/frames/<species>/swim_%03d.png
```

**Manual filter pass:**
- Keep only frames where fish body axis ⊥ camera (pure side view).
- Drop blurry / cropped / overlapping-fish frames.
- Target 8–16 keyframes per action covering full cycle.

Output: `references/frames/<species>/<action>/keyframe_NN.png`

---

## Stage 3 — Skeleton / Rig Definition

**Goal:** structural template independent of style. Maps 1:1 to Godot `Skeleton2D` bones.

Agent reads keyframes, identifies:
- **Bones:** head, body segments (2–4), tail base, tail fin, dorsal fin, pectoral fins (L/R), pelvic fins.
- **Joints / pivots:** head-body, body segments, body-tail base, tail base-tail fin.
- **Bone lengths** (normalized to body length = 1.0).
- **Range of motion** per joint (degrees min/max observed across frames).
- **Parent chain** — Godot `Bone2D` hierarchy.

Output: `resources/rigs/<species>.json`

```json
{
  "species": "angelfish",
  "bones": [
    { "name": "body", "length": 0.45, "parent": null, "pos": [0, 0] },
    { "name": "head", "length": 0.25, "parent": "body", "rom_deg": [-15, 15] },
    { "name": "tail_base", "length": 0.15, "parent": "body", "rom_deg": [-25, 25] },
    { "name": "tail_fin", "length": 0.15, "parent": "tail_base", "rom_deg": [-35, 35] },
    { "name": "fin_pectoral", "length": 0.12, "parent": "body", "rom_deg": [-40, 40] }
  ],
  "anchor": "body_center"
}
```

---

## Stage 4 — SVG Structure Template

**Goal:** geometric blueprint matching rig. No color, no detail.

- Draw flat shapes per bone (ellipses, triangles).
- Group + name each part = bone name (matches Stage 3 JSON).
- Pivot points marked at joint centers.
- Export `resources/templates/<species>_template.svg`.

This SVG = **structure contract**. AI hero image must conform to these proportions. Also doubles as visual reference when building rig in Godot.

---

## Stage 5 — Hero Image (AI Color Pass)

**Goal:** ONE canonical colored character. Side view, neutral pose, all parts visible, T-pose equivalent (tail straight, fins extended).

- Use SVG template as ControlNet input (canny/lineart) OR img2img with low denoise (~0.4).
- Prompt locks: side view, flat shading, game asset, no background, centered, neutral pose.
- Generate batch → pick best ONE.
- Save seed + prompt + model in `resources/heroes/<species>.meta.json` for reproducibility.

Output: `resources/heroes/<species>_hero.png` (transparent bg, power-of-two canvas).

---

## Stage 6 — Part Slicing

**Goal:** split hero into per-bone PNGs ready for Godot `Sprite2D`.

- Open hero in editor (Aseprite / Photoshop / Krita / Inkscape).
- Use SVG template as overlay layer to align cuts.
- Cut along joint lines. Reconstruct hidden edges where parts overlap (clone/heal). Extend ~5px past joint for clean overlap, no gap on bend.
- Each part = separate PNG. Record pivot pixel coords.

Output:
```
resources/parts/<species>/
  body.png        + body.pivot.json        # {"pivot":[120,80]}
  head.png        + head.pivot.json
  tail_base.png
  tail_fin.png
  fin_pectoral.png
  fin_dorsal.png
```

---

## Stage 7 — Godot Skeleton2D Setup

**Goal:** scene-level rig wired and ready to animate.

### Scene structure

```
Fish (Node2D)
└── Skeleton2D
    ├── Bone2D "body"            ← root bone
    │   ├── Sprite2D "body_sprite"   (texture: body.png, offset = pivot)
    │   ├── Bone2D "head"
    │   │   └── Sprite2D "head_sprite"
    │   ├── Bone2D "tail_base"
    │   │   ├── Sprite2D "tail_base_sprite"
    │   │   └── Bone2D "tail_fin"
    │   │       └── Sprite2D "tail_fin_sprite"
    │   └── Bone2D "fin_pectoral"
    │       └── Sprite2D "fin_pectoral_sprite"
└── AnimationPlayer
```

### Steps

1. Add `Skeleton2D` node.
2. Add `Bone2D` children matching rig JSON parent chain. Set bone length via `Length` property and tip via `Set Bone2D Rest`.
3. Use SVG template as background reference (`Sprite2D` on separate layer, hidden at runtime) to position bones.
4. Attach sliced PNG `Sprite2D` as child of each `Bone2D`. Set `offset` = -pivot so part rotates around joint.
5. Click **"Set Rest Pose"** in Skeleton2D toolbar — locks neutral pose.
6. Z-order: set per-sprite `z_index` so far fin behind body, near fin in front, etc.

### Optional — Polygon2D mesh deform (smooth body bend)

For fish where rigid body segments look stiff (long body, eel, shark):
- Convert `body.png` region to `Polygon2D` (Godot's `UV Editor` → polygon trace).
- Add `Skeleton2D` reference in `Polygon2D` inspector.
- Paint bone weights via `Bones` tab (body bone full weight at root, tail_base weight blends toward tail end).
- Result: smooth S-curve bend instead of hinge break.

---

## Stage 8 — AnimationPlayer

**Goal:** author animations keying `Bone2D.rotation` (and `position`/`scale` if needed).

Track per action, looping where cyclic:

| Animation | Loop | Length | Key targets |
|---|---|---|---|
| `swim_idle` | yes | 1.0s | tail_fin rot ±25°, tail_base rot ±10° (offset phase), body slight Y bob |
| `turn_left` | no | 0.4s | head rot -15°, body rot -10°, tail_base counter |
| `turn_right` | no | 0.4s | mirror of turn_left |
| `dart` | no | 0.3s | body scale.x 1.15, fins rot back, tail amp ×2 |
| `brake` | no | 0.3s | fins rot forward 30°, tail amp ↓ |
| `eat` | no | 0.25s | head rot small forward bite, optional mouth bone |
| `die` | no | 1.0s | body rot 90°, modulate alpha→0.3, drift |

Reference Stage 2 keyframes for timing & pose extremes. Use `Bezier` curves for natural motion, not linear.

---

## Stage 9 — Validation

Per character:
- [ ] Rest pose matches SVG template overlay.
- [ ] All cyclic anims loop cleanly (first key == last key).
- [ ] No visible seams at joints during bend (extend slices if seen).
- [ ] Z-order correct from all angles (mirror via `scale.x = -1` test).
- [ ] Pose extremes match reference video keyframes (side-by-side diff).
- [ ] Silhouette readable at target game resolution (zoom out test).
- [ ] ROM clamped — no joint exceeds `rom_deg` from rig JSON.

---

## Stage 10 — Scaling to New Species

Reuse Stages 3–4 rig if body plan similar. Per new species redo:
- Stage 1–2: new video + frames.
- Stage 5: new hero (same prompt skeleton, different species token).
- Stage 6: re-slice.
- Stage 7: duplicate scene, swap part textures, re-position bones.
- Stage 8: tweak ROM + animation amplitudes (eel ≠ angelfish ≠ shark).

Rig families to maintain:
- `rig_round` — angelfish, pufferfish, discus
- `rig_elongate` — barracuda, pike
- `rig_serpentine` — eel, moray (Polygon2D mesh deform mandatory)
- `rig_flat` — flounder, ray

Save base scene per family as `scenes/fish/_base_<family>.tscn`, inherit for species.

---

## Directory Layout

```
references/
  video/<species>/
  frames/<species>/<action>/
resources/
  rigs/<species>.json
  templates/<species>_template.svg
  heroes/<species>_hero.png
  heroes/<species>.meta.json
  parts/<species>/
scenes/
  fish/
    _base_round.tscn
    _base_elongate.tscn
    angelfish.tscn
    barracuda.tscn
scripts/
  fish/
    fish_controller.gd        # picks animation by AI state
```

---

## Runtime Hookup (sketch)

`scripts/fish/fish_controller.gd`:

```gdscript
extends Node2D

@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var skel: Skeleton2D = $Skeleton2D

var velocity := Vector2.ZERO

func _process(delta: float) -> void:
    _update_animation()
    _face_direction()

func _update_animation() -> void:
    var speed := velocity.length()
    if speed < 5.0:
        anim.play("swim_idle")
    elif speed > 200.0:
        anim.play("dart")
    else:
        anim.play("swim_idle")  # speed-scale time_scale by velocity

func _face_direction() -> void:
    if velocity.x != 0:
        scale.x = sign(velocity.x)  # mirror horizontally
```

---

## Why Skeleton2D Beats Sprite Sheets

| | Sprite sheet | Skeleton2D |
|---|---|---|
| File size | Large (N frames × species) | Tiny (~6 PNGs / species) |
| Scale-free | No (pixelates) | Yes |
| New animation | Re-render full sheet | New AnimationPlayer track |
| Tune motion | Re-render | Drag curve in editor |
| Memory | Atlas in VRAM | Few small textures |
| Mirroring | Separate frames or shader | `scale.x = -1` |
| Mesh deform | Impossible | `Polygon2D` + bone weights |

---

## Common Pitfalls

- Skipping Stage 2 filter → rig built from bad angles → broken proportions.
- Hero image not matching SVG template → slicing misaligns → joints visible.
- Forgetting pivot metadata → sprite rotates around wrong point → wobble.
- Slices cut flush at joint → gap visible on bend. **Extend ~5px past joint.**
- Z-order set globally not per-bone → fins render wrong on mirror.
- Linear animation curves → robotic motion. Use Bezier.
- ROM copy-paste between species → unnatural motion (eel ≠ tuna).
- Over-detailed hero → slicing artifacts at small game resolution.
- Rigid `Sprite2D` on long body → stiff. Use `Polygon2D` mesh deform.

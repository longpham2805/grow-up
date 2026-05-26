# Rig Generator Spec — Auto-build Godot Fish Scenes

One-shot tool. Input: rig JSON + SVG template + sliced parts. Output: ready-to-run `.tscn` with Skeleton2D, bones, sprites, Polygon2D mesh deform, AnimationPlayer baseline.

Target: new species onboarding **< 10 min you-time**.

---

## Architecture Choice

Two viable paths:

### Path A — Python CLI (recommended)
- Standalone script. Reads JSON/SVG/PNG. Emits `.tscn` text.
- Pros: easy to iterate, runs in CI, agent-friendly (writes diffs).
- Cons: doesn't live-preview in Godot until reopen.

### Path B — Godot EditorPlugin (GDScript)
- Adds dock + "Generate Fish" button to editor.
- Pros: live preview, gizmos, drag-handles for fixes.
- Cons: GDScript editor API verbose, harder for agent to author.

**Pick A** for now. Promote to B later if manual nudges become frequent.

---

## Inputs

```
resources/rigs/<species>.json              # Stage 3 output
resources/templates/<species>_template.svg # Stage 4, has pivot markers
resources/parts/<species>/                 # Stage 6 PNGs + pivot.json
resources/heroes/<species>_hero.png        # for Polygon2D body (optional)
```

### Required SVG pivot markers

Each bone joint marked in template as:
```xml
<circle id="pivot_body" cx="120" cy="80" r="2" data-bone="body"/>
<circle id="pivot_head" cx="180" cy="78" r="2" data-bone="head"/>
<circle id="pivot_tail_base" cx="60" cy="82" r="2" data-bone="tail_base"/>
```

Generator reads these → bone world positions.

### Required pivot.json per part

```json
{ "pivot": [120, 80], "z_index": 0, "bone": "body" }
```

---

## Outputs

```
scenes/fish/<species>.tscn          # full scene
scenes/fish/<species>_anim.tres     # AnimationLibrary resource
```

---

## CLI

```bash
python tools/rig_generator.py \
  --species angelfish \
  --rig resources/rigs/angelfish.json \
  --template resources/templates/angelfish_template.svg \
  --parts resources/parts/angelfish/ \
  --hero resources/heroes/angelfish_hero.png \
  --out scenes/fish/angelfish.tscn \
  --mesh-deform body,tail_base \
  --base-family round
```

Flags:
- `--mesh-deform <bones>` — bones to render as Polygon2D (smooth bend) instead of Sprite2D
- `--base-family` — inherit from `_base_<family>.tscn`
- `--anim-preset swim,turn,dart,brake,eat,die` — anims to author
- `--dry-run` — print scene tree, don't write

---

## Generator Pipeline

### Step 1 — Parse inputs
```python
rig = json.load("rigs/<species>.json")
pivots = parse_svg_pivots("templates/<species>_template.svg")
parts = scan_parts_dir("parts/<species>/")
```

### Step 2 — Compute bone world transforms
- Root bone = `rig.bones[parent=null]`. Position = pivot from SVG.
- Children: position = parent.pivot. Rotation = vector from parent.pivot → child.pivot.
- Bone length = `dist(this.pivot, tip)` where tip = next child pivot or rig.length × body_size.

### Step 3 — Emit Skeleton2D tree

Template snippet:
```
[node name="Skeleton2D" type="Skeleton2D" parent="."]

[node name="body" type="Bone2D" parent="Skeleton2D"]
position = Vector2({x}, {y})
rest = Transform2D(1, 0, 0, 1, {x}, {y})
length = {length}
auto_calculate_length_and_angle = false

[node name="body_sprite" type="Sprite2D" parent="Skeleton2D/body"]
texture = ExtResource("body_tex")
offset = Vector2({-pivot_x}, {-pivot_y})
z_index = {z}
```

Recurse for children.

### Step 4 — Polygon2D mesh deform (for `--mesh-deform` bones)

For each bone in mesh-deform list:
1. Trace part PNG alpha → polygon outline (use `cv2.findContours` or `Pillow` + simplification).
2. Tessellate to triangles (e.g., `triangle` Python lib).
3. For each vertex, compute weights to all bones via **inverse-distance to bone segment**:
   ```python
   def vertex_weights(v, bones):
       dists = [point_to_segment_dist(v, b.head, b.tail) for b in bones]
       inv = [1/(d+epsilon) for d in dists]
       total = sum(inv)
       return [w/total for w in inv]
   ```
4. Apply falloff cutoff: drop bones with weight < 0.05, renormalize.
5. Emit `Polygon2D` node with `bones`, `polygon`, `uv`, `internal_vertex_count`.

```
[node name="body_mesh" type="Polygon2D" parent="Skeleton2D/body"]
texture = ExtResource("body_tex")
polygon = PackedVector2Array(...)
uv = PackedVector2Array(...)
skeleton = NodePath("../..")
bones = [NodePath("../"), PackedFloat32Array(1.0, 0.95, 0.8, ...), ...]
```

### Step 5 — AnimationPlayer baseline

For each preset in `--anim-preset`:
- Generate keyframes from rig ROM + preset templates (below).
- Bezier transitions via `transitions = PackedFloat32Array(0.5, 0.5, ...)` (ease-in-out).
- Length per preset table in `CHARACTER_WORKFLOW.md` Stage 8.

#### Preset templates

```python
PRESETS = {
    "swim_idle": {
        "length": 1.0, "loop": True,
        "tracks": [
            ("tail_fin:rotation", sine_wave(amp_deg=25, phase=0)),
            ("tail_base:rotation", sine_wave(amp_deg=10, phase=0.25)),
            ("body_sprite:position:y", sine_wave(amp=2, phase=0.5)),
        ],
    },
    "dart": {
        "length": 0.3, "loop": False,
        "tracks": [
            ("body:scale:x", [1.0, 1.15, 1.0]),
            ("tail_fin:rotation", [0, 50, -50, 0]),
            ("fin_pectoral:rotation", [0, -60, -60]),
        ],
    },
    # ... turn_left, turn_right, brake, eat, die
}
```

`sine_wave(amp, phase)` returns `(times[], values[])` over preset length.

### Step 6 — Validation pass

After scene write:
- Re-parse output `.tscn`. Check:
  - All bones have parent in tree.
  - All sprite offsets within texture bounds.
  - Polygon2D vertex count ≤ 256 (Godot soft limit for perf).
  - Animation keyframes ROM-clamped (no rotation outside `rom_deg`).
- Fail loud with line numbers.

### Step 7 — Open in Godot to verify (optional)

```bash
godot --headless --quit --path . scenes/fish/<species>.tscn
```

Catches parse errors before manual open.

---

## File Layout

```
tools/
  rig_generator.py
  rig_lib/
    svg_parser.py        # pivot marker extraction
    bone_math.py         # transform composition
    polygon_trace.py     # PNG → polygon + tessellation
    weight_solver.py     # distance falloff bone weights
    tscn_emitter.py      # text scene serializer
    anim_presets.py      # PRESETS dict + sine_wave helper
    validator.py
tests/
  fixtures/
    angelfish/           # canonical sample → expected .tscn
  test_generator.py
```

---

## Build Order (suggested)

1. **MVP — Sprite2D only** (no mesh deform, no anims): parse rig + SVG pivots, emit Skeleton2D tree with attached Sprite2D parts. Verify visually in Godot.
2. **AnimationPlayer presets**: add swim_idle + dart. Iterate curves until "feels right" → bake into PRESETS.
3. **Polygon2D mesh deform**: add for body bone first. Tune weight falloff epsilon.
4. **Remaining anims**: turn_left/right, brake, eat, die.
5. **Validation + headless verify**: CI gate.
6. **Scaling**: run on 3 species (round, elongate, serpentine families) to find edge cases.

---

## Dependencies

```
pip install pillow opencv-python svgpathtools triangle numpy
```

Or pure-stdlib + regex SVG parser if avoiding deps (SVG markers = simple `<circle>` tags).

---

## Non-Goals

- **Live Godot integration** — Path B. Defer.
- **Hand-painted weights** — distance falloff baseline only. Manual touch-up in Godot when needed.
- **IK chains** — not needed for fish. Add later for legged characters.
- **Multi-resolution variants** — Godot handles scale natively via `Camera2D.zoom`.

---

## Success Metric

New species pipeline time:
- Stage 1 (video find): 20 min you
- Stage 2 (frame filter): 10 min you
- Stage 3+4 (rig + SVG): agent autonomous
- Stage 5 (hero pick): 10 min you
- Stage 6 (slicing): 15 min you + agent assist
- Stage 7 (Godot scene): **`rig_generator.py` < 5 sec** + 5 min visual check
- Stage 8 (anim polish): 10 min you (dart + die only)

**Total per species: ~70 min you-time** (down from ~4 hrs manual).

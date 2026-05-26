```markdown
# 🐟 Fish Design Workflow for AI-Generated Game Assets

A structured pipeline to create **consistent, scalable fish designs and animations** for a “fish eat fish” style mobile game.

---

## 🎯 1. Define a Fish Design System (DO NOT SKIP)

Before generating anything, lock your visual rules.

### Core Variables
- **Shape language**: simple geometric — oval / teardrop / diamond body. Predator = elongated + sharper tail. Prey = rounder + softer fins.
- **Eyes**: small black dot + tiny white highlight. NO large cartoon eyes. Single eye visible (side view).
- **Fins/Tail**: flat shapes, often contrasting accent color, slight asymmetric curves. No feathering.
- **Color palette**: 2–4 flat colors per fish. One body base + 1–2 accent stripes/spots + fin color. Saturated but soft (coral, teal, mustard, magenta, sky blue).
- **Outline**: NONE. Shapes defined by color blocks only.
- **Shading**: NONE. Pure flat fill. Optional single subtle gradient on body (≤2 stops, low contrast) — no highlights, no shadows.
- **Patterns**: stripes, dots, scallop scales — drawn as solid shapes, not textures.
- **Perspective**: strict side view, facing right (mirror for left).
- **Proportions**: head ~30%, body ~50%, tail ~20% of length.

### Reference Style
Flat vector illustration (iStock/Freepik tropical fish set). Think children's book + modern infographic. No realism, no painterly shading.

### Example Spec
```
Style: flat vector, no outline, no shading
Perspective: side view, facing right
Eyes: 3–4px black dot + 1px white highlight
Body: oval/teardrop, single flat color or 2-stop gradient
Accents: 1–2 stripes or dot rows in contrast color
Tail/Fins: flat triangular or scalloped shapes, accent color
Palette: 2–4 colors, saturated-soft (coral #FF7A6B, teal #4FB3B8, mustard #F2C14E, magenta #D4427E, sky #6FA8DC)
```

---

## 🎨 2. Generate a “Master Fish” (Single Pose)

Create ONE perfect fish first.

### Tools
- MidJourney / DALL·E / Stable Diffusion

### Prompt Example
```
flat vector tropical fish, side view facing right,
NO outline, NO shading, pure flat colors,
simple geometric body (oval/teardrop),
small dot eye with white highlight,
2–4 saturated-soft colors, decorative stripes or dots,
modern infographic / children's book style,
transparent background, centered, game asset
```

### Negative Prompt
```
outline, black border, realistic, 3D, shading, gradient mesh,
highlights, shadows, texture, scales detail, big cartoon eyes,
painterly, watercolor, photorealistic
```

👉 Generate multiple → choose ONE as your **canonical fish**

---

## 🔒 3. Lock Style Consistency (Critical Step)

### Option A (Recommended)
- Use **image-to-image / reference image**
- Strength: ~0.3–0.5

### Option B
Keep identical:
- Prompt
- Seed
- Model
- Aspect ratio

👉 Goal: Every new image must look like the SAME fish

---

## 🧩 4. Break Fish into Parts (for Animation)

Instead of full frames, split into:

- Body (static)
- Tail (animated)
- Fins (animated)
- Mouth (state-based)

### Why?
- Easier animation in game engine
- Smaller spritesheets
- Reusable parts

---

## 🎬 5. Generate Animation Frames (Controlled)

Generate frames per action, not randomly.

### Swim Cycle
- Tail: left → center → right
- Body stays identical

### Eat
- Mouth: open → closed
- Slight squash/stretch

### Speed Boost
- Body stretched forward
- Fins angled backward

### Death (Be Eaten)
- Rotate body
- Fade or desaturate

---

## 🧠 Advanced Prompt Strategy

Instead of:
```

fish swimming frame 1
fish swimming frame 2

```

Use:
```

same fish as reference, tail slightly bent left
same fish, tail centered
same fish, tail bent right

```

👉 Control **small changes**, not full regeneration

---

## 🧱 6. Assemble Sprite Sheet

### Tools
- TexturePacker
- Aseprite
- Photoshop

### Requirements
- Same canvas size
- Same anchor point (VERY important)
- Consistent spacing

---

## 🎮 7. Import into Game Engine

### Best Practices
- Uniform frame size
- Organized animation names:
  - `swim`
  - `eat`
  - `boost`
  - `die`
- Set correct pivot/offset

---

## 🔁 8. Scale to Multiple Fish Types

Reuse the system.

### Only change:
- Color palette (body + accent)
- Body silhouette (oval / teardrop / diamond / koi-elongated)
- Fin/tail shape (triangular / scalloped / flowing)
- Pattern (stripes / dots / scales / solid)
- Size ratio (predator larger, prey small + schooling)

### Keep:
- Flat vector style (no outline, no shading)
- Side-view perspective
- Dot-eye + highlight convention
- Palette saturation level
- Proportion rules (30/50/20)

👉 This ensures consistency across 10–50+ fish types

---

## ⚠️ Common Mistakes

- ❌ Generating full spritesheets in one prompt
- ❌ Changing prompts between frames
- ❌ No fixed perspective
- ❌ No reference reuse
- ❌ Over-detailed textures (bad for mobile)

---

## 🚀 Optional Advanced Pipeline

### Option 1: Procedural Generator
- Input: base fish PNG
- Output: variations (color, tail movement, etc.)

### Option 2: Vector-Based System (Recommended for Scale)
- Use SVG fish
- Animate via code instead of spritesheets

👉 Better performance + easier scaling

---

## ✅ Summary

1. Define style system  
2. Create ONE master fish  
3. Lock consistency with reference  
4. Break into parts  
5. Generate controlled animation frames  
6. Build spritesheet  
7. Import into engine  
8. Scale variations  

---

This workflow ensures:
- Visual consistency
- Faster iteration
- Scalable asset generation
- Game-ready animation structure
```

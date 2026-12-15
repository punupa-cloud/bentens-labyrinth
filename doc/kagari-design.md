# Kagari — Canonical Visual Design v1.0

**Project:** Benten's Labyrinth  
**Status:** LOCKED character design; no redesigns without explicit approval.  
**Primary image reference:** `Kagari – Charakterdesign-Referenzblatt(1).png` (user-provided).  
**Priority rule:** The primary image takes precedence over later generated concept/reference sheets. Where a detail cannot be resolved at small scale, consult the full-body views in the primary image. Preserve visible design, not accidental additions from other generations.

## Layout and source views
- The source image has four large full-body views from left to right: playful dynamic pose, neutral front, side profile, and back; plus a larger upper-body portrait and three simplified top-down exploration views (front, side, back) on the right.
- The full-body neutral front, side, and back views are authoritative for costume construction and placement.
- The simplified top-down views are authoritative for *which* features should survive into small exploration sprites, not for adding costume elements.

## Identity, proportions and demeanor
- Anime-style young heroine; compact, slightly chibi/stylized proportions in the full-body views; top-down exploration variant is more chibi with a very large head relative to the short body.
- Personality is mischievous, playful, energetic, slightly reckless. Relaxed, cheeky grin with a small visible fang in the dynamic view; bright amber-orange eyes.

## Locked head and hair
- **Base hair:** abundant, shoulder-length, dark plum-purple; broad voluminous silhouette with pointed, irregular, outward-flipping tufts, especially at the sides and nape. Not long all over; no ponytail or braid.
- **Bangs:** thick, uneven, jagged layered fringe over forehead; forehead/eyes remain visible.
- **Top curl:** a single conspicuous curved ahoge rising from the crown, curled toward the character's left (viewer left in front view).
- **Asymmetric dyed lock:** one separate long lock hanging from Kagari's **left side** (viewer right in the front view), transitioning from plum into vivid red-orange near its lower half/tip; curves and swings outward. It should remain a *single obvious shape*, not multiple red streaks or uniformly red hair.
- **Fox mask:** an off-white/white kitsune mask tilted onto Kagari's **left upper side** of the head (viewer right in the front view), above temple/ear level, worn off the face. Two prominent triangular ears; large simple red eye/cheek markings and red detailing. It is not a live animal feature and there are no actual fox ears or tail.
- **Face:** amber/gold-orange eyes, dark lashes/eyebrows, lively open grin / visible small fang in expressive view, skin peach, subtle blush. For neutral front, smile remains playful.

## Locked outfit
- **Haori:** short, open **charcoal-black** wide-sleeved jacket, with saturated red-orange inside lining and red hems/cuffs. Relaxed open silhouette, flaring/trapezoidal lower panels, especially in action. Black is the dominant outside color; red shows on the inside of sleeves and lower edge.
- **Back mark:** **exactly one** large, simple **five-petal gold flower** crest centered high on the rear haori, between the shoulder blades. No other gold flowers/patterns across front, sleeves, hem or back.
- **Inner top:** off-white/cream crossed-collar kimono/kosode top with a dark outline at the crossed neckline; visible central V.
- **Waist:** wide bright gold obi sash around torso, tied at front with a compact saturated red bow/knot and short red cords. **Never** a giant gold bow.
- **Bottom:** very dark charcoal/black short shorts with narrow gold trim along the lower hems.
- **Legs:** exposed peach thighs; white/off-white cloth leg wraps from below the knees down to ankles, visibly banded diagonally, secured with conspicuous bright red ties/bows near the upper calf.
- **Footwear:** raised brown wooden **geta**, with red straps; soles are blocky and clearly elevated.

## Accessories and arrangement
- **Blue ink pot:** a small but unmistakable bright cobalt/ink-blue glass bottle, hanging by a short strap from Kagari's **right hip** (viewer left in the front view). The illustration shows a simplified blue bottle with a lighter rectangular highlight.
- **Spare brush:** slim calligraphy brush hanging from her **left hip** (viewer right in the front view), with small brown/gold shaft and cream brush end. Distinct from large polearm.
- **Giant brush polearm:** tall brush, roughly equal to or taller than her body in static sheet, held upright on Kagari's **right side** (viewer left in front view). Long dark brown wooden shaft; red cord wrapping near ferrule; gold metal ferrule/connection; large cream bristle tuft with distinct bold red-orange ink-dipped upper tip and pointed silhouette; red tassel hangs near the ferrule and another tassel or cord end is visible near the bottom. Maintain its recognizable brush shape, not a spear or torch.

## Fixed front/back spatial anchors
- **Front, viewer left:** upright oversized brush, blue ink pot on hip.
- **Front, viewer right:** high tilted fox mask, long red-orange hair lock, spare waist brush.
- **Back:** thick plum hair over collar, single gold flower crest centered on back, red-lined hem and sleeve edges; white wrapped legs, red calf ties and elevated geta. Brush visible alongside silhouette when held.
- **Side profile:** long red-dipped lock hangs on the side toward the face, mask remains perched above the side of hair; haori sleeve/hem remains broad and short.

## Color authority
- Pixel assets use the **approved Palette v2.1 (65 indexed colors)**. The palette is applied during conversion (see "How the art is made"). Source art does not need to use it: draw with the colours of the primary image.
- For concept illustrations preserve the source's visible look: dark plum-purple hair, red-orange lock/lining, creamy mask/top/wraps, gold sash/crest/ferrule, warm peach skin, bright blue ink bottle, deep brown brush/wooden geta.
- Preferred key palette indices in the v2.1 list: hair fill #33 `#6D4B86`, hair shadow #9 `#58366C`, highlight #10 `#8660A0` (all material ramps in `art-assets.md`, section 2; nothing darker than #9 on the hair); brush bristles #8 `#F4EFE6` with shadow #54 `#C7C5CE`, never skin colour; outline #1 `#14121D`; red #13 `#D8402E`; gold #17 `#E9B744`; off-white #8 `#F4EFE6`; skin #20 `#F7D8C0` and shadow #21 `#C99479`; ink blue #23 `#5B7FD6`.

## How the art is made
- The game runs at 480×270 pixels, scaled ×4 to 1920×1080. It has three kinds of screens: exploration (Kagari walks through dungeon rooms, seen from slightly above), the fight screen (Kagari on the left facing an enemy on the right), and the result, shop and other screens (a large picture of Kagari next to the text).
- **ChatGPT draws the source art. Claude converts it into pixel art in code.** Claude removes the background, scales the drawing down to the target size, maps every pixel to Palette v2.1 and cleans it up by hand. ChatGPT never makes pixel art itself.
- Source art rules:
  - One large image (for example 1024×1024), full body, centred, with margin. Several poses go in one wide image only when a prompt asks for it, same size and on the same baseline.
  - Flat pure green `#00FF00` background, nothing else in that colour, no ground shadow, no text or labels.
  - Bold shapes, clear dark outlines, flat cel shading: per material one base colour plus at most a shadow, a deep shadow and a highlight.
  - No gradients, glow, textures, noise, motion blur or soft lighting.
  - Details that are too small for the target size get lost in conversion, so the shapes that matter must be big and clear.
  - Draw key poses only, never every frame of an animation; in-betweens are made in pixel space. The poses of one animation go into one wide image, at the same scale and on the same baseline, with the approved base pose as a reference.
  - Shade white cloth (mask, inner top, leg wraps, brush bristles) in cool light grey, never pink or warm beige.
  - Show folds on the black haori and shorts in dark grey, never brown or olive.
  - Brush bristles cream, clearly lighter than skin.
  - Bare feet in the geta: skin, red strap, dark wooden sole. No socks or white on the feet.
  - Anime face: the eyes carry the expression, the mouth stays small. No wide grins with rows of teeth, except for big moments such as an attack.
  - These rules come from converting the first sprites (22.11.2026); the full list, with palette indices, is in `art-assets.md`, sections 2 and 4.

## Detail grades
Kagari exists in three detail grades. All three show the same design. Each grade gets its own source drawing.

| Grade | Size | View | Source art |
|---|---|---|---|
| Exploration sprite | 32×44 | Front, back, right, left; slightly top-down chibi with a very large head | Simplified top-down views of the primary image |
| Combat sprite | about 64×104 | Side view, facing right, fighting stance; full-body proportions, smaller head than exploration | Full-body views of the primary image |
| Illustration | about 188×282, lower legs cut off by the screen edge | Free pose (result screen, shop) | Dynamic pose and portrait of the primary image |

## Exploration sprite translation (design, not a literal pixel map)
- The top-down exploration variant has a larger head, short visible body/legs, slightly visible top of head, and simplified broad hair, mask, lock, obi, bottle, brush and back flower.
- For front, side, back direction sets, preserve the **same items in the same physical positions**, accounting for projection/mirroring. Do not copy front facial features to back.
- If an element cannot fit at 32×44, prioritize in order: hair shape + curl, white/red mask, tall red-tipped brush, red side lock, gold obi, bright blue ink pot, red-trimmed haori silhouette, rear gold crest in back view. Facial detail and thin bandage strokes may be reduced.
- Use a neutral exploration stance for directional production; the dynamic illustration is for personality/expressions, not the walking-pose base.

## Combat sprite translation
- Facing right (toward the enemy). Kagari's right side faces the viewer, so the brush, held in her right hand, is in front of the body; the mask and the red-orange lock are on the far side and show only partly.
- Fighting stance: knees slightly bent, brush angled forward and ready. Same items in the same physical positions as the full-body views.
- At this size the face, the obi bow, the leg wraps with red ties and the geta must stay readable.

## Explicit prohibitions / common generation drift
- NO fox tail or real fox ears.
- NO long floor-length hair, braids, ponytails, pale silver hair, or recolored outfit.
- NO multiple floral motifs, petal embroidery, or decorative flower patterns anywhere except the **one gold flower crest on the back**.
- NO large gold waist bow: gold sash + **small red knot/bow**.
- NO thigh-high stockings, knee boots, or flat zori: **white calf wraps and raised wooden geta**.
- NO changing left/right asymmetries between views.
- NO swapping brush for staff, spear, torch or sword.
- NO adding jewelry, ribbons, dangling ornaments or new details absent from the primary image without approval.
- NO earrings. A tassel earring under the mask appeared in a generated drawing (21.11.2026) and was rejected.
- NO hair longer than shoulder length. The same drawing made the hair longer and fuller than the primary image; follow the primary image.

## Workflow rules
1. Always attach or explicitly reference `Kagari – Charakterdesign-Referenzblatt(1).png` and this specification to new generation/conversion requests.
2. Reproduce the approved garment and silhouette before exploring a new pose or direction.
3. For any proposed design change, list it explicitly and ask for approval rather than silently committing it.
4. Compare outputs against **the primary image**, not against the most recent generated derivative.
5. This file is a durable, portable design record; it is **not** a promise that a model will remember it across conversations without the file being provided again.

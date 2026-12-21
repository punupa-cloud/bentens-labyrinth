# Art Assets: Benten's Labyrinth

What art the game needs, in which size, and by which milestone. ChatGPT draws the source art and Claude converts it into pixel art (see the workflow at the end of this file).

## 1. Rules for every asset

- **Base resolution:** 480×270, scaled up by a whole number (×4 to 1920×1080). All sizes below are in base pixels. Tested with true-scale wireframes on 21.11.2026.
- **Tile size:** 16×16. A room is 11×8 tiles, walls included.
- **Three detail grades** for characters (decided 21.11.2026):

| Grade | Where | Kagari | Enemies |
|---|---|---|---|
| Exploration sprite | Walking through the dungeon | 32×44 | none: in exploration they only appear as a puff of smoke |
| Combat sprite | Fight screen | 80×104 frame (Kagari's attack and hit: 144×144, feet at the same point), three-quarter view facing right towards the enemy | about 64×64 to 96×96, bosses larger |
| Illustration | Result screen, shop, other screens, cut-ins | about 188×282, cut off at the screen's bottom edge (lower legs hidden) | not planned |

- **One fixed palette of 65 colours** for everything (section 2). Every colour in the game comes from this one list. Always give ChatGPT the hex list.
- **Hard edges only:** no anti-aliasing, no soft shadows, no semi-transparent pixels.
- **1-pixel dark outline** around characters, enemies and items.
- **Transparent background,** saved as PNG.
- **Same pixel size everywhere.** Larger pictures (illustrations, boss) are bigger canvases, not finer pixels.
- **Sprite sheets:** equal cells in a grid, one row per direction or animation, frames left to right.
- **Reference:** always attach Kagari's design sheet and `kagari-design.md` (the locked design spec), so every picture shows the same character.

## 2. Palette v2.1 (65 colours)

The reference for all art, worked out with ChatGPT on 20 and 21.11.2026. Index order and hex values are locked: change them only with a new palette version. Files for pixel editors: `bentens-labyrinth-palette-v2.1.gpl` (GIMP format, also read by Aseprite and Pixelorama) and `bentens-labyrinth-palette-v2.1.hex` (Lospec format), in `doc/Art/`.

| # | Hex | Use |
|---|---|---|
| 1 | `#14121D` | Deep black, character outline |
| 2 | `#2B2734` | Charcoal, softer internal outlines |
| 3 | `#263742` | Shared deep shadow: stone, blue and green |
| 4 | `#4A6A7A` | Stone shadow |
| 5 | `#6E8A9A` | Mid stone |
| 6 | `#9CB3C0` | Light stone |
| 7 | `#C9D7DE` | Stone highlight |
| 8 | `#F4EFE6` | Warm white, UI white |
| 9 | `#58366C` | Kagari's hair, main colour |
| 10 | `#8660A0` | Hair highlight |
| 11 | `#B48AC8` | Hair shine, single pixels only |
| 12 | `#9A3A5E` | Ink pink |
| 13 | `#D8402E` | Red: haori lining, ink |
| 14 | `#E68A35` | Torch orange, warm effects |
| 15 | `#7A2E1B` | Deep red-brown |
| 16 | `#B88637` | Gold shadow |
| 17 | `#E9B744` | Gold / obi |
| 18 | `#FFD477` | Amber / torchlight |
| 19 | `#F0A056` | Amber |
| 20 | `#F7D8C0` | Skin base |
| 21 | `#C99479` | Skin shadow |
| 22 | `#415E8F` | Ink blue shadow, deep blue |
| 23 | `#5B7FD6` | Ink pot blue |
| 24 | `#83B9DC` | Water highlight |
| 25 | `#B5BBFA` | Pale periwinkle: water, ice, cool highlights |
| 26 | `#326B58` | Moss green |
| 27 | `#5ABF80` | Slime green |
| 28 | `#A2DF91` | Slime highlight |
| 29 | `#76604B` | Wood brown |
| 30 | `#B58A5F` | Wood light |
| 31 | `#7BE4D2` | Turquoise accent: UI selection, water, special items |
| 32 | `#F28AC2` | Pink accent: UI, effects, rare items |
| 33 | `#6D4B86` | Hair midtone |
| 34 | `#9D76B5` | Bright hair highlight |
| 35 | `#E3B296` | Skin midtone |
| 36 | `#E9959A` | Skin blush, warm accent |
| 37 | `#A62A22` | Red lining shadow |
| 38 | `#F05F4A` | Red highlight |
| 39 | `#8F6424` | Deep gold shadow |
| 40 | `#F6C85E` | Warm gold highlight |
| 41 | `#364C5C` | Stone mid-dark |
| 42 | `#587787` | Stone mid-light |
| 43 | `#3D2552` | Yokai purple shadow |
| 44 | `#8A15D3` | Saturated yokai purple |
| 45 | `#C36BFF` | Violet magic |
| 46 | `#1E6F78` | Teal shadow |
| 47 | `#39A8B3` | Teal base |
| 48 | `#8FF4FF` | Cyan magic |
| 49 | `#1C4A34` | Deep green |
| 50 | `#2E8C54` | Rich green |
| 51 | `#6ED46E` | Slime highlight, acid |
| 52 | `#56545F` | Dark neutral grey |
| 53 | `#8A8B94` | Mid neutral grey |
| 54 | `#C7C5CE` | Light neutral grey |
| 55 | `#FFF1A8` | Pale yellow UI highlight |
| 56 | `#FF6FD8` | Pink magic |
| 57 | `#FF3B8D` | Magenta UI accent |
| 58 | `#4FD0FF` | Bright blue selection |
| 59 | `#2E4CC9` | Deep cobalt |
| 60 | `#FF9C73` | Coral hit effect |
| 61 | `#A14F2A` | Rust and leather |
| 62 | `#A4FFEE` | Mint magic |
| 63 | `#6B1E3C` | Deep maroon |
| 64 | `#E8FF6A` | Electric yellow-green |
| 65 | `#403D49` | Soft dark grey: black fabric soft highlight (v2.1) |

**Usage rules:**
- Outline `#14121D` around characters, `#2B2734` for softer internal outlines.
- **Material ramps (decided 01.12.2026):** every material has one base colour and at most three shading colours: one shadow, one deep shadow and one highlight. A material may use fewer roles; it never uses more, and it never borrows a colour from another material's ramp (for example blush pink on thighs, or orange on the obi). Fixed ramps for Kagari, also in the Aseprite palette `doc/Art/kagari-shading-ramps.gpl`:

| Material | Deep shadow | Shadow | Base | Highlight |
|---|---|---|---|---|
| Hair | none (see below) | #9 `#58366C` | #33 `#6D4B86` | #10 `#8660A0` |
| Skin | #21 `#C99479` | #35 `#E3B296` | #20 `#F7D8C0` | none |
| White (mask, inner top, leg wraps, bristles) | #53 `#8A8B94` | #54 `#C7C5CE` | #8 `#F4EFE6` | none |
| Black fabric (haori, shorts) | none | #1 `#14121D` (also the outline) | #2 `#2B2734` | #65 `#403D49` (soft), #52 `#56545F` (fold edges) |
| Red (haori lining, red lock, ribbons, geta straps, ink tip) | #15 `#7A2E1B` | #37 `#A62A22` | #13 `#D8402E` | #38 `#F05F4A` |
| Gold (obi, shorts hem, brush cap and ferrule) | #39 `#8F6424` | #16 `#B88637` | #17 `#E9B744` | #40 `#F6C85E` |
| Blue (ink pot) | #3 `#263742` | #22 `#415E8F` | #23 `#5B7FD6` | #24 `#83B9DC` |
| Wood (geta, brush shaft) | none | #63 `#6B1E3C` | #15 `#7A2E1B` | #61 `#A14F2A` |

  Not shading, so outside the ramps: eyes (#19 `#F0A056`, #14 `#E68A35`, #18 `#FFD477`), mouth #12 `#9A3A5E`, blush #36 `#E9959A` (cheeks only), the red markings on the mask, and the dark grey collar lines on the inner top.
  Shading is drawn as shapes (bands, cast shadows under overhangs), not as scattered single pixels.
  **Shading style (decided 03.12.2026, from the user's frame 1 of the combat idle v8, full analysis in the pixel workspace `work/idle-v8-shading-analysis.md`):** light from the top right. Big flat planes with straight diagonal edges, no dithering, no pillow shading. Face, mask, inner top, obi and shorts hem stay flat. Cast shadows under overhangs (chin on neck, haori on hand, arm on lining, above the leg ribbons), and a 1-2 px shadow strip down the far (left) edge of each limb. The far leg's wrap is fully in deep shadow. On black fabric the soft highlight #65 is the main lit fill, the base #2 stays only in hidden areas, and #52 is a 1 px rim on top of the shoulders and on single fold edges. Red highlight only on the ink tip. One outline pixel on the lit corner of a shiny object may become a highlight sparkle (the ink pot has one in #24).
  Wood ramp changed 03.12.2026: the old highlight #39 `#8F6424` is gold's deep shadow and read as gold on the geta, so wood got its own shadow (#63) and highlight (#61, rust, same hue as the base). There is no deep shadow: the only darker colours are the outline and black fabric, so the geta's darkest edge is the outline. Empty roles elsewhere are on purpose: hair has no deep shadow (#43 is banned, see below), skin and white have no highlight (their base is already the lightest warm colour), and black fabric's deep shadow is the outline.
- Kagari's hair: no darker colour than #9: #43 `#3D2552` is for yokai and merges with the outline and the black haori at small sizes. The bright highlight #34 `#9D76B5` and the shine #11 `#B48AC8` (hair roles of 22.11.2026) are no longer used: one highlight band in #10. The light comes from the top right in every view, including the back and side views (changed from top left on 03.12.2026 with the combat idle v8 shading; the exploration sprites v2 are still lit from the top left and need reshading). The edges between hair bands may be straight diagonals with even steps (1:1, as in the combat idle v8, 03.12.2026) or follow the round shape of the head; they are never straight horizontal or vertical lines, and never uneven, jagged steps.
- The bristles of Kagari's brushes are cream #8 `#F4EFE6` with light grey #54 `#C7C5CE` as shadow, never skin colour, so the brush head doesn't merge with her hand and face. The red-orange ink tip stays on top.
- White materials (mask, leg wraps, bristles, inner top) are shaded with light grey #54 `#C7C5CE`, never with pink. Pink #36 `#E9959A` is only for blush on skin. Conversions often map soft source shading to pink: check for it after every conversion.
- Black fabric (haori, shorts) shows folds in dark grey #52 `#56545F`, never in brown. Brown on black reads as dirt.
- Leg wraps on combat sprites and larger: diagonal bands in #54 `#C7C5CE`, one band every 4 rows, stepping 1 px down every 2 px, mirrored on the other leg so the bands run across each leg, plus a grey edge on the side away from the light. Anchor the bands to the top of the wrap so they move with the leg.
- Kagari's feet are bare: the wraps end above the ankle, then skin, the red geta strap, the skin of the foot and the dark wooden geta. No white on the foot, or it reads as socks.
- Other assets follow the same four roles (deep shadow, shadow, base, highlight), picked from the palette's ramps (for example stone: #3, #41, #4, #42, #5, #6, #7).
- **Readability (decided 03.12.2026, from the hand cleanup of the combat idle v8 base):** check every cleanup pass and every review against these rules:
  - Few, big, clean shapes instead of many small ones. Flat areas stay flat.
  - No noise: no stray single pixels and no specks of a foreign colour (brown or red dirt on cloth, skin pixels in fabric, stray black pixels).
  - Straight objects are drawn straight: the brush shaft is one solid, even band. A tilt uses clean, even steps.
  - Dark lines inside a shape only where they show its form. Black fabric reads as one shape, outlined at its edges.
  - Small parts (ink pot, obi pattern, brush cap) are simple, clear shapes, not detailed blobs.
- Transparency is true alpha 0, not a palette colour.
- No generated in-between colours, blended edges or partial alpha. This matters more than the palette size: blurred edge pixels make sprites look soft next to clean ones. Portraits and illustrations use the same palette.

**Every pixel is exact.** Sprites are produced by converting source art onto the pixel grid and palette in code (section 4), never taken directly from a generated image.

**History:** v1.0 (32 colours) had purple-grey stones that Kagari's hair blended into. v1.1 moved the stones to blue-grey and merged near-identical reds and whites. v1.2 merged near-identical darks. v2.0 extends to 64 colours for richer shading ramps, enemy colours and effects, and replaced three near-duplicates (#25, #36, #44). The remaining closest pairs are neighbouring steps of the same ramp, which is intended. v2.1 (03.12.2026) adds #65 `#403D49`, a neutral grey halfway between #2 and #52, so black fabric gets a soft highlight step (the palette had only tinted colours in that gap: #22 blue, #43 yokai purple, #41 teal stone). Indexes 1 to 64 are unchanged.

**Tests:** a 16×24 Kagari (20.11.2026) passed all technical checks but looked too plain. On 21.11.2026 the workflow changed to ChatGPT source art plus conversion by Claude: a chibi source converts well at 28×36 and 32×44, a detailed source at combat size (64×104) converts almost cleanly. Wireframes at 480×270 settled the exploration size at 32×44.

## 3. What is needed when

Milestone numbers follow the plan of the second build (requirements, section 9). Milestone 5 (real content) needs no art.

### Milestones 1 to 4 (content, fight screen, saving, boss fight)

Nothing is required: placeholders and Godot's default UI are enough. Optional, to make the fight screen feel real early:

| Asset | Size | Content |
|---|---|---|
| Kagari, combat | 80×104 per frame (attack and hit: 144×144) | Three-quarter view facing right, base pose with the brush resting across her shoulders (approved 21.11.2026). Idle (8 frames, 100/110/170/110 ms repeated, holds at the extremes; inspired by the movement quality of Bridget's idle in Guilty Gear Strive): the body sways and dips, the brush tilts with the shoulders and its tip runs a little late, and the hair follows the head step by step from root to tip. The ahoge tip trails about 1.5 frames behind the sway and dip; the red lock goes from plum to red, tapers from 3 px to a 1 px tip, bows outward and trails up to 2 frames at the tip. Done 21.11.2026 as `kagari-combat-idle-sheet-80x104.png`. **v2 (22.11.2026):** pink shadows on the mask, leg wraps and bristles replaced by light grey, bristles cream instead of pink and skin colour, stray pink removed from the hair and the mask edge, diagonal bands on the leg wraps, and the olive-brown folds on the haori changed to dark grey (rules in section 2). Poses, timing, outlines and the hair highlights unchanged. Delivered as `kagari-combat-idle-sheet-80x104-v2.png` with previews `kagari-combat-idle-v2.gif` and `kagari-combat-idle-preview-4x-v2.gif` next to the v1 files. **v3 (22.11.2026):** bare feet (the white on top of the feet, which read as socks, became skin) and a white speck at the outer end of the shorts hem removed. Delivered as `kagari-combat-idle-sheet-80x104-v3.png`, `kagari-combat-idle-v3.gif` and `kagari-combat-idle-preview-4x-v3.gif`. **v5 (22.11.2026):** new idle face: half-closed eyes (the upper lid lowered 1 row with a thick, flat black lash line, skin-shadow corners on the lower lid, a black flick at each outer corner), a small 4 px smile in #12 `#9A3A5E`, and 2 px of blush under each eye; the bangs hang 1 px lower over her right eye, and the black line between face and red lock is replaced by hair colour. The face follows the head's sway in every frame. Delivered as `kagari-combat-idle-sheet-80x104-v5.png`, `kagari-combat-idle-v5.gif` and `kagari-combat-idle-preview-4x-v5.gif` (v4 was a working step and was not delivered). **v6 (22.11.2026):** the inner top gets a clear crossed collar: two dark grey #52 `#56545F` lines from the neck that meet and continue diagonally (the overlapping panel), a narrower neck V, the haori lapping slightly over the top on the left, and a light grey #54 `#C7C5CE` shadow along the right edge under the haori. Delivered as `kagari-combat-idle-sheet-80x104-v6.png`, `kagari-combat-idle-v6.gif` and `kagari-combat-idle-preview-4x-v6.gif`. **v7 (22.11.2026):** open eyes again (the eyes from v3), because the half-lidded look is too strong to loop through a whole fight and is saved for short moments (see "Reserved expressions" in section 5). The bangs, the outer-corner flicks, the blush and the small smile from v5 stay. Delivered as `kagari-combat-idle-sheet-80x104-v7.png`, `kagari-combat-idle-v7.gif` and `kagari-combat-idle-preview-4x-v7.gif`. **v8 (04.12.2026):** completely re-shaded with the material ramps and the shading style from section 2: light from the top right, big flat planes with straight diagonal edges, the new soft grey #65 on the black fabric, and a wood ramp on the geta and brush shaft. The user cleaned the flat base by hand (straight brush shaft, simpler cap and ink pot, noise removed from shorts, legs and haori), shaded frame 1 by hand and adjusted the eyes (grey eye white on the shadow side, irises brown, orange and a bright #18 bottom row). Claude copied that shading onto frames 2 to 8, and an adversarial Codex review against frame 1 led to 57 single-pixel fixes. Poses, timing and outlines unchanged. Delivered as `kagari-combat-idle-sheet-80x104-v8.png`, `kagari-combat-idle-v8.gif` and `kagari-combat-idle-preview-4x-v8.gif`. **v9 (05.12.2026):** the red smear between the thighs and the red haori pieces beside the thighs were removed as unnecessary detail (the user cleaned frame 1 and then all 8 frames). The gap between the legs is open again with an outline, and the haori there is black fabric (#2 base, #65 soft highlight). Delivered as `kagari-combat-idle-sheet-80x104-v9.png`, `kagari-combat-idle-v9.gif` and `kagari-combat-idle-preview-4x-v9.gif`. **v10 (05.12.2026):** the sleeves are separated from the haori body by an outline (they had merged into one black shape, which also carried over into the attack frames), the haori hem gets a red stripe (#13 `#D8402E` with #37 shadow and #38 highlight), the lower haori and part of the sleeves are shaded, and a bit of the red hem shows between the thighs. The user drew it on all 8 frames; Claude closed 7 outline gaps on the right sleeve (frames 3, 5, 6). Delivered as `kagari-combat-idle-sheet-80x104-v10.png`, `kagari-combat-idle-v10.gif` and `kagari-combat-idle-preview-4x-v10.gif`. **v11 (05.12.2026):** red stripe at the end of both sleeves, as in the concept art: on her right arm (left in the image) a 2 px stripe along the sleeve opening next to the forearm (#38 at the top, #13 down the straight part, #37 along the diagonal), on the hand at her hip a 2-row band above the red lining (#37 on the left, #13 toward the lit outline) with an outline line between band and lining. The user drew it on one frame; Claude fitted it to the others. Delivered as `kagari-combat-idle-sheet-80x104-v11.png`, `kagari-combat-idle-v11.gif` and `kagari-combat-idle-preview-4x-v11.gif`. **v12 (13.12.2026)** is the canonical combat reference. All eight idle frames have separated rear locks, revised bangs and two swept tips on the viewer's right. The artist corrected frames 3 and 4 by hand. The 980 ms timing is unchanged. See [sprite sheet](Art/Combat/Idle/kagari-combat-idle-sheet-80x104-v12.png), [native loop](Art/Combat/Idle/kagari-combat-idle-v12.gif) and [4x preview](Art/Combat/Idle/kagari-combat-idle-preview-4x-v12.gif). Attack V1 (12 frames, 144×144, see section 5), Hit V1 (4 frames, 144×144, see section 5), defeated (1) |
| One enemy, combat | about 64×64 to 96×96 | Idle (2 frames), hit (1) |
| Training dummy, combat | about 64×64 to 96×96 | The opponent in the review, exam mode and archive, where failures cost nothing (SRS-16). A training dummy that fits the shrine setting. Idle (2 frames), hit (1) |
| Fight backdrop | 480×about 185 | Dungeon wall and floor behind the combatants |

### Milestone 6 (dungeon floor)

| Asset | Size | Content |
|---|---|---|
| Kagari, walking | 32×44 per frame | Front, back, right and left (left is drawn separately, because mirroring would swap the mask, lock and brush). Per direction: 4 walk frames (stand, step, stand, other step; the upper body is the same in all frames and drops 1 pixel on the step frames) and 4 idle frames (upper body bobs 1 pixel; the ahoge and the tip of the red lock follow one frame later, 400/200/400/200 ms). Brush and haori move with the body; on step frames the haori hem corners shift 1 pixel. While walking, the red lock tip swings out 1 pixel over one step and back over the next, and the ahoge leans 1 pixel left on one step and right on the other. Frames are delivered per direction as `kagari-<direction>-sheet-32x44.png` and all together as `kagari-explore-sheet-32x44.png` (4 columns; rows in pairs of walk and idle: front, back, right, left) (row 1: walk 1 to 4, 160 ms each; row 2: idle 1 to 4). ChatGPT draws three key poses per direction; legs and face are finished by hand. All four directions done 21.11.2026 (the back source art had the sides swapped and was mirrored before conversion). The two side views share one base (head, face, hair, body, legs) that is mirrored; only the asymmetric items (mask, lock, brush, ink pot, spare brush, near hand) are drawn per side. In the side views the near leg uses the normal colours and the far leg darker ones (skin shadow, light grey wraps, dark red tie); while walking, the lock tip trails 1 pixel behind her. **v2 (22.11.2026):** hair reshaded with the hair roles from section 2 (fill #33, shadow #9, highlight band from the top left) and brush bristles changed from skin colour to cream, in all 32 frames; poses, timing and outlines unchanged. Delivered as `-v2` files next to the v1 files (`kagari-explore-sheet-32x44-v2.png`, `kagari-<direction>-sheet-32x44-v2.png`, previews `kagari-explore-walk-v2.gif` and `kagari-explore-idle-v2.gif`). v2 is the current version. |
| Floor tiles | 16×16 | 2 to 3 variants, plus a corridor variant |
| Wall tiles | 16×16 | Wall top, wall face with bricks, inner and outer corners, door opening |
| Lectern with book | 16×16 | Where the room's cards are read |
| Torch | 16×16 | 3 frames of flame animation |
| Boss door seal | 16×16 | Chains or a seal over the door |
| Smoke puff | 32×32 to 48×48 | 4 to 6 frames, for the enemy appearing before the switch to the fight screen |
| Book | about 420×225 | The open book for the cards, both pages, with the spine at the edge of the text area. Optional: 3 frames for flipping a page |

### Milestone 7 (items, credits, special rooms)

| Asset | Size | Content |
|---|---|---|
| Item icons | 16×16 | Potion, boots, sword, glasses |
| Coin | 8×8 | For credits |
| Shop | 16×16 tiles | A counter or stall |
| Altar | 16×32 | |
| Treasure chest | 16×16 | Closed and open |
| Rest room fire | 16×16 | 3 frames |
| Trap floor | 16×16 | Cracked floor, recognizable once lit |
| Archive | 16×32 | Bookshelf |
| Minimap icons | 8×8 | Shop, boss, current room |

### Milestone 8 (skill tree)

| Asset | Size | Content |
|---|---|---|
| Skill tree nodes | 16×16 | Not learned, learned, mastered, fading |

### Milestone 9 (polish)

| Asset | Size | Content |
|---|---|---|
| Themed enemies, combat | about 64×64 to 96×96 | Per theme (math, computer science, project): about 3 room enemies and 1 elite |
| Themed bosses, combat | about 128×128 | One per theme, idle and hit frames |
| Golden and veteran variants | same as the enemy | Made as palette swaps, not drawn new |
| Fight backdrops | 480×about 185 | One per theme |
| Kagari illustrations | about 188×282, the bottom edge of the screen cuts off the lower legs | Result screen: won (celebrating, brush raised) and lost (moping or pouting). Shop: suspicious, excited, disappointed. A neutral portrait |
| Kagari cut-ins | about 240×90 | One per item: drinking the potion, boots, a dramatic brush swing for the sword, glasses. Short, wide banner format |

**Fonts** are not generated. Use free pixel fonts: one for the UI and one monospace font for the ASCII diagrams on cards. Both must contain the Unicode math symbols the cards use (CARD-07). The fonts are chosen in milestone 1 of the second build, before any screen is laid out, because every layout depends on them.

## 4. Workflow (decided 21.11.2026, extended 22.11.2026)

**ChatGPT draws, Claude pixelizes.** ChatGPT is good at detailed art but bad at real pixel art, so the work is split:

1. **ChatGPT makes the source art:** a clean, detailed drawing of the key poses, following the source art rules below.
2. **Claude converts it into the sprite:** removes the background, crops, scales it down to the target size on the pixel grid, maps every pixel to palette v2.1, enforces the 1-pixel `#14121D` outline, removes stray pixels and fixes details in code.
3. **Claude runs the post-conversion checklist** (below) before showing anything.
4. **Review and iterate** (review loop below), then deliver a new version.

Simple, regular assets such as floor and wall tiles can be made directly in code, without source art.

**How many images ChatGPT makes:** key poses only, never every frame. ChatGPT drifts between images (an earring and longer hair appeared on their own on 21.11.2026), so separately drawn frames would flicker. In-betweens and small movements (sway, bob, hair trailing, blinking) are made in pixel space, where the timing from section 5 is set too.

| Animation | Source art |
|---|---|
| Idle, walk | One base pose (walk: three key poses per direction); the frames are made in pixel space |
| Attack (9 concept poses, 12 animation frames) | All key poses in one image (concept approved 23.11.2026: `Concept/Attack animation concept art.png`), since every frame is a key pose |
| Hit (4) | All poses in one image (concept: `Combat/Taking damage/TD Concept.png`): idle, shocked, hit, annoyed recovery |
| Defeated (1) | One pose |

The poses of one animation go into **one wide image**, at the same scale and on the same baseline, with the approved base pose (for example the combat idle) attached as a reference. One image keeps proportions and details consistent across the poses.

**Source art rules (for ChatGPT):**
- Full body, centred, with some margin. Large image (for example 1024×1024; wider for several poses).
- Flat chroma-key background in pure green `#00FF00`, nothing else in that colour. No shadow on the ground.
- Bold shapes and a clear dark outline, flat cel shading: per material one base colour plus at most a shadow, a deep shadow and a highlight.
- No gradients, glow, textures, noise, motion blur or soft lighting.
- Shade white cloth (mask, inner top, leg wraps, brush bristles) in cool light grey, never pink or warm beige.
- Show folds on black fabric (haori, shorts) in dark grey, never brown or olive.
- Brush bristles cream, clearly lighter than skin, with the red-orange ink tip.
- Bare feet in the geta: skin, red strap, dark wooden sole. No socks or white on the feet.
- Anime face: the eyes carry the expression, the mouth stays small. No wide grins with rows of teeth, except for big moments such as the attack.
- Proportions and view by grade: exploration sprites as in the design sheet's top-down views (chibi, slightly top-down); combat sprites as a full-body three-quarter view facing right; illustrations free. See `kagari-design.md`.
- Kagari's design follows `kagari-design.md`. Any change to it needs explicit approval.
- For several views of the same character, keep the same scale and framing in every image.

**Post-conversion checklist (Claude, after every conversion):**
- Only palette v2.1 colours, no partial alpha, 1 px `#14121D` outline, no lone or stray pixels.
- No pink on white materials (grey #54 `#C7C5CE` instead); pink #36 only for blush on skin.
- No brown or olive on black fabric (dark grey #52 `#56545F` instead).
- Bristles cream with grey shadow, not skin colour.
- Feet bare; no white on the foot.
- No pink or other in-between pixels on borders between materials (hair and skin, hair and mask, shorts and leg).
- Hair colours in their roles (section 2), light from the top right.
- Face follows the face rules in section 5.
- Leg wraps banded on combat sprites and larger (section 2).

**Review loop (used since 22.11.2026):**
- **Test on one frame first,** compare it with the current version, then roll it out to all frames. When several options are possible, show them side by side.
- **Changes follow the movement:** for rollouts, the offset of the head or body is measured in every frame, so a change stays attached instead of sliding. Pixels that differ because of the animation are checked by hand, never overwritten blindly.
- **Live preview:** the workspace in the aseprite-mcp repo (`projects/bentens-labyrinth/`) has a local preview page that plays the animation in progress next to the last delivered version.
- **Editing by hand in Aseprite:** use the `-frames.aseprite` file (real frames, timing, palette v2.1). Claude reads it after saving, checks for accidental moves of the whole frame, and rolls hand edits out to all frames. Claude writes the result into a new version and never into a file that is open in Aseprite.
- **Versions:** every delivery is a new `-vN` file next to the old ones; nothing is overwritten. Section 3 records what each version changed.

## 5. Animation principles (21.11.2026)

Collected from the work on Kagari's idle, the study of Bridget's idle in Guilty Gear Strive, a frame study of Femme Soule in Drunken Goddess Reflux (art and animation by odyk) and general animation principles (follow-through, overlapping action). Only timing and structure are taken from these games. Kagari's design, poses and effects stay original.

**Core rule:** animate what Kagari means before animating what her clothes do. Body and props come first, hair and haori last.

### Order of work

1. **Intention:** write in one line what Kagari does or feels in the animation.
2. **Key poses:** 2 to 5 strong poses. Each must read as a silhouette without the face.
3. **Body mechanics:** feet, hips, shoulders, head, hands and brush move as one body. The brush is one rigid prop: shaft, ferrule and tuft stay on one line and turn around the same pivot; the hand gripping it moves with it.
4. **Face:** one complete expression per pose (see below).
5. **Timing:** set holds and snaps (see below).
6. **Secondary motion last:** ahoge, red lock, haori, sleeves.
7. **Review:** at native size and enlarged on the stone background, including the loop seam.
8. **Keep versions:** approved sheets are never overwritten. New animations start from copies of them.

### Timing

- **Choppy is fine.** A drawing stays on screen for about 100 to 170 ms. Kagari's idle uses 100 to 170 ms; Drunken Goddess Reflux holds most drawings for 3 to 4 frames at 30 fps (100 to 130 ms).
- **Holds carry the weight.** Key poses and extremes are held longer (170 ms in the idle, 200 to 300 ms for a wind-up).
- **Anticipation is a held pose, not slow movement.** A crouch, a droop or a wind-up is held, then the action happens.
- **Big actions snap.** The extreme pose follows the wind-up directly, with at most one in-between. If there is one, it is squashed or smeared (eyes shut, limbs blurred into a shape).
- **Squash before stretch:** compress first, then release into the extended pose, then settle slightly.
- **Impact is added in code, not in frames:** 2 to 3 frames of hit-stop (freeze), a small screen shake and a short flash. This gives punch without extra drawings.

### Secondary motion

- **Chain from root to tip:** the part nearest the body moves first, each part further out a little later. A lock or curl bends from a C curve into an S curve and back.
- **Weight sets the lag:** light parts lag less and settle sooner. In the combat idle the ahoge tip trails about 1.5 frames, the red lock up to 2 frames at the tip.
- **After the body stops, hair keeps going** for 2 to 4 drawings, then settles. This is what sells a snap.
- **Not everything at full strength at once:** pick which part leads in each animation (brush tip, ahoge, lock or haori) and keep the others smaller.
- **At pixel scale:** offsets are 1 to 2 px, every part stays connected (no gaps or floating pixels), lengths stay constant, and the outline is rebuilt after moving parts.
- **Fabric bends from its attachment.** Move whole haori panels from where they are fixed; never shift a strip of outline so the jacket looks squashed.

### Faces

- **An expression is the whole face:** eyes, lids and mouth change together. Changing only the mouth reads as goofy at small sizes.
- **Swap whole shapes, not single pixels:** closed arcs, half-lidded eyes, an open mouth as one dark shape. Single-pixel edits read as noise at 80×104.
- **Keep the face stable** between frames unless the expression changes.
- **Expression sets:** when a grade needs several moods, define them once (eyes and mouth together) and reuse them.
- **Anime faces keep the mouth small** (decided 22.11.2026): the eyes and lids carry the expression, the mouth stays 1 to 4 px in combat sprites. Wide mouths with lip lines and rows of teeth read as Western cartoon mouths and were rejected. Kagari's base combat face (v7): open eyes with flicks at the outer corners, a little blush and a small smile; the fang only in big, open expressions (attack, illustrations). The exploration sprite has no mouth and keeps its 2×2 eyes.
- **Reserved expressions** (decided 22.11.2026): Kagari's half-lidded face (upper lid 1 row lower with a thick, flat black lash line, skin-shadow corners on the lower lid, flicks at the outer corners, blush, small smile) is kept for short moments, so it has more impact. It is not used in looping animations. Possible uses: a short taunt or smug reaction after a correct answer, a victory frame, an illustration. The finished pixels are in the v6 combat idle (`kagari-combat-idle-sheet-80x104-v6.png`; work file `kagari-combat-idle-v6-frames.aseprite` in the pixel-art workspace), all 8 frames, so they can be copied onto a new pose.

### Overlap order, combat sprite

Recorded so frames never swap layers by accident:

- The brush shaft runs behind the head, hair and collar; only the parts left and right of them are visible.
- The gripping fist is in front of the shaft.
- The red lock is in front of the shaft and ferrule, separated by a 1 px dark edge.
- The ahoge curl is in front of the mask where they touch, with an outline between them.
- The left hand rests in front of the haori on the hip.

### Plan for the remaining combat frames

- **Attack V1 (12 frames, 144×144, approved 13.12.2026):** a show-off attack that goes slightly wrong and ends well. Source: `Concept/Attack animation concept art.png` (poses) and `Concept/Attack animation concept art motions.pdf` (notes per pose). Frames 1 and 12 match V12 idle frame 1 at (32, 34). The [sheet](Art/Combat/Attack/kagari-combat-attack-sheet-144x144-v1.png) runs left to right with durations of 150, 250, 250, 150, 120, 150, 60, 60, 60, 60, 400 and 150 ms (1.86 s total). See the [native loop](Art/Combat/Attack/kagari-combat-attack-v1.gif) and [4× preview](Art/Combat/Attack/kagari-combat-attack-preview-4x-v1.gif). Frames (1) standard pose from the idle; (2) squat, the near arm points at the enemy, the brush held down behind her back, half-lidded smug face (the reserved expression); (3) jump with the brush wound up overhead, wide eyes, open smile with the fang; (4) impact: bristles low in front, ink smear; (5) follow-through: the brush has gone all the way round and ends behind her, full-circle ink smear, arms crossed over the body; (6) losing balance: legs straight, body tipped forward, flat hand out, round open mouth; (7–10) four rotations of the cartoon spin ball (purple hair, obi, pouch and black/red haori whirled into a ball); (11) perfect landing on both feet, arms raised, eyes and smile closed; (12) back to the standard pose. The jump height is drawn into the frames, the feet sit at the same point as in the idle, so Godot only swaps the animation. The red brush arcs in frames 4 and 5 represent ink. Frame 3 holds the wind-up for 250 ms, frame 4 shows impact for 150 ms and frame 11 holds the landing for 400 ms. Hit-stop and screen shake are separate Godot effects. Fixes made during conversion instead of a new source image: the inner top in (3) (the source shows bare skin), a real crouch in (2), feet clear of the ground in (3), one brush length in all frames.
- **Hit V1 (4 frames, 144×144, approved 13.12.2026):** Source: `Combat/Taking damage/TD Concept.png`. Frames: (1) standard pose from the idle; (2) shocked: white round eyes, small open mouth, ahoge spiking straight up, knees bent, near hand raised; (3) the hit: eyes squeezed shut (>_<), gritted teeth, leaning back, near hand open towards the enemy, ahoge flung back; (4) annoyed recovery: back to the standard pose with a frown and narrowed eyes. Same scale and feet point as the idle and attack, so Godot only swaps the animation. The [transparent sheet](Art/Combat/Hit/kagari-combat-hit-sheet-144x144-v1.png) runs left to right for 150, 120, 300 and 250 ms (820 ms total). Frame 1 matches Idle V12 at (32, 34). Frame 4 keeps the narrowed eyes and frown. Godot handles the short shake on frame 3. See the [native loop](Art/Combat/Hit/kagari-combat-hit-v1.gif) and [4× preview](Art/Combat/Hit/kagari-combat-hit-preview-4x-v1.gif).
- **Defeated (1):** a snap to the ground. Godot holds the hit pose (hit frame 3) briefly before it, so the fall reads as droop, then drop. If a second frame is ever added, the ahoge flops last.

### Ideas for later (not planned)

- **Idles that show a state,** for example a tired idle at low HP: same loop structure, different face and posture.
- **Acting in illustrations:** for the shop illustrations (suspicious, excited, disappointed), think of them as beats of one reaction (notice, inspect, suspect, smirk) so the set reads as one character.

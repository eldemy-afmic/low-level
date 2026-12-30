# Art and Rive animation pipeline

Until **Phase 7**, all characters, rooms and objects are drawn as **clean, labeled colored rectangles** so gameplay, pathfinding, routines and saves can be verified without blocking on art.

## Originality rule

All character designs, room layouts, props, icons, music and SFX must be **100% original**. Classic cutaway comedy sneaking games are referenced strictly for genre and camera framing.

## Generation prompt templates

**Character prompt:**
> 2D cartoon game character, side view facing right, full body, standing, limbs clearly separated, big head and hands, thick outlines, flat colors, plain white background. Character: `[description]`.

**Room prompt:**
> 2D cartoon room, straight side view, front wall removed, flat floor line, thick outlines, flat colors, no people. Room: `[description]`.

## Phase 7 production workflow

1. **Style anchor first:** Generate and approve **one character** (e.g., Omar) before generating Sara or Ali. Use that approved image as the visual style reference for every other character and room so outline weight, head-to-body ratio and color flatness match.
2. **Check Rive plan & export limits first:** Before creating rigs, verify Rive's current free/paid plan limits (file exports, `.riv` download, state machines, image embedding) and confirm `flame_rive` version compatibility with the installed Flame version.
3. **Limb-cutting guide:** Cut each approved character PNG (transparent background) into separate pivot-friendly parts:
   - Head (separate eyes/mouth optional for funny reactions)
   - Torso
   - Upper arm (front & back), Lower arm (front & back), Hand (front & back)
   - Upper leg (front & back), Lower leg (front & back), Foot (front & back)
4. **Rive rigging & state machine:** Build one shared state-machine contract per character with animations:
   - `idle`
   - `walk` (mirrored horizontally when walking left)
   - `use` (eating, working, grabbing, saving)
   - `angry` (catching a thief, low mood confrontation)
   - `surprised` (caught stealing, fainting, traced consequence)
5. **Drop-in replacement:** Swap placeholder rectangle rendering in `lib/game/components/` for `RiveComponent` / sprite backgrounds without touching `lib/core/` or `lib/data/` rules.

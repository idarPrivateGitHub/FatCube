# FatCube

An Android-first 2D platformer. Roll through the garden, eat shapes, and reach
the red flag. The upper route is optional. Can you find all 27 shapes?

## Play

- **Android:** Open [Releases](https://github.com/idarPrivateGitHub/FatCube/releases) while signed in, download
  `FatCube.apk` from the prototype release, and open it on your phone. This
  is a debug build for testing, not a Play Store package. If prompted, allow
  installs for the app opening this APK only, then turn that permission off.
- **Windows:** Clone the repository, import `prototype/project.godot` into
  Godot Standard (built with 4.5.1), and press **F5**. No plugins required.

| Action | Phone (landscape) | Keyboard |
| --- | --- | --- |
| Move and roll | Hold left or right | A/D or arrows |
| Jump and spin | Tap up while moving | Space, W or up |
| Restart | Reset / Play Again | R |

Jump through a platform from below to land on top. Walls are solid. Each shape
adds 12% of its diameter to the cube's side length. Land on a monster to bounce
and remove it. Side contact costs 10 pixels (minimum size 48), with brief
protection from repeated hits. The progress bar tracks distance, not pickups.
At about two-thirds progress, climb three steps to a guarded summit. Watch
the faster patrols on the descent and time your jump over the last wall.
The flag is 6,628 pixels from spawn (about 19 seconds at full speed without
stopping). Small shapes make higher pops; stomps play a separate rising chord.

## Two projects, one repository

Import each project separately. The repository root is not a Godot project.
`prototype/` is the playable experiment. `game/` is an independent blank Godot
project reserved for the final game; it intentionally has no main scene yet.
Neither imports the other. Move proven features into `game/` deliberately
rather than making the final game depend on experimental code.

| Prototype file | Change here |
| --- | --- |
| `levels/garden.tscn` | Main scene. Select **Cube** in the Inspector to tune speed, jump speed, gravity and growth. |
| `levels/garden.gd` | Level layout, walls, one-way ledges, pickup and patrol positions, contact rules and finish line. Coordinates are in pixels; Y increases downwards. |
| `levels/sky.gd` | Layered scrolling scenery. |
| `actors/cube.gd` | Movement, jump buffering, size and hit response. Tune **Jiggle Strength** on Cube (0 disables it). Squash, stretch and spin are visual only. |
| `audio/` | Pickup and stomp WAVs. Adjust volume on the corresponding audio players in the Garden scene. |
| `actors/food.gd`, `actors/monster.gd` | Shape art, bobbing, enemy appearance and patrol. |
| `ui/hud.gd` | Multitouch, keyboard, counters and replay controls. |

Level geometry and art are drawn at runtime. Run with **F5** to preview layout
changes. Start with the default **350 px/s**; changing speed or jump height
can make the upper route harder. The current build has no bosses or weapons.

## Local Android builds

Install export templates matching your editor version. In **Editor Settings →
Export → Android**, select the JDK 17 and Android SDK root folders. In
**Project → Export → Android**, choose **Export Project**, select an output
path and keep **Export With Debug** enabled. For direct deployment, authorize
USB debugging on your device and use Godot's one-click Android deploy.

Android requires the same signing key for in-place updates. When switching
between a downloaded build and one signed on your PC, uninstall the previous
prototype first if the keys differ. Keep signing keys out of Git.

## Regression tests

From `prototype/`, using the Godot console executable on your PATH (import
once after a fresh clone so Godot can load the sounds):

```sh
godot --headless --import
godot --headless --fixed-fps 60 --script tests/play.gd
```

The test drives the scene with touch events, checks wall collision, growth,
jumping, stomping and damage, then runs a second traversal to the flag.

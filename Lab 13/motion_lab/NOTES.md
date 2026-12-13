# Lab 13: Motion Lab: Notes

## Assets (source and licence)

> Fill these in before submitting. A file without source and licence scores zero for its task.

- `assets/lottie/heart.json`: source: https://app.lottiefiles.com/animation/5f31ef3a-33d8-4eb8-8170-dab76563747f?channel=web&from=download&panel=download&source=public-animation&format=lottie-json, licence: https://lottiefiles.com/page/license 
- `assets/rive/animation.riv`: source: https://rive.app/marketplace/28761-54484-sobo/, licence: https://creativecommons.org/licenses/by/4.0/

---

## Part 1: Setup

1. **First question of the decision tree** (docs.flutter.dev/ui/animations): "Is my animation more like a drawing, or can it be built out of Flutter widget primitives?" Drawing-like animations go to a design tool (Lottie/Rive); widget-like ones continue to implicit vs explicit.
2. **Rows that use a controller without me creating one:** 3 Pre-canned (the package's transitions), 8 Shared element (Hero, driven by the route transition's controller), 10 Animated list (AnimatedList drives each insert/remove).
3. **Built-in animation that also became slow with `timeDilation = 5.0`:** the page transition when opening a demo screen from the home list (also ink ripples and other built-in motion).

## Part 2: Implicit and tween

1. **Tapping the FAB twice quickly:** it does not jump or restart. It turns around smoothly from where it is. An implicit animation always starts from the value currently shown, not from the old end value.
2. **`begin: 0.5`:** `begin` is used only on the first build (the screen opens and animates from 0.5 to the current end). After that it is ignored; every new end animates from the current value.
3. **Curve that goes past the end and comes back:** `Curves.elasticOut`. It is still a tween between two values: the curve maps time to a number that can go above 1, and the tween turns that into `begin + (end - begin) * t`. (`bounceOut` bounces but never passes the end.)

## Part 3: Explicit, staggered, physics

1. **Dispose commented out, Repeat running, back to home:** the console shows a "was disposed with an active Ticker" error naming `_ExplicitDemoState`. The cause is the missing `_controller.dispose();` in `dispose()`; the controller (created with `vsync: this`) still owns a running ticker.
2. **Damping 12 vs 30:** at 12 the card overshoots the centre and wobbles a few times (underdamped). At 30 it glides back with no overshoot (overdamped, slower). Critical damping = 2 x sqrt(180 x 1) = about 26.8; any damping at or above 26.8 gives no overshoot.
3. **Overlap:** the width (0.25-0.6) and the radius (0.5-0.8) run together between 0.5 and 0.6; radius and colour also overlap a little (0.75-0.8). Strictly sequential intervals: opacity 0-0.25, width 0.25-0.5, radius 0.5-0.75, colour 0.75-1.0.
4. **`AnimatedBuilder` vs `setState` in a listener:** `AnimatedBuilder` rebuilds only its own builder subtree each frame. `setState` in `addListener` rebuilds the whole `build` of the State (the whole Scaffold subtree) every frame.

## Part 4: Hero, Material motion, lists

1. **Two Heroes with the same tag on one screen:** an assertion error "There are multiple heroes that share the same tag within a subtree". It appears when the page transition starts (on push/pop), not when the screen is built.
2. **Why `removeItem` needs a builder:** the item is already gone from `_items`, but the list must keep drawing it while it animates out. The builder gets the animation (1 to 0) so it can render the item one last time.
3. **FadeThrough vs SharedAxis:** `SharedAxisTransition` says the screens are next to each other in space (onboarding steps, settings sub-pages). `FadeThroughTransition` is for unrelated screens (switching bottom-navigation tabs such as Inbox and Starred).
4. **AnimatedGrid version of the shopping list:** the widget becomes `AnimatedGrid` with `GlobalKey<AnimatedGridState>` and a `gridDelegate` (two columns). `insertItem`, `removeItem` and the builder signature stay the same. Rows become cells, and a `ScaleTransition` fits better than the `SizeTransition` used for rows.

## Part 5: Custom, Lottie, Rive
"fr":60,"ip":40,"op":220
1. **Removing `super(repaint: progress)`:** the wave stops moving (stays on the first frame). `shouldRepaint => true` does not fix it because `shouldRepaint` is only asked when the widget rebuilds with a new painter, and controller ticks do not rebuild the widget. `repaint:` is what redraws on every tick.
2. **Lottie `fr`:60, `ip`:40, `op`:220** `fr` is the frame rate, `ip` the first frame, `op` the last frame. Length in seconds = (op - ip) / fr. <WRITE YOUR FILE'S VALUES HERE: fr = 60, ip = 40, op = 220 -> 3 s>; this matches `composition.duration`.
3. **What a Rive state machine can do that Lottie cannot:** react to inputs (bool, number, trigger) at runtime and switch between animations by rules. Lottie is only a timeline you play, reverse or scrub.
4. **When a CustomPainter beats Lottie:** tiny size (no asset file), theme colours at runtime, drawing from live data (progress, charts), sharp at any size.

## Part 6: Firebase (individual)

- Own Firebase project: <PROJECT NAME>
- Registered app (Project settings -> Your apps): <ANDROID / iOS / WEB>
- Screenshots: `screenshots/` in my own repo

---

## Checkpoint questions

1. **One frame of the explicit demo.** The screen refreshes, and the scheduler calls the **Ticker** (created because `_ExplicitDemoState` uses `SingleTickerProviderStateMixin` and `vsync: this`, in `lib/demos/explicit_demo.dart`). The ticker updates the **AnimationController** (`_controller`, same file), which moves its linear 0-1 value and notifies listeners. The **CurvedAnimation** (`_turns`, same file) turns that into an eased value. The **RotationTransition** (created in `build()`, same file) listens to it and rebuilds only its own subtree. It produces a Transform widget whose **render object** (inside the Flutter framework) rotates the logo at paint time. Only the Ticker, RotationTransition and render object are framework code; the rest are in `explicit_demo.dart`.
2. **Implicit or explicit.** Implicit: `ImplicitDemo` (`AnimatedContainer`, `AnimatedOpacity`); a value changes once per tap and nothing needs to be controlled. Explicit: `ExplicitDemo` and `StaggeredDemo`; they need repeat, reverse, stop, scrubbing and several coordinated animations on one controller. Switch from implicit to explicit when the animation must repeat or loop, be stopped or scrubbed, or several widgets must animate together.
3. **Tween vs Curve.** A tween decides which values (begin to end, e.g. 100 to 200, orange to teal); a curve decides how fast it gets there over time. At half the duration, `Curves.linear` gives 150. `Curves.easeIn` gives a smaller value (about 131), because it starts slowly.
4. **Hero and AnimatedList.** A Hero needs the same tag on the old and new route; without it there is no flight (the widget just appears), and the same tag twice on one screen throws an error. AnimatedList needs a `GlobalKey` to its state and every data change mirrored with `insertItem`/`removeItem` at the same index; without that the list shows the wrong item, throws a range error, or does not animate.
5. **dispose and vsync.** A controller owns a Ticker, so without `dispose()` the ticker is still active after the State is gone: an error in debug ("disposed with an active Ticker") and a leak in release. `vsync` ties the ticker to the screen refresh and to visibility, so an animation that is off screen is muted and does not waste CPU and battery.
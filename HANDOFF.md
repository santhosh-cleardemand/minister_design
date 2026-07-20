# Minister — Build Handoff for Claude Code

**Instruction to Claude Code:** Read this entire file and execute every step
yourself. The user does nothing manually. Ask no questions unless a step
hard-fails; prefer sensible defaults and report what you did.

---

## 0. Goal
A runnable iOS app: a **single** animated welcome screen for **Minister**, a
screen-time / self-control app. A storybook **fox** mascot waves + blinks over a
pastel background, purple theme. **Pure SwiftUI, zero third-party dependencies.**

## 1. Environment / assumptions
- macOS with **Xcode 16+** (`xcodebuild -version` to confirm).
- Deployment target **iOS 16.0**, Swift 5, SwiftUI lifecycle, `@main` App.
- **No dependencies.** No CocoaPods, SPM packages, or Carthage.

## 2. Structure
```
minister_design/
  Minister.xcodeproj          (objectVersion 77, file-system-synchronized group)
  Minister/
    MinisterApp.swift          (@main → WelcomeScreen())
    FoxMascot.swift            (TimelineView-driven wave + blink)
    WelcomeScreen.swift        (single screen: title + fox + button)
    Assets.xcassets/           (AppIcon, AccentColor, bg_plate, 7 fox imagesets)
  pictures/                    (raw fox PNG frames — source of truth)
  HANDOFF.md                   (this file)
```
Bundle id `com.santhosh.minister`. The synchronized group auto-includes any
file under `Minister/`, so adding/removing Swift files needs no pbxproj edit.

## 3. Assets — fox frames → Assets.xcassets (Render As: Original)
Raw 2048×2048 fox frames live in `pictures/`. Each shipped with a gray/white
checkerboard baked in as OPAQUE pixels (corner alpha 255 — fake transparency),
so each was border-flood-filled to real transparency (neutral+bright region
connected to the edge → alpha 0, ~65% of each frame cleared) before import.

| Fox frame (identify by look)                     | Imageset name       | Source PNG suffix |
|--------------------------------------------------|---------------------|-------------------|
| eyes open, both arms down (neutral)              | fox_base            | (none)            |
| eyes open, one arm raised partway (mid wave)     | fox_wave_mid        | (3)               |
| eyes open, arm up, paw forward                   | fox_wave_up         | (4)               |
| eyes open, arm up, paw tilted outward            | fox_wave_up_out     | (5)               |
| eyes closed, arm up (blink while waving)         | fox_wave_up_blink   | (6)               |
| eyes half/droopy, arms down                      | fox_blink_half      | (1)               |
| eyes closed, arms down                           | fox_blink_closed    | (2)               |
| pastel sky + sun + clouds + ground-shadow oval   | bg_plate            | gh8cp8 (1408×3040)|

All source suffixes refer to `Gemini_Generated_Image_ox61cxox61cxox61 *.png`.
No fox placeholders were needed — all seven frames were present.

## 4. Screen & animation
Single `WelcomeScreen`: `bg_plate` background (its built-in ground-shadow oval
sits at ~89% height), title "Hi, I'm your Minister" + subtitle in the upper
area, `FoxMascot(mode: .greeting)` whose VISIBLE feet are seated on that shadow
(the art has ~8.3% transparent margin below the feet, subtracted in layout),
dark pill "Hi, Minister" button.

`FoxMascot` uses ONE continuous `TimelineView(.animation)` clock and is
**grounded** per the animation brief:
- Feet stay planted — NO bob, NO whole-body rotation/slide (verified: paw
  bottom edge constant to ±1px across frames).
- Breathing: subtle scale pulse 1.0 → ~1.025 anchored at the feet.
- Wave: one arm, sine ease-in-out crossfade between up ↔ up_out from the
  shoulder; arm raises in on open (base → mid → up).
- Blink: independent eased sin-arch pulse (~0.15s) every ~3.8s, so it can blink
  mid-wave.
- Per-frame `fit` alignment knobs remove residual drift.

## 5. Build & run
- CLI: `xcodebuild -scheme Minister -destination 'platform=iOS Simulator,name=iPhone 15' build`
  (this environment used **iPhone 17** — iPhone 15 sim not installed).
- Verified live: fox raises its arm and waves smoothly, blinks every few
  seconds including mid-wave, title + button placed correctly.

## 6. Tuning knobs (FoxMascot)
`waveSpeed` (swing rate) · `raiseTime` (arm raise-in) · `blinkEvery` / `blinkDur`
(blink frequency / length) · `fit[...]` (per-frame drift alignment) ·
`WelcomeScreen` `.padding(.bottom, …)` on the fox to seat it on the shadow.

## 7. Dependencies
None.

## History
Previously a 3-screen **owl** onboarding flow; fully restructured into this
single fox welcome screen (owl flow + owl assets deleted).

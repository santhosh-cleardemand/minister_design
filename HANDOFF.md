# Minister — Full Build Handoff for Claude Code

**Instruction to Claude Code:** Read this entire file and execute every step
yourself. Create the folders, the Xcode project, all source files, wire the
asset catalog, build & run, then initialise Git and publish a **public** repo.
The user will do nothing manually. Ask no questions unless a step hard-fails;
prefer sensible defaults and report what you did.

---

## 0. Goal
Build a runnable iOS app: an animated onboarding for **Minister**, a
screen-time / self-control app. A storybook owl mascot with wave + blink +
smile states over a pastel background, purple theme. The first 3 onboarding
screens must work end to end. **Pure SwiftUI, zero third-party dependencies.**

## 1. Environment / assumptions
- macOS with **Xcode 16+** (`xcodebuild -version` to confirm).
- Deployment target **iOS 16.0**, Swift 5, SwiftUI lifecycle, `@main` App.
- **No dependencies.** No CocoaPods, SPM packages, or Carthage. If asked to
  "install dependencies," verify the target has none and state that — do NOT
  add any packages.

## 2. Create this exact structure
Root: `codebase/santhosh_pc/minister_design/`
```
minister_design/
  Minister.xcodeproj
  Minister/
    MinisterApp.swift
    Theme.swift
    Components.swift
    MascotView.swift
    OnboardingV2.swift
    Assets.xcassets/        (AppIcon, AccentColor, + imagesets in §3)
  pictures/                 (raw PNG frames already here — source of truth)
  HANDOFF.md                (this file)
```
Create the Xcode project **Minister** (interface SwiftUI, language Swift,
bundle id `com.santhosh.minister`), add all five Swift files to the app
target, and set the app to launch `OnboardingV2()`.

If you can generate the `.xcodeproj` programmatically (XcodeGen or a written
`project.pbxproj` using a file-system-synchronized group), do so. Otherwise
create it via `xcodebuild`/template and add the files. The build must succeed
from Xcode with ⌘R and from CLI with `xcodebuild -scheme Minister
-destination 'platform=iOS Simulator,name=iPhone 15' build`.

## 3. Assets — map pictures/ → Assets.xcassets (exact imageset names)
The PNGs are in `pictures/`. Open each, match by description, create one
imageset per name (single universal scale is fine; Render As: Original):

| Picture (identify by look)                | Imageset name    | Used for                    |
|-------------------------------------------|------------------|-----------------------------|
| eyes open, waving, gentle smile           | owl_wave_a       | greeting wave pos 1         |
| eyes open, waving higher/out              | owl_wave_b       | greeting wave pos 2         |
| eyes closed, waving, happy                | owl_wave_blink   | blink during greeting wave  |
| eyes open, arms down, calm, NO smile      | owl_still        | after button tap            |
| happy + sparkle eyes, arm down, smiling   | owl_type         | while typing the name       |
| eyes closed, arm down, happy              | owl_type_blink   | blink while typing          |
| pastel sky + flowers scene (portrait)     | bg_plate         | still background            |

If any of the six owl frames is missing from `pictures/`, create its imageset
anyway using `owl_wave_a` as a temporary placeholder so the app still builds,
and note in your summary which frames the user must replace.

## 4. Flow to implement (already coded in §6, this is the spec)
- **Screen 1 Welcome:** owl `.greeting` — alternate owl_wave_a/owl_wave_b
  (~0.45s) to wave, auto-blink (owl_wave_blink) every few seconds, breathe
  (scale 1.0↔1.03 + slight bob). Title "Hi, I'm your Minister" + subtitle.
  Dark pill "Hi, Minister" → set owl `.still`, go to screen 2.
- **Screen 2 Who are you:** owl `.still` until the Name field is focused/typed
  → owl `.typing` (owl_type + owl_type_blink). Confirm (→) → screen 3.
- **Screen 3 Acquainted:** owl `.greeting` again; typewriter-reveal
  "Let's get to know each other, <name>!" then subtitle + "Go for it".

## 5. Animation notes
Frames were generated separately so bodies drift; MascotView uses fast
crossfades + a continuous breathe to hide it, plus per-frame alignment knobs
(`adjust` dict) to nudge drift, and a ground shadow that stays put while the
owl bobs.

---

## 6. Source files
See `Minister/` — the five Swift files are written verbatim from the spec.

## 7. Build & run
1. Open `Minister.xcodeproj`, select an iOS Simulator (iPhone 15), ⌘R.
   Or CLI: `xcodebuild -scheme Minister -destination 'platform=iOS Simulator,name=iPhone 15' build`.
2. Fix any compile error before continuing.
3. Verify behaviour: owl waves + blinks on screen 1; goes still on the button;
   turns happy + blinks while typing; waves again with typewriter text on
   screen 3. If an owl frame "jumps" when it swaps in, nudge that frame's
   dx/dy/scale in `MascotView.adjust`.

## 8. Dependencies
None. The target has zero external packages. Do not add any.

## 9. Publish to GitHub as a PUBLIC repo
```bash
curl -sL https://www.toptal.com/developers/gitignore/api/swift,xcode,macos -o .gitignore
git init
git add .
git commit -m "Minister onboarding: SwiftUI owl mascot, first 3 screens"
gh repo create minister_design --public --source=. --remote=origin --push
```

## 10. Asset frame → source PNG mapping (as imported)
| Imageset        | Source PNG                                    |
|-----------------|-----------------------------------------------|
| owl_wave_a      | Gemini_Generated_Image_u0ufr3u0ufr3u0uf.png   |
| owl_wave_b      | Gemini_Generated_Image_9u4doe9u4doe9u4d.png   |
| owl_wave_blink  | Gemini_Generated_Image_4qjmgh4qjmgh4qjm.png   |
| owl_still       | Gemini_Generated_Image_v6ym08v6ym08v6ym.png   |
| owl_type        | Gemini_Generated_Image_eipls4eipls4eipl.png   |
| owl_type_blink  | Gemini_Generated_Image_3a9kn03a9kn03a9k.png   |
| bg_plate        | Gemini_Generated_Image_upx7w9upx7w9upx7.png   |

All seven frames were present — no placeholders used.

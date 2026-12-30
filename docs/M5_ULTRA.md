# M5 Ultra Mac Studio (Mac17,15)

Use **Fans → Smart Curve → Follow → M5 Ultra Studio**. Start with **Balanced**.
Selecting a mode can immediately change fan control. To preview without changing
anything, run `swift run macfanctl studio`. The preview reports the instantaneous
curves before smoothing, helper availability and safety checks.

The Studio source follows the maximum of the hottest identified CPU sensor,
the hottest identified GPU sensor, TVDC and TVDG. If either category or either
power reading is missing, Smart Curve releases control to macOS. The existing
emergency checks still cover all safety-relevant sensors. Switching sources
changes the presets. Custom retains your saved points.

## Measurements

One Mac17,15 with two fans fixed around 2,310 RPM. Values in °C are snapshots
taken at light load, about nine seconds into a 36-worker floating-point CPU
workload and about six seconds into a Metal compute workload. The samples were
taken separately. Use `macfanctl keys` to inspect raw readings.

| SMC reading | Light | CPU | Metal |
| --- | ---: | ---: | ---: |
| Tp maximum | 23.70 | 45.70 | 26.00 |
| Tg maximum | 22.38 | 26.73 | 35.72 |
| TVDC | 32.37 | 53.70 | 35.42 |
| TVDG | 33.86 | 38.19 | 44.02 |
| TVD0 | 33.86 | 53.70 | 44.02 |
| TCDX | 22.36 | 37.34 | 25.40 |
| TVmS | 40.00 | 40.00 | 40.00 |

TVDC and TVDG tracked CPU and GPU work respectively. Labels describe that
correlation. Physical placement is unknown. TVD0 matched the higher of those
two in these samples. TCDX tracked the CPU cluster peak during CPU work.
Key suffixes distinguish sensors across launches without assigning core numbers.
Each Tf06 through Tf96 (step 10) stayed at its own value between 41 and 53.81 °C
in these samples. These and TVmS are excluded during discovery. Earlier observations
differed across sessions, so filtering by temperature would be unreliable.

## Starting curves

Both fans reported 1,000–3,625 RPM. Approximate target RPM per fan follow.

| Source °C | Quiet | Balanced | Strong |
| ---: | ---: | ---: | ---: |
| 35 | 1,000 | 1,000 | 1,459 |
| 45 | 1,118 | 1,525 | 2,098 |
| 55 | 1,545 | 2,181 | 2,684 |
| 85 | 3,625 | 3,625 | 3,625 |

These are initial tuning choices. Short fixed-speed runs establish which
inputs respond. They do not establish equilibrium temperatures, noise or
closed-loop behavior. Check sustained CPU, GPU and combined work before
treating the curves as calibrated.

## Local build

With a full Xcode installation use `STUDIO=1 scripts/build-app.sh`. This
writes `build/Studio/MacFan.app` and omits the upstream Sparkle feed.
The app shares preferences and the helper identifier with upstream. Quit the
other copy before launching this one.

With the Command Line Tools on this machine, use the installed 26.5 SDK because
the 27.3 SDK requires a SwiftUI macro plugin absent from these tools.

```sh
sdk=/Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk
swift test --sdk "$sdk"
swift run --sdk "$sdk" macfanctl studio
STUDIO=1 MACFAN_SDK="$sdk" scripts/build-app.sh
```

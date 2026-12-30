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

## Retained and clamped readings

The early snapshots above made eleven keys look constant. Across 326 samples
on this Mac, all ten numeric `Tf?6` readings rose at least once and none
decreased. Each stayed high during cooldown while the adjacent `Tf?4` reading
fell. This is consistent with retained peaks. The reset condition and exact
firmware meaning remain unknown.

Values in °C from `macfanctl keys`, rounded to two decimals. The first four
numbers are successive observations of the retained key. The last two show
how the neighboring live key cooled.

| Retained key | Start | After short runs | After repeats | Final | Live key | Live max | Live final |
| --- | ---: | ---: | ---: | ---: | --- | ---: | ---: |
| Tf06 | 52.67 | 52.67 | 53.81 | 64.91 | Tf04 | 63.24 | 39.23 |
| Tf16 | 53.81 | 53.81 | 56.09 | 66.05 | Tf14 | 63.91 | 39.24 |
| Tf26 | 41.00 | 47.27 | 55.80 | 63.48 | Tf24 | 61.78 | 38.45 |
| Tf36 | 42.14 | 48.97 | 56.94 | 64.91 | Tf34 | 63.09 | 38.96 |
| Tf46 | 44.98 | 44.98 | 44.98 | 53.81 | Tf44 | 52.69 | 38.41 |
| Tf56 | 52.67 | 52.67 | 53.25 | 64.34 | Tf54 | 63.05 | 39.02 |
| Tf66 | 52.11 | 52.11 | 53.81 | 64.62 | Tf64 | 62.88 | 37.98 |
| Tf76 | 41.00 | 48.12 | 56.38 | 63.77 | Tf74 | 62.03 | 38.24 |
| Tf86 | 41.00 | 48.41 | 56.38 | 64.34 | Tf84 | 62.34 | 38.59 |
| Tf96 | 44.98 | 44.98 | 44.98 | 54.09 | Tf94 | 52.90 | 38.56 |

The last sample illustrates the effect on Smart Curve. Including `Tf16` would
give a CPU maximum of 66.05 °C. The hottest remaining CPU key, `Tf18`, read
39.38 °C. A filtered key is still visible in `macfanctl keys` but unavailable
to live displays and saved curves.

`TVmS` matched `min(46, max(40, TVMR))` in every sample at the reported precision.
`TVMR` was below 40 °C in 199 samples, within the band in 105, and above 46 °C
in 22. At 48.35 °C on `TVMR`, `TVmS` read 46 °C. Keep `TVMR` as the live
reading. The observed limits describe this trace only. The filter uses chip
and key identity and never applies these limits to a sensor value.

### Collection

The [initial report](https://github.com/alvinmr/macfan/issues/40) used 56
samples at two-second intervals across baseline, CPU, Metal, memory copy
and recovery. The follow-ups used roughly one-second intervals.

- 151 samples covered a 30-second CPU run, 35-second Metal run, shorter
  repeats and recovery.
- 89 samples covered baseline, memory copy, 40 seconds of simultaneous CPU
  and Metal work and 26 cooldown samples before the reader was interrupted.
- A separate 30-sample cooldown check confirmed retention after the gap.

These runs used the existing fan curve. The recorder only read sensors.
No process names or raw logs are included. These observations cover one
Mac17,15 and do not establish behavior on other M5 variants.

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

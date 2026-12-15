# Color Scale 🎨

A tiny, **zero-dependency** Python CLI/TUI that expands a single color into a
graded scale and exports it in whatever format you need.

Two step modes (chosen per run in the TUI, or via `-m`):

| mode | grades                                 | shades |
|------|----------------------------------------|--------|
| `10` | 0, 100, 200, … 800, 900                | 10     |
| `20` | 0, 50, 100, 150, … 900, 950            | 20     |

The scale is **inverted**: grade `0` is the *brightest* shade (near white) and
the top grade (`900` / `950`) is the *darkest* (near black).

```
Enter a color code -> #3b82f6
Scale mode: 1) 10 shades - 0-900 step 100   2) 20 shades - 0-950 step 50
Mode [1] -> 1
Detected grade: 400   (base #3b82f6)

0    #fcfdfe   100  #cddefa   ...   900  #030a15
```

## Features

- **Grade detection** — figures out where your color sits on the ladder
  (by HSL lightness) and generates the whole ramp *around* that position; the
  detected grade is always **exactly your input color**, so extreme colors
  like `#000000` / `#ffffff` are never lost or snapped.
- **Any input format** — `#hex` (3/4/6/8-digit), `rgb()/rgba()` (comma or space
  syntax, `%` values), `hsl()/hsla()`, `hsb()/hsv()` (with `deg/rad/turn` hues),
  and ~30 named colors (`tomato`, `rebeccapurple`, …). Everything is translated
  internally to every other space.
- **Selectable exports** — pick one or many per run:
  | format | output |
  |--------|--------|
  | `css`      | `:root { --brand-500: …; }` custom properties |
  | `hex`      | array of hex strings |
  | `rgb`      | array of `rgb(r, g, b)` |
  | `hsl`      | array of `hsl(h, s%, l%)` |
  | `hsb`      | array of `hsb(h, s%, v%)` |
  | `json`     | `{ grade: {hex, rgb, hsl} }` object |
  | `scss`     | `$name-500` variables + SCSS map |
  | `tailwind` | ready-to-paste `theme.extend.colors` block |
- **Simple TUI loop** — splash banner → "Press Ctrl+C to exit" → color prompt →
  step-mode picker → format picker → colored ANSI swatches + output → repeats.
  No screen clearing, handles `Ctrl+C` / EOF gracefully, no console cleaning
  needed.
- **One-shot mode** too, for scripting.

## Interactive use

```bash
python3 color-scale.py
```

Each round asks for a color, then the step mode (`Enter` = 10 shades 0-900,
`2` = 20 shades 0-950), then which export formats you want.

```
  ___      _                         ___                      _
 / __|___ | |___ _ _ ___ _  _ ___   / __|__ _ ___ _ _ _  _ __| |_   Press Ctrl+C to exit.
...
------------------------------------------------------------
Enter a color code -> hsl(217, 91%, 60%)
Select output formats (comma separated, 'all', or empty for css+hex):
  css | hex | rgb | hsl | hsb | json | scss | tailwind
Formats -> css, tailwind
```

Invalid colors are reported and simply re-prompted — the loop never crashes.

## One-shot / flags

```bash
color-scale "#8b5cf6"                 # default: css + hex
color-scale rgb\(139,92,246\) -f json -f hsl
color-scale tomato -f all -n brand    # all formats, CSS var name = --brand-*
color-scale "#3b82f6" -m 20           # fine-grained step-50 mode (0..950, 20 shades)
color-scale --list                    # show formats & modes
color-scale -h                        # help
```

## Install

Prebuilt packages are published on the
[Releases](https://github.com/nicked-nicky/color-scale/releases) page.

### Windows

Download and run `color-scale-setup-<version>.exe`. The installer wizard
installs a standalone `color-scale.exe` (no Python needed) into
`%LOCALAPPDATA%\Programs\color-scale`, with a Start Menu shortcut, an optional
"Add to PATH" task (so `color-scale` works in terminals), and an uninstaller.

### Linux

Download either the `.deb` package:

```bash
sudo apt install ./color-scale_<version>_amd64.deb
```

or the tarball:

```bash
tar -xzf color-scale-<version>-linux-x86_64.tar.gz
install -Dm755 color-scale-<version>-linux-x86_64/color-scale ~/.local/bin/color-scale
```

Both contain a standalone binary and the `color-scale.desktop` entry.

## Releases / CI

[`.github/workflows/release.yml`](.github/workflows/release.yml) builds the
standalone executables with PyInstaller, creates the Windows installer wizard
with Inno Setup, builds the Linux `.tar.gz` + `.deb`, and attaches everything
to a GitHub Release when a `v*` tag is pushed.

To publish a new version:

1. Bump `APP_VERSION` in `color-scale.py`.
2. Commit and tag: `git tag v1.2.0 && git push origin main --tags`.

To build locally on Windows:

```bat
python -m pip install pyinstaller
pyinstaller --onefile --console --name color-scale --clean color-scale.py
iscc /DAppVersion=1.2.0 installer\color-scale.iss
```

## Requirements

Python ≥ 3.7, standard library only (`argparse`, `colorsys`, `re`). Nothing else.

## Layout

```
color-scale/
├── color-scale.py                   # the whole app (single file)
├── color-scale.desktop              # freedesktop entry (bundled in Linux packages)
├── installer/
│   └── color-scale.iss              # Windows installer wizard (Inno Setup)
└── .github/workflows/release.yml    # CI/CD: build + attach assets to releases
```

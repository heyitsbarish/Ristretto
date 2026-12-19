#!/usr/bin/env python3
"""Renders the full app icon, light and dark, for the README.

AppIcon.icon has no background of its own (macOS draws it), so this places
the rosetta artwork on the default macOS icon backgrounds, on the standard
macOS icon grid. Output: docs/icon/light.png and docs/icon/dark.png.

Needs Pillow:  python3 -m pip install pillow
Run:           python3 scripts/readme_icons.py
"""
import pathlib
from PIL import Image, ImageDraw, ImageFilter

ROOT = pathlib.Path(__file__).resolve().parent.parent
ART = ROOT / "Ristretto" / "AppIcon.icon" / "Assets" / "rosetta.png"
OUT = ROOT / "docs" / "icon"

SS = 4                          # supersampling for smooth edges
CANVAS, TILE, RADIUS = 1024, 824, 186   # macOS icon grid, as in Downstroke
SIZE = 512                      # output size
BACKGROUNDS = {                 # top and bottom of the system icon backgrounds
    "light": ("#FFFFFF", "#E9E9EE"),
    "dark": ("#3A3A3E", "#1C1C1E"),
}


def hex_rgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))


def render(top, bottom):
    c, t, r = CANVAS * SS, TILE * SS, RADIUS * SS
    off = (c - t) // 2
    mask = Image.new("L", (t, t), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, t - 1, t - 1), r, fill=255)

    # Vertical gradient for the tile.
    a, b = hex_rgb(top), hex_rgb(bottom)
    grad = Image.new("RGB", (1, t))
    for y in range(t):
        k = y / (t - 1)
        grad.putpixel((0, y), tuple(round(a[i] + (b[i] - a[i]) * k) for i in range(3)))
    tile = grad.resize((t, t)).convert("RGBA")
    tile.putalpha(mask)

    # The artwork fills the whole Icon Composer canvas, which maps to the tile.
    art = Image.open(ART).convert("RGBA").resize((t, t), Image.LANCZOS)
    tile = Image.alpha_composite(tile, Image.composite(art, Image.new("RGBA", (t, t)), mask))

    # Soft drop shadow, as macOS draws under app icons.
    out = Image.new("RGBA", (c, c), (0, 0, 0, 0))
    shadow = Image.new("RGBA", (c, c), (0, 0, 0, 0))
    shadow.paste((0, 0, 0, 70), (off, off + 10 * SS), mask)
    out = Image.alpha_composite(out, shadow.filter(ImageFilter.GaussianBlur(14 * SS)))
    out.alpha_composite(tile, (off, off))
    return out.resize((SIZE, SIZE), Image.LANCZOS)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for name, (top, bottom) in BACKGROUNDS.items():
        path = OUT / f"{name}.png"
        render(top, bottom).save(path, optimize=True)
        print(f"Wrote {path.relative_to(ROOT)}")


if __name__ == "__main__":
    main()

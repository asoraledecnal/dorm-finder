"""Draws the app icon in every size. Run from the project folder."""
from PIL import Image, ImageDraw

CLAY, CREAM, AMBER = "#A8482C", "#FFF8F1", "#F2B65A"


def icon(size, art=0.62, rounded=True, bg=True):
    s = 1024
    im = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    if bg:
        d.rounded_rectangle((0, 0, s - 1, s - 1), s // 5 if rounded else 0, fill=CLAY)
    # A house, with coordinates from -1 to 1 around the centre.
    p = lambda x, y: (s / 2 + x * s * art / 2, s / 2 + y * s * art / 2)
    d.polygon([p(0, -1), p(1, -0.12), p(0.74, -0.12), p(0.74, 0.92), p(-0.74, 0.92), p(-0.74, -0.12), p(-1, -0.12)], fill=CREAM)
    # A lit window with a map pin in it.
    d.pieslice((*p(-0.36, -0.3), *p(0.36, 0.42)), 0, 360, fill=CLAY)
    d.polygon([p(-0.33, 0.2), p(0.33, 0.2), p(0, 0.78)], fill=CLAY)
    d.ellipse((*p(-0.16, -0.1), *p(0.16, 0.22)), fill=AMBER)
    return im.resize((size, size), Image.LANCZOS)


res = "android/app/src/main/res"
for name, n in dict(mdpi=48, hdpi=72, xhdpi=96, xxhdpi=144, xxxhdpi=192).items():
    icon(n).save(f"{res}/mipmap-{name}/ic_launcher.png")
    # Adaptive layers are 108dp; only the middle 66dp is always visible.
    icon(n * 108 // 48, art=0.44, bg=False).save(f"{res}/mipmap-{name}/ic_launcher_foreground.png")
for n in (192, 512):
    icon(n).save(f"web/icons/Icon-{n}.png")
    icon(n, art=0.5, rounded=False).save(f"web/icons/Icon-maskable-{n}.png")
icon(48).save("web/favicon.png")

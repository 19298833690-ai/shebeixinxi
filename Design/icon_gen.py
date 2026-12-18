#!/usr/bin/env python3
import sys
from PIL import Image, ImageDraw, ImageFilter

S = 1024
out = sys.argv[1] if len(sys.argv) > 1 else "AppIcon-1024.png"

def lerp(a, b, t):
    return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(3))

top, bottom = (0x1F, 0x4B, 0xE6), (0x2F, 0xB3, 0xF5)
row = Image.new("RGB", (1, S))
rp = row.load()
for y in range(S):
    rp[0, y] = lerp(top, bottom, y / (S - 1))
bg = row.resize((S, S))

glow = Image.new("L", (S, S), 0)
ImageDraw.Draw(glow).ellipse([-S * 0.35, -S * 0.45, S * 0.75, S * 0.55], fill=70)
glow = glow.filter(ImageFilter.GaussianBlur(S * 0.12))
bg = Image.composite(Image.new("RGB", (S, S), (255, 255, 255)), bg, glow.point(lambda v: int(v * 0.55)))

shade = Image.new("L", (S, S), 0)
ImageDraw.Draw(shade).ellipse([S * 0.55, S * 0.62, S * 1.35, S * 1.40], fill=90)
shade = shade.filter(ImageFilter.GaussianBlur(S * 0.10))
bg = Image.composite(Image.new("RGB", (S, S), (0x0B, 0x2A, 0x8C)), bg, shade.point(lambda v: int(v * 0.45)))

img = bg.convert("RGBA")
layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
d = ImageDraw.Draw(layer)

cw, ch = int(S * 0.36), int(S * 0.66)
cx, cy = S // 2, S // 2
left, right = cx - cw // 2, cx + cw // 2
topY, botY = cy - ch // 2, cy + ch // 2
rad = int(cw * 0.26)
stroke = int(S * 0.030)
d.rounded_rectangle([left, topY, right, botY], radius=rad, fill=(255, 255, 255, 255))
inset = stroke
d.rounded_rectangle([left + inset, topY + inset, right - inset, botY - inset], radius=int(rad * 0.78), fill=(0x2A, 0x6C, 0xF0, 255))
iw, ih = int(cw * 0.34), int(cw * 0.085)
ix = cx - iw // 2
iy = topY + inset + int(cw * 0.07)
d.rounded_rectangle([ix, iy, ix + iw, iy + ih], radius=ih // 2, fill=(255, 255, 255, 255))

cx2 = cx
cy2 = topY + ch // 2 + int(ch * 0.02)
R = int(cw * 0.26)
d.ellipse([cx2 - R, cy2 - R, cx2 + R, cy2 + R], fill=(255, 255, 255, 255))
bw = int(R * 0.24)
bh = int(R * 0.78)
bx0 = cx2 - bw // 2
by0 = cy2 - int(R * 0.02)
d.rounded_rectangle([bx0, by0, bx0 + bw, by0 + bh], radius=bw // 2, fill=(0x1F, 0x55, 0xE0, 255))
dr = int(bw * 0.62)
dy = cy2 - int(R * 0.40)
d.ellipse([cx2 - dr, dy - dr, cx2 + dr, dy + dr], fill=(0x1F, 0x55, 0xE0, 255))

Image.alpha_composite(img, layer).convert("RGB").save(out, "PNG", optimize=True)
print("icon written:", out)

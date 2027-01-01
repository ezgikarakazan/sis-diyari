"""Turns the Unutturan into Umut: python3 tool/render_umut.py

The same figure once the fog has left it: a sea blue cloak with a lit lantern,
and eyes of light that smile under the hood.
"""
import cv2
import numpy as np

src = cv2.imread('assets/images/keeper.webp', -1).astype('f4') / 255
h, w = src.shape[:2]
bgr, a = src[..., :3].copy(), src[..., 3].copy()
yy, xx = np.mgrid[0:h, 0:w].astype('f4')


def smooth(lo, hi, x):
    t = np.clip((x - lo) / (hi - lo), 0, 1)
    return t * t * (3 - 2 * t)


def blob(x, y, rx, ry, soft=.35):
    return 1 - smooth(1 - soft, 1 + soft, np.hypot((xx - x) / rx, (yy - y) / ry))


lum = bgr.mean(2)
leather = smooth(.05, .13, bgr[..., 2] - bgr[..., 0])

# The fog around him goes, and what is left at his feet turns to light.
body = cv2.GaussianBlur((a > .93).astype('f4'), (0, 0), 3)
body = smooth(.45, .9, body)
a = a * np.maximum(body, .0)
a *= 1 - smooth(h * .86, h * .985, yy + 26 * np.sin(xx / 37) * smooth(h * .8, h, yy))

# Cloth: a gradient from deep to light sea blue, by how bright it was.
t = np.clip(lum / .52, 0, 1)[..., None] ** .8
deep, mid, light = (np.array(c, 'f4') / 255 for c in ((58, 34, 16), (138, 88, 36), (214, 188, 146)))
cloth = np.where(t < .5, deep + (mid - deep) * t * 2, mid + (light - mid) * (t * 2 - 1))
bgr = cloth * (1 - leather[..., None]) + np.clip(bgr * 1.35, 0, 1) * leather[..., None]

# Warm light from the lantern and from the face.
lamp, face = (566, 503), (573, 100)
for (x, y), r, k in ((lamp, 190, .62), (face, 120, .40)):
    glow = np.exp(-((xx - x) ** 2 + (yy - y) ** 2) / r ** 2)[..., None] * k
    bgr = 1 - (1 - bgr) * (1 - glow * np.array((.30, .68, 1.), 'f4') * (.35 + lum[..., None]))

# The lit glass.
glass = blob(566, 503, 21, 30)[..., None]
core = blob(566, 509, 11, 18, .8)[..., None]
bgr = bgr * (1 - glass * .9) + np.array((.25, .68, 1.), 'f4') * glass * .9
bgr = bgr * (1 - core) + np.array((.80, .96, 1.), 'f4') * core

# Under the hood: the cold hollow turns warm, with eyes of light that smile.
hollow = cv2.GaussianBlur((lum < .16).astype('f4') * blob(570, 112, 50, 66, .15), (0, 0), 3)
eyes_before = blob(557, 92, 17, 11) + blob(587, 99, 13, 13)
hollow = np.clip(hollow + eyes_before, 0, 1)[..., None]
shade = np.exp(-((xx - 571) / 34) ** 2 - ((yy - 104) / 46) ** 2)[..., None]
warm = np.array((.05, .11, .22), 'f4') + np.array((.10, .27, .44), 'f4') * shade
bgr = bgr * (1 - hollow) + warm * hollow


def arc(x, y, rx, ry, start, end, tilt):
    t = np.radians(np.linspace(start, end, 24))
    px, py = np.cos(t) * rx, np.sin(t) * ry
    c, n = np.cos(np.radians(tilt)), np.sin(np.radians(tilt))
    return np.stack([x + px * c - py * n, y + px * n + py * c], 1)


def shine(points, width, strength):
    """A stroke of light with a glow around it."""
    global bgr
    big = np.zeros((h * 4, w * 4), 'u1')
    cv2.polylines(big, [(points * 4).round().astype('i4')], False, 255, round(width * 4), cv2.LINE_AA)
    m = cv2.resize(big, (w, h), interpolation=cv2.INTER_AREA).astype('f4') / 255
    for size, k in ((9, 1.6), (3.5, .9)):
        glow = cv2.GaussianBlur(m, (0, 0), size)[..., None] * k * strength
        bgr = 1 - (1 - bgr) * (1 - np.clip(glow * np.array((.22, .62, 1.), 'f4'), 0, 1) * hollow)
    m = m[..., None] * strength
    bgr = bgr * (1 - m) + np.array((.72, .95, 1.), 'f4') * m


shine(arc(556, 99, 8.5, 8, 195, 345, 4), 4, 1)
shine(arc(588, 102, 7.5, 8, 195, 345, 10), 4, 1)
shine(arc(571, 117, 11, 7, 25, 155, 7), 2.6, .6)

a = np.minimum(a, cv2.GaussianBlur(cv2.erode(body, np.ones((5, 5), 'u1')), (0, 0), 1))
out = np.dstack([np.clip(bgr, 0, 1), np.clip(a, 0, 1)])
# The same crop as before, so that both stand in the same place.
cv2.imwrite('assets/images/umut.webp', (out * 255).round().astype('u1'), [cv2.IMWRITE_WEBP_QUALITY, 90])

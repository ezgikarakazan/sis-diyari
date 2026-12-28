"""Draws the app icon and launch pictures: python3 tool/render_icon.py

A lantern in the fog. Needs build/tool/libbuilding.so, see tool/README.md.
"""
import ctypes, json, os
import cv2, numpy as np
from PIL import Image

L = ctypes.CDLL('build/tool/libbuilding.so')
L.render.argtypes = [ctypes.c_int, ctypes.c_int, ctypes.c_void_p]
S = 1024


def over(base, rgba, x, y, tint=(1, 1, 1), alpha=1.):
    h, w = rgba.shape[:2]
    x0, y0, x1, y1 = max(0, x), max(0, y), min(S, x + w), min(S, y + h)
    p = rgba[y0 - y:y1 - y, x0 - x:x1 - x]
    a = p[..., 3:] * alpha
    base[y0:y1, x0:x1] = base[y0:y1, x0:x1] * (1 - a) + p[..., :3] * np.array(tint, 'f4') * a


def picture(name, height):
    im = cv2.imread(f'assets/images/{name}.webp', -1).astype('f4') / 255
    return cv2.resize(im, (round(im.shape[1] * height / im.shape[0]), height), interpolation=cv2.INTER_AREA)


def lantern(size):
    o = np.zeros((size * 2, size * 2, 4), 'f4')
    L.render(2, size * 2, o.ctypes.data)
    o = cv2.resize(o, (size, size), interpolation=cv2.INTER_AREA)
    a = o[..., 3:]
    return np.dstack([np.where(a > 0, o[..., :3] / np.maximum(a, 1e-4), 0)[..., ::-1], a])


def icon(scale=1.):
    y, x = np.mgrid[0:S, 0:S].astype('f4') / S
    top, low = np.array([.30, .21, .07]), np.array([.55, .46, .28])  # BGR
    im = (top + (low - top) * y[..., None]).astype('f4')
    d = np.hypot(x - .5, (y - .52)) / .62
    glow = np.clip(1 - d, 0, 1)[..., None] ** 1.7
    im = im * (1 - glow * .9) + np.array([.42, .78, 1.], 'f4') * glow * .9
    for px, py, h in ((-.17, .40, .56), (.66, .36, .60)):
        f = picture('foggy', int(S * h * scale))
        cx = .5 + (px + .25 - .5) * scale
        over(im, f, int(S * cx - f.shape[1] / 2), int(S * (.5 + (py - .5) * scale)), (.92, .92, .88))
    # The lantern fills most of the picture.
    n = int(S * 1.12 * scale); lamp = lantern(n)
    halo = np.clip(1 - np.hypot(x - .5, (y - (.5 + .06 * scale)) * 1.) / (.46 * scale), 0, 1)[..., None] ** 2
    im = im + (1 - im) * halo * np.array([.35, .72, 1.], 'f4') * .75
    over(im, lamp, (S - n) // 2, int(S * .5 - n * .5 + S * .03 * scale))
    return (im.clip(0, 1) * 255).astype('u1')


def write(path, im, size):
    cv2.imwrite(path, cv2.resize(im, (size, size), interpolation=cv2.INTER_AREA))


full, safe, inner = icon(), icon(.74), icon(.66)
os.makedirs('build/tool', exist_ok=True)
cv2.imwrite('build/tool/icon.png', np.hstack([full, safe]))
for d, n in (('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)):
    r = f'android/app/src/main/res/mipmap-{d}'
    write(f'{r}/ic_launcher.png', full, n)
    write(f'{r}/ic_launcher_foreground.png', inner, n * 108 // 48)
ios = 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
for i in json.load(open(f'{ios}/Contents.json'))['images']:
    if 'filename' in i:
        write(f"{ios}/{i['filename']}", full, round(float(i['size'].split('x')[0]) * int(i['scale'][0])))
for n in (16, 32, 64, 128, 256, 512, 1024):
    write(f'macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_{n}.png', full, n)
Image.fromarray(full[..., ::-1]).save('windows/runner/resources/app_icon.ico', sizes=[(n, n) for n in (16, 24, 32, 48, 64, 128, 256)])
for n in (192, 512):
    write(f'web/icons/Icon-{n}.png', full, n)
    write(f'web/icons/Icon-maskable-{n}.png', safe, n)
write('web/favicon.png', full, 48)

# Just the lantern while the game loads.
lamp = lantern(864)
for path, n in [
    ('ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage.png', 144),
    ('ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage@2x.png', 288),
    ('ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage@3x.png', 432),
    ('android/app/src/main/res/drawable-xxhdpi/launch_lantern.png', 432),
]:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    write(path, (lamp.clip(0, 1) * 255).astype('u1'), n)

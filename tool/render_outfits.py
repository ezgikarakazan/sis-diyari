"""Makes the cloak and banner colours that are laid over the commander.

Run from the project folder:  python3 tool/render_outfits.py
"""

from pathlib import Path

import cv2
import numpy as np

OUT = Path(__file__).parent.parent / "assets" / "images"
picture = cv2.imread(str(OUT / "commander.webp"), cv2.IMREAD_UNCHANGED)
height, width = picture.shape[:2]
alpha = picture[..., 3].astype("f4") / 255
hsv = cv2.cvtColor(picture[..., :3], cv2.COLOR_BGR2HSV).astype("i4")
hue, sat, val = (hsv[..., k] for k in range(3))
y, x = np.mgrid[:height, :width]


def soft(mask, close):
    mask = mask.astype("u1") * 255
    mask = cv2.morphologyEx(mask, cv2.MORPH_OPEN, np.ones((3, 3), "u1"))
    mask = cv2.morphologyEx(mask, cv2.MORPH_CLOSE, np.ones((close, close), "u1"))
    count, labels, stats, _ = cv2.connectedComponentsWithStats(mask)
    for k in range(1, count):
        if stats[k, cv2.CC_STAT_AREA] < 500:
            mask[labels == k] = 0
    return cv2.GaussianBlur(mask, (5, 5), 0).astype("f4") / 255 * alpha


cloak = soft((hue > 62) & (hue < 105) & (sat > 50) & (y > 185) & (y < 815)
             & ((y < 600) | (x < 110) | (x > 300) | (val < 70)), 7)
# The banner lies right of its pole, which leans.
pole = 484 - (y - 5) * .068
banner = soft((hue > 8) & (hue < 28) & (sat > 100) & (val > 45) & (x > pole - 26)
              & (y > 32) & (y < 595) & ((y < 280) | (x > pole + 14)), 5)
banner *= ~((y > 360) & (y < 440) & (x < 478))


def save(name, mask, tint, lift, sat_scale):
    """Keeps the folds and changes the colour."""
    light = val.astype("f4") / 255
    target = np.zeros_like(picture[..., :3])
    target[..., 0] = tint
    target[..., 1] = np.clip(sat * sat_scale, 0, 255)
    target[..., 2] = np.clip(light ** .85 * lift * 255, 0, 255)
    colour = cv2.cvtColor(target, cv2.COLOR_HSV2BGR)
    picture_out = np.dstack([colour, (mask * 255).astype("u1")])
    cv2.imwrite(str(OUT / f"{name}.webp"), picture_out, [cv2.IMWRITE_WEBP_QUALITY, 82])


save("cloak_red", cloak, 176, 1.45, 1.35)
save("cloak_blue", cloak, 112, 1.45, 1.35)
save("cloak_purple", cloak, 140, 1.40, 1.0)
save("banner_red", banner, 176, 1.0, .95)
save("banner_teal", banner, 92, .95, .85)
save("banner_purple", banner, 140, 1.0, .70)

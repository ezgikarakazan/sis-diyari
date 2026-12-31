"""Renders the village pictures into assets/images.

Every model is a signed distance function in models.c and animals.c. Needs gcc,
numpy and OpenCV. Run from the project folder:  python3 tool/village/render.py
"""

import ctypes
import subprocess
import tempfile
from pathlib import Path

import cv2
import numpy as np

HERE = Path(__file__).parent
OUT = HERE.parent.parent / "assets" / "images"

lib = Path(tempfile.mkdtemp()) / "models.so"
subprocess.run(
    ["gcc", "-O3", "-march=native", "-ffast-math", "-fopenmp", "-shared", "-fPIC",
     str(HERE / "models.c"), "-o", str(lib), "-lm"],
    check=True,
)
models = ctypes.CDLL(str(lib))
f, i = ctypes.c_float, ctypes.c_int
models.render.argtypes = [i, f, f, f, f, f, f, f, i, i, ctypes.c_void_p]


def draw(model, a=0, yaw=.55, pitch=.50, cx=0, cy=.45, scale=2.9, w=320, h=None,
         eye=0, sharp=2):
    """One picture as BGRA. [a] is the pose, [eye] the distance in perspective."""
    h = h or w
    big = np.zeros((h * sharp, w * sharp, 4), "f4")
    models.render(model, a, yaw, pitch, cx, cy, scale, eye, w * sharp, h * sharp,
                  big.ctypes.data)
    small = cv2.resize(big, (w, h), interpolation=cv2.INTER_AREA)
    alpha = small[..., 3:]
    colour = np.where(alpha > 0, small[..., :3] / np.maximum(alpha, 1e-4), 0)
    return np.clip(np.dstack([colour[..., ::-1], alpha]) * 255 + .5, 0, 255).astype("u1")


def save(name, picture, quality=88):
    cv2.imwrite(str(OUT / f"{name}.webp"), picture.copy(),
                [cv2.IMWRITE_WEBP_QUALITY, quality])


def trim(picture):
    seen = picture[..., 3] > 8
    y, x = np.where(seen.any(1))[0], np.where(seen.any(0))[0]
    return picture[y[0]:y[-1] + 1, x[0]:x[-1] + 1]


ground = dict(yaw=0, pitch=.36, cy=3.6, eye=5.2, scale=1.24, w=1742, h=972)
animal = dict(yaw=.55, pitch=.28)

save("village", draw(9, cx=0, **ground)[..., :3], 84)
save("pasture", draw(9, cx=31, **ground)[..., :3], 84)
inside = dict(yaw=0, pitch=.13, cy=1.95, eye=5.4, scale=.60, w=1600, h=893)
for k, name in enumerate(("library", "barracks", "canteen", "mill", "bakery", "school")):
    save(f"room_{name}", draw(70 + k, **inside)[..., :3], 84)
save("gears", np.hstack([draw(76, n, yaw=0, pitch=0, cy=0, scale=2.6, w=360) for n in (8, 12, 16, 24)]))
save("spines", np.hstack([draw(77, k, yaw=.12, pitch=.05, cy=.5, scale=1.12, w=64, h=160) for k in range(4)]))
save("canteen", draw(0, w=560, cy=.47))
save("lab", draw(11, w=560, cy=.55))
save("room_lab", draw(78, **inside)[..., :3], 84)
save("market", draw(35, w=560, cy=.55))
save("bakery", draw(8, w=560, cy=.50))
save("school", draw(10, w=560, cy=.50))
save("level_front", draw(60, w=560, cy=.47))
save("level_back", draw(61, w=560, cy=.47))
save("scoop", draw(62, yaw=.35, pitch=.45, cx=.18, cy=.05, scale=1.5, w=240))
save("mill_frames", np.hstack([draw(1, k * np.pi / 16, cy=.62, scale=3.1, w=300) for k in range(8)]))
save("plane_frames", np.hstack([draw(2, k * np.pi / 4, yaw=.5, pitch=.28, cy=.02, scale=1.75, w=400, h=280) for k in range(4)]))
save("crate_air", draw(3, cy=0, pitch=.2, scale=2.0, w=300))
save("crate", draw(4, cy=0, scale=1.1, w=260))
save("soil", draw(5, pitch=.55, yaw=0, cy=0, scale=1.1, w=440, h=220))
save("watering_can", draw(6, yaw=.3, pitch=.35, cy=0, cx=.1, scale=1.5, w=240))
save("job_board", draw(7, yaw=.35, pitch=.25, cy=-.05, scale=2, w=320))
save("seeds", np.hstack([draw(20 + k, yaw=.3, pitch=.45, cy=0, scale=1.2, w=200) for k in range(4)]))
save("crops", np.vstack([np.hstack([draw(100 + c * 10 + s, yaw=0, pitch=.55, cy=.42, scale=1.7, w=200) for s in range(3)]) for c in range(4)]))
save("goods", np.hstack([draw(40 + k, yaw=.4, pitch=.3, cy=0, scale=1.25, w=160) for k in range(8)]))
save("chicken_frames", np.hstack([draw(30, k, cy=.5, scale=1.4, w=220, **animal) for k in (0, 1)]))
save("sheep_frames", np.hstack([draw(31, k, cy=.5, scale=1.5, w=240, **animal) for k in (0, 1)]))
save("hive", draw(32, cy=.5, scale=1.5, w=240, **animal))
save("pen", draw(36, cy=.05, scale=1.7, w=520, h=290))
save("fox", trim(draw(33, cy=.58, scale=1.5, w=560, **animal)))
save("owl", trim(draw(34, cy=.48, scale=1.5, w=560, **animal)))
save("giant", np.hstack([draw(63, k, yaw=-.42, pitch=.16, cy=1.06, scale=2.5, w=560) for k in range(4)]))
save("chest", np.hstack([draw(64, k, yaw=.45, pitch=.42, cy=.36, scale=1.45, w=240) for k in (0, 1)]))
for name, model, cy, scale in (("fountain", 50, .5, 2.2), ("flowers", 51, .22, 1.9),
                               ("flags", 52, .65, 2.1), ("park", 53, .62, 1.9),
                               ("lamps", 54, .62, 1.6)):
    save(name, draw(model, yaw=.45, pitch=.38, cy=cy, scale=scale, w=280))

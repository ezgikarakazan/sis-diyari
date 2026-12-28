"""Synthesizes all of the game's music and sound effects (no recordings are used).

Run from the project root: python3 tool/render_audio.py   Requires: numpy, scipy, ffmpeg.
"""
import subprocess
import numpy as np
from scipy.signal import lfilter, fftconvolve, butter, sosfilt

SR = 44100
rng = np.random.default_rng(12)
t_ = lambda s: np.arange(int(s * SR)) / SR


def hz(m): return 440 * 2 ** ((m - 69) / 12)
def bp(x, lo, hi, o=2): return sosfilt(butter(o, [lo, hi], 'band', fs=SR, output='sos'), x)
def lp(x, f, o=2): return sosfilt(butter(o, f, 'low', fs=SR, output='sos'), x)
def hp(x, f, o=2): return sosfilt(butter(o, f, 'high', fs=SR, output='sos'), x)
def noise(s): return rng.standard_normal(int(s * SR))


def env(n, a, r):
    e = np.ones(n); a = min(n, max(1, int(a * SR))); r = min(n, max(1, int(r * SR)))
    e[:a] *= np.linspace(0, 1, a); e[-r:] *= np.linspace(1, 0, r) ** 1.5
    return e


def room(x, s=1.4, wet=.22):
    n = int(s * SR); ir = rng.standard_normal(n) * np.exp(-np.arange(n) / SR * 5.2 / s)
    ir = lp(ir, 4800); ir[:int(.012 * SR)] = 0; ir /= np.sqrt((ir ** 2).sum())
    return np.concatenate([x, np.zeros(n - 1)]) + wet * fftconvolve(x, ir)


# ---- instruments ----
def pluck(m, s, bright=.5):
    """Plucked string (Karplus-Strong)."""
    f = hz(m); N = SR / f - .5; Ni = int(N); fr = N - Ni; n = int(s * SR)
    x = np.zeros(n); b = rng.uniform(-1, 1, Ni); b = lp(b, 1500 + 6500 * bright, 1); x[:Ni] = b - b.mean()
    g = .996 if m > 60 else .9975
    a = np.zeros(Ni + 3); a[0] = 1; a[Ni] = -g * .5 * (1 - fr); a[Ni + 1] = -g * .5; a[Ni + 2] = -g * .5 * fr
    y = lfilter([1], a, x); return y / (abs(y).max() + 1e-9) * env(n, .001, .08)


def flute(m, s):
    t = t_(s); f = hz(m); vib = 1 + .006 * np.sin(2 * np.pi * 5 * t) * np.clip(t * 2.5 - .5, 0, 1)
    ph = 2 * np.pi * np.cumsum(f * vib) / SR
    y = np.sin(ph) + .28 * np.sin(2 * ph) + .10 * np.sin(3 * ph) + .06 * bp(noise(s)[:len(t)], f * .8, min(f * 3, 9000))
    return y * env(len(t), .07, .14) * .6


def pad(m, s):
    t = t_(s); y = sum(np.sin(2 * np.pi * hz(m) * d * k * t + p) / k ** 1.7 for k in (1, 2, 3, 4, 5) for d, p in ((.997, 0), (1.003, 2)))
    return y * env(len(t), .5, .7) * .22


def horn(m, s, bend=.03):
    t = t_(s); f = hz(m) * (1 - bend * np.exp(-t * 22)); ph = 2 * np.pi * np.cumsum(f) / SR
    e = env(len(t), .035, .16); y = np.zeros(len(t))
    for k in range(1, 13): y += np.sin(k * ph) / k * np.clip(e * 1.5 - (k - 1) * .075, 0, 1)
    return lp(y, 3600) * e * .5


def dum(s=.5, f=72):
    t = t_(s); return (np.sin(2 * np.pi * (f * t + 34 * (1 - np.exp(-t * 32)) / 32)) * np.exp(-t * 9) + .25 * lp(noise(s), 900)[:len(t)] * np.exp(-t * 55))


def tek(s=.16): t = t_(s); return bp(noise(s), 1300, 5200)[:len(t)] * np.exp(-t * 48) * .55 + np.sin(2 * np.pi * 410 * t) * np.exp(-t * 60) * .3
def shaker(s=.09): t = t_(s); return hp(noise(s), 6000)[:len(t)] * np.exp(-t * 60) * .3


def bell(f, s, d=5):
    t = t_(s); return sum(a * np.sin(2 * np.pi * f * r * t) * np.exp(-t * d * (.6 + .4 * r)) for r, a in ((1, 1), (2.01, .5), (2.99, .28), (4.2, .16), (5.4, .08)))


class Track:
    def __init__(s, sec): s.b = np.zeros(int((sec + 6) * SR))
    def add(s, at, x, v=1.):
        i = int(at * SR); j = min(len(s.b), i + len(x)); s.b[i:j] += x[:j - i] * v


def loop(tr, sec, wet):
    """Wraps the tail to the start so the loop point is inaudible."""
    y = room(tr.b, 2., wet); n = int(sec * SR); o = np.zeros(n)
    for i in range(0, len(y), n): c = y[i:i + n]; o[:len(c)] += c
    return o


def save(name, x, peak, rate='96k', fade=True):
    x = hp(x, 35); x = np.tanh(x / abs(x).max() * 1.25); x = x / abs(x).max() * peak
    if fade: k = np.where(abs(x) > peak * .004)[0][-1] + 1; x = x[:k]; q = min(len(x), int(.03 * SR)); x[-q:] *= np.linspace(1, 0, q)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 's16le', '-ar', str(SR), '-ac', '1', '-i', '-', '-b:a', rate, f'assets/sounds/{name}.mp3'],
                   input=(x * 32767).astype('<i2').tobytes(), check=True)
    print(f'{name:12s} {len(x) / SR:5.2f} s  rms {20 * np.log10(np.sqrt((x ** 2).mean())):.1f} dB')


# ---- music ----
Dm, Bb, F, C, Gm, A, Am = [50, 57, 62, 65], [46, 58, 62, 65], [53, 57, 60, 65], [48, 55, 60, 64], [43, 58, 62, 67], [45, 57, 61, 64], [45, 57, 60, 64]


def camp():
    q = 60 / 74; bar = 4 * q; ch = [Dm, Bb, F, C, Dm, Gm, Bb, A, Dm, F, Gm, A]; T = Track(bar * 12)
    for i, c in enumerate(ch):
        for m in c[1:]: T.add(i * bar, pad(m, bar + .5), .16)
        T.add(i * bar, pluck(c[0], 3, .25), .55)
        for k, n in enumerate([1, 2, 3, 2, 1, 3, 2, 3]): T.add(i * bar + k * q / 2, pluck(c[n], 1.8, .35), .22 + .07 * (k % 4 == 0))
    mel = [(0, 69, 2), (2, 72, 1), (3, 70, 1), (4, 69, 3), (8, 65, 2), (10, 67, 1), (11, 69, 1), (12, 64, 3), (17, 62, 1), (18, 65, 1), (19, 69, 1), (20, 70, 2), (22, 67, 2), (24, 65, 2), (26, 62, 1.5), (28, 64, 3.2),
           (32, 74, 2), (34, 72, 1), (35, 69, 1), (36, 72, 3), (40, 70, 1.5), (41.5, 69, .5), (42, 67, 2), (44, 69, 1.5), (45.5, 67, .5), (46, 64, 1.8)]
    for b, m, d in mel: T.add(b * q, flute(m, d * q), .30)
    return loop(T, bar * 12, .34)


def march():
    q = 60 / 106; bar = 4 * q; ch = [Dm, Dm, C, Dm, F, C, Bb, A] * 2; T = Track(bar * 16)
    for i, c in enumerate(ch):
        o = i * bar
        for b in (0, 1.5, 2, 3.5): T.add(o + b * q, pluck(c[0] if b != 1.5 else c[0] + 12, 1.1, .3), .5)
        for k in range(8): T.add(o + k * q / 2, pluck(c[1 + (k * 2) % 3], .7, .55), .17 + .08 * (k % 2))
        for b in (0, 2.5): T.add(o + b * q, dum(), .60)
        for b in (1, 2, 3, 3.5): T.add(o + b * q, tek(), .20)
        for k in range(8): T.add(o + (k + .5) * q / 2, shaker(), .10)
        if i >= 8:
            for m in c[1:]: T.add(o, pad(m, bar + .3), .10)
    A1 = [(0, 74, .5), (.5, 72, .5), (1, 69, 1), (2, 74, .5), (2.5, 77, .5), (3, 76, .5), (3.5, 74, .5), (4, 69, 1.5), (6, 65, .5), (6.5, 67, .5), (7, 69, 1), (8, 72, .5), (8.5, 76, .5), (9, 79, 1), (10, 76, .5), (10.5, 72, .5), (11, 67, 1), (12, 69, .5), (12.5, 72, .5), (13, 74, 2)]
    B1 = [(16, 77, 1), (17, 76, .5), (17.5, 74, .5), (18, 72, 1), (19, 69, 1), (20, 76, 1), (21, 74, .5), (21.5, 72, .5), (22, 67, 2), (24, 74, .5), (24.5, 70, .5), (25, 74, .5), (25.5, 77, .5), (26, 74, 1), (27, 70, 1), (28, 73, 1), (29, 76, .5), (29.5, 73, .5), (30, 69, 1.5)]
    for rep in (0, 32):
        for b, m, d in A1 + B1:
            T.add((b + rep) * q, pluck(m, .5 + d * q, .75), .42)
            if rep: T.add((b + rep) * q, flute(m, max(.25, d * q)), .16)
    return loop(T, bar * 16, .20)


def riddle():
    """Question scene: curious, never rushed."""
    q = 60 / 84; bar = 4 * q; ch = [Dm, Dm, Bb, A, Dm, Gm, A, Dm]; T = Track(bar * 8)
    for i, c in enumerate(ch):
        o = i * bar
        for m in c[1:3]: T.add(o, pad(m - 12, bar + .5), .20)
        for k, n in enumerate([0, 2, 3, 2, 0, 3, 2, 1]): T.add(o + k * q / 2, pluck(c[n] + (12 if n == 0 else 0), .5, .2), .30 - .08 * (k % 2))
        T.add(o, dum(.6, 58), .38); T.add(o + 2.5 * q, dum(.5, 58), .20)
        T.add(o + 3 * q, tek(), .08)
    for b, m in ((3, 81), (7, 80), (11, 77), (15, 76), (19, 81), (23, 82), (27, 85), (30, 81)): T.add(b * q, bell(hz(m), 1.6, 3), .07)
    return loop(T, bar * 8, .34)


# ---- effects ----
def seq(sec, *items):
    b = np.zeros(int(sec * SR))
    for at, x, v in items: i = int(at * SR); j = min(len(b), i + len(x)); b[i:j] += x[:j - i] * v
    return b


def poof(s=.5, f=1.):
    t = t_(s); n = noise(s)[:len(t)]; return (lp(n, 900 * f) * 1.8 * np.exp(-t * 13) + bp(n, 1800 * f, 5200 * f) * .5 * np.exp(-t * 8)) * env(len(t), .006, .1) + .35 * np.sin(2 * np.pi * (170 * f * t - 90 * t * t)) * np.exp(-t * 14)


def feet(sec, rate, crowd, grow=True):
    b = np.zeros(int((sec + .3) * SR))
    for _ in range(int(sec * rate * crowd)):
        at = rng.random() * sec; at = round(at * rate) / rate + rng.normal(0, .022) if rng.random() < .75 else at
        t = t_(.11); f = rng.uniform(70, 130); x = np.sin(2 * np.pi * f * t) * np.exp(-t * 45) + .5 * bp(noise(.11), 300, 1800)[:len(t)] * np.exp(-t * 60)
        i = int(np.clip(at, 0, sec) * SR); b[i:i + len(t)] += x * rng.uniform(.3, 1) * ((.35 + .65 * at / sec) if grow else 1)
    return b


def crowd(sec, up):
    """A cheerful distant crowd, made of many vowel-like voices."""
    t = t_(sec); o = np.zeros(len(t))
    for _ in range(26):
        f0 = rng.uniform(190, 430); g = f0 * (1 + up * .28 * t / sec + .03 * np.sin(2 * np.pi * rng.uniform(4, 7) * t + rng.random() * 6)); ph = np.cumsum(g) / SR + rng.random()
        saw = 2 * (ph % 1) - 1; k = rng.uniform(.9, 1.15); o += (bp(saw, 620 * k, 900 * k) * 1.3 + bp(saw, 1050 * k, 1400 * k) * .7) * env(len(t), rng.uniform(.05, .3), sec * .55) * rng.uniform(.4, 1)
    return o / abs(o).max()


def effects():
    t = t_(.09); save('tap', np.sin(2 * np.pi * 520 * t) * np.exp(-t * 60) + .4 * bp(noise(.09), 900, 3000) * np.exp(-t * 90), .45)
    roll = seq(.95, *[(i * .055, tek(.12), .12 + .5 * (i / 15) ** 1.5) for i in range(16)])
    save('select', roll + seq(.95, (0, bell(660, .5, 9), .35)), .42)
    save('correct', room(seq(1.3, *[(i * .085, bell(hz(m), 1., 5), .5 + .1 * i) for i, m in enumerate((74, 79, 81, 86))]), 1.2, .3), .62)
    save('wrong', room(seq(.8, (0, pluck(57, .5, .3), .8), (.16, pluck(53, .6, .3), .8), (.0, poof(.5, .6), .3)), .8, .2), .5)
    save('horn', room(seq(1.7, (0, horn(62, .26), .8), (.27, horn(62, .2), .8), (.48, horn(69, 1.1), 1), (.48, horn(62, 1.1), .5), (.48, horn(65, 1.1), .35)), 1.8, .35), .72)
    run = feet(1.6, 7, 9); run += .40 * abs(run).max() * seq(len(run) / SR + .01, (.15, crowd(1.4, 1), 1))[:len(run)]; save('charge', room(run, .8, .15), .60)
    hits = []
    for i in range(20): a = .05 + 1.95 * (i + rng.random()) / 20; hits += [(a, poof(.5, rng.uniform(.8, 1.5)), rng.uniform(.4, .8)), (a + .02, bell(rng.choice([1174, 1318, 1568, 1760, 2093]), .5, 9), rng.uniform(.05, .13))]
    save('clash', room(seq(2.7, *hits), .9, .2), .62)
    fan = seq(2.4, *[(a, horn(m, d), v) for a, m, d, v in ((0, 69, .16, .7), (.17, 69, .14, .7), (.32, 69, .14, .7), (.48, 74, 1.2, .9), (.48, 66, 1.2, .5), (.48, 62, 1.2, .5))]); fan += .30 * seq(2.4, (.35, crowd(1.7, .4), 1)); save('victory', room(fan, 1.6, .3), .68)
    save('region', room(seq(1.4, *[(i * .045, bell(hz(m), .8, 6), .3 + .05 * i) for i, m in enumerate((74, 77, 81, 84, 86, 89))], (0, bp(noise(.7), 3000, 9000) * env(int(.7 * SR), .35, .35), .10)), 1.5, .4), .45)
    save('march', feet(1., 6.5, 5, False), .36)
    t = t_(.07); save('wheel', bp(noise(.07), 1500, 4500) * np.exp(-t * 85) + .6 * np.sin(2 * np.pi * 880 * t) * np.exp(-t * 95), .42)
    save('unlock', room(seq(1.5, (0, dum(.3, 120), .7), (0, bp(noise(.12), 900, 5000) * np.exp(-t_(.12) * 40), .8), (.2, bell(196, 1.2, 4), .5), (.22, bell(294, 1.2, 4), .4), (.34, bell(1174, .9, 5), .3)), 1.2, .3), .62)
    save('coins', seq(.6, *[(i * .06, bell(f, .4, 12), .6) for i, f in enumerate((1976, 2637, 2093, 2794, 3136))]), .34)
    s = 1.7; t = t_(s); w = noise(s)[:len(t)]; save('darkness', room(lp(w, 700) * env(len(t), .5, 1.0) * 1.2 + .5 * np.sin(2 * np.pi * np.cumsum(220 * np.exp(-t * 1.1) + 45) / SR) * env(len(t), .05, 1.2) + .25 * bp(w, 2000, 6000) * env(len(t), .01, .3), 2., .4), .55)
    big = [(0, 62, .3), (.3, 66, .3), (.6, 69, .3), (.9, 74, .75), (1.7, 71, .3), (2.0, 74, .3), (2.3, 78, 1.8)]; x = seq(4.6, *[(a, horn(m, d), .85) for a, m, d in big], *[(a, horn(m - 12, d), .35) for a, m, d in big], (.9, horn(66, .75), .35), (2.3, horn(74, 1.8), .5), (2.3, horn(69, 1.8), .4), *[(a, dum(.5, 66), .8) for a in (0, .9, 1.7, 2.3, 2.6, 2.75)], *[(2.3 + i * .09, bell(hz(m), 1., 4), .16) for i, m in enumerate((74, 78, 81, 86, 90, 93, 98))], (2.35, crowd(2., .3), .28)); save('freed', room(x, 2., .32), .74)
    helpers()


def helpers():
    t = t_(.45); swish = bp(noise(.45), 1200, 6500)[:len(t)] * np.exp(-((t - .13) / .07) ** 2)
    save('arrow', room(seq(.9, (0, pluck(50, .3, .8), .7), (.02, swish, .8), (.26, dum(.25, 150), .8), (.27, bp(noise(.08), 700, 3500) * np.exp(-t_(.08) * 60), .6)), .8, .18), .55)
    save('shield', room(seq(1.2, (0, dum(.35, 95), .8), (.01, bell(311, 1., 6), .45), (.01, bell(466, 1., 7), .3), (.12, bell(932, .9, 6), .25)), 1.1, .28), .55)



if __name__ == '__main__':
    effects()
    save('music_camp', camp(), .50, '112k', False)
    save('music_map', march(), .50, '112k', False)
    save('music_question', riddle(), .45, '112k', False)

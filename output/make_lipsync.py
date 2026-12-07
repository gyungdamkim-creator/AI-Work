import numpy as np, subprocess, math, sys
from PIL import Image, ImageDraw, ImageFilter

FPS = 30
SR = 16000
W, H = 1080, 1440
import os
HERE = os.path.dirname(os.path.abspath(__file__))
ASSETS = os.path.join(HERE, 'assets')
IMG = os.path.join(ASSETS, 'character.webp')
SONG = os.path.join(ASSETS, 'suresro.m4a')
LIMIT = int(sys.argv[1]) if len(sys.argv) > 1 else None
OUT = sys.argv[2] if len(sys.argv) > 2 else os.path.join(HERE, 'lipsync_suresro.mp4')

# ---------- audio analysis ----------
pcm = subprocess.run(['ffmpeg', '-v', 'error', '-i', SONG, '-ac', '1', '-ar', str(SR), '-f', 'f32le', '-'],
                     check=True, capture_output=True).stdout
a = np.frombuffer(pcm, np.float32)
N = int(len(a) / SR * FPS)
win = 1024
freqs = np.fft.rfftfreq(win, 1 / SR)
vband = (freqs > 250) & (freqs < 3500)
hiband = (freqs > 2000) & (freqs < 5000)
loband = (freqs > 250) & (freqs < 1000)
env, bright = np.zeros(N), np.zeros(N)
hann = np.hanning(win)
for i in range(N):
    c = int((i + 0.5) * SR / FPS)
    seg = a[max(0, c - win // 2):c + win // 2]
    if len(seg) < win:
        seg = np.pad(seg, (0, win - len(seg)))
    s = np.abs(np.fft.rfft(seg * hann)) ** 2
    env[i] = math.sqrt(s[vband].sum())
    bright[i] = s[hiband].sum() / (s[loband].sum() + 1e-9)

def rolling(x, k, q):
    h = k // 2
    xp = np.pad(x, h, mode='edge')
    return np.array([np.percentile(xp[i:i + k], q) for i in range(len(x))])

lo = rolling(env, 2 * FPS + 1, 15)
hi = rolling(env, 3 * FPS + 1, 95)
glob = np.percentile(env, 30)
op = np.clip((env - np.maximum(lo, glob * 0.6)) / (hi - lo + 1e-9), 0, 1)
op = op ** 0.8
# smooth: fast attack, slower release
sm = np.zeros(N)
for i in range(N):
    p = sm[i - 1] if i else 0
    sm[i] = p + (op[i] - p) * (0.7 if op[i] > p else 0.4)
op = sm
op[op < 0.08] = 0
br = np.clip((np.log10(bright + 1e-9) + 1.5) / 1.5, 0, 1)
br = np.convolve(br, np.ones(3) / 3, mode='same')
loud = np.convolve(env / (np.percentile(env, 95) + 1e-9), np.ones(15) / 15, mode='same')

# ---------- base image ----------
_rgba = Image.open(IMG).convert('RGBA')
src = Image.new('RGBA', _rgba.size, (255, 255, 255, 255))
src.alpha_composite(_rgba)
src = src.convert('RGB')
base = np.asarray(src).astype(np.float32).copy()
# erase original smile: interpolate columns between rows above/below
x0, x1, y0, y1 = 548, 640, 674, 712
top, bot = base[y0, x0:x1], base[y1, x0:x1]
for y in range(y0, y1):
    t = (y - y0) / (y1 - y0)
    base[y, x0:x1] = top * (1 - t) + bot * t
clean = Image.fromarray(base.clip(0, 255).astype(np.uint8))
patch = clean.crop((x0 - 4, y0 - 4, x1 + 4, y1 + 4)).filter(ImageFilter.GaussianBlur(3))
m = Image.new('L', patch.size, 0)
ImageDraw.Draw(m).rectangle((4, 4, patch.size[0] - 5, patch.size[1] - 5), fill=255)
m = m.filter(ImageFilter.GaussianBlur(2))
clean.paste(patch, (x0 - 4, y0 - 4), m)
skin = tuple(int(v) for v in base[y0 - 6, (x0 + x1) // 2])

MX, MY = 593, 684  # mouth corners height
SS = 4
PW, PH = 120, 80   # patch size around mouth
LIP = (168, 42, 40)
INSIDE = (92, 22, 30)
TONGUE = (226, 112, 118)
TEETH = (250, 244, 238)

def mouth_layer(o, b):
    """o: openness 0..1, b: brightness ('ee' wide) 0..1 -> RGBA patch"""
    img = Image.new('RGBA', (PW * SS, PH * SS), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    cx, cy = PW * SS // 2, 14 * SS
    if o <= 0.02:
        # closed smile (like original): arc
        w = 36 * SS
        pts = []
        for k in range(41):
            t = -1 + 2 * k / 40
            pts.append((cx + t * w, cy + (1 - t * t) * 15 * SS - 2 * SS))
        d.line(pts, fill=LIP + (255,), width=int(3.6 * SS), joint='curve')
        r = 1.8 * SS
        for p in (pts[0], pts[-1]):
            d.ellipse((p[0] - r, p[1] - r, p[0] + r, p[1] + r), fill=LIP + (255,))
    else:
        w = (34 - 9 * o * (1 - b) + 3 * b) * SS
        hgt = (6 + 30 * o) * SS
        n = 60
        topc, botc = [], []
        for k in range(n + 1):
            t = -1 + 2 * k / n
            sh = 1 - abs(t) ** 2.2
            topc.append((cx + t * w, cy + (1 - t * t) * 6 * SS + 2 * SS * o * sh - 2 * SS))
            botc.append((cx + t * w, cy + (1 - t * t) * 10 * SS + hgt * sh - 2 * SS))
        poly = topc + botc[::-1]
        d.polygon(poly, fill=INSIDE + (255,))
        # tongue
        inner = Image.new('L', img.size, 0)
        ImageDraw.Draw(inner).polygon(poly, fill=255)
        tg = Image.new('RGBA', img.size, (0, 0, 0, 0))
        tby = max(p[1] for p in botc)
        tw = w * 0.62
        ImageDraw.Draw(tg).ellipse((cx - tw, tby - hgt * 0.45 - 4 * SS, cx + tw, tby + hgt * 0.5), fill=TONGUE + (255,))
        # upper teeth
        if o > 0.25:
            th = min(5.5, 2 + 6 * o) * SS
            tpoly = topc + [(x, y + th) for x, y in topc[::-1]]
            tt = [p for p in tpoly]
            ImageDraw.Draw(tg).polygon([(cx + (x - cx) * 0.8, y) for x, y in tt], fill=TEETH + (255,))
        tg.putalpha(Image.fromarray(np.minimum(np.asarray(tg.split()[3]), np.asarray(inner))))
        img.alpha_composite(tg)
        d = ImageDraw.Draw(img)
        d.line(poly + [poly[0]], fill=LIP + (255,), width=int(3.2 * SS), joint='curve')
    return img.resize((PW, PH), Image.LANCZOS)

# ---------- blink schedule ----------
rng = np.random.default_rng(7)
blink = np.zeros(N)
t = int(rng.uniform(40, 90))
while t < N - 8:
    for k, v in enumerate([0.5, 1, 1, 0.6, 0.2]):
        blink[t + k] = v
    t += int(rng.uniform(70, 160))
EYES = [(461, 584, 74, 68), (724, 590, 72, 72)]  # cx, cy, rx, ry

def draw_blink(im, v):
    if v <= 0:
        return
    big = Image.new('RGBA', (im.size[0], im.size[1]), (0, 0, 0, 0))
    dd = ImageDraw.Draw(big)
    for ex, ey, rx, ry in EYES:
        top = ey - ry
        bottom = top + 2 * ry * v
        dd.ellipse((ex - rx - 4, top - ry * 0.3, ex + rx + 4, bottom), fill=skin + (255,))
        if v > 0.8:
            dd.arc((ex - rx * 0.75, ey - 40, ex + rx * 0.75, ey + 22), 25, 155, fill=(60, 30, 25, 255), width=6)
    mask = Image.new('L', im.size, 0)
    md = ImageDraw.Draw(mask)
    for ex, ey, rx, ry in EYES:
        md.ellipse((ex - rx, ey - ry, ex + rx, ey + ry), fill=255)
    mask = mask.filter(ImageFilter.GaussianBlur(1.5))
    a_ = np.minimum(np.asarray(big.split()[3]), np.asarray(mask))
    big.putalpha(Image.fromarray(a_))
    im.alpha_composite(big)

# ---------- render ----------
frames = N if LIMIT is None else min(N, LIMIT)
cmd = ['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', f'{W}x{H}', '-r', str(FPS),
       '-i', '-', '-i', SONG, '-map', '0:v', '-map', '1:a', '-c:v', 'libx264', '-preset', 'medium',
       '-crf', '20', '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '192k', '-shortest', '-movflags', '+faststart', OUT]
p = subprocess.Popen(cmd, stdin=subprocess.PIPE)
cleanA = clean.convert('RGBA')
for i in range(frames):
    tm = i / FPS
    fr = cleanA.copy()
    ml = mouth_layer(op[i], br[i])
    fr.alpha_composite(ml, (MX - PW // 2, MY - 14))
    draw_blink(fr, blink[i])
    # body motion: sway + bob, stronger when loud
    amp = 0.6 + 0.8 * min(loud[i], 1.2)
    ang = math.sin(tm * 2 * math.pi * 0.45) * 2.2 * amp
    dy = -abs(math.sin(tm * 2 * math.pi * 0.9)) * 10 * amp - op[i] * 4
    sc = 1 + 0.008 * math.sin(tm * 2 * math.pi * 0.9)
    frr = fr.convert('RGB')
    pivot = (543, 1330)  # feet
    frr = frr.rotate(ang, center=pivot, resample=Image.BICUBIC, fillcolor=(255, 255, 255))
    canvas = Image.new('RGB', (W, H), (255, 255, 255))
    canvas.paste(frr, (-3, int(dy) - 4))
    # soft ground shadow
    p.stdin.write(canvas.tobytes())
    if i % 300 == 0:
        print(i, '/', frames, flush=True)
p.stdin.close()
p.wait()
print('done', OUT)

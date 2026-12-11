#!/usr/bin/env python3
import argparse
from pathlib import Path

import numpy as np
from PIL import Image

INKS = {
    "bath": "1b2140",
    "inks": ["6b1e23", "c8912c", "efe3c8", "2f4f7a", "8a3b2e", "d9c08a", "14182e"],
}


def hex_rgb(h):
    return [int(h[i:i + 2], 16) for i in (0, 2, 4)]


def build_ops(rng, w, h):
    ops = []
    for i in range(320):
        cx, cy = rng.uniform(-0.05, 1.05) * w, rng.uniform(-0.05, 1.05) * h
        r = rng.uniform(0.015, 0.06) * w
        ops.append(("drop", cx, cy, r, i % len(INKS["inks"])))
    for i, y in enumerate(np.arange(0, h, h / 14)):
        ops.append(("tine", 0.0, y, 1.0, 0.0, 0.09 * w * (1 if i % 2 else -1), 0.012 * w))
    for x in np.arange(0, w, w / 9):
        ops.append(("tine", x, 0.0, 0.0, 1.0, 0.05 * h, 0.01 * w))
    ops.append(("wave", 0.035 * h, 2 * np.pi / (0.45 * w)))
    return ops


def render(w, h, seed):
    rng = np.random.default_rng(seed)
    ops = build_ops(rng, w, h)
    ys, xs = np.mgrid[0:h, 0:w].astype(np.float32)
    px, py = xs.ravel(), ys.ravel()
    color = np.full(px.shape, -1, dtype=np.int16)
    live = np.arange(px.size)
    for op in reversed(ops):
        x, y = px[live], py[live]
        if op[0] == "drop":
            _, cx, cy, r, ink = op
            dx, dy = x - cx, y - cy
            d2 = dx * dx + dy * dy
            inside = d2 < r * r
            color[live[inside]] = ink
            out = ~inside
            k = np.sqrt(1 - (r * r) / d2[out])
            px[live[out]] = cx + dx[out] * k
            py[live[out]] = cy + dy[out] * k
            live = live[out]
        elif op[0] == "tine":
            _, lx, ly, mx, my, alpha, lam = op
            d = np.abs((x - lx) * my - (y - ly) * mx)
            shift = alpha * lam / (d + lam)
            px[live] = x - shift * mx
            py[live] = y - shift * my
        else:
            _, amp, freq = op
            py[live] = y - amp * np.sin(x * freq)
    palette = np.array([hex_rgb(c) for c in INKS["inks"]] + [hex_rgb(INKS["bath"])], dtype=np.uint8)
    color[color < 0] = len(INKS["inks"])
    return palette[color].reshape(h, w, 3)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--width", type=int, default=1920)
    ap.add_argument("--height", type=int, default=1080)
    ap.add_argument("--supersample", type=int, default=2)
    ap.add_argument("--seed", type=int, default=7)
    ap.add_argument("--out", default=str(Path.home() / ".config/hypr/wallpapers/marble.png"))
    a = ap.parse_args()
    s = a.supersample
    img = Image.fromarray(render(a.width * s, a.height * s, a.seed))
    img = img.resize((a.width, a.height), Image.LANCZOS)
    Path(a.out).parent.mkdir(parents=True, exist_ok=True)
    img.save(a.out)
    print(a.out)


if __name__ == "__main__":
    main()

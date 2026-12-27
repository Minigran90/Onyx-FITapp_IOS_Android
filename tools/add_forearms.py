"""Extend cut-off upper arms with stylized forearms on muscle PNGs."""

from __future__ import annotations

from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1] / "assets" / "muscles"

# Images that show arms (skip pure legs).
TARGETS = [
    *sorted((ROOT / "all_gray").glob("front.png")),
    *sorted((ROOT / "all_gray").glob("back.png")),
    *sorted(ROOT.glob("chest_*.png")),
    *sorted(ROOT.glob("front_chest_*.png")),
    *sorted(ROOT.glob("back_muscle_*.png")),
    *sorted(ROOT.glob("muscle_back_*.png")),
]


def silhouette_edges(alpha: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    h, w = alpha.shape
    left, right = [], []
    for y in range(h):
        xs = np.where(alpha[y])[0]
        if len(xs) < 5:
            continue
        left.append((int(xs.min()), y))
        right.append((int(xs.max()), y))
    return np.array(left), np.array(right)


def unit(v: np.ndarray) -> np.ndarray:
    n = float(np.linalg.norm(v))
    return v / n if n > 1e-6 else np.array([0.0, 1.0])


def find_arm_anchors(alpha: np.ndarray) -> tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    left_edge, right_edge = silhouette_edges(alpha)
    ys = left_edge[:, 1]
    y0, y1 = float(ys.min()), float(ys.max())
    span = max(1.0, y1 - y0)

    def band(lo: float, hi: float) -> np.ndarray:
        return (ys > y0 + span * lo) & (ys < y0 + span * hi)

    le = left_edge[band(0.45, 0.95)]
    re = right_edge[band(0.45, 0.95)]
    lt = le[np.argmin(le[:, 0])]
    rt = re[np.argmax(re[:, 0])]

    lu = left_edge[band(0.12, 0.42)]
    ru = right_edge[band(0.12, 0.42)]
    ls = lu[np.argmin(lu[:, 0])]
    rs = ru[np.argmax(ru[:, 0])]
    return ls, lt, rs, rt


def sample_colors(arr: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    alpha = arr[:, :, 3] > 10
    lum = arr[:, :, :3].astype(np.float32).sum(2) / 3.0
    light_m = alpha & (lum >= 120) & (lum <= 165)
    dark_m = alpha & (lum >= 40) & (lum < 85)
    if not light_m.any():
        light_m = alpha & (lum >= 100) & (lum <= 180)
    if not dark_m.any():
        dark_m = alpha & (lum >= 30) & (lum < 100)
    light = np.median(arr[light_m][:, :3], 0).astype(np.uint8)
    dark = np.median(arr[dark_m][:, :3], 0).astype(np.uint8)
    return light, dark


def stump_width(alpha: np.ndarray, tip: np.ndarray, side: str) -> float:
    """Approximate cut width near the arm tip."""
    tx, ty = int(tip[0]), int(tip[1])
    h, w = alpha.shape
    widths = []
    for dy in range(-40, 41, 2):
        y = ty + dy
        if y < 0 or y >= h:
            continue
        xs = np.where(alpha[y])[0]
        if len(xs) == 0:
            continue
        if side == "L":
            # continuous run from left edge
            run = []
            for x in range(int(xs.min()), min(w, int(xs.min()) + 160)):
                if alpha[y, x]:
                    run.append(x)
                elif run:
                    break
            if run:
                widths.append(run[-1] - run[0] + 1)
        else:
            run = []
            for x in range(int(xs.max()), max(-1, int(xs.max()) - 160), -1):
                if alpha[y, x]:
                    run.append(x)
                elif run:
                    break
            if run:
                widths.append(run[0] - run[-1] + 1 if run[0] > run[-1] else run[-1] - run[0] + 1)
                widths[-1] = max(run) - min(run) + 1
    if not widths:
        return 64.0
    return float(np.median(widths))


def draw_forearm(
    draw: ImageDraw.ImageDraw,
    tip: np.ndarray,
    direction: np.ndarray,
    width: float,
    length: float,
    light: np.ndarray,
    dark: np.ndarray,
) -> None:
    d = unit(direction)
    # Prefer downward continuation.
    if d[1] < 0.25:
        d = unit(d + np.array([0.0, 0.55]))
    n = np.array([-d[1], d[0]])
    start = tip.astype(float) - d * (width * 0.15)
    end = tip.astype(float) + d * length
    half = width * 0.50
    half_end = width * 0.34

    dark_t = tuple(int(x) for x in dark) + (255,)
    light_t = tuple(int(x) for x in light) + (255,)

    # Outer dark capsule (outline / base).
    outer = [
        tuple(start - n * half),
        tuple(start + n * half),
        tuple(end + n * half_end),
        tuple(end - n * half_end),
    ]
    draw.polygon(outer, fill=dark_t)

    # Two light muscle plates with dark separator (flexor / extensor).
    gap = width * 0.08
    for sign in (-1.0, 1.0):
        off = sign * (width * 0.18)
        w0 = half * 0.38
        w1 = half_end * 0.40
        c0 = start + n * off + d * (length * 0.04)
        c1 = end + n * off * 0.75 - d * (length * 0.04)
        plate = [
            tuple(c0 - n * w0),
            tuple(c0 + n * w0),
            tuple(c1 + n * w1),
            tuple(c1 - n * w1),
        ]
        draw.polygon(plate, fill=light_t)

    # Soft rounded tip
    r = max(6, int(half_end * 0.9))
    ex, ey = end
    draw.ellipse((ex - r, ey - r, ex + r, ey + r), fill=dark_t)
    r2 = max(4, int(r * 0.55))
    draw.ellipse((ex - r2, ey - r2, ex + r2, ey + r2), fill=light_t)


def add_forearms(path: Path) -> None:
    im = Image.open(path).convert("RGBA")
    arr = np.asarray(im)
    h, w = arr.shape[:2]
    alpha = arr[:, :, 3] > 10
    ls, lt, rs, rt = find_arm_anchors(alpha)
    light, dark = sample_colors(arr)

    ld = unit(lt.astype(float) - ls.astype(float))
    rd = unit(rt.astype(float) - rs.astype(float))
    # Bias outward a bit.
    ld = unit(ld + np.array([-0.15, 0.1]))
    rd = unit(rd + np.array([0.15, 0.1]))

    upper_len_l = float(np.linalg.norm(lt.astype(float) - ls.astype(float)))
    upper_len_r = float(np.linalg.norm(rt.astype(float) - rs.astype(float)))
    length_l = max(140.0, upper_len_l * 0.72)
    length_r = max(140.0, upper_len_r * 0.72)
    width_l = max(48.0, stump_width(alpha, lt, "L") * 0.95)
    width_r = max(48.0, stump_width(alpha, rt, "R") * 0.95)

    pad = int(max(length_l, length_r) + max(width_l, width_r) + 40)
    canvas = Image.new("RGBA", (w + pad * 2, h + pad), (0, 0, 0, 0))
    canvas.paste(im, (pad, 0), im)
    draw = ImageDraw.Draw(canvas)
    draw_forearm(draw, lt + np.array([pad, 0]), ld, width_l, length_l, light, dark)
    draw_forearm(draw, rt + np.array([pad, 0]), rd, width_r, length_r, light, dark)

    out_arr = np.asarray(canvas)
    mask = out_arr[:, :, 3] > 10
    ys, xs = np.where(mask)
    out = canvas.crop((xs.min() - 4, ys.min() - 4, xs.max() + 5, ys.max() + 5))
    out.save(path, optimize=True)
    print(f"{path.relative_to(ROOT.parent)} -> {out.size}")


def main() -> None:
    seen = set()
    for path in TARGETS:
        if not path.exists() or path in seen:
            continue
        seen.add(path)
        add_forearms(path)
    preview = ROOT / "all_gray" / "_forearm_preview.png"
    if preview.exists():
        preview.unlink()
    print("Done")


if __name__ == "__main__":
    main()

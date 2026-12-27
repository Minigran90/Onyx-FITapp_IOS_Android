"""Merge posterior torso + legs into one continuous full-body figure."""

from __future__ import annotations

from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1] / "assets" / "muscles"
BACKUP = Path(__file__).resolve().parents[1] / "tools" / "muscle_backup_pre_merge"

TORSO = [
    "muscle_back_lats_center_white.png",
    "muscle_back_lower_white.png",
    "back_muscle_deltoids_white.png",
    "back_muscle_rhomboids_white.png",
    "back_muscle_trapezius_white.png",
    "back_muscle_triceps_white.png",
]

LEGS = [
    "legs_back_glutes_white.png",
    "legs_back_hamstrings_white.png",
    "legs_back_calves_white.png",
]

NEUTRAL_TORSO = "muscle_back_lats_center_white.png"
NEUTRAL_LEGS = "legs_back_calves_white.png"


def load(name: str) -> Image.Image:
    src = BACKUP / name if (BACKUP / name).exists() else ROOT / name
    return Image.open(src).convert("RGBA")


def content_bbox(arr: np.ndarray, alpha_thresh: int = 12) -> tuple[int, int, int, int]:
    mask = arr[:, :, 3] > alpha_thresh
    rows = np.where(mask.sum(axis=1) >= 8)[0]
    cols = np.where(mask.sum(axis=0) >= 8)[0]
    if len(rows) == 0 or len(cols) == 0:
        h, w = arr.shape[:2]
        return 0, 0, w - 1, h - 1
    return int(cols.min()), int(rows.min()), int(cols.max()), int(rows.max())


def crop_content(im: Image.Image, pad: int = 2) -> Image.Image:
    arr = np.asarray(im)
    x0, y0, x1, y1 = content_bbox(arr)
    x0 = max(0, x0 - pad)
    y0 = max(0, y0 - pad)
    x1 = min(im.width - 1, x1 + pad)
    y1 = min(im.height - 1, y1 + pad)
    return im.crop((x0, y0, x1 + 1, y1 + 1))


def neutralize_highlights(im: Image.Image) -> Image.Image:
    arr = np.asarray(im).copy()
    alpha = arr[:, :, 3] > 10
    lum = arr[:, :, :3].astype(np.float32).sum(axis=2) / 3.0
    body = alpha & (lum > 60) & (lum <= 200)
    if not body.any():
        return im
    fill = np.median(arr[body][:, :3], axis=0).astype(np.uint8)
    white = alpha & (lum > 200)
    arr[white, 0:3] = fill
    return Image.fromarray(arr, "RGBA")


def core_width(im: Image.Image, y: int) -> float:
    arr = np.asarray(im)
    y = int(np.clip(y, 0, im.height - 1))
    row = arr[y, :, 3] > 12
    c = im.width // 2
    if not row[c]:
        xs = np.where(row)[0]
        if len(xs) == 0:
            return float(im.width)
        return float(xs.max() - xs.min() + 1)
    left = c
    while left > 0 and row[left]:
        left -= 1
    right = c
    while right < im.width - 1 and row[right]:
        right += 1
    return float(right - left + 1)


def trim_torso_waist_stub(im: Image.Image) -> Image.Image:
    """Remove the artificially narrow flat waist stub (~bottom 8%)."""
    cut = int(im.height * 0.08)
    return im.crop((0, 0, im.width, im.height - cut))


def trim_legs_top(im: Image.Image) -> Image.Image:
    cut = int(im.height * 0.015)
    return im.crop((0, cut, im.width, im.height))


def scale_to(im: Image.Image, scale: float) -> Image.Image:
    nw = max(1, int(round(im.width * scale)))
    nh = max(1, int(round(im.height * scale)))
    return im.resize((nw, nh), Image.Resampling.LANCZOS)


def compose(torso: Image.Image, legs: Image.Image) -> Image.Image:
    torso = crop_content(torso)
    legs = crop_content(legs)
    torso = trim_torso_waist_stub(torso)
    legs = trim_legs_top(legs)

    # Match join widths (lower-back ≈ glute top).
    tw = core_width(torso, torso.height - 4)
    lw = core_width(legs, 4)
    if tw > 1 and lw > 1:
        target = (tw + lw) / 2.0
        torso = scale_to(torso, target / tw)
        legs = scale_to(legs, target / lw)

    # Overlap enough to hide the seam inside the glute/lower-back region.
    overlap = max(60, int(min(torso.height, legs.height) * 0.12))
    width = max(torso.width, legs.width) + 24
    height = torso.height + legs.height - overlap + 24
    canvas = Image.new("RGBA", (width, height), (0, 0, 0, 0))

    tx = (width - torso.width) // 2
    ty = 8
    lx = (width - legs.width) // 2
    ly = ty + torso.height - overlap

    canvas.alpha_composite(legs, (lx, ly))
    canvas.alpha_composite(torso, (tx, ty))
    return crop_content(canvas, pad=6)


def main() -> None:
    if not BACKUP.exists() or not any(BACKUP.glob("*.png")):
        raise SystemExit(f"Missing backup originals in {BACKUP}")

    neutral_torso = neutralize_highlights(load(NEUTRAL_TORSO))
    neutral_legs = neutralize_highlights(load(NEUTRAL_LEGS))

    torso_imgs = {name: load(name) for name in TORSO}
    legs_imgs = {name: load(name) for name in LEGS}

    for name, img in torso_imgs.items():
        print(f"compose torso {name}")
        out = compose(img, neutral_legs)
        out.save(ROOT / name, optimize=True)
        print(f"  -> {out.size}")

    for name, img in legs_imgs.items():
        print(f"compose legs {name}")
        out = compose(neutral_torso, img)
        out.save(ROOT / name, optimize=True)
        print(f"  -> {out.size}")

    print("Done")


if __name__ == "__main__":
    main()

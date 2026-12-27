"""Make dark solid backgrounds in assets/muscles/*.png transparent."""

from __future__ import annotations

from collections import deque
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1] / "assets" / "muscles"
LUM_THRESH = 58.0


def remove_background(path: Path) -> int:
    im = Image.open(path).convert("RGBA")
    arr = np.asarray(im).copy()
    h, w = arr.shape[:2]
    lum = arr[:, :, :3].astype(np.float32).sum(axis=2) / 3.0
    cand = lum < LUM_THRESH

    visited = np.zeros((h, w), dtype=bool)
    q: deque[tuple[int, int]] = deque()

    for y in (0, h - 1):
        for x in np.where(cand[y])[0]:
            if not visited[y, x]:
                visited[y, x] = True
                q.append((int(x), int(y)))
    for x in (0, w - 1):
        for y in np.where(cand[:, x])[0]:
            if not visited[y, x]:
                visited[y, x] = True
                q.append((int(x), int(y)))

    while q:
        x, y = q.popleft()
        for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
            if 0 <= nx < w and 0 <= ny < h and not visited[ny, nx] and cand[ny, nx]:
                visited[ny, nx] = True
                q.append((nx, ny))

    removed = int(visited.sum())
    arr[visited, 3] = 0
    Image.fromarray(arr, "RGBA").save(path, optimize=True)
    return removed


def main() -> None:
    files = sorted(ROOT.glob("*.png"))
    print(f"Processing {len(files)} files in {ROOT}")
    for path in files:
        removed = remove_background(path)
        print(f"{path.name}: removed {removed} px, {path.stat().st_size} bytes")
    print("Done")


if __name__ == "__main__":
    main()

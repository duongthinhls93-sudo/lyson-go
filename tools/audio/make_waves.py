"""Tính độ to nhỏ của từng bài thuyết minh để vẽ hình sóng âm trên trang nghe.

Chạy lại sau khi thu giọng mới:  python tools/audio/make_waves.py
Cần ffmpeg và numpy. Ghi ra lib/features/listen/data/guide_waves.g.dart.
"""
import subprocess
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[2]
RATE, BARS, WINDOW = 8000, 70, 0.14


def wave(path):
    raw = subprocess.run(['ffmpeg', '-v', 'error', '-i', path, '-ac', '1', '-ar', str(RATE), '-f', 's16le', '-'],
                         check=True, capture_output=True).stdout
    x = np.frombuffer(raw, dtype=np.int16).astype(np.float64)
    half = int(RATE * WINDOW / 2)
    level = []
    for i in range(BARS):
        mid = int((i + 0.5) * len(x) / BARS)
        level.append(np.sqrt(np.mean(x[max(0, mid - half):mid + half] ** 2)))
    level = np.array(level)
    top = np.percentile(level, 96) or 1
    return ''.join('%x' % round(15 * min(1, v / top) ** 0.8) for v in level)


files = sorted((ROOT / 'assets/audio').glob('*.mp3'))
with ThreadPoolExecutor(4) as pool:
    waves = list(pool.map(wave, files))
out = ROOT / 'lib/features/listen/data/guide_waves.g.dart'
out.write_text(
    '// File tạo tự động bởi tools/audio/make_waves.py.\n\n'
    f'/// Độ to nhỏ thật của từng bài, {BARS} vạch, mỗi vạch một chữ số từ 0 tới f.\n'
    'const guideWaves = {\n' + ''.join(f"  '{f.stem}': '{w}',\n" for f, w in zip(files, waves)) + '};\n', encoding='utf-8')
print(len(files), 'bài')

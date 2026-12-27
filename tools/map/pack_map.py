"""Bước 3 của việc vẽ bản đồ: nén các mảnh thành WebP không mất nét, chép vào assets/map
và ghi danh sách mảnh đang có ra lib/features/map/data/map_tiles.g.dart.
    pip install pillow numpy
    python tools/map/pack_map.py <thư mục tạm>
"""
import glob
import os
import re
import shutil
import sys
from collections import defaultdict
from multiprocessing import Pool

import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = f'{ROOT}/assets/map'
COLORS = 128
TABLE = None


def read(p):
    """Mỗi điểm ảnh thành một số 0xRRGGBB."""
    return np.asarray(Image.open(p).convert('RGB')).astype(np.uint32) @ np.array([65536, 256, 1], np.uint32)


def rgb(v):
    return np.stack([v >> 16, v >> 8 & 255, v & 255], -1)


def count(p):
    return np.unique(read(p), return_counts=True)


def palette(pool, files):
    """Một bảng màu chung cho mọi mảnh, trả về bảng tra: màu gốc → màu dùng.
    Màu khai trong draw_map.js giữ đúng tuyệt đối, nên hai mảnh cạnh nhau, và mảnh với nền biển
    của app, không bao giờ lệch màu."""
    js = open(f'{ROOT}/tools/map/draw_map.js').read()
    base = np.array([int(h, 16) for h in dict.fromkeys(re.findall(r"'#([0-9A-F]{6})'", js))])
    total = np.zeros(1 << 24, np.int64)
    for px, n in pool.map(count, files):
        total[px] += n
    used = np.flatnonzero(total)
    rest = np.setdiff1d(used, base)
    edge = np.repeat(rgb(rest), np.minimum(40, 1 + total[rest] // 200), axis=0).astype(np.uint8)
    q = Image.fromarray(edge[None]).quantize(COLORS - len(base), method=Image.Quantize.MEDIANCUT)
    colors = np.vstack([rgb(base), np.array(q.getpalette()).reshape(-1, 3)[:COLORS - len(base)]]).astype(np.int32)
    table = np.zeros((1 << 24, 3), np.uint8)
    for part in np.array_split(used, max(1, len(used) // 20000)):
        far = ((rgb(part)[:, None].astype(np.int32) - colors[None]) ** 2 * np.array([2, 4, 3])).sum(-1)
        table[part] = colors[far.argmin(-1)]
    return table


def pack(p):
    z, name = p.split('/')[-2:]
    to = f'{OUT}/{z}/{name[:-4]}.webp'
    Image.fromarray(TABLE[read(p)]).save(to, lossless=True, quality=100, method=4)
    return os.path.getsize(to)


def main(tmp):
    files = sorted(glob.glob(f'{tmp}/png/*/*.png'))
    shutil.rmtree(OUT, ignore_errors=True)
    tiles = defaultdict(lambda: defaultdict(list))
    for p in files:
        z, name = p.split('/')[-2:]
        x, y = name[:-4].split('_')
        tiles[int(z)][int(x)].append(int(y))
        os.makedirs(f'{OUT}/{z}', exist_ok=True)
    global TABLE
    with Pool() as pool:
        TABLE = palette(pool, files)
    with Pool() as pool:  # mở lại để các tiến trình con thấy bảng tra
        size = sum(pool.imap_unordered(pack, files, 8))
    lines = ['// Tạo bằng tools/map/pack_map.py, không sửa tay.', '',
             '/// Các mảnh bản đồ có trong assets/map: mức phóng to → cột → những hàng có hình.', '/// Chỗ không có mảnh là biển.',
             'const mapTiles = <int, Map<int, Set<int>>>{']
    for z in sorted(tiles):
        lines.append(f'  {z}: {{')
        lines += [f"    {x}: {{{', '.join(map(str, sorted(tiles[z][x])))}}}," for x in sorted(tiles[z])]
        lines.append('  },')
    open(f'{ROOT}/lib/features/map/data/map_tiles.g.dart', 'w').write('\n'.join(lines + ['};', '']))
    print(len(files), 'mảnh,', round(size / 1e6, 2), 'MB')


if __name__ == '__main__':
    main(sys.argv[1])

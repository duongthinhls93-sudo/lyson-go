"""Tạo lib/features/map/data/roads.g.dart: toàn bộ đường trên Đảo Lớn và Đảo Bé.

Nguồn: OpenStreetMap (giấy phép ODbL), lấy qua bộ dữ liệu mở Overture Maps.
Chạy lại khi OpenStreetMap có đường mới:
    pip install pyarrow shapely
    python tools/roads/build_roads.py 2026-12-16.0
(số bản phát hành xem tại docs.overturemaps.org/release)
"""
import os
import sys
from collections import Counter, defaultdict
from pathlib import Path

import pyarrow.compute as pc
import pyarrow.dataset as ds
import pyarrow.fs as fs
import shapely.wkb

BOX = (109.065, 15.355, 109.155, 15.445)
OUT = Path(__file__).resolve().parents[2] / 'lib/features/map/data/roads.g.dart'

# Nhóm đường: m = đường lớn, r = đường nhỏ xe chạy được, t = đường đất/đường ruộng, f = lối đi bộ.
KIND = {'secondary': 'm', 'tertiary': 'm', 'track': 't', 'footway': 'f', 'path': 'f', 'steps': 'f', 'pedestrian': 'f', 'cycleway': 'f'}


def fetch(release, kind):
    s3 = fs.S3FileSystem(anonymous=True, region='us-west-2', proxy_options=os.environ.get('HTTPS_PROXY'))
    base = f'overturemaps-us-west-2/release/{release}/theme=transportation/type={kind}'
    files = [f.path for f in s3.get_file_info(fs.FileSelector(base))]
    w, s, e, n = BOX
    b = lambda k: pc.field('bbox', k)
    inside = (b('xmin') < e) & (b('xmax') > w) & (b('ymin') < n) & (b('ymax') > s)
    return ds.dataset(files, filesystem=s3, format='parquet').to_table(filter=inside).to_pylist()


def key(xy):
    """Toạ độ tính bằng phần trăm nghìn độ (khoảng 1 mét)."""
    return (round(xy[1] * 1e5), round(xy[0] * 1e5))


def encode(points):
    """Nén chuỗi điểm theo kiểu Google polyline."""
    out, last = [], (0, 0)
    for p in points:
        for v, l in zip(p, last):
            d = v - l
            d = ~(d << 1) if d < 0 else d << 1
            while d >= 0x20:
                out.append(chr((0x20 | (d & 0x1F)) + 63))
                d >>= 5
            out.append(chr(d + 63))
        last = p
    return ''.join(out)


def edges(segments, connectors):
    """Cắt mỗi con đường tại các ngã rẽ."""
    joints = {c['id']: key(shapely.wkb.loads(c['geometry']).coords[0]) for c in connectors}
    for s in segments:
        if s['subtype'] != 'road':
            continue
        line = [key(p) for p in shapely.wkb.loads(s['geometry']).coords]
        ends = {joints[c['connector_id']] for c in s['connectors'] if c['connector_id'] in joints}
        kind = KIND.get(s['class'], 'r')
        denied = any(
            r['access_type'] == 'denied' and (r['when'] or {}).get('heading') == 'backward'
            for r in s['access_restrictions'] or []
        )
        part = [line[0]]
        for i, p in enumerate(line[1:], 1):
            if p != part[-1]:
                part.append(p)
            if (p in ends or i == len(line) - 1) and len(part) > 1:
                yield kind + ('1' if denied and kind != 'f' else ''), part
                part = [p]


def main_networks(all_edges):
    """Giữ mạng đường lớn nhất của mỗi đảo, bỏ đoạn lẻ không nối với đường nào."""
    near = defaultdict(set)
    for _, p in all_edges:
        near[p[0]].add(p[-1])
        near[p[-1]].add(p[0])
    seen, groups = set(), []
    for n in near:
        if n in seen:
            continue
        group, todo = set(), [n]
        while todo:
            x = todo.pop()
            if x not in group:
                group.add(x)
                todo += near[x]
        seen |= group
        groups.append(group)
    small = lambda g: next(iter(g))[0] > 1541000
    keep = set()
    for island in (True, False):
        keep |= max((g for g in groups if small(g) == island), key=len)
    dropped = [e for e in all_edges if e[1][0] not in keep]
    print('bỏ', len(dropped), 'đoạn lẻ:', [(k, p[0], len(p)) for k, p in dropped])
    return [e for e in all_edges if e[1][0] in keep]


if __name__ == '__main__':
    release = sys.argv[1]
    if len(sys.argv) > 2:  # thư mục có segment.parquet, connector.parquet đã tải sẵn
        import pyarrow.parquet as pq
        segments, connectors = (pq.read_table(f'{sys.argv[2]}/{k}.parquet').to_pylist() for k in ('segment', 'connector'))
    else:
        segments, connectors = fetch(release, 'segment'), fetch(release, 'connector')
    result = sorted(set((k, encode(p)) for k, p in main_networks(list(edges(segments, connectors)))))
    print(len(result), 'đoạn', Counter(k for k, _ in result), sum(len(p) for _, p in result), 'ký tự')
    lines = ''.join(f"  ('{k}', r'''{p}'''),\n" for k, p in result)
    OUT.write_text(
        '// Tạo tự động bằng tools/roads/build_roads.py. Đừng sửa tay.\n'
        f'// © OpenStreetMap contributors (ODbL), qua Overture Maps bản {release}.\n\n'
        "/// Từng đoạn đường giữa hai ngã rẽ: loại đường ('m' đường lớn, 'r' đường nhỏ, 't' đường đất, 'f' lối đi bộ,\n"
        "/// thêm '1' nếu một chiều) và các điểm nén theo kiểu Google polyline.\n"
        f'const roadLines = <(String, String)>[\n{lines}];\n',
        encoding='utf-8',
    )

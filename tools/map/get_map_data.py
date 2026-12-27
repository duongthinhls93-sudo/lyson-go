"""Bước 1 của việc vẽ bản đồ: tải dữ liệu mở của Đảo Lớn và Đảo Bé, ghi ra map_data.json.

Nguồn: OpenStreetMap (giấy phép ODbL) và một phần nền nhà của Google Open Buildings,
lấy qua bộ dữ liệu mở Overture Maps. Không lấy hình từ máy chủ tile.openstreetmap.org:
chính sách của họ cấm tải sẵn và dùng khi mất mạng.
    pip install pyarrow shapely
    python tools/map/get_map_data.py 2026-12-16.0 <thư mục tạm>
Bước 2: node tools/map/draw_map.js <thư mục tạm>, rồi python tools/map/pack_map.py <thư mục tạm>
"""
import json
import math
import os
import pickle
import sys
from concurrent.futures import ThreadPoolExecutor

import pyarrow.compute as pc
import pyarrow.dataset as ds
import pyarrow.fs as fs
import shapely
import shapely.wkb

BOX = (109.045, 15.335, 109.175, 15.455)
FERRY_BOX = (108.90, 15.20, 109.30, 15.50)  # tuyến tàu vẽ dài hơn, không để nét đứt cụt giữa biển
LAYERS = [('base', 'land'), ('base', 'land_use'), ('base', 'water'), ('base', 'infrastructure'),
          ('divisions', 'division'), ('buildings', 'building'), ('transportation', 'segment')]

# Tên trên bản đồ do app chọn: chỉ địa danh và nơi công cộng chưa có ghim. Núi, cảng Bến Đình, cầu tàu
# Đảo Bé và cơ sở dịch vụ đã có ghim riêng của app, ghi thêm thì chữ chồng lên nhau.
# Không ghi, không tô khu quân sự và nhà riêng, dù dữ liệu gốc có.
VILLAGE = {**{k: k for k in ('Tây An Vĩnh', 'Đông An Vĩnh', 'Tây An Hải', 'Đông An Hải', 'Bắc An Bình')}, 'Đồng Hộ An Hải': 'Đồng Hộ'}
SPOT = {'Quảng trường': 'Quảng trường', 'Công Viên trung tâm Huyện Lý Sơn': 'Công viên trung tâm',
        'Cảng Lý Sơn': 'Cảng Lý Sơn', 'Cảng An Hải': 'Cảng An Hải', 'Nhà thi đấu đa năng': 'Nhà thi đấu'}


def fetch(release, tmp, theme, kind):
    cache = f'{tmp}/{theme}_{kind}.pkl'
    if os.path.exists(cache):
        return pickle.load(open(cache, 'rb'))
    s3 = fs.S3FileSystem(anonymous=True, region='us-west-2', proxy_options=os.environ.get('HTTPS_PROXY'))
    base = f'overturemaps-us-west-2/release/{release}/theme={theme}/type={kind}'
    files = [f.path for f in s3.get_file_info(fs.FileSelector(base))]
    w, s, e, n = BOX
    b = lambda k: pc.field('bbox', k)
    inside = (b('xmin') < e) & (b('xmax') > w) & (b('ymin') < n) & (b('ymax') > s)
    rows = ds.dataset(files, filesystem=s3, format='parquet').to_table(filter=inside).to_pylist()
    pickle.dump(rows, open(cache, 'wb'))
    return rows


def project(lon, lat):
    """Toạ độ Web Mercator trong khoảng 0–1."""
    r = math.radians(lat)
    return [round((lon + 180) / 360, 9), round((1 - math.log(math.tan(r) + 1 / math.cos(r)) / math.pi) / 2, 9)]


def rings(g):
    """Mọi vòng của vùng, hoặc mọi nét của đường."""
    if g.is_empty:
        return []
    if hasattr(g, 'geoms'):
        return [r for x in g.geoms for r in rings(x)]
    lines = [g.exterior, *g.interiors] if g.geom_type == 'Polygon' else [g]
    return [[project(*c[:2]) for c in line.coords] for line in lines]


def main(release, tmp):
    with ThreadPoolExecutor(4) as pool:
        got = dict(zip(LAYERS, pool.map(lambda k: fetch(release, tmp, *k), LAYERS)))
    box = shapely.box(*BOX)
    area = {k: [] for k in ('land', 'reef', 'forest', 'farm', 'town', 'grave', 'park', 'plaza', 'pond', 'stone', 'pier', 'house')}
    line = {k: [] for k in ('ditch', 'major', 'minor', 'track', 'foot', 'ferry')}
    label, tree, road_name = [], [], []

    def put(kind, g):
        g = shapely.intersection(shapely.make_valid(g), box)
        if g.geom_type == 'GeometryCollection':
            g = shapely.union_all([x for x in g.geoms if x.area])
        area[kind] += [r for r in ([rings(p) for p in getattr(g, 'geoms', [g])]) if r]

    def name(kind, text, at):
        label.append({'kind': kind, 'text': text, 'at': project(at.x, at.y)})

    for (theme, kind), rows in got.items():
        for r in rows:
            g, sub, cls = shapely.wkb.loads(r['geometry']), r.get('subtype'), r.get('class')
            title = (r.get('names') or {}).get('primary')
            big = g.area > 1e-3 or sub in ('military', 'protected')
            if kind == 'land':
                if cls == 'land':
                    put('land', g)
                elif cls == 'reef':
                    put('reef', g)
                elif sub == 'forest':
                    put('forest', g)
                elif cls == 'tree':
                    tree.append(project(g.x, g.y))
            elif kind == 'land_use' and not big:
                to = {'residential': 'town', 'agriculture': 'farm', 'cemetery': 'grave', 'park': 'park', 'pedestrian': 'plaza'}.get(sub)
                if to:
                    put(to, g)
                if title in SPOT:
                    name('spot', SPOT[title], g.centroid)
            elif kind == 'water':
                if g.geom_type == 'LineString':
                    line['ditch'] += rings(g)
                elif cls in ('pond', 'water'):
                    put('pond', g)
                    if title and title.startswith('Hồ Th'):
                        name('water', 'Hồ Thới Lới', g.centroid)
            elif kind == 'infrastructure':
                if cls == 'breakwater':
                    put('stone', g)
                elif cls == 'pier':
                    put('pier', g)
                    if title in SPOT:
                        name('spot', SPOT[title], g.centroid)
            elif kind == 'division' and title in VILLAGE:
                name('village', VILLAGE[title], g)
            elif kind == 'building' and g.area:
                put('house', g)
                if title in SPOT and SPOT[title] not in [x['text'] for x in label]:
                    name('spot', SPOT[title], g.centroid)
            elif kind == 'segment':
                if sub == 'water':
                    line['ferry'] += rings(shapely.intersection(g, shapely.box(*FERRY_BOX)))
                elif sub == 'road':
                    to = {'secondary': 'major', 'tertiary': 'major', 'track': 'track', 'footway': 'foot', 'path': 'foot', 'steps': 'foot'}.get(cls, 'minor')
                    line[to] += rings(g)
                    if title and title.startswith('Đường '):
                        road_name.append({'text': title, 'line': rings(g)[0]})
    lands = sorted(area['land'], key=lambda p: -len(p[0]))
    # Tên hai đảo đặt trên mặt biển, cách bờ bắc 'up' điểm ảnh để không vướng ghim.
    label.append({'kind': 'island', 'text': 'Đảo Lớn', 'at': project(109.1150, 15.3934), 'up': 46})
    label.append({'kind': 'island', 'text': 'Đảo Bé', 'at': project(109.0808, 15.4352), 'up': 20})
    label.append({'kind': 'sea', 'text': 'Vũng neo đậu tàu thuyền', 'at': project(109.1452, 15.3775)})
    json.dump({'release': release, 'area': area, 'line': line, 'label': label, 'tree': tree, 'road': road_name},
              open(f'{tmp}/map_data.json', 'w'), ensure_ascii=False)
    print({k: len(v) for k, v in {**area, **line}.items()}, len(lands), 'đảo;', len(tree), 'cây')
    for x in label:
        print(x['kind'], x['text'])


main(*sys.argv[1:3])

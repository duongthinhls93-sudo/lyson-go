# Đổi ảnh toàn cảnh chụp bằng điện thoại (chế độ Toàn cảnh, quay đủ một vòng) thành ảnh cho khung xem 360°.
#
#   python3 tools/pano.py anh.jpg ra.webp [--chan-troi 0.54] [--giua 0.0] [--bo 0.30-0.71]
#
# --chan-troi  đường chân trời nằm ở đâu theo chiều cao ảnh (0 là mép trên, 1 là mép dưới)
# --giua       điểm muốn thấy đầu tiên, theo chiều ngang ảnh (0 là mép trái)
# --bo         đoạn cần bỏ, theo chiều ngang (ví dụ có nhà riêng), ảnh ra không còn đủ một vòng
#
# In ra ba số để điền vào SightPanorama: độ rộng, độ cao, độ lệch chân trời.
import argparse, math
import numpy as np
from PIL import Image

a = argparse.ArgumentParser()
a.add_argument('vao'); a.add_argument('ra')
a.add_argument('--chan-troi', type=float, default=0.5, dest='horizon')
a.add_argument('--giua', type=float, default=0.0, dest='center')
a.add_argument('--bo', default='', dest='cut')
o = a.parse_args()

# Chỉ lấy điểm ảnh, bỏ mọi thông tin đi kèm (nơi chụp, máy chụp).
im = np.asarray(Image.open(o.vao).convert('RGB')).astype(np.float32)
h, w = im.shape[:2]
f = w / (2 * math.pi)                       # ảnh cuộn thành ống tròn, đây là bán kính ống
top = math.atan(o.horizon * h / f)          # góc nhìn lên và nhìn xuống
bottom = math.atan((1 - o.horizon) * h / f)
n = round((top + bottom) * f)
# Mỗi hàng của ảnh mới ứng với một góc đều nhau, tìm hàng tương ứng trên ảnh cũ.
y = o.horizon * h - f * np.tan(top - (np.arange(n) + 0.5) / n * (top + bottom)) - 0.5
y = np.clip(y, 0, h - 1); y0 = np.floor(y).astype(int); y1 = np.minimum(y0 + 1, h - 1); t = (y - y0)[:, None, None]
im = im[y0] * (1 - t) + im[y1] * t

wide = 360.0
if o.cut:
    x0, x1 = (float(v) for v in o.cut.split('-'))
    im = np.roll(im, -round(x1 * w), axis=1)[:, : round((1 - (x1 - x0)) * w)]
    wide = 360 * (1 - (x1 - x0))
else:
    im = np.roll(im, w // 2 - round(o.center * w), axis=1)
out = Image.fromarray(im.round().astype(np.uint8))
if out.width > 4096:                        # rộng hơn thì nhiều điện thoại không mở được
    out = out.resize((4096, round(out.height * 4096 / out.width)), Image.LANCZOS)
out.save(o.ra, quality=85, method=6)
print(f'{out.width} x {out.height}, wide: {wide:.0f}, tall: {math.degrees(top + bottom):.1f}, horizon: {math.degrees(top - bottom) / 2:.1f}')

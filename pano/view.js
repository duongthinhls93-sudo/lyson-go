// Khung xem ảnh 360°. Dùng Pannellum (giấy phép MIT, xem file LICENSE cạnh đây).
// p: { src, wide, tall, horizon, english }. Ba số đầu do tools/pano.py in ra.
function showPano(box, p) {
  // Góc nhìn rộng nhất mà không hở nền ở trên và dưới, tùy khung đang cao hay dẹt.
  const rad = Math.PI / 180;
  const widest = () => Math.min(90, (2 * Math.atan((Math.tan((p.tall / 2) * rad) * box.clientWidth) / box.clientHeight)) / rad);
  const say = (vi, en) => (p.english ? en : vi);
  const offline = say('Chưa tải được ảnh. Kiểm tra mạng rồi mở lại.', 'The photo did not load. Check your connection and open it again.');
  const still = matchMedia('(prefers-reduced-motion: reduce)').matches;

  // Máy không xoay được thì vẫn xem được ảnh phẳng, kéo ngang.
  const flat = () => {
    const strip = document.createElement('div'), img = new Image();
    strip.className = 'flat';
    strip.tabIndex = 0;
    img.alt = say('Ảnh toàn cảnh, kéo ngang để xem', 'Panorama photo, drag sideways to look around');
    img.onload = () => { strip.scrollLeft = (strip.scrollWidth - strip.clientWidth) / 2; };
    img.onerror = () => { strip.textContent = offline; };
    img.src = p.src;
    strip.append(img);
    box.replaceChildren(strip);
  };

  try {
    const view = pannellum.viewer(box, {
      type: 'equirectangular', panorama: p.src, autoLoad: true, showControls: false,
      haov: p.wide, vaov: p.tall, vOffset: p.horizon, avoidShowingBackground: true,
      // Ghi rõ mép ảnh, nếu không thư viện để hở nền ở trên và dưới.
      minPitch: p.horizon - p.tall / 2, maxPitch: p.horizon + p.tall / 2, pitch: p.horizon,
      ...(p.wide < 360 ? { minYaw: -p.wide / 2, maxYaw: p.wide / 2 } : {}),
      hfov: widest(), minHfov: 20, maxHfov: widest(), backgroundColor: [0.027, 0.239, 0.259],
      ...(still ? {} : { autoRotate: -3 }),
      strings: {
        loadingLabel: say('Đang tải ảnh…', 'Loading the photo…'), bylineLabel: '%s',
        fileAccessError: offline, malformedURLError: offline, noPanoramaError: offline,
        iOS8WebGLError: '', genericWebGLError: '', textureSizeError: '', unknownError: offline,
      },
    });
    view.on('error', flat);
    const refit = () => setTimeout(() => {
      view.setHfovBounds([20, widest()]);
      view.setHfov(widest(), false);
    }, 150);
    addEventListener('resize', refit);
    return { stop: () => { removeEventListener('resize', refit); try { view.destroy(); } catch (_) {} } };
  } catch (_) {
    flat();
  }
  return { stop: () => {} };
}

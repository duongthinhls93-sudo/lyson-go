import 'dart:js_interop';
import 'dart:ui_web' as ui_web;
import 'package:web/web.dart' as web;
import 'guide_audio.dart';

GuideAudio createGuideAudio(String asset, String title) => _WebGuideAudio(asset, title);

class _WebGuideAudio extends GuideAudio {
  final web.HTMLAudioElement _el;
  final String _title;
  final _handlers = <String, JSFunction>{};
  bool _disposed = false;

  _WebGuideAudio(String asset, this._title) : _el = web.HTMLAudioElement() {
    _el.preload = 'metadata';
    _el.src = ui_web.assetManager.getAssetUrl(asset);
    _on('playing', () => _set(GuideStatus.playing));
    _on('waiting', () => _set(GuideStatus.loading));
    _on('pause', () {
      if (!_el.ended && state.value.status != GuideStatus.error) _set(GuideStatus.paused);
    });
    _on('ended', () => _set(GuideStatus.ended));
    // Lỗi khi mới tải trước thì bỏ qua: chỉ báo sau khi người dùng bấm nghe.
    _on('error', () {
      if (state.value.status != GuideStatus.idle) _set(GuideStatus.error);
    });
    _on('timeupdate', _sync);
    _on('seeked', _sync);
    _on('loadedmetadata', _sync);
  }

  void _on(String event, void Function() run) {
    final f = ((web.Event _) => run()).toJS;
    _handlers[event] = f;
    _el.addEventListener(event, f);
  }

  void _set(GuideStatus s) {
    if (!_disposed) state.value = state.value.copyWith(status: s);
  }

  void _sync() {
    if (_disposed) return;
    final d = _el.duration;
    state.value = state.value.copyWith(
      position: _time(_el.currentTime),
      duration: d.isFinite && d > 0 ? _time(d) : null,
    );
  }

  Duration _time(double s) => Duration(milliseconds: (s * 1000).round());

  @override
  void play() {
    if (_el.error != null) _el.load();
    _set(GuideStatus.loading);
    // Gọi thẳng, không chờ gì trước đó: xem ghi chú ở GuideAudio.
    _el.play().toDart.then((_) {}, onError: (Object _) {
      // Bấm dừng khi đang tải cũng rơi vào đây, lúc đó không phải lỗi.
      if (state.value.status == GuideStatus.loading) _set(GuideStatus.error);
    });
    // Tên bài trên màn hình khóa.
    try {
      web.window.navigator.mediaSession.metadata =
          web.MediaMetadata(web.MediaMetadataInit(title: _title, artist: 'Lý Sơn Go'));
    } catch (_) {}
  }

  @override
  void pause() {
    _el.pause();
    _set(GuideStatus.paused);
  }

  @override
  void seek(Duration to) {
    _el.currentTime = to.inMilliseconds / 1000;
    if (!_disposed) {
      state.value = state.value.copyWith(
        position: to,
        status: state.value.status == GuideStatus.ended ? GuideStatus.paused : null,
      );
    }
  }

  @override
  void setSpeed(double speed) {
    _el.defaultPlaybackRate = speed;
    _el.playbackRate = speed;
  }

  @override
  void dispose() {
    _disposed = true;
    _handlers.forEach((e, f) => _el.removeEventListener(e, f));
    _el.pause();
    _el.removeAttribute('src');
    _el.load();
    super.dispose();
  }
}

import 'dart:async';
import 'package:just_audio/just_audio.dart';
import 'guide_audio.dart';

GuideAudio createGuideAudio(String asset, String title) => _IoGuideAudio(asset);

class _IoGuideAudio extends GuideAudio {
  final String _asset;
  AudioPlayer? _player;
  final _subs = <StreamSubscription<Object?>>[];
  double _speed = 1;
  bool _wantPlay = false;
  bool _disposed = false;

  _IoGuideAudio(this._asset);

  void _set(GuideStatus s) {
    if (!_disposed) state.value = state.value.copyWith(status: s);
  }

  @override
  void play() {
    _wantPlay = true;
    _start();
  }

  Future<void> _start() async {
    try {
      var p = _player;
      if (p == null) {
        _set(GuideStatus.loading);
        p = _player = AudioPlayer();
        _subs.add(p.positionStream.listen((t) {
          if (!_disposed) state.value = state.value.copyWith(position: t);
        }));
        _subs.add(p.playerStateStream.listen((s) {
          if (s.processingState == ProcessingState.completed) {
            _wantPlay = false;
            _set(GuideStatus.ended);
          } else if (s.playing && s.processingState == ProcessingState.ready) {
            _set(GuideStatus.playing);
          }
        }));
        final d = await p.setAsset(_asset);
        if (_disposed) return;
        state.value = state.value.copyWith(duration: d);
        await p.setSpeed(_speed);
      } else if (state.value.status == GuideStatus.ended) {
        await p.seek(Duration.zero);
      }
      if (_wantPlay && !_disposed) unawaited(p.play());
    } catch (_) {
      final broken = _player;
      _player = null;
      _wantPlay = false;
      for (final s in _subs) {
        unawaited(s.cancel());
      }
      _subs.clear();
      if (broken != null) unawaited(broken.dispose().catchError((Object _) {}));
      _set(GuideStatus.error);
    }
  }

  @override
  void pause() {
    _wantPlay = false;
    unawaited(_player?.pause());
    _set(GuideStatus.paused);
  }

  @override
  void seek(Duration to) {
    unawaited(_player?.seek(to));
    if (!_disposed) {
      state.value = state.value.copyWith(
        position: to,
        status: state.value.status == GuideStatus.ended ? GuideStatus.paused : null,
      );
    }
    if (!_wantPlay) unawaited(_player?.pause());
  }

  @override
  void setSpeed(double speed) {
    _speed = speed;
    unawaited(_player?.setSpeed(speed));
  }

  @override
  void dispose() {
    _disposed = true;
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    unawaited(_player?.dispose());
    super.dispose();
  }
}

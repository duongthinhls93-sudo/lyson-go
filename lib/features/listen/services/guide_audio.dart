import 'package:flutter/foundation.dart';
import 'guide_audio_io.dart' if (dart.library.js_interop) 'guide_audio_web.dart' as platform;

enum GuideStatus { idle, loading, playing, paused, ended, error }

@immutable
class GuideAudioState {
  final GuideStatus status;
  final Duration position;

  /// Null khi chưa tải xong file.
  final Duration? duration;

  const GuideAudioState({this.status = GuideStatus.idle, this.position = Duration.zero, this.duration});

  GuideAudioState copyWith({GuideStatus? status, Duration? position, Duration? duration}) => GuideAudioState(
        status: status ?? this.status,
        position: position ?? this.position,
        duration: duration ?? this.duration,
      );
}

/// Trình phát một bài thuyết minh. Web dùng thẻ audio của trình duyệt để lệnh
/// phát chạy ngay trong lúc người dùng chạm nút (Safari trên iPhone bắt buộc
/// như vậy); điện thoại cài app dùng just_audio.
abstract class GuideAudio {
  /// Thay được trong bài kiểm tra.
  static GuideAudio Function(String asset, String title) create = platform.createGuideAudio;

  final state = ValueNotifier(const GuideAudioState());

  void play();
  void pause();
  void seek(Duration to);
  void setSpeed(double speed);

  @mustCallSuper
  void dispose() => state.dispose();
}

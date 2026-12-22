"""Tạo file đọc thuyết minh từ scripts.json.

Cách dùng: python make_audio.py <thư mục mô hình vi_VN-vais1000-medium> [thư mục ra]
Cần: pip install "sherpa-onnx<2" numpy (bản 2 không còn kèm phiên âm), và ffmpeg.
Mô hình giọng: Piper vi_VN-vais1000-medium, dữ liệu VAIS1000, giấy phép CC BY 4.0.

Điểm nào có người thu giọng thật thì chép file mp3 đè vào assets/audio và
chạy lại với --only-dart để cập nhật thời lượng (không tạo lại giọng máy).
"""
import json, os, subprocess, sys, wave
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(ROOT, 'assets', 'audio')


def speak(model_dir, scripts):
    import numpy as np
    import sherpa_onnx
    vits = sherpa_onnx.OfflineTtsVitsModelConfig(
        model=os.path.join(model_dir, 'vi_VN-vais1000-medium.onnx'),
        tokens=os.path.join(model_dir, 'tokens.txt'),
        data_dir=os.path.join(model_dir, 'espeak-ng-data'),
    )
    tts = sherpa_onnx.OfflineTts(sherpa_onnx.OfflineTtsConfig(
        model=sherpa_onnx.OfflineTtsModelConfig(vits=vits, num_threads=4)))

    def one(item):
        sight, paragraphs = item
        parts = []
        for p in paragraphs:
            for s in [x.strip() for x in p.replace('. ', '.\n').split('\n') if x.strip()]:
                a = tts.generate(s, sid=0, speed=0.66)
                rate = a.sample_rate
                parts += [np.asarray(a.samples, dtype=np.float32), np.zeros(int(rate * .45), np.float32)]
            parts.append(np.zeros(int(rate * .5), np.float32))
        wav = os.path.join(OUT, sight + '.wav')
        with wave.open(wav, 'wb') as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(rate)
            w.writeframes((np.clip(np.concatenate(parts), -1, 1) * 32767).astype('<i2').tobytes())
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', wav, '-af', 'loudnorm=I=-16:TP=-1.5', '-ar', '44100',
                        '-ac', '1', '-b:a', '64k', wav[:-4] + '.mp3'], check=True)
        os.remove(wav)

    list(map(one, scripts.items()))


def seconds(path):
    return round(float(subprocess.check_output(
        ['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', path])))


def main():
    scripts = json.load(open(os.path.join(HERE, 'scripts.json'), encoding='utf-8'))
    if sys.argv[1] != '--only-dart':
        speak(sys.argv[1], scripts)
    lines = ["// File tạo tự động bởi tools/audio/make_audio.py. Sửa lời đọc trong tools/audio/scripts.json.",
             "import 'audio_guides.dart';", '', 'const generatedGuides = <AudioGuide>[']
    for sight, paragraphs in scripts.items():
        lines += ['  AudioGuide(', f"    sightId: '{sight}',", f"    asset: 'assets/audio/{sight}.mp3',",
                  f"    seconds: {seconds(os.path.join(OUT, sight + '.mp3'))},", '    transcript: [']
        lines += [f"      '{p}'," for p in paragraphs]
        lines += ['    ],', '  ),']
    lines += ['];', '']
    target = os.path.join(ROOT, 'lib', 'features', 'listen', 'data', 'audio_guides.g.dart')
    os.makedirs(os.path.dirname(target), exist_ok=True)
    open(target, 'w', encoding='utf-8').write('\n'.join(lines))


main()

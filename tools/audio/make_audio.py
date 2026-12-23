"""Tạo file đọc thuyết minh từ scripts.json, mỗi bài một giọng nữ và một giọng nam.

Cách dùng: python make_audio.py [mã điểm ...]     (bỏ trống là làm hết)
           python make_audio.py --only-dart       (chỉ cập nhật thời lượng, không tạo giọng)
Cần: pip install vieneu faster-whisper jiwer librosa, và ffmpeg. Mô hình tự tải từ Hugging Face.
Giọng: VieNeu-TTS v3 Turbo của Phạm Nguyễn Ngọc Bảo, giấy phép Apache 2.0.

Mỗi đoạn được phần mềm nhận dạng tiếng nói (Whisper) chép lại và so với lời gốc.
Chưa đủ rõ thì đọc lại, tối đa TAKES lần, rồi lấy bản rõ nhất.

Bài tiếng Anh: xem make_audio_en.py.

Có người thu giọng thật thì chép file mp3 đè vào assets/audio rồi chạy --only-dart.
"""
import json, os, re, subprocess, sys, unicodedata, wave

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(ROOT, 'assets', 'audio')

# Tên trong app -> giọng dựng sẵn của VieNeu-TTS.
VOICES = {'female': 'Quỳnh Anh', 'male': 'Thiện Minh'}
TAKES, GOOD = 3, 0.07

NUMBERS = [
    ('một nghìn bảy trăm bảy mươi sáu', '1776'), ('hai nghìn không trăm mười ba', '2013'),
    ('một triệu', '1 triệu'), ('bốn trăm nghìn', '400000'), ('400 nghìn', '400000'), ('400 000', '400000'),
    ('bảy mươi', '70'), ('sáu tháng', '6 tháng'), ('năm chiếc', '5 chiếc'), ('ba ngày ba đêm', '3 ngày 3 đêm'),
    ('năm ngọn', '5 ngọn'), ('tháng tám', 'tháng 8'), ('tháng hai', 'tháng 2'), ('tháng ba', 'tháng 3'),
    ('thứ nhất', 'thứ 1'), ('thứ hai', 'thứ 2'), ('thứ ba', 'thứ 3'), ('một vụ', '1 vụ'),
    ('một nghìn chín trăm chín mươi tư', '1994'), ('hai nghìn không trăm lẻ chín', '2009'),
    ('hai nghìn không trăm hai mươi lăm', '2025'), ('hai nghìn không trăm hai mươi', '2020'),
    ('một trăm sáu mươi chín', '169'), ('hai mươi lăm', '25'), ('hai mươi bốn', '24'), ('hai mươi', '20'),
    ('ba mươi', '30'), ('mười bảy', '17'), ('xvii', '17'), ('tháng chín', 'tháng 9'), ('tháng giêng', 'tháng 1'),
    ('ba mét', '3 mét'), ('ba xan', 'bazan'), ('basen', 'bazan'), ('một tép', '1 tép'), ('ký', 'kg'),
]


def sounds(text):
    """Đưa về cách phát âm: số viết chữ hay chữ số, tr/ch, s/x, d/gi/r coi như nhau."""
    s = unicodedata.normalize('NFC', text.lower())
    s = re.sub(r'\s+', ' ', re.sub(r'[^\w\s]', ' ', s)).strip()
    s = re.sub(r'(\d) ?m\b', r'\1 mét', s)
    for a, b in NUMBERS:
        s = re.sub(rf'\b{a}\b', b, s)
    s = s.replace('uỷ', 'ủy').replace('mỹ', 'mĩ')
    return ' '.join(re.sub(r'^(gi|r)(?=\w)', 'd', re.sub(r'^s', 'x', re.sub(r'^tr', 'ch', w))) for w in s.split())


def speak(only):
    import jiwer, librosa
    import numpy as np
    from faster_whisper import WhisperModel
    from vieneu import Vieneu

    tts = Vieneu()
    asr = WhisperModel('large-v3-turbo', device='cpu', compute_type='int8')
    rate = 48000

    def errors(audio, text):
        heard, _ = asr.transcribe(librosa.resample(audio, orig_sr=rate, target_sr=16000), language='vi')
        heard = ' '.join(s.text for s in heard)
        return jiwer.wer(sounds(text), sounds(heard)), heard

    for sight, paragraphs in load().items():
        if only and sight not in only:
            continue
        for key, voice in VOICES.items():
            parts = []
            for text in paragraphs:
                best = None
                for _ in range(TAKES):
                    audio = np.asarray(tts.infer(text, voice=voice), dtype=np.float32)
                    wer, heard = errors(audio, text)
                    if best is None or wer < best[0]:
                        best = (wer, audio, heard)
                    if wer <= GOOD:
                        break
                print(f'{sight} {key} {best[0]:.2f}' + (f' | {text} | {best[2]}' if best[0] > GOOD else ''), flush=True)
                parts += [librosa.effects.trim(best[1], top_db=45)[0], np.zeros(int(rate * .65), np.float32)]
            save(np.concatenate(parts), rate, f'{sight}_{key}', '80k')


def save(audio, rate, name, bitrate):
    wav = os.path.join(OUT, name + '.wav')
    with wave.open(wav, 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(rate)
        w.writeframes((audio.clip(-1, 1) * 32767).astype('<i2').tobytes())
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', wav, '-af', 'loudnorm=I=-16:TP=-1.5', '-ar', '48000',
                    '-ac', '1', '-b:a', bitrate, wav[:-4] + '.mp3'], check=True)
    os.remove(wav)


def load():
    return json.load(open(os.path.join(HERE, 'scripts.json'), encoding='utf-8'))


def seconds(path):
    return round(float(subprocess.check_output(
        ['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', path])))


def write_dart():
    def text(t):
        return "'" + t.replace("'", "\\'") + "'"

    english = json.load(open(os.path.join(HERE, 'scripts_en.json'), encoding='utf-8'))
    lines = ["// File tạo tự động bởi tools/audio/make_audio.py. Sửa lời đọc trong tools/audio/scripts.json, scripts_en.json.",
             "import 'audio_guides.dart';", '', 'const generatedGuides = <AudioGuide>[']
    for sight, paragraphs in load().items():
        en = english[sight]
        lines += ['  AudioGuide(', f"    sightId: '{sight}',", '    seconds: {']
        lines += [f"      GuideVoice.{v}: {seconds(os.path.join(OUT, f'{sight}_{v}.mp3'))}," for v in [*VOICES, 'english']]
        lines += ['    },', '    transcript: [']
        lines += [f'      {text(p)},' for p in paragraphs]
        lines += ['    ],', '    english: EnglishGuide(', f"      title: {text(en['title'])},", f"      sub: {text(en['sub'])},",
                  '      transcript: [']
        lines += [f'        {text(p)},' for p in en['text']]
        lines += ['      ],', '    ),', '  ),']
    lines += ['];', '']
    target = os.path.join(ROOT, 'lib', 'features', 'listen', 'data', 'audio_guides.g.dart')
    open(target, 'w', encoding='utf-8').write('\n'.join(lines))


def main():
    if sys.argv[1:] != ['--only-dart']:
        speak(sys.argv[1:])
    write_dart()


if __name__ == '__main__':
    main()

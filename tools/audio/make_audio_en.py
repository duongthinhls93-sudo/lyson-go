"""Tạo file đọc tiếng Anh từ scripts_en.json, rồi cập nhật audio_guides.g.dart.

Cách dùng: python make_audio_en.py [mã bài ...]     (bỏ trống là làm hết)
Cần: pip install kokoro-onnx faster-whisper jiwer librosa, ffmpeg, và hai file kokoro-v1.0.onnx,
voices-v1.0.bin (https://github.com/thewh1teagle/kokoro-onnx/releases) trong thư mục KOKORO_DIR.
Giọng: Kokoro-82M của hexgrad, giấy phép Apache 2.0.

Tên riêng tiếng Việt đọc theo bảng NAMES. Thêm tên mới vào lời đọc thì phải thêm cách đọc ở đây.
"""
import json, os, re, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import make_audio

VOICE, SPEED = 'af_heart', 0.95

# Cách đọc theo phiên âm quốc tế, gần tiếng Việt nhất trong bộ âm của Kokoro.
NAMES = {
    'Lý Sơn': 'lˈi sˈɜn', 'Đảo Bé': 'dˈaʊ bˈɛ', 'Bờ Bãi': 'bˈɜ bˈaɪ', 'Tò Vò': 'tˈɔ vˈɔ', 'tò vò': 'tˈɔ vˈɔ',
    'Giếng Tiền': 'zˈiəŋ tˈiən', 'Chùa Hang': 'ʧˈuə hˈɑŋ', 'Thới Lới': 'tˈəɪ lˈəɪ', 'Hoàng Sa': 'hwˈɑŋ sˈɑ',
    'Nguyễn': 'ŋwˈiən', 'Lê Quý Đôn': 'lˈeɪ kwˈi dˈoʊn', 'An Vĩnh': 'ˈɑn vˈɪn', 'Phú Xuân': 'fˈu swˈən',
    'Âm Linh': 'ˈʌm lˈɪŋ',
    'Paracels': 'pˈæɹəsˌɛlz',
}
PATTERN = re.compile('(' + '|'.join(sorted(NAMES, key=len, reverse=True)) + ')')


def sounds(text):
    """Bỏ tên riêng và dấu câu, để chỉ so phần tiếng Anh."""
    return re.sub(r'\s+', ' ', re.sub(r"[^a-z0-9' ]", ' ', text.lower())).strip()


def main():
    import jiwer, librosa
    import numpy as np
    from faster_whisper import WhisperModel
    from kokoro_onnx import Kokoro

    scripts = json.load(open(os.path.join(HERE, 'scripts_en.json'), encoding='utf-8'))
    for text in (t for s in scripts.values() for t in s['text']):
        left = re.search(r'[^\x00-\x7f]\w*', PATTERN.sub('', text))
        assert not left, f'Chưa có cách đọc: {left and left.group()} trong "{text}"'
    where = os.environ['KOKORO_DIR']
    tts = Kokoro(os.path.join(where, 'kokoro-v1.0.onnx'), os.path.join(where, 'voices-v1.0.bin'))
    asr = WhisperModel('large-v3-turbo', device='cpu', compute_type='int8')

    def phonemes(text):
        parts = [NAMES.get(p) or tts.tokenizer.phonemize(p, 'en-us') for p in PATTERN.split(text) if p.strip()]
        return re.sub(r' ([,.!?;:])', r'\1', ' '.join(p.strip() for p in parts))

    for sight, script in scripts.items():
        if sys.argv[1:] and sight not in sys.argv[1:]:
            continue
        parts = []
        for text in script['text']:
            audio, rate = tts.create(phonemes(text), voice=VOICE, speed=SPEED, is_phonemes=True)
            audio = np.asarray(audio, dtype=np.float32)
            heard, _ = asr.transcribe(librosa.resample(audio, orig_sr=rate, target_sr=16000), language='en')
            heard = ' '.join(s.text for s in heard)
            # Chừa mỗi tên riêng hai chữ: máy nghe không viết đúng tên Việt.
            names = 2 * len(PATTERN.findall(text))
            wrong = jiwer.process_words(sounds(PATTERN.sub(' ', text)), sounds(heard))
            misses = max(0, wrong.substitutions + wrong.deletions + wrong.insertions - names)
            print(f'{sight} {misses}' + (f' | {text} | {heard}' if misses or names else ''), flush=True)
            parts += [librosa.effects.trim(audio, top_db=45)[0], np.zeros(int(rate * .6), np.float32)]
        make_audio.save(np.concatenate(parts), rate, f'{sight}_english', '64k')
    make_audio.write_dart()


if __name__ == '__main__':
    main()

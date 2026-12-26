"""Tạo file đọc tiếng Anh từ scripts_en.json, rồi chạy make_audio.py --only-dart.

Cách dùng: python make_audio_en.py [mã bài ...]     (bỏ trống là làm hết)
Cần: pip install kokoro-onnx faster-whisper jiwer librosa, ffmpeg, và hai file kokoro-v1.0.onnx,
voices-v1.0.bin (https://github.com/thewh1teagle/kokoro-onnx/releases) trong thư mục KOKORO_DIR.
Giọng: Kokoro-82M của hexgrad, giấy phép Apache 2.0.

Tên riêng tiếng Việt đọc theo bảng NAMES. Thêm tên mới vào lời đọc thì phải thêm cách đọc ở đây.
"""
import json, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import make_audio
import numbers_vi_en as numbers

VOICE, SPEED = 'af_heart', 0.95

# Cách đọc theo phiên âm quốc tế, gần tiếng Việt nhất trong bộ âm của Kokoro.
NAMES = {
    'Lý Sơn': 'lˈi sˈɜn', 'Đảo Bé': 'dˈaʊ bˈɛ', 'Bờ Bãi': 'bˈɜ bˈaɪ', 'Tò Vò': 'tˈɔ vˈɔ', 'tò vò': 'tˈɔ vˈɔ',
    'Giếng Tiền': 'zˈiəŋ tˈiən', 'Chùa Hang': 'ʧˈuə hˈɑŋ', 'Thới Lới': 'tˈəɪ lˈəɪ', 'Hoàng Sa': 'hwˈɑŋ sˈɑ',
    'Nguyễn': 'ŋwˈiən', 'Lê Quý Đôn': 'lˈeɪ kwˈi dˈoʊn', 'An Vĩnh': 'ˈɑn vˈɪn', 'Phú Xuân': 'fˈu swˈən',
    'Âm Linh': 'ˈʌm lˈɪŋ', 'Âm Linh Tự': 'ˈʌm lˈɪŋ tˈu', 'Trường Sa': 'ʧˈuəŋ sˈɑ', 'Huế': 'hwˈeɪ', 'Quảng Ngãi': 'kwˈɑŋ ŋˈaɪ',
    'An Hải': 'ˈɑn hˈaɪ', 'An Bình': 'ˈɑn bˈɪn', 'Ba Làng An': 'bˈɑ lˈɑŋ ˈɑn', 'Sa Huỳnh': 'sˈɑ hwˈɪn',
    'Hang Câu': 'hˈɑŋ kˈoʊ', 'rau câu': 'zˈaʊ kˈoʊ', 'Bãi Hang': 'bˈaɪ hˈɑŋ', 'Hòn Mù Cu': 'hˈɔn mˈu kˈu',
    'Hòn Đụn': 'hˈɔn dˈun', 'Mom Tàu': 'mˈɑm tˈaʊ', 'Suối Chình': 'sˈuəɪ ʧˈɪn', 'Xó La': 'sˈɔ lˈɑ', 'Nhà Pha': 'njˈɑ fˈɑ',
    'Chùa Đục': 'ʧˈuə dˈʊk', 'Quan Âm': 'kwˈɑn ˈʌm', 'Thiên Y A Na': 'tˈiən ˈi ˈɑ nˈɑ', 'Yàng': 'jˈɑŋ',
    'Bà Thủy Long': 'bˈɑ twˈi lˈɔŋ', 'Bà Chúa Yàng': 'bˈɑ ʧˈuə jˈɑŋ', 'Dinh Đụn': 'zˈɪn dˈun', 'Dinh Tam Tòa': 'zˈɪn tˈɑm twˈɑ',
    'Lăng Tân': 'lˈʌŋ tˈʌn', 'Lăng Chánh': 'lˈʌŋ ʧˈaɪn', 'Lăng Đông Hải': 'lˈʌŋ dˈoʊŋ hˈaɪ', 'lân': 'lˈʌn',
    'Lân Vĩnh Hòa': 'lˈʌn vˈɪn hwˈɑ', 'Lân Vĩnh Lộc': 'lˈʌn vˈɪn lˈoʊk', 'Gia Long': 'zˈɑ lˈɔŋ', 'Minh Mạng': 'mˈɪn mˈɑŋ',
    'Phạm Quang Ảnh': 'fˈɑm kwˈɑŋ ˈaɪn', 'Võ Văn Khiết': 'vˈɔ vˈʌn kˈiət', 'Võ Văn': 'vˈɔ vˈʌn',
    'Bãi Sau': 'bˈaɪ sˈaʊ', 'Hòn Sỏi': 'hˈɔn sˈɔɪ', 'Hòn Tai': 'hˈɔn tˈaɪ', 'Hòn Vung': 'hˈɔn vˈʊŋ', 'mù cu': 'mˈu kˈu',
    'Dinh Ông': 'zˈɪn ˈoʊŋ', 'Lăng Thứ': 'lˈʌŋ tˈu', 'Lăng Cồn': 'lˈʌŋ kˈoʊn', 'Lăng Cồn Trong': 'lˈʌŋ kˈoʊn ʧˈɔŋ',
    'Lân Tân Thành': 'lˈʌn tˈʌn tˈaɪn', 'Dinh Âm Hồn': 'zˈɪn ˈʌm hˈoʊn', 'Thần Nông': 'tˈʌn nˈoʊŋ', 'Bà Roi': 'bˈɑ ɹˈɔɪ',
    'Trần': 'ʧˈʌn', 'Phạm Hữu Nhật': 'fˈɑm hˈiu nˈʌt', 'Sa Kỳ': 'sˈɑ kˈi',
    # Tên trong Địa chí huyện Lý Sơn.
    'Dinh Bà': 'zˈɪn bˈɑ', 'Bà Bạch': 'bˈɑ bˈaɪk', 'Bà Chúa Ngọc': 'bˈɑ ʧˈuə ŋˈɔk', 'Bình Hải': 'bˈɪn hˈaɪ',
    'Bắc An Bình': 'bˈʌk ˈɑn bˈɪn', 'Bến Ngoài': 'bˈeɪn ŋwˈaɪ', 'Kim Bồng': 'kˈim bˈoʊŋ', 'Dinh Chàm': 'zˈɪn ʧˈɑm',
    'Chánh': 'ʧˈaɪn', 'Chình': 'ʧˈɪn', 'Trần Công Thành': 'ʧˈʌn kˈoʊŋ tˈaɪn', 'Trần Công Hiền': 'ʧˈʌn kˈoʊŋ hˈiən',
    'Trần Công Quận': 'ʧˈʌn kˈoʊŋ kwˈʌn', 'Cồn': 'kˈoʊn', 'cồn': 'kˈoʊn', 'Dương': 'zˈuəŋ', 'Võ Văn Hùng': 'vˈɔ vˈʌn hˈʊŋ',
    'Hồng Nương': 'hˈoʊŋ nˈuəŋ', 'Kiều Kiều': 'kˈiu kˈiu', 'Lân Vĩnh Thành': 'lˈʌn vˈɪn tˈaɪn', 'Ngũ Đức': 'ŋˈu dˈʊk',
    'Võ Văn Phú': 'vˈɔ vˈʌn fˈu', 'Nguyễn Phúc Nguyên': 'ŋwˈiən fˈʊk ŋwˈiən', 'Phạm': 'fˈɑm', 'Phạm Quang': 'fˈɑm kwˈɑŋ',
    'Quang Ảnh': 'kwˈɑŋ ˈaɪn', 'Phạm Tiên Điều': 'fˈɑm tˈiən dˈiu', 'Pô Inư Nagar': 'pˈoʊ ˈinu nəɡˈɑɹ',
    'Thiên Khổng Thạch Tự': 'tˈiən kˈoʊŋ tˈɑk tˈu', 'Thái Giám': 'tˈaɪ zˈɑm', 'Dinh Ông Thắm': 'zˈɪn ˈoʊŋ tˈʌm',
    'Võ Văn Thắm': 'vˈɔ vˈʌn tˈʌm', 'Thứ': 'tˈu', 'Tuấn': 'twˈʌn', 'Tân': 'tˈʌn', 'Tây An Vĩnh': 'tˈeɪ ˈɑn vˈɪn',
    'Đông An Vĩnh': 'dˈoʊŋ ˈɑn vˈɪn', 'Tây Sơn': 'tˈeɪ sˈɜn', 'Tết': 'tˈeɪt', 'Tự Đức': 'tˈu dˈʊk', 'Võ Huệ': 'vˈɔ hwˈeɪ',
    'Nguyễn Văn Tuất': 'ŋwˈiən vˈʌn twˈʌt', 'Vĩnh Thạnh': 'vˈɪn tˈaɪn', 'Vĩnh Ân': 'vˈɪn ˈʌn',
    'U Linh Xà Nữ Vương': 'ˈu lˈɪŋ sˈɑ nˈu vˈuəŋ', 'Xóm Ốc': 'sˈɔm ˈoʊk', 'cá Ông': 'kˈɑ ˈoʊŋ', 'dồi bòng': 'zˈɔɪ bˈɔŋ',
    'nghê': 'ŋˈeɪ', 'sỏi': 'sˈɔɪ', 'vạn': 'vˈɑn', 'xó': 'sˈɔ', 'Bà': 'bˈɑ', 'Ông': 'ˈoʊŋ', 'Đặng': 'dˈʌŋ',
    'Đỉnh Meo': 'dˈɪn mˈɛoʊ', 'Đỉnh Liêm Tự': 'dˈɪn lˈiəm tˈu', 'Đục': 'dˈʊk',
    'Paracels': 'pˈæɹəsˌɛlz',
}
PATTERN = re.compile('(' + '|'.join(sorted(NAMES, key=len, reverse=True)) + ')')


def sounds(text):
    """Bỏ dấu câu, đổi số thành chữ. Tên riêng thành chữ x: máy nghe không viết đúng tên Việt."""
    s = numbers.read_english(PATTERN.sub(' x ', text)).lower().replace('-', ' ')
    s = re.sub(r"[^a-z0-9' ]", ' ', s)
    for a, b in (('centuries', 'century'), ('kilometres?', 'kilometers'), ('metres?', 'meters'), ('and', ''), ('percent', '')):
        s = re.sub(rf'\b{a}\b', b, s)
    return re.sub(r'\s+', ' ', s).strip()


def main():
    import numpy as np
    from kokoro_onnx import Kokoro

    scripts = json.load(open(os.path.join(HERE, 'scripts_en.json'), encoding='utf-8'))
    for text in (t for s in scripts.values() for t in s['text']):
        left = re.search(r'[^\x00-\x7f]\w*', PATTERN.sub('', text))
        assert not left, f'Chưa có cách đọc: {left and left.group()} trong "{text}"'
    where = os.environ['KOKORO_DIR']
    tts = Kokoro(os.path.join(where, 'kokoro-v1.0.onnx'), os.path.join(where, 'voices-v1.0.bin'))

    def phonemes(text):
        parts = [NAMES.get(p) or tts.tokenizer.phonemize(numbers.read_english(p), 'en-us')
                 for p in PATTERN.split(text) if p.strip()]
        return re.sub(r' ([,.!?;:])', r'\1', ' '.join(p.strip() for p in parts))

    def say(text):
        audio, _ = tts.create(phonemes(text), voice=VOICE, speed=SPEED, is_phonemes=True)
        return np.asarray(audio, dtype=np.float32)

    studio = make_audio.Studio('en', 24000, say, sounds, .6)
    studio.voice, studio.takes = f'{VOICE} {SPEED}', 1  # Kokoro đọc lần nào cũng như nhau
    pieces = sys.argv[1:]
    for sight, script in scripts.items():
        if (not pieces and not sight.startswith('story_')) or sight in pieces:
            studio.record(f'{sight}_english', script['text'])


if __name__ == '__main__':
    main()

"""Tạo file đọc thuyết minh từ scripts.json, mỗi bài một giọng nữ và một giọng nam.

Cách dùng: python make_audio.py [female|male] [mã điểm ...]
           Bỏ trống là làm mọi điểm tham quan. Bài nào lời và giọng không đổi thì bỏ qua.
           Ba câu chuyện (story_...) chỉ làm khi ghi rõ mã.
           python make_audio.py --only-dart       (làm sau cùng: cập nhật audio_guides.g.dart, guide_texts.g.dart)
Cần: pip install vieneu faster-whisper jiwer librosa, và ffmpeg. Mô hình tự tải từ Hugging Face.
Giọng: VieNeu-TTS v3 Turbo của Phạm Nguyễn Ngọc Bảo, giấy phép Apache 2.0.

Số trong lời đọc cứ viết bằng chữ số (1842, 24 mét): numbers_vi_en.py đổi thành chữ trước khi đọc.
Mỗi đoạn được phần mềm nhận dạng tiếng nói (Whisper) chép lại và so với lời gốc.
Chưa đủ rõ thì đọc lại, tối đa TAKES lần, rồi lấy bản rõ nhất.

Bài tiếng Anh: xem make_audio_en.py.

Có người thu giọng thật thì chép file mp3 đè vào assets/audio rồi chạy --only-dart.
"""
import hashlib, json, os, re, subprocess, sys, unicodedata, wave

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import numbers_vi_en as numbers

ROOT = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(ROOT, 'assets', 'audio')

# Tên trong app -> giọng dựng sẵn của VieNeu-TTS.
VOICES = {'female': 'Ngọc Huyền', 'male': 'Thiện Minh'}
TAKES, GOOD = 3, 0.04
RATE, BITRATE = 32000, '48k'

# Viết khác đi để giọng đọc không đọc sai.
SPEAK = {'kayak': 'ca dắc', 'Hawaii': 'Ha oai', 'Naga': 'Na ga', 'Pô Inư Nagar': 'Pô I Nư Na Ga', 'app': 'áp', '3D': 'ba đê',
         'Phare Pulo Canton': 'Pha Pu lô Căng tông', '"': ''}

# Cách viết khác nhau của cùng một tiếng, khi so lời gốc với lời máy nghe được.
SAME = [('ba dan', 'bazan'), ('ba gian', 'bazan'), ('ba xan', 'bazan'), ('basen', 'bazan'), ('hawaii', 'ha oai'),
        ('kayak', 'ca dắc'), ('xvii', 'mười bảy'), ('xix', 'mười chín'), ('xviii', 'mười tám'), ('kilomet', 'ki lô mét'),
        ('kilômét', 'ki lô mét'), ('centimet', 'xăng ti mét'), ('xentimét', 'xăng ti mét'), ('hecta', 'héc ta'),
        ('ha', 'héc ta'), ('kg', 'ký'), ('app', 'áp'), ('ngàn', 'nghìn'), ('linh', 'lẻ'), ('tư', 'bốn'), ('lăm', 'năm'),
        ('mốt', 'một'), ('giêng', 'một'), ('chạp', 'mười hai'), ('mồng', 'mùng'), ('uỷ', 'ủy'), ('mỹ', 'mĩ'), ('lí', 'lý'), ('gành', 'ghềnh')]


def sounds(text):
    """Đưa về cách phát âm: số viết chữ hay chữ số, tr/ch, s/x, d/gi/r coi như nhau."""
    s = unicodedata.normalize('NFC', text.lower())
    s = re.sub(r'(\d+),(\d) ?(?:m|mét)\b', lambda m: f"{m[1]} mét {'rưỡi' if m[2] == '5' else m[2]}", s)
    s = numbers.read_vietnamese(s)
    s = re.sub(r'\s+', ' ', re.sub(r'[^\w\s]', ' ', s)).strip()
    for a, b in SAME:
        s = re.sub(rf'\b{a}\b', b, s)
    return ' '.join(re.sub(r'^(gi|r)(?=\w)', 'd', re.sub(r'^s', 'x', re.sub(r'^tr', 'ch', w))) for w in s.split())


class Studio:
    """Đọc từng đoạn, cho máy nghe lại, đọc lại đoạn nào chưa rõ rồi ghép thành một file."""

    voice, takes = '', TAKES

    def __init__(self, language, rate, speak, sounds, pause):
        from faster_whisper import WhisperModel
        self.language, self.rate, self.speak, self.sounds, self.pause = language, rate, speak, sounds, pause
        self.asr = WhisperModel('large-v3-turbo', device='cpu', compute_type='int8')

    def check(self, clips):
        """Số tiếng sai của từng đoạn. Whisper nghe mỗi lần 30 giây nên ghép các đoạn ngắn lại cho nhanh."""
        import jiwer, librosa
        import numpy as np
        wrong, heard = [0] * len(clips), [''] * len(clips)
        groups, length = [[]], 0
        for i, (_, audio) in enumerate(clips):
            seconds = len(audio) / self.rate + self.pause
            if groups[-1] and length + seconds > 28:
                groups.append([]); length = 0
            groups[-1].append(i); length += seconds
        for group in groups:
            quiet = np.zeros(int(self.rate * self.pause), np.float32)
            audio = np.concatenate([x for i in group for x in (clips[i][1], quiet)])
            said, _ = self.asr.transcribe(librosa.resample(audio, orig_sr=self.rate, target_sr=16000), language=self.language)
            words = [self.sounds(clips[i][0]).split() for i in group]
            owner = [i for i, w in zip(group, words) for _ in w]
            result = jiwer.process_words(' '.join(' '.join(w) for w in words), self.sounds(' '.join(s.text for s in said)))
            for chunk in result.alignments[0]:
                got = result.hypotheses[0][chunk.hyp_start_idx:chunk.hyp_end_idx]
                if chunk.type == 'insert':
                    i = owner[min(chunk.ref_start_idx, len(owner) - 1)]
                    wrong[i] += len(got); heard[i] += ' +' + ' '.join(got)
                elif chunk.type != 'equal':
                    refs = result.references[0][chunk.ref_start_idx:chunk.ref_end_idx]
                    for k, ref in enumerate(refs):
                        i = owner[chunk.ref_start_idx + k]
                        wrong[i] += 1; heard[i] += f' {ref}>{got[k] if k < len(got) else ""}'
        return list(zip(wrong, heard))

    def record(self, name, paragraphs):
        import librosa
        import numpy as np
        mark = hashlib.sha1(json.dumps([self.voice, paragraphs], ensure_ascii=False).encode()).hexdigest()
        target = os.path.join(OUT, name + '.mp3')
        if os.path.exists(target) and mark in tag(target):
            return
        best, todo = [None] * len(paragraphs), list(range(len(paragraphs)))
        for take in range(self.takes):
            clips = [(paragraphs[i], librosa.effects.trim(self.speak(paragraphs[i]), top_db=45)[0]) for i in todo]
            for i, clip, (wrong, heard) in zip(todo, clips, self.check(clips)):
                if best[i] is None or wrong < best[i][0]:
                    best[i] = (wrong, clip[1], heard)
            # Sai một tiếng thì thử lại một lần, sai nhiều hơn mới thử đủ số lần.
            todo = [i for i in todo if best[i][0] > (GOOD * len(paragraphs[i].split()) if take == 0 else 1)]
            if not todo:
                break
        for i, (wrong, _, heard) in enumerate(best):
            if wrong:
                print(f'{name} {i} {wrong} |{heard} | {paragraphs[i]}', flush=True)
        quiet = np.zeros(int(self.rate * self.pause), np.float32)
        audio = np.concatenate([x for b in best for x in (b[1], quiet)])
        print(f'{name} XONG {len(audio) / self.rate:.0f} giây', flush=True)
        save(audio, self.rate, name, mark)


def speak(only):
    import numpy as np
    from vieneu import Vieneu

    tts = Vieneu()

    def say(text):
        for a, b in SPEAK.items():
            text = text.replace(a, b)
        return np.asarray(tts.infer(numbers.read_vietnamese(text), voice=studio.voice), dtype=np.float32)

    studio = Studio('vi', 48000, say, sounds, .65)
    voices = [v for v in VOICES if v in only] or list(VOICES)
    pieces = [i for i in only if i not in VOICES]
    scripts = load()
    for sight in pieces or [i for i in scripts if not i.startswith('story_')]:
        for key in voices:
            studio.voice = VOICES[key]
            studio.record(f'{sight}_{key}', scripts[sight])


def tag(path):
    return subprocess.check_output(['ffprobe', '-v', 'error', '-show_entries', 'format_tags=comment', '-of', 'csv=p=0', path], text=True)


def save(audio, rate, name, mark):
    """mark ghi trong file mp3: lần sau lời và giọng không đổi thì khỏi đọc lại."""
    mp3 = os.path.join(OUT, name + '.mp3')
    wav = f'{mp3[:-4]}.{os.getpid()}.wav'  # chạy hai lượt cùng lúc thì không ghi đè nhau
    with wave.open(wav, 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(rate)
        w.writeframes((audio.clip(-1, 1) * 32767).astype('<i2').tobytes())
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', wav, '-af', 'loudnorm=I=-16:TP=-1.5', '-ar', str(RATE),
                    '-ac', '1', '-b:a', BITRATE, '-metadata', f'comment={mark}', mp3], check=True)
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
    note = '// File tạo tự động bởi tools/audio/make_audio.py. Sửa lời đọc trong tools/audio/scripts.json, scripts_en.json.'
    guides = [note, "import 'audio_guides.dart';", '', 'const generatedGuides = <AudioGuide>[']
    # Lời đọc để file riêng: dài, và chỉ trang nghe với trợ lý cần, nên app tải sau.
    texts = [note, '', 'const guideTexts = <String, (List<String> vi, List<String> en)>{']
    for sight, paragraphs in load().items():
        en = english[sight]
        guides += ['  AudioGuide(', f"    sightId: '{sight}',", '    seconds: {']
        guides += [f"      GuideVoice.{v}: {seconds(os.path.join(OUT, f'{sight}_{v}.mp3'))}," for v in [*VOICES, 'english']]
        guides += ['    },', f"    english: EnglishGuide(title: {text(en['title'])}, sub: {text(en['sub'])}),", '  ),']
        texts += [f"  '{sight}': ("]
        for group in (paragraphs, en['text']):
            texts += ['    ['] + [f'      {text(p)},' for p in group] + ['    ],']
        texts += ['  ),']
    for name, lines in (('audio_guides', [*guides, '];', '']), ('guide_texts', [*texts, '};', ''])):
        target = os.path.join(ROOT, 'lib', 'features', 'listen', 'data', f'{name}.g.dart')
        open(target, 'w', encoding='utf-8').write('\n'.join(lines))


def main():
    if sys.argv[1:] != ['--only-dart']:
        speak(sys.argv[1:])
    else:
        write_dart()


if __name__ == '__main__':
    main()

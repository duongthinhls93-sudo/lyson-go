"""Đổi số và đơn vị viết tắt thành chữ, để giọng đọc đọc đúng và để so với lời máy nghe được."""
import re

ONES = ['không', 'một', 'hai', 'ba', 'bốn', 'năm', 'sáu', 'bảy', 'tám', 'chín']
UNITS = [('km²', 'ki lô mét vuông'), ('km2', 'ki lô mét vuông'), ('m2', 'mét vuông'), ('m3', 'mét khối'), ('m²', 'mét vuông'), ('m³', 'mét khối'), ('km', 'ki lô mét'),
         ('cm', 'xăng ti mét'), ('kg', 'ký'), ('m', 'mét')]


def _three(n, full):
    a, b, c = n // 100, n // 10 % 10, n % 10
    out = [ONES[a], 'trăm'] if a or full else []
    if b == 0:
        return out + (['lẻ', ONES[c]] if c and out else [ONES[c]] if c else [])
    out += ['mười'] if b == 1 else [ONES[b], 'mươi']
    last = {0: [], 1: ['mốt' if b > 1 else 'một'], 4: ['tư' if b > 1 else 'bốn'], 5: ['lăm']}
    return out + last.get(c, [ONES[c]])


def vietnamese(n):
    """1997 -> một nghìn chín trăm chín mươi bảy."""
    if n == 0:
        return 'không'
    out = []
    for size, name in ((10**6, 'triệu'), (10**3, 'nghìn'), (1, '')):
        part, n = n // size, n % size
        if part:
            out += _three(part, bool(out)) + ([name] if name else [])
    return ' '.join(out)


def read_vietnamese(text):
    """Lời đưa cho giọng đọc."""
    text = re.sub(r'(?<=\d)\.(?=\d{3}\b)', '', text)
    for short, full in UNITS:
        text = re.sub(rf'(?<=\d) ?{short}(?!\w)', ' ' + full, text)
    text = re.sub(r'\bkg\b', 'ký', text)
    text = re.sub(r'(?i)\b(tháng) 4\b', r'\1 tư', text)
    return re.sub(r'\d+', lambda m: vietnamese(int(m[0])), text)


EN = ('zero one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen sixteen '
      'seventeen eighteen nineteen').split()
TENS = 'x x twenty thirty forty fifty sixty seventy eighty ninety'.split()
ORDINAL = {'one': 'first', 'two': 'second', 'three': 'third', 'five': 'fifth', 'eight': 'eighth', 'nine': 'ninth',
           'twelve': 'twelfth'}


def english(n):
    for size, name in ((10**6, 'million'), (10**3, 'thousand'), (100, 'hundred')):
        if n >= size:
            return f'{english(n // size)} {name}' + (f' {english(n % size)}' if n % size else '')
    return EN[n] if n < 20 else TENS[n // 10] + (f' {EN[n % 10]}' if n % 10 else '')


def _year(n):
    if 2000 <= n < 2010 or n % 100 == 0:
        return english(n)
    return f'{english(n // 100)} {english(n % 100)}'


def _ordinal(n):
    head, _, last = english(n).rpartition(' ')
    last = ORDINAL.get(last) or (last[:-1] + 'ieth' if last.endswith('y') else last + 'th')
    return f'{head} {last}'.strip()


def read_english(text):
    text = re.sub(r'(?<=\d),(?=\d{3}\b)', '#', text)  # 6,000 là số lượng, 1842 là năm
    text = re.sub(r'\b(\d+)(?:st|nd|rd|th)\b', lambda m: _ordinal(int(m[1])), text)
    text = re.sub(r'\b(1[0-9]{3})s\b', lambda m: re.sub('y$', 'ies', _year(int(m[1]))), text)
    text = re.sub(r'\b\d+(#\d{3})+\b', lambda m: english(int(m[0].replace('#', ''))), text)
    text = re.sub(r'\b(1[1-9]|20)\d\d\b', lambda m: _year(int(m[0])), text)
    return re.sub(r'\d+', lambda m: english(int(m[0])), text)


if __name__ == '__main__':
    for text, want in (
        ('năm 1997, 2009, 2025', 'năm một nghìn chín trăm chín mươi bảy, hai nghìn không trăm lẻ chín, hai nghìn không trăm hai mươi lăm'),
        ('khoảng 6.000 năm, 24 m, 21 cm, 1 km², tháng 4', 'khoảng sáu nghìn năm, hai mươi tư mét, hai mươi mốt xăng ti mét, một ki lô mét vuông, tháng tư'),
        ('15 và 14, 169, 105, 1820', 'mười lăm và mười bốn, một trăm sáu mươi chín, một trăm lẻ năm, một nghìn tám trăm hai mươi'),
    ):
        assert read_vietnamese(text) == want, read_vietnamese(text)
    for text, want in (
        ('In 1842, 2009 and 2025', 'In eighteen forty two, two thousand nine and twenty twenty five'),
        ('6,000 years, the 1830s, the 25th, the 17th, 2nd', 'six thousand years, the eighteen thirties, the twenty fifth, the seventeenth, second'),
        ('362 steps, 169 meters', 'three hundred sixty two steps, one hundred sixty nine meters'),
    ):
        assert read_english(text) == want, read_english(text)
    print('ok')

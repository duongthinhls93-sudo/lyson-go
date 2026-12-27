const _groups = {
  'a': 'àáảãạăằắẳẵặâầấẩẫậ',
  'e': 'èéẻẽẹêềếểễệ',
  'i': 'ìíỉĩị',
  'o': 'òóỏõọôồốổỗộơờớởỡợ',
  'u': 'ùúủũụưừứửữự',
  'y': 'ỳýỷỹỵ',
  'd': 'đ',
};

final Map<String, String> _map = {
  for (final e in _groups.entries)
    for (final c in e.value.split('')) c: e.key,
};

/// Bỏ dấu tiếng Việt và đổi sang chữ thường: "Hải Sản" → "hai san".
String foldVi(String s) =>
    s.toLowerCase().split('').map((c) => _map[c] ?? c).join();

/// Có chứa [query] không, bỏ qua dấu nếu người dùng gõ không dấu.
/// Gõ có dấu thì so đúng dấu, để "tỏi" không lẫn với "tôi".
bool matchesVi(String text, String query) {
  final q = query.toLowerCase().trim();
  if (q.isEmpty) return false;
  return foldVi(q) == q ? foldVi(text).contains(q) : text.toLowerCase().contains(q);
}

/// Mỗi dòng: chữ không dấu thanh, rồi huyền, sắc, hỏi, ngã, nặng.
const _toneRows = [
  'aàáảãạ', 'ăằắẳẵặ', 'âầấẩẫậ', 'eèéẻẽẹ', 'êềếểễệ', 'iìíỉĩị', //
  'oòóỏõọ', 'ôồốổỗộ', 'ơờớởỡợ', 'uùúủũụ', 'ưừứửữự', 'yỳýỷỹỵ',
];

/// Dấu gõ rời: năm dấu thanh theo thứ tự của [_toneRows], rồi dấu mũ, dấu trăng, dấu móc.
const _toneMarks = ['\u0300', '\u0301', '\u0309', '\u0303', '\u0323'];
const _shapeMarks = {'\u0302': {'a': 'â', 'e': 'ê', 'o': 'ô'}, '\u0306': {'a': 'ă'}, '\u031b': {'o': 'ơ', 'u': 'ư'}};

/// Đưa chữ Việt về một kiểu viết, chữ thường: ghép dấu gõ rời của vài loại máy, và
/// "hoà", "thuỷ" thành "hòa", "thủy".
String tidyVi(String s) {
  var t = s.toLowerCase().replaceAllMapped(RegExp('([a-zà-ỹ])([\u0300-\u0323]+)'), (m) {
    var letter = m[1]!, tone = 0;
    final row = _toneRows.where((r) => r.contains(letter)).firstOrNull;
    if (row != null) {
      tone = row.indexOf(letter);
      letter = row[0];
    }
    for (final mark in m[2]!.split('')) {
      letter = _shapeMarks[mark]?[letter] ?? letter;
      if (_toneMarks.contains(mark)) tone = _toneMarks.indexOf(mark) + 1;
    }
    return _toneRows.where((r) => r[0] == letter).firstOrNull?[tone] ?? letter;
  });
  t = t.replaceAllMapped(RegExp('(?<!q)(o[àáảãạèéẻẽẹ]|u[ỳýỷỹỵ])(?![a-zà-ỹđ])'), (m) {
    final row = _toneRows.firstWhere((r) => r.contains(m[1]![1]));
    return _toneRows.firstWhere((r) => r[0] == m[1]![0])[row.indexOf(m[1]![1])] + row[0];
  });
  return t;
}

/// Câu gồm các từ cách nhau một dấu cách, bỏ dấu câu, có dấu cách hai đầu.
String wordsOf(String s) =>
    ' ${s.toLowerCase().replaceAll(RegExp(r'[^0-9a-zà-ỹđ]+'), ' ').trim()} ';

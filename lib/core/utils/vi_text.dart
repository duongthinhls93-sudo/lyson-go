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

/// Câu gồm các từ cách nhau một dấu cách, bỏ dấu câu, có dấu cách hai đầu.
String wordsOf(String s) =>
    ' ${s.toLowerCase().replaceAll(RegExp(r'[^0-9a-zà-ỹđ]+'), ' ').trim()} ';

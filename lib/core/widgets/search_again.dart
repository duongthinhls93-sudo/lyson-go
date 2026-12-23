import 'package:flutter/material.dart';
import '../services/language.dart';
import '../services/search_keyword.dart';
import 'choice_pill.dart';

/// Gọi lại câu vừa tìm, sau khi kết quả cũ đã được xoá lúc mở một địa điểm.
class SearchAgain extends StatelessWidget {
  const SearchAgain({super.key});

  @override
  Widget build(BuildContext context) => SearchKeyword.last.isEmpty
      ? const SizedBox.shrink()
      : ChoicePill(
          label: say('Tìm lại "${SearchKeyword.last}"', 'Search "${SearchKeyword.last}" again'),
          selected: false,
          onTap: () => SearchKeyword.text.value = SearchKeyword.last,
        );
}

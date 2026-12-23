import 'package:flutter/material.dart';
import '../data/spots.dart';
import '../services/language.dart';
import '../theme/app_theme.dart';

/// Cho khách biết app hiểu câu tìm thế nào, và nơi nào bị thiếu vì chưa có giá.
class SearchNotes extends StatelessWidget {
  final SpotSearch search;
  const SearchNotes(this.search, {super.key});

  @override
  Widget build(BuildContext context) {
    final q = search.query;
    final lines = [
      if (q.detailed) say('Đang tìm: ${q.summary}', 'Looking for: ${q.summary}'),
      if (q.near != null && search.found.any((s) => search.metersOf(s) != null))
        say('Khoảng cách tính theo đường chim bay.', 'Distances are in a straight line.'),
      if (search.noPrice > 0)
        say('Còn ${search.noPrice} nơi chưa có giá trong app, bạn gọi hỏi thêm.',
            '${search.noPrice} more ${search.noPrice == 1 ? 'place has' : 'places have'} no price in the app yet. Call to ask.'),
    ];
    if (lines.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(lines.join('\n'), style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.textSecondary)),
    );
  }
}

/// Đầu mục cho các nơi chỉ khớp một phần.
String similarTitle() => say('Nơi khác, chưa khớp hết ý bạn tìm', 'Other places that only partly match');

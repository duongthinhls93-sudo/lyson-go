import '../../../core/services/language.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data/service_kinds.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/vi_text.dart';
import '../../booking/data/places.dart';
import '../../booking/data/sample_places.dart';
import '../../sights/data/sights.dart';
import '../../specialty/data/specialties.dart';
import '../../specialty/widgets/specialty_link.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/home_leading.dart';

List<Sight> searchSights(String q) =>
    sights.where((s) => matchesVi(s.searchText, q)).toList();

/// Khi khách chọn English thì tìm được bằng cả hai thứ tiếng.
String _english(String shown) => AppLanguage.english ? shown : '';

/// Tiếng Anh: đủ các từ là khớp, không cần đúng thứ tự ("Đảo Bé tour", "tour to Đảo Bé").
bool _matches(String text, String q) =>
    AppLanguage.english ? q.trim().split(RegExp(r'\s+')).every((w) => matchesVi(text, w)) : matchesVi(text, q);

/// Nơi khớp tên hoặc đặc điểm xếp trước, khớp trong phần mô tả xếp sau.
List<Place> searchPlaces(String q) {
  bool main(Place p) => _matches('${p.name} ${p.tags} ${_english(p.shownName)} ${_english(p.shownTags)}', q);
  final all = allPlaces.where((p) => main(p) || _matches('${p.name} ${p.tags} ${p.area} ${p.description} ${_english(p.shownName)} ${_english(p.shownTags)} ${_english(p.shownArea)} ${_english(p.shownDescription)}', q));
  return [...all.where(main), ...all.where((p) => !main(p))];
}

/// Từ khoá có chạm tới trang Đặc sản không.
bool matchesSpecialty(String q) =>
    q.trim().length > 1 && specialties.any((s) => matchesVi('đặc sản quà ${s.name} ${s.sub} ${_english('specialty gift ${tr(s.name)} ${tr(s.sub)}')}', q));

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  /// Gợi ý lúc chưa gõ gì. Câu nào cũng phải tìm ra kết quả.
  static List<String> get suggestions => AppLanguage.english
      ? const ['Chùa Hang', 'Homestay', 'Seafood', 'Đảo Bé tour', 'Motorbike', 'Garlic salad', 'Snorkeling']
      : const ['Chùa Hang', 'Homestay', 'Hải sản', 'Tour Đảo Bé', 'Xe máy', 'Gỏi tỏi', 'Lặn san hô'];

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  List<Place> _results = [];
  List<Sight> _sights = [];
  bool _specialty = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search(String query) {
    setState(() {
      _specialty = matchesSpecialty(query);
      _sights = searchSights(query);
      _results = searchPlaces(query);
    });
  }

  void _showCategory(String cat) {
    setState(() {
      _specialty = false;
      _sights = [];
      _results = allPlaces.where((p) => p.category == cat).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final extra = _specialty ? 1 : 0;
    return Scaffold(
      appBar: AppBar(
        leading: homeLeading(context),
        title: Text(say('Tìm kiếm', 'Search')),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _controller,
              autofocus: true,
              onChanged: _search,
              decoration: InputDecoration(
                hintText: say('Tìm điểm đến, quán ăn, homestay...', 'Find sights, food, homestays...'),
                prefixIcon: const Icon(LucideIcons.search),
                suffixIcon: _controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(LucideIcons.x),
                        onPressed: () {
                          _controller.clear();
                          _search('');
                        },
                      )
                    : null,
              ),
            ),
          ),
          if (_controller.text.isEmpty)
            Expanded(child: _buildSuggestions())
          else if (_results.isEmpty && _sights.isEmpty && !_specialty)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.searchX, size: 48, color: AppColors.muted),
                    const SizedBox(height: 10),
                    Text(say('Không tìm thấy kết quả',
                        'Nothing found'), style: TextStyle(fontSize: 15, color: AppColors.muted)),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: extra + _sights.length + _results.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) => i < extra
                    ? const Padding(padding: EdgeInsets.only(bottom: 10), child: SpecialtyLink())
                    : i - extra < _sights.length
                        ? _buildSightItem(_sights[i - extra])
                        : _buildResultItem(_results[i - extra - _sights.length]),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSuggestions() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(say('Tìm kiếm phổ biến',
              'Popular searches'), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.muted)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: SearchScreen.suggestions.map((s) => Pressable(
              onTap: () {
                _controller.text = s;
                _search(s);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(s, style: const TextStyle(fontSize: 13)),
              ),
            )).toList(),
          ),
          const SizedBox(height: 24),
          Text(say('Danh mục',
              'Categories'), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.muted)),
          const SizedBox(height: 10),
          _buildCategoryTile(ServiceKind.stay, say('cơ sở', 'places')),
          _buildCategoryTile(ServiceKind.eat, say('quán', 'places')),
          _buildCategoryTile(ServiceKind.bike, say('dịch vụ', 'services')),
          _buildCategoryTile(ServiceKind.tour, say('tour', 'tours')),
        ],
      ),
    );
  }

  Widget _buildCategoryTile(ServiceKind kind, String unit) {
    final count = allPlaces.where((p) => p.category == kind.name).length;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: AppColors.teal.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(kind.icon, size: 20, color: AppColors.teal),
      ),
      title: Text(kind.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      subtitle: Text('$count $unit', style: TextStyle(fontSize: 12, color: AppColors.muted)),
      trailing: Icon(LucideIcons.chevronRight, size: 18, color: AppColors.muted),
      onTap: () {
        _controller.text = kind.title;
        _showCategory(kind.name);
      },
    );
  }

  Widget _buildSightItem(Sight s) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 6),
      leading: Container(
        width: 56, height: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: AppColors.placeholder,
        ),
        clipBehavior: Clip.antiAlias,
        child: s.thumb == null
            ? const Icon(LucideIcons.mountain, color: AppColors.muted)
            : Image.asset(s.thumb!, fit: BoxFit.cover),
      ),
      title: Text(s.shownName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      subtitle: Text(
        say('Điểm đến · ${s.area}', 'Sight · ${s.shownArea}'),
        style: const TextStyle(fontSize: 12, color: AppColors.muted),
        overflow: TextOverflow.ellipsis,
      ),
      onTap: () => context.push('/sight/${s.id}'),
    );
  }

  Widget _buildResultItem(Place p) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 6),
      leading: Container(
        width: 56, height: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: AppColors.placeholder,
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          p.imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Icon(ServiceKind.of(p.category)?.icon ?? LucideIcons.mapPin, color: AppColors.muted),
        ),
      ),
      title: Text(p.shownName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      subtitle: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: AppColors.teal.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              ServiceKind.of(p.category)?.title ?? '',
              style: TextStyle(fontSize: 11, color: AppColors.teal, fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(p.shownArea, style: TextStyle(fontSize: 12, color: AppColors.muted), overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
      onTap: () => context.push('/place/${p.id}'),
    );
  }
}

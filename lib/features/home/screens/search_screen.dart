import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data/service_kinds.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/vi_text.dart';
import '../../booking/data/sample_places.dart';
import '../../sights/data/sights.dart';
import '../../specialty/data/specialties.dart';
import '../../specialty/widgets/specialty_link.dart';
import '../../../core/widgets/pressable.dart';

List<Sight> searchSights(String q) =>
    sights.where((s) => matchesVi('${s.name} ${s.sub}', q)).toList();

/// Nơi khớp tên hoặc đặc điểm xếp trước, khớp trong phần mô tả xếp sau.
List<Place> searchPlaces(String q) {
  bool main(Place p) => matchesVi('${p.name} ${p.tags}', q);
  final all = samplePlaces.where((p) => main(p) || matchesVi('${p.area} ${p.description}', q));
  return [...all.where(main), ...all.where((p) => !main(p))];
}

/// Từ khoá có chạm tới trang Đặc sản không.
bool matchesSpecialty(String q) =>
    q.trim().length > 1 && specialties.any((s) => matchesVi('đặc sản quà ${s.name} ${s.sub}', q));

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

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
      _results = samplePlaces.where((p) => p.category == cat).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final extra = _specialty ? 1 : 0;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tìm kiếm'),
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
                hintText: 'Tìm điểm đến, quán ăn, homestay...',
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
                    Text('Không tìm thấy kết quả', style: TextStyle(fontSize: 15, color: AppColors.muted)),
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
    final popular = ['Chùa Hang', 'Homestay', 'Hải sản', 'Tour Đảo Bé', 'Xe máy', 'Gỏi tỏi', 'Lặn san hô'];
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Tìm kiếm phổ biến', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.muted)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: popular.map((s) => Pressable(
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
          Text('Danh mục', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.muted)),
          const SizedBox(height: 10),
          _buildCategoryTile(ServiceKind.stay, 'cơ sở'),
          _buildCategoryTile(ServiceKind.eat, 'quán'),
          _buildCategoryTile(ServiceKind.bike, 'dịch vụ'),
          _buildCategoryTile(ServiceKind.tour, 'tour'),
        ],
      ),
    );
  }

  Widget _buildCategoryTile(ServiceKind kind, String unit) {
    final count = samplePlaces.where((p) => p.category == kind.name).length;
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
      title: Text(kind.label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      subtitle: Text('$count $unit', style: TextStyle(fontSize: 12, color: AppColors.muted)),
      trailing: Icon(LucideIcons.chevronRight, size: 18, color: AppColors.muted),
      onTap: () {
        _controller.text = kind.label;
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
      title: Text(s.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      subtitle: Text(
        'Điểm đến · ${s.area}',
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
      title: Text(p.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      subtitle: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: AppColors.teal.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              ServiceKind.of(p.category)?.label ?? '',
              style: TextStyle(fontSize: 11, color: AppColors.teal, fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(p.area, style: TextStyle(fontSize: 12, color: AppColors.muted), overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
      onTap: () => context.push('/place/${p.id}'),
    );
  }
}

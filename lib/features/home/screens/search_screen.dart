import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/vi_text.dart';
import '../../booking/data/sample_places.dart';
import '../../sights/data/sights.dart';
import '../../../core/widgets/pressable.dart';

List<Sight> searchSights(String q) =>
    sights.where((s) => matchesVi('${s.name} ${s.sub}', q)).toList();

/// Nơi khớp tên hoặc đặc điểm xếp trước, khớp trong phần mô tả xếp sau.
List<Place> searchPlaces(String q) {
  bool main(Place p) => matchesVi('${p.name} ${p.tags}', q);
  final all = samplePlaces.where((p) => main(p) || matchesVi('${p.area} ${p.description}', q));
  return [...all.where(main), ...all.where((p) => !main(p))];
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  List<Place> _results = [];
  List<Sight> _sights = [];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search(String query) {
    setState(() {
      _sights = searchSights(query);
      _results = searchPlaces(query);
    });
  }

  void _showCategory(String cat) {
    setState(() {
      _sights = [];
      _results = samplePlaces.where((p) => p.category == cat).toList();
    });
  }

  String _categoryLabel(String cat) {
    return switch (cat) {
      'stay' => 'Lưu trú',
      'eat' => 'Ăn uống',
      'tour' => 'Tour',
      'bike' => 'Xe máy',
      _ => cat,
    };
  }

  IconData _categoryIcon(String cat) {
    return switch (cat) {
      'stay' => Icons.hotel_outlined,
      'eat' => Icons.restaurant_outlined,
      'tour' => Icons.sailing_outlined,
      'bike' => Icons.two_wheeler_outlined,
      _ => Icons.place_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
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
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close),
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
          else if (_results.isEmpty && _sights.isEmpty)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.search_off, size: 48, color: AppColors.muted),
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
                itemCount: _sights.length + _results.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) => i < _sights.length
                    ? _buildSightItem(_sights[i])
                    : _buildResultItem(_results[i - _sights.length]),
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
          _buildCategoryTile('stay', 'Lưu trú', Icons.hotel_outlined, '${samplePlaces.where((p) => p.category == "stay").length} cơ sở'),
          _buildCategoryTile('eat', 'Ăn uống', Icons.restaurant_outlined, '${samplePlaces.where((p) => p.category == "eat").length} quán'),
          _buildCategoryTile('tour', 'Tour', Icons.sailing_outlined, '${samplePlaces.where((p) => p.category == "tour").length} tour'),
          _buildCategoryTile('bike', 'Xe máy', Icons.two_wheeler_outlined, '${samplePlaces.where((p) => p.category == "bike").length} dịch vụ'),
        ],
      ),
    );
  }

  Widget _buildCategoryTile(String cat, String label, IconData icon, String count) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: AppColors.teal.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: AppColors.teal),
      ),
      title: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      subtitle: Text(count, style: TextStyle(fontSize: 12, color: AppColors.muted)),
      trailing: Icon(Icons.chevron_right, size: 18, color: AppColors.muted),
      onTap: () {
        _controller.text = label;
        _showCategory(cat);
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
            ? const Icon(Icons.landscape_outlined, color: AppColors.muted)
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
          errorBuilder: (_, __, ___) => Icon(_categoryIcon(p.category), color: AppColors.muted),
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
              _categoryLabel(p.category),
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

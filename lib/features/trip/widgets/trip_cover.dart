import 'package:flutter/material.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pressable.dart';
import '../../sights/data/sights.dart';

/// Thẻ ảnh đầu tab Chuyến đi: nhãn tình trạng, tên chuyến và nút sửa.
/// Chưa có chuyến nào thì chính thẻ này là lời mời lập chuyến.
class TripCover extends StatelessWidget {
  final IconData icon;
  final String chip, title, text;

  /// Nút tròn góc dưới: hình và tên đọc cho người dùng trình đọc màn hình.
  final IconData actionIcon;
  final String action;
  final VoidCallback onAction;

  /// Bấm cả thẻ, không chỉ nút tròn.
  final bool wholeCard;
  const TripCover({
    super.key,
    required this.icon,
    required this.chip,
    required this.title,
    required this.text,
    required this.actionIcon,
    required this.action,
    required this.onAction,
    this.wholeCard = false,
  });

  /// Thuyền thúng trên mặt biển Hòn Mù Cu.
  static final _photo = sightById('sight_mucu')!.photos[1];

  @override
  Widget build(BuildContext context) {
    final round = Container(
      width: 44,
      height: 44,
      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
      child: Icon(actionIcon, size: 20, color: AppColors.passport),
    );
    final card = ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        children: [
          const Positioned.fill(child: ColoredBox(color: AppColors.passport)),
          Positioned.fill(
            child: Image.asset(
              _photo.asset,
              fit: BoxFit.cover,
              alignment: const Alignment(0, 0.6),
              excludeFromSemantics: true,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x59062C30), Color(0x40062C30), Color(0xD9062C30)],
                ),
              ),
            ),
          ),
          Container(
            constraints: const BoxConstraints(minHeight: 158),
            padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Khách để cỡ chữ rất to thì tên tác giả xuống dòng dưới, không tràn ra ngoài ảnh.
                OverflowBar(
                  alignment: MainAxisAlignment.spaceBetween,
                  overflowAlignment: OverflowBarAlignment.start,
                  spacing: 12,
                  overflowSpacing: 8,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: AppColors.creamChip, borderRadius: BorderRadius.circular(10)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icon, size: 15, color: AppColors.passport),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(chip,
                                style: const TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.passport)),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${say('Ảnh', 'Photo')}: ${_photo.author}\n${_photo.shownLicense}',
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 10, height: 1.35, color: Color(0xD9FFFFFF)),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: AppTheme.display(24, color: Colors.white)),
                          const SizedBox(height: 4),
                          Text(text, style: const TextStyle(fontSize: 13, height: 1.4, color: Colors.white)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    wholeCard ? round : Tooltip(message: action, child: Pressable(onTap: onAction, label: action, child: round)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return wholeCard ? Pressable(onTap: onAction, child: card) : card;
  }
}

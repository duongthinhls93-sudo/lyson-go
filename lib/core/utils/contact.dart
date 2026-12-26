import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/language.dart';
import '../theme/app_theme.dart';

String _digits(String phone) => phone.replaceAll(RegExp(r'[^0-9+]'), '');

/// "+84 912…" và "0912…" là một số.
String _local(String phone) => _digits(phone).replaceFirst(RegExp(r'^\+84'), '0');

/// Zalo mở theo số di động. Số bàn (02…) và tổng đài (1800, 1900) không có Zalo.
bool hasZalo(String phone) => RegExp(r'^0[35789]\d{8}$').hasMatch(_local(phone));

Future<void> callPhone(BuildContext context, String phone) =>
    _open(context, Uri(scheme: 'tel', path: _digits(phone)), say('Máy này không gọi được. Số cần gọi: $phone',
        'This device cannot make calls. The number is $phone'));

Future<void> openZalo(BuildContext context, String phone) => _open(
    context, Uri.parse('https://zalo.me/${_local(phone)}'), say('Mở Zalo: $phone', 'Open Zalo: $phone'),
    mode: LaunchMode.externalApplication);

/// Máy không mở được thì hiện số để khách tự gọi.
Future<void> _open(BuildContext context, Uri uri, String fallback, {LaunchMode mode = LaunchMode.platformDefault}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  // Mở thẳng, không hỏi canLaunchUrl trước: Android 11 trở lên trả lời "không" khi app chưa khai báo.
  final ok = await launchUrl(uri, mode: mode).catchError((_) => false);
  if (!ok) {
    messenger?.showSnackBar(SnackBar(content: Text(fallback), backgroundColor: AppColors.teal));
  }
}

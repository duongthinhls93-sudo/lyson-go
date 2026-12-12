import 'package:flutter/foundation.dart';

enum UserRole { guest, user, admin }

class AppUser {
  final String phone;
  final String name;
  final UserRole role;

  const AppUser({required this.phone, required this.name, required this.role});

  bool get isAdmin => role == UserRole.admin;
  bool get isUser => role == UserRole.user;

  String get initials {
    if (name.isEmpty) return '?';
    final parts = name.split(' ');
    if (parts.length >= 2) return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    return name[0].toUpperCase();
  }
}

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._();
  static AuthService get instance => _instance;
  AuthService._();

  static const adminPhones = ['0123456789'];

  AppUser? _user;
  AppUser? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isAdmin => _user?.isAdmin ?? false;
  bool get isGuest => _user == null;

  Future<bool> sendOtp(String phone) async {
    await Future.delayed(const Duration(seconds: 1));
    return true;
  }

  Future<bool> verifyOtp(String phone, String otp) async {
    await Future.delayed(const Duration(seconds: 1));
    if (otp.length != 4) return false;

    final role = adminPhones.contains(phone) ? UserRole.admin : UserRole.user;
    final name = role == UserRole.admin ? 'Quản trị viên' : 'Khách $phone';

    _user = AppUser(phone: phone, name: name, role: role);
    notifyListeners();
    return true;
  }

  void updateName(String name) {
    if (_user == null) return;
    _user = AppUser(phone: _user!.phone, name: name, role: _user!.role);
    notifyListeners();
  }

  void logout() {
    _user = null;
    notifyListeners();
  }
}

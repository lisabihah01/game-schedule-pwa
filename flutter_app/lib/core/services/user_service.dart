import 'package:shared_preferences/shared_preferences.dart';

class UserService {
  UserService._();
  static final UserService instance = UserService._();

  static const _keyDisplayName = 'display_name';
  static const _keyRole = 'user_role';
  static const _keyUserId = 'user_id';
  static const _keyOnboarded = 'onboarded';

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<void> _ensurePrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // ─── Onboarding ────────────────────────────────────────────────

  bool get isOnboarded => _prefs?.getBool(_keyOnboarded) ?? false;

  Future<void> completeOnboarding({
    required String displayName,
    required String role,
    required String userId,
  }) async {
    await _ensurePrefs();
    await _prefs!.setString(_keyDisplayName, displayName);
    await _prefs!.setString(_keyRole, role);
    await _prefs!.setString(_keyUserId, userId);
    await _prefs!.setBool(_keyOnboarded, true);
  }

  // ─── Getters ───────────────────────────────────────────────────

  String get displayName => _prefs?.getString(_keyDisplayName) ?? 'Pengguna';

  String get role => _prefs?.getString(_keyRole) ?? 'member';

  String get userId => _prefs?.getString(_keyUserId) ?? '';

  bool get isOwner => role == 'owner';

  bool get isMember => role == 'member';

  // ─── Update ────────────────────────────────────────────────────

  Future<void> updateDisplayName(String name) async {
    await _ensurePrefs();
    await _prefs!.setString(_keyDisplayName, name);
  }

  Future<void> updateRole(String role) async {
    await _ensurePrefs();
    await _prefs!.setString(_keyRole, role);
  }

  // ─── Clear ─────────────────────────────────────────────────────

  Future<void> clear() async {
    await _ensurePrefs();
    await _prefs!.clear();
  }
}

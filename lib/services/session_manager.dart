import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  static const String _keepSignedInKey = 'keep_signed_in';
  static const String _lastActiveMsKey = 'last_active_ms';
  static const String _cachedRoleKey = 'cached_user_role';
  static const Duration inactivityLimit = Duration(days: 7);

  final DateTime Function() _now;
  final Future<SharedPreferences> Function() _prefsProvider;

  SessionManager({
    DateTime Function()? now,
    Future<SharedPreferences> Function()? prefsProvider,
  })  : _now = now ?? DateTime.now,
        _prefsProvider = prefsProvider ?? SharedPreferences.getInstance;

  Future<void> saveSession({
    required bool keepSignedIn,
    String? role,
  }) async {
    final prefs = await _prefsProvider();
    await prefs.setBool(_keepSignedInKey, keepSignedIn);

    if (keepSignedIn) {
      await prefs.setInt(_lastActiveMsKey, _now().millisecondsSinceEpoch);
      if (role != null) {
        await prefs.setString(_cachedRoleKey, role);
      }
    } else {
      await prefs.remove(_lastActiveMsKey);
      await prefs.remove(_cachedRoleKey);
    }
  }

  Future<bool> isKeepSignedInEnabled() async {
    final prefs = await _prefsProvider();
    return prefs.getBool(_keepSignedInKey) ?? false;
  }

  Future<bool> isSessionValid() async {
    final prefs = await _prefsProvider();
    final keepSignedIn = prefs.getBool(_keepSignedInKey) ?? false;
    if (!keepSignedIn) return false;

    final lastActiveMs = prefs.getInt(_lastActiveMsKey);
    if (lastActiveMs == null) return false;

    final lastActive = DateTime.fromMillisecondsSinceEpoch(lastActiveMs);
    final elapsed = _now().difference(lastActive);
    return elapsed < inactivityLimit;
  }

  Future<bool> didExpireDueToInactivity() async {
    final prefs = await _prefsProvider();
    final keepSignedIn = prefs.getBool(_keepSignedInKey) ?? false;
    if (!keepSignedIn) return false;

    final lastActiveMs = prefs.getInt(_lastActiveMsKey);
    if (lastActiveMs == null) return false;

    final lastActive = DateTime.fromMillisecondsSinceEpoch(lastActiveMs);
    return _now().difference(lastActive) >= inactivityLimit;
  }

  Future<void> recordActivity() async {
    final prefs = await _prefsProvider();
    final keepSignedIn = prefs.getBool(_keepSignedInKey) ?? false;
    if (!keepSignedIn) return;

    await prefs.setInt(_lastActiveMsKey, _now().millisecondsSinceEpoch);
  }

  Future<String?> getCachedRole() async {
    final prefs = await _prefsProvider();
    return prefs.getString(_cachedRoleKey);
  }

  Future<void> clearSession() async {
    final prefs = await _prefsProvider();
    await prefs.remove(_keepSignedInKey);
    await prefs.remove(_lastActiveMsKey);
    await prefs.remove(_cachedRoleKey);
  }
}

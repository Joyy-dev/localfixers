import 'package:localfixers/core/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SessionLocalDatasource {
  static const Duration inactivityLimit = AppConstants.sessionInactivityLimit;

  final DateTime Function() _now;
  final Future<SharedPreferences> Function() _prefsProvider;

  SessionLocalDatasource({
    DateTime Function()? now,
    Future<SharedPreferences> Function()? prefsProvider,
  })  : _now = now ?? DateTime.now,
        _prefsProvider = prefsProvider ?? SharedPreferences.getInstance;

  Future<void> saveSession({
    required bool keepSignedIn,
    String? role,
  }) async {
    final prefs = await _prefsProvider();
    await prefs.setBool(AppConstants.keepSignedInKey, keepSignedIn);

    if (keepSignedIn) {
      await prefs.setInt(
        AppConstants.lastActiveMsKey,
        _now().millisecondsSinceEpoch,
      );
      if (role != null) {
        await prefs.setString(AppConstants.cachedRoleKey, role);
      }
    } else {
      await prefs.remove(AppConstants.lastActiveMsKey);
      await prefs.remove(AppConstants.cachedRoleKey);
    }
  }

  Future<bool> isKeepSignedInEnabled() async {
    final prefs = await _prefsProvider();
    return prefs.getBool(AppConstants.keepSignedInKey) ?? false;
  }

  Future<bool> isSessionValid() async {
    final prefs = await _prefsProvider();
    final keepSignedIn = prefs.getBool(AppConstants.keepSignedInKey) ?? false;
    if (!keepSignedIn) return false;

    final lastActiveMs = prefs.getInt(AppConstants.lastActiveMsKey);
    if (lastActiveMs == null) return false;

    final lastActive = DateTime.fromMillisecondsSinceEpoch(lastActiveMs);
    final elapsed = _now().difference(lastActive);
    return elapsed < inactivityLimit;
  }

  Future<bool> didExpireDueToInactivity() async {
    final prefs = await _prefsProvider();
    final keepSignedIn = prefs.getBool(AppConstants.keepSignedInKey) ?? false;
    if (!keepSignedIn) return false;

    final lastActiveMs = prefs.getInt(AppConstants.lastActiveMsKey);
    if (lastActiveMs == null) return false;

    final lastActive = DateTime.fromMillisecondsSinceEpoch(lastActiveMs);
    return _now().difference(lastActive) >= inactivityLimit;
  }

  Future<void> recordActivity() async {
    final prefs = await _prefsProvider();
    final keepSignedIn = prefs.getBool(AppConstants.keepSignedInKey) ?? false;
    if (!keepSignedIn) return;

    await prefs.setInt(
      AppConstants.lastActiveMsKey,
      _now().millisecondsSinceEpoch,
    );
  }

  Future<String?> getCachedRole() async {
    final prefs = await _prefsProvider();
    return prefs.getString(AppConstants.cachedRoleKey);
  }

  Future<void> clearSession() async {
    final prefs = await _prefsProvider();
    await prefs.remove(AppConstants.keepSignedInKey);
    await prefs.remove(AppConstants.lastActiveMsKey);
    await prefs.remove(AppConstants.cachedRoleKey);
  }
}

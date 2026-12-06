import 'package:shared_preferences/shared_preferences.dart';

/// Device-local marker. It contains no account identifier or child data and
/// is written only after the remote deletion succeeds.
abstract class AccountCleanupStore {
  Future<bool> isPending();

  Future<void> markPending();

  Future<void> clearPending();
}

class SharedPreferencesAccountCleanupStore implements AccountCleanupStore {
  const SharedPreferencesAccountCleanupStore();

  static const _key = 'deleted_account_cleanup_pending';

  @override
  Future<bool> isPending() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_key) ?? false;
  }

  @override
  Future<void> markPending() async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setBool(_key, true)) {
      throw StateError('Could not save pending account cleanup');
    }
  }

  @override
  Future<void> clearPending() async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.remove(_key)) {
      throw StateError('Could not clear pending account cleanup');
    }
  }
}

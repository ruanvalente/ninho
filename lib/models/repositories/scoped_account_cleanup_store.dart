import 'package:shared_preferences/shared_preferences.dart';

import 'account_cleanup_store.dart';

class ScopedAccountCleanupStore implements AccountCleanupStore {
  const ScopedAccountCleanupStore(this.accountId);

  static const _key = 'deleted_account_cleanup_scope_v1';
  final String accountId;

  static Future<String?> pendingAccountId() async =>
      _pendingId(await SharedPreferences.getInstance());

  static String? _pendingId(SharedPreferences preferences) {
    final id = preferences.getString(_key);
    if (id != null && id.isEmpty) {
      throw StateError('Invalid pending account cleanup');
    }
    return id;
  }

  @override
  Future<bool> isPending() async => await pendingAccountId() != null;

  @override
  Future<void> markPending() async {
    final preferences = await SharedPreferences.getInstance();
    _checkOwner(preferences);
    if (!await preferences.setString(_key, accountId)) {
      throw StateError('Could not save pending account cleanup');
    }
  }

  @override
  Future<void> clearPending() async {
    final preferences = await SharedPreferences.getInstance();
    _checkOwner(preferences);
    if (!await preferences.remove(_key)) {
      throw StateError('Could not clear pending account cleanup');
    }
  }

  void _checkOwner(SharedPreferences preferences) {
    final pending = _pendingId(preferences);
    if (pending != null && pending != accountId) {
      throw StateError('Another account has pending cleanup');
    }
  }
}

import 'dart:convert';

/// An immutable namespace, shared by the local data sources for one account.
class AccountStorageScope {
  const AccountStorageScope(this.accountId, {this.isCurrent});

  final String? accountId;
  final bool Function()? isCurrent;

  String key(String name) {
    final id = accountId;
    if (id == null || id.isEmpty || !(isCurrent?.call() ?? true)) {
      throw StateError('Account storage is not available');
    }
    return 'account.v1.${base64Url.encode(utf8.encode(id))}.$name';
  }
}

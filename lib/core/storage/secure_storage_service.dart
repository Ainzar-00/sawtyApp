import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final secureStorageServiceProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService(const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  ));
});

class SecureStorageService {
  final FlutterSecureStorage _storage;

  String? _cachedAccessToken;
  String? _cachedRefreshToken;
  String? _cachedUserId;
  String? _cachedUserRole;
  String? _cachedUserStatus;

  SecureStorageService(this._storage);

  static const String _accessTokenKey = 'sawty_access_token';
  static const String _refreshTokenKey = 'sawty_refresh_token';
  static const String _userIdKey = 'sawty_user_id';
  static const String _userRoleKey = 'sawty_user_role';
  static const String _userStatusKey = 'sawty_user_status';

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    _cachedAccessToken = accessToken;
    _cachedRefreshToken = refreshToken;
    await Future.wait([
      _storage.write(key: _accessTokenKey, value: accessToken),
      _storage.write(key: _refreshTokenKey, value: refreshToken),
    ]);
  }

  Future<String?> getAccessToken() async {
    if (_cachedAccessToken != null && _cachedAccessToken!.isNotEmpty) {
      return _cachedAccessToken;
    }
    _cachedAccessToken = await _storage.read(key: _accessTokenKey);
    return _cachedAccessToken;
  }

  Future<String?> getRefreshToken() async {
    if (_cachedRefreshToken != null && _cachedRefreshToken!.isNotEmpty) {
      return _cachedRefreshToken;
    }
    _cachedRefreshToken = await _storage.read(key: _refreshTokenKey);
    return _cachedRefreshToken;
  }

  Future<void> saveUserData({
    required String userId,
    required String role,
    required String status,
  }) async {
    _cachedUserId = userId;
    _cachedUserRole = role;
    _cachedUserStatus = status;
    await Future.wait([
      _storage.write(key: _userIdKey, value: userId),
      _storage.write(key: _userRoleKey, value: role),
      _storage.write(key: _userStatusKey, value: status),
    ]);
  }

  Future<String?> getUserId() async {
    if (_cachedUserId != null) return _cachedUserId;
    _cachedUserId = await _storage.read(key: _userIdKey);
    return _cachedUserId;
  }

  Future<String?> getUserRole() async {
    if (_cachedUserRole != null) return _cachedUserRole;
    _cachedUserRole = await _storage.read(key: _userRoleKey);
    return _cachedUserRole;
  }

  Future<String?> getUserStatus() async {
    if (_cachedUserStatus != null) return _cachedUserStatus;
    _cachedUserStatus = await _storage.read(key: _userStatusKey);
    return _cachedUserStatus;
  }

  Future<void> clearAll() async {
    _cachedAccessToken = null;
    _cachedRefreshToken = null;
    _cachedUserId = null;
    _cachedUserRole = null;
    _cachedUserStatus = null;
    await _storage.deleteAll();
  }
}

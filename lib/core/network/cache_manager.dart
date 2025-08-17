import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../error/exceptions.dart';

/// Abstract interface for cache operations.
///
/// This interface provides methods for storing and retrieving cached data,
/// supporting offline-first architecture by enabling data persistence.
abstract class CacheManager {
  /// Stores data in cache with the given [key].
  Future<void> cacheData(String key, Map<String, dynamic> data);

  /// Stores a list of data in cache with the given [key].
  Future<void> cacheListData(String key, List<Map<String, dynamic>> data);

  /// Retrieves cached data for the given [key].
  /// Throws [CacheException] if data is not found or corrupted.
  Future<Map<String, dynamic>> getCachedData(String key);

  /// Retrieves cached list data for the given [key].
  /// Throws [CacheException] if data is not found or corrupted.
  Future<List<Map<String, dynamic>>> getCachedListData(String key);

  /// Checks if data exists in cache for the given [key].
  Future<bool> hasCachedData(String key);

  /// Removes cached data for the given [key].
  Future<void> removeCachedData(String key);

  /// Clears all cached data.
  Future<void> clearCache();

  /// Stores simple string value in cache.
  Future<void> cacheString(String key, String value);

  /// Retrieves cached string value.
  /// Throws [CacheException] if value is not found.
  Future<String> getCachedString(String key);

  /// Stores timestamp for cache expiration management.
  Future<void> setCacheTimestamp(String key);

  /// Checks if cached data is expired based on [maxAgeInHours].
  Future<bool> isCacheExpired(String key, int maxAgeInHours);
}

/// Implementation of [CacheManager] using SharedPreferences.
///
/// This class provides persistent local storage for cached data, enabling
/// offline-first functionality by storing API responses and user data locally.
@LazySingleton(as: CacheManager)
class CacheManagerImpl implements CacheManager {
  /// SharedPreferences instance for persistent storage.
  final SharedPreferences _prefs;

  /// Prefix for cache keys to avoid conflicts.
  static const String _cachePrefix = 'cache_';

  /// Prefix for timestamp keys.
  static const String _timestampPrefix = 'timestamp_';

  /// Creates a [CacheManagerImpl] with the provided [SharedPreferences] instance.
  CacheManagerImpl(this._prefs);

  @override
  Future<void> cacheData(String key, Map<String, dynamic> data) async {
    try {
      final String encodedData = json.encode(data);
      final bool success = await _prefs.setString(
        _getCacheKey(key),
        encodedData,
      );
      if (!success) {
        throw const CacheException(message: 'Failed to cache data');
      }
      await setCacheTimestamp(key);
    } catch (e) {
      if (e is CacheException) rethrow;
      throw CacheException(message: 'Failed to cache data: ${e.toString()}');
    }
  }

  @override
  Future<void> cacheListData(
    String key,
    List<Map<String, dynamic>> data,
  ) async {
    try {
      final String encodedData = json.encode(data);
      final bool success = await _prefs.setString(
        _getCacheKey(key),
        encodedData,
      );
      if (!success) {
        throw const CacheException(message: 'Failed to cache list data');
      }
      await setCacheTimestamp(key);
    } catch (e) {
      if (e is CacheException) rethrow;
      throw CacheException(
        message: 'Failed to cache list data: ${e.toString()}',
      );
    }
  }

  @override
  Future<Map<String, dynamic>> getCachedData(String key) async {
    try {
      final String? cachedData = _prefs.getString(_getCacheKey(key));
      if (cachedData == null) {
        throw const CacheException(message: 'No cached data found');
      }

      final dynamic decodedData = json.decode(cachedData);
      if (decodedData is! Map<String, dynamic>) {
        throw const CacheException(message: 'Invalid cached data format');
      }

      return decodedData;
    } catch (e) {
      if (e is CacheException) rethrow;
      throw CacheException(
        message: 'Failed to retrieve cached data: ${e.toString()}',
      );
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getCachedListData(String key) async {
    try {
      final String? cachedData = _prefs.getString(_getCacheKey(key));
      if (cachedData == null) {
        throw const CacheException(message: 'No cached list data found');
      }

      final dynamic decodedData = json.decode(cachedData);
      if (decodedData is! List) {
        throw const CacheException(message: 'Invalid cached list data format');
      }

      return List<Map<String, dynamic>>.from(
        decodedData.map(
          (dynamic item) => Map<String, dynamic>.from(item as Map),
        ),
      );
    } catch (e) {
      if (e is CacheException) rethrow;
      throw CacheException(
        message: 'Failed to retrieve cached list data: ${e.toString()}',
      );
    }
  }

  @override
  Future<bool> hasCachedData(String key) async {
    return _prefs.containsKey(_getCacheKey(key));
  }

  @override
  Future<void> removeCachedData(String key) async {
    await _prefs.remove(_getCacheKey(key));
    await _prefs.remove(_getTimestampKey(key));
  }

  @override
  Future<void> clearCache() async {
    final Set<String> keys = _prefs.getKeys();
    final List<String> cacheKeys = keys
        .where(
          (String key) =>
              key.startsWith(_cachePrefix) || key.startsWith(_timestampPrefix),
        )
        .toList();

    for (final String key in cacheKeys) {
      await _prefs.remove(key);
    }
  }

  @override
  Future<void> cacheString(String key, String value) async {
    try {
      final bool success = await _prefs.setString(_getCacheKey(key), value);
      if (!success) {
        throw const CacheException(message: 'Failed to cache string');
      }
      await setCacheTimestamp(key);
    } catch (e) {
      if (e is CacheException) rethrow;
      throw CacheException(message: 'Failed to cache string: ${e.toString()}');
    }
  }

  @override
  Future<String> getCachedString(String key) async {
    try {
      final String? cachedString = _prefs.getString(_getCacheKey(key));
      if (cachedString == null) {
        throw const CacheException(message: 'No cached string found');
      }
      return cachedString;
    } catch (e) {
      if (e is CacheException) rethrow;
      throw CacheException(
        message: 'Failed to retrieve cached string: ${e.toString()}',
      );
    }
  }

  @override
  Future<void> setCacheTimestamp(String key) async {
    final int timestamp = DateTime.now().millisecondsSinceEpoch;
    await _prefs.setInt(_getTimestampKey(key), timestamp);
  }

  @override
  Future<bool> isCacheExpired(String key, int maxAgeInHours) async {
    final int? timestamp = _prefs.getInt(_getTimestampKey(key));
    if (timestamp == null) return true;

    final DateTime cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final DateTime expiryTime = cacheTime.add(Duration(hours: maxAgeInHours));

    return DateTime.now().isAfter(expiryTime);
  }

  /// Generates cache key with prefix.
  String _getCacheKey(String key) => '$_cachePrefix$key';

  /// Generates timestamp key with prefix.
  String _getTimestampKey(String key) => '$_timestampPrefix$key';
}

import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants.dart';

/// 收藏服务：负责收藏数据的持久化存储和加载
class FavoritesService {
  static const String _keyColorFavorites = 'color_favorites';
  static const String _keyFavorites = 'favorites';
  static const String _keyIptvUrl = 'iptv_url';

  /// 加载收藏数据
  Future<Map<String, dynamic>> loadFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final colorFavorites = prefs.getStringList(_keyColorFavorites)
              ?.map((e) => int.parse(e))
              .toList() ?? [0, 0, 0, 0];
      final favorites = prefs.getStringList(_keyFavorites)
              ?.map((e) => int.parse(e))
              .toSet() ?? {};
      return {
        'colorFavorites': colorFavorites,
        'favorites': favorites.toList(),
      };
    } catch (e) {
      return {
        'colorFavorites': [0, 0, 0, 0],
        'favorites': [],
      };
    }
  }

  /// 保存彩色收藏按钮的频道映射
  Future<void> saveColorFavorites(List<int> colorFavorites) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _keyColorFavorites,
        colorFavorites.map((e) => e.toString()).toList(),
      );
    } catch (e) {
      // 忽略保存失败
    }
  }

  /// 保存收藏频道集合
  Future<void> saveFavorites(Set<int> favorites) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _keyFavorites,
        favorites.map((e) => e.toString()).toList(),
      );
    } catch (e) {
      // 忽略保存失败
    }
  }

  /// 保存所有收藏数据
  Future<void> saveAll({
    required List<int> colorFavorites,
    required Set<int> favorites,
  }) async {
    await Future.wait([
      saveColorFavorites(colorFavorites),
      saveFavorites(favorites),
    ]);
  }

  /// 保存自定义 IPTV 源地址
  Future<void> saveIptvUrl(String url) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyIptvUrl, url);
    } catch (e) {
      // 忽略保存失败
    }
  }

  /// 获取自定义 IPTV 源地址
  Future<String?> getIptvUrl() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_keyIptvUrl);
    } catch (e) {
      return null;
    }
  }

  /// 恢复默认 IPTV 源地址
  Future<void> resetIptvUrl() async {
    await saveIptvUrl(AppConstants.iptvUrl);
  }
}

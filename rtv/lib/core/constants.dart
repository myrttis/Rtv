import 'package:flutter/material.dart';

/// 应用常量定义
class AppConstants {
  // IPTV 源地址 - GitHub 直接 M3U 文件链接
  static const String iptvUrl =
      'https://raw.githubusercontent.com/imDazui/Tvlist-awesome-m3u-m3u8/master/m3u/%E5%9B%BD%E5%86%85%E7%94%B5%E8%A7%86%E5%8F%B0202509.m3u';

  // 收藏按钮颜色调色板
  static const List<Color> colorPalette = [
    Color(0xFFE74C3C), // 红色
    Color(0xFF2ECC71), // 绿色
    Color(0xFFF1C40F), // 黄色
    Color(0xFF3498DB), // 蓝色
  ];

  // 动画时长
  static const Duration pressAnimationDuration = Duration(milliseconds: 80);

  // 按钮尺寸
  static const double defaultButtonSize = 70.0;
  static const double powerButtonSize = 85.0;
  static const double favoriteButtonWidth = 60.0;
  static const double favoriteButtonHeight = 18.0;
  static const double smallFavButtonSize = 55.0;

  // 状态栏固定位置：电视屏幕下方20px
  static const double statusBarOffsetFromTv = 20.0;
}
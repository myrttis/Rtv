import 'package:flutter/material.dart';

/// 玻璃拟态装饰工具类
/// 统一了所有玻璃效果的样式定义
class GlassDecoration {
  /// 创建基础玻璃卡片装饰
  static BoxDecoration create({
    BorderRadius? borderRadius,
    Border? border,
    List<BoxShadow>? shadows,
  }) {
    return BoxDecoration(
      borderRadius: borderRadius ?? BorderRadius.zero,
      border: border,
      color: Colors.white.withOpacity(0.08),
      boxShadow: shadows ?? [
        BoxShadow(
          color: Colors.white.withOpacity(0.08),
          blurRadius: 20,
          spreadRadius: 1,
        ),
        BoxShadow(
          color: Colors.black.withOpacity(0.3),
          blurRadius: 10,
          offset: const Offset(0, 5),
        ),
      ],
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withOpacity(0.12),
          Colors.white.withOpacity(0.04),
        ],
      ),
    );
  }

  /// 创建按钮装饰
  static BoxDecoration createButton({
    bool isPressed = false,
    Color? color,
  }) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(15),
      color: (color ?? Colors.white).withOpacity(isPressed ? 0.25 : 0.15),
      border: Border.all(
        color: Colors.white.withOpacity(0.2),
        width: 1,
      ),
      boxShadow: [
        BoxShadow(
          color: (color ?? Colors.white).withOpacity(0.1),
          blurRadius: 8,
          spreadRadius: 0,
          offset: const Offset(0, 3),
        ),
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          blurRadius: 3,
          offset: const Offset(0, -1),
        ),
      ],
    );
  }

  /// 创建圆形按钮装饰
  static BoxDecoration createRoundButton({
    bool isPressed = false,
    Color? color,
    Color? borderColor,
    double borderRadius = 8.0,
  }) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(borderRadius),
      color: (color ?? Colors.white).withOpacity(isPressed ? 0.18 : 0.12),
      border: Border.all(
        color: borderColor ?? Colors.white.withOpacity(0.15),
        width: 1.5,
      ),
      boxShadow: [
        BoxShadow(
          color: (color ?? Colors.white).withOpacity(0.15),
          blurRadius: 12,
          spreadRadius: isPressed ? 0 : 2,
          offset: const Offset(0, 3),
        ),
        BoxShadow(
          color: Colors.black.withOpacity(0.08),
          blurRadius: 4,
          offset: const Offset(0, -1),
        ),
      ],
    );
  }

  /// 创建垂直按钮装饰（CH+/VOL+）
  static BoxDecoration createVerticalButton({
    bool isPressed = false,
  }) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      color: Colors.white.withOpacity(isPressed ? 0.2 : 0.12),
      border: Border.all(
        color: Colors.white.withOpacity(0.15),
        width: 1,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.white.withOpacity(0.08),
          blurRadius: 5,
          spreadRadius: 0,
          offset: const Offset(0, 2),
        ),
        BoxShadow(
          color: Colors.black.withOpacity(0.08),
          blurRadius: 2,
          offset: const Offset(0, -1),
        ),
      ],
    );
  }

  /// 创建玻璃卡片容器
  static Widget wrap({
    required Widget child,
    double? width,
    BorderRadius? borderRadius,
    Border? border,
  }) {
    return Container(
      width: width,
      decoration: create(
        borderRadius: borderRadius ?? BorderRadius.circular(20),
        border: border ?? Border.all(color: Colors.white.withOpacity(0.15), width: 1),
      ),
      child: child,
    );
  }
}

/// 玻璃卡片组件
class GlassCard extends StatelessWidget {
  final Widget child;
  final double? width;
  final BorderRadius? borderRadius;

  const GlassCard({
    Key? key,
    required this.child,
    this.width,
    this.borderRadius,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GlassDecoration.wrap(
      child: child,
      width: width,
      borderRadius: borderRadius,
    );
  }
}
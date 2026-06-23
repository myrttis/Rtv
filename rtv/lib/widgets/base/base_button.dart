import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants.dart';
import 'glass_decoration.dart';

/// 通用扁平按钮基类
/// 消除了 FlatButton、FlatVerticalButton、FlatPowerButton、SmallFavButton 的重复代码
abstract class BaseFlatButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final double size;
  final Color? color;
  final IconData? icon;
  final double iconScale;

  const BaseFlatButton({
    super.key,
    this.onPressed,
    required this.size,
    this.color,
    this.icon,
    this.iconScale = 0.45,
  });

  @override
  State<BaseFlatButton> createState() => _BaseFlatButtonState();
}

class _BaseFlatButtonState extends State<BaseFlatButton> {
  bool _isPressed = false;

  void _handlePressDown() {
    if (widget.onPressed != null) {
      setState(() => _isPressed = true);
    }
  }

  void _handlePressUp() {
    if (_isPressed) {
      setState(() => _isPressed = false);
      HapticFeedback.lightImpact();
      widget.onPressed?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanDown: (_) => _handlePressDown(),
      onPanEnd: (_) => _handlePressUp(),
      onPanCancel: () => _handlePressUp(),
      child: AnimatedContainer(
        duration: AppConstants.pressAnimationDuration,
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: Colors.white.withOpacity(0.15),
          border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
        ),
        child: Center(
          child: widget.icon != null
              ? Icon(
                  widget.icon,
                  size: widget.size * widget.iconScale,
                  color: Colors.white,
                )
              : const SizedBox.shrink(),
        ),
      ),
    );
  }
}

/// 圆形按钮（用于电源按钮等）
/// 独立实现，复用GlassDecoration统一样式
class RoundButton extends StatefulWidget {
  final double size;
  final Color? color;
  final Color? borderColor;
  final IconData? icon;
  final VoidCallback? onPressed;
  final double borderRadius;
  final double iconScale;
  final Color? iconColor;

  const RoundButton({
    super.key,
    required this.size,
    this.color,
    this.borderColor,
    this.icon,
    this.onPressed,
    this.borderRadius = 20.0,
    this.iconScale = 0.45,
    this.iconColor,
  });

  @override
  State<RoundButton> createState() => _RoundButtonState();
}

class _RoundButtonState extends State<RoundButton> {
  bool _isPressed = false;

  void _handlePressDown() {
    if (widget.onPressed != null) {
      setState(() => _isPressed = true);
    }
  }

  void _handlePressUp() {
    if (_isPressed) {
      setState(() => _isPressed = false);
      HapticFeedback.lightImpact();
      widget.onPressed?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanDown: (_) => _handlePressDown(),
      onPanEnd: (_) => _handlePressUp(),
      onPanCancel: () => _handlePressUp(),
      child: AnimatedContainer(
        duration: AppConstants.pressAnimationDuration,
        width: widget.size,
        height: widget.size,
        decoration: GlassDecoration.createRoundButton(
          isPressed: _isPressed,
          color: widget.color,
          borderColor: widget.borderColor,
          borderRadius: widget.borderRadius,
        ),
        child: Center(
          child: widget.icon != null
              ? Icon(
                  widget.icon,
                  size: widget.size * widget.iconScale,
                  color: widget.iconColor ?? Colors.white,
                )
              : const SizedBox.shrink(),
        ),
      ),
    );
  }
}

/// 垂直按钮（用于 CH+/VOL+ 上下按钮）
class VerticalButton extends BaseFlatButton {
  final double widthRatio;

  const VerticalButton({
    super.key,
    super.onPressed,
    required super.size,
    required super.icon,
    this.widthRatio = 0.45,
  });

  @override
  State<BaseFlatButton> createState() => _VerticalButtonState();
}

class _VerticalButtonState extends State<VerticalButton> {
  bool _isPressed = false;

  void _handlePressDown() {
    if (widget.onPressed != null) {
      setState(() => _isPressed = true);
    }
  }

  void _handlePressUp() {
    if (_isPressed) {
      setState(() => _isPressed = false);
      HapticFeedback.lightImpact();
      widget.onPressed?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanDown: (_) => _handlePressDown(),
      onPanEnd: (_) => _handlePressUp(),
      onPanCancel: () => _handlePressUp(),
      child: AnimatedContainer(
        duration: AppConstants.pressAnimationDuration,
        width: widget.size * widget.widthRatio,
        height: widget.size,
        decoration: GlassDecoration.createVerticalButton(isPressed: _isPressed),
        child: Center(
          child: Icon(
            widget.icon!,
            size: widget.size * 0.4,
            color: Colors.white.withOpacity(0.7),
          ),
        ),
      ),
    );
  }
}

/// 彩色收藏按钮（长条形）
class ColorFavoriteButton extends StatefulWidget {
  final bool isPowerOn;
  final Color color;
  final double width;
  final double height;
  final bool hasFavorite;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const ColorFavoriteButton({
    super.key,
    this.isPowerOn = false,
    required this.color,
    required this.width,
    required this.height,
    required this.hasFavorite,
    this.onTap,
    this.onLongPress,
  });

  @override
  State<ColorFavoriteButton> createState() => _ColorFavoriteButtonState();
}

class _ColorFavoriteButtonState extends State<ColorFavoriteButton> {
  bool _isPressed = false;

  void _handleTapDown(TapDownDetails _) {
    if (!widget.isPowerOn) return;
    setState(() => _isPressed = true);
  }

  void _handleTapUp(TapUpDetails _) {
    if (!widget.isPowerOn) return;
    if (_isPressed) {
      setState(() => _isPressed = false);
      HapticFeedback.lightImpact();
      widget.onTap?.call();
    }
  }

  void _handleTapCancel() {
    if (_isPressed) {
      setState(() => _isPressed = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      onLongPress: () {
        if (!widget.isPowerOn) return;
        HapticFeedback.lightImpact();
        widget.onLongPress?.call();
      },
      child: Opacity(
        opacity: widget.isPowerOn ? 1.0 : 0.35,
        child: AnimatedContainer(
          duration: AppConstants.pressAnimationDuration,
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: widget.color.withOpacity(_isPressed ? 1.0 : 0.8),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: widget.hasFavorite
                  ? Colors.white.withOpacity(_isPressed ? 0.8 : 0.5)
                  : Colors.transparent,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(_isPressed ? 0.6 : 0.3),
                blurRadius: 8,
                spreadRadius: _isPressed ? 0 : 1,
                offset: Offset(0, _isPressed ? 1 : 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 小型收藏按钮（用于收藏弹窗）
class SmallFavButton extends BaseFlatButton {
  final String? label;

  const SmallFavButton({
    super.key,
    super.onPressed,
    required super.icon,
    this.label,
    required super.size,
    super.color,
  });

  @override
  State<BaseFlatButton> createState() => _SmallFavButtonState();
}

class _SmallFavButtonState extends State<SmallFavButton> {
  bool _isPressed = false;

  void _handlePressDown() {
    if (widget.onPressed != null) {
      setState(() => _isPressed = true);
    }
  }

  void _handlePressUp() {
    if (_isPressed) {
      setState(() => _isPressed = false);
      HapticFeedback.lightImpact();
      widget.onPressed?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanDown: (_) => _handlePressDown(),
      onPanEnd: (_) => _handlePressUp(),
      onPanCancel: () => _handlePressUp(),
      child: AnimatedContainer(
        duration: AppConstants.pressAnimationDuration,
        width: widget.size,
        height: widget.size,
        decoration: GlassDecoration.createButton(
          isPressed: _isPressed,
          color: widget.color,
        ),
        child: Center(
          child: widget.label != null
              ? Text(
                  widget.label!,
                  style: TextStyle(
                    color: (widget.color ?? Colors.white).withOpacity(0.8),
                    fontSize: widget.size * 0.15,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                )
              : Icon(
                  widget.icon,
                  size: widget.size * 0.4,
                  color: (widget.color ?? Colors.white).withOpacity(0.8),
                ),
        ),
      ),
    );
  }
}
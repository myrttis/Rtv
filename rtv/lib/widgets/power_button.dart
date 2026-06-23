import 'package:flutter/material.dart';
import 'base/base.dart';

/// 电源按钮模块
class PowerButton extends StatelessWidget {
  final bool isPowerOn;
  final VoidCallback onPressed;
  final double size;

  const PowerButton({
    Key? key,
    required this.isPowerOn,
    required this.onPressed,
    this.size = 85.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return RoundButton(
      size: size,
      icon: Icons.power_settings_new,
      onPressed: onPressed,
      iconColor: Colors.white,
      borderRadius: size / 2,
    );
  }
}
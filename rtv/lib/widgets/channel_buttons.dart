import 'package:flutter/material.dart';
import 'base/base.dart';
import '../../core/constants.dart';

/// 频道控制按钮模块
/// 包含 CH+ 和 CH- 按钮
class ChannelButtons extends StatelessWidget {
  final bool isPowerOn;
  final Function(int delta) onChannelChange;
  final double buttonSize;
  final double spacing;

  const ChannelButtons({
    Key? key,
    required this.isPowerOn,
    required this.onChannelChange,
    this.buttonSize = AppConstants.defaultButtonSize,
    this.spacing = 45.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.15),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'CH+',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(width: 8),
              VerticalButton(
                icon: Icons.keyboard_arrow_up,
                onPressed: isPowerOn ? () => onChannelChange(1) : null,
                size: buttonSize,
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'CH-',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(width: 8),
              VerticalButton(
                icon: Icons.keyboard_arrow_down,
                onPressed: isPowerOn ? () => onChannelChange(-1) : null,
                size: buttonSize,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
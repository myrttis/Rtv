import 'package:flutter/material.dart';
import 'base/base.dart';
import '../../core/constants.dart';

/// 音量控制按钮模块
/// 包含 VOL+ 和 VOL- 按钮
class VolumeButtons extends StatelessWidget {
  final bool isPowerOn;
  final Function(int delta) onVolumeChange;
  final double buttonSize;

  const VolumeButtons({
    Key? key,
    required this.isPowerOn,
    required this.onVolumeChange,
    this.buttonSize = AppConstants.defaultButtonSize,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              VerticalButton(
                icon: Icons.keyboard_arrow_up,
                onPressed: isPowerOn ? () => onVolumeChange(5) : null,
                size: buttonSize,
              ),
              const SizedBox(width: 8),
              const Text(
                'VOL+',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              VerticalButton(
                icon: Icons.keyboard_arrow_down,
                onPressed: isPowerOn ? () => onVolumeChange(-5) : null,
                size: buttonSize,
              ),
              const SizedBox(width: 8),
              const Text(
                'VOL-',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
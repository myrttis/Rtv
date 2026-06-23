import 'package:flutter/material.dart';
import '../models/channel.dart';

/// 状态栏组件
/// 显示当前频道信息和电源状态
/// 支持响应式：宽度根据屏幕尺寸自动调整
class StatusBar extends StatelessWidget {
  final bool isPowerOn;
  final bool isVideoInitialized;
  final bool isChannelLoading;
  final bool channelLoadFailed;
  final int currentChannel;
  final List<Channel> channels;
  final int volume;
  final bool showVolume;
  final Color? customColor;
  final double? maxWidth;

  const StatusBar({
    Key? key,
    required this.isPowerOn,
    this.isVideoInitialized = false,
    this.isChannelLoading = false,
    this.channelLoadFailed = false,
    required this.currentChannel,
    required this.channels,
    this.volume = 50,
    this.showVolume = false,
    this.customColor,
    this.maxWidth,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    // 响应式宽度：小屏170，中屏190，大屏210（增加10px）
    final baseWidth = screenWidth < 400 ? 170.0 : screenWidth < 600 ? 190.0 : 210.0;
    final effectiveWidth = maxWidth != null 
        ? (baseWidth > maxWidth! ? maxWidth! : baseWidth) 
        : baseWidth;
    
    return Container(
      width: effectiveWidth,
      padding: EdgeInsets.symmetric(
        horizontal: effectiveWidth < 160 ? 12 : 16,
        vertical: effectiveWidth < 160 ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(effectiveWidth < 160 ? 6 : 8),
        border: Border.all(
          color: Colors.white.withOpacity(0.15),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 信号指示灯
          Container(
            width: effectiveWidth < 160 ? 8 : 10,
            height: effectiveWidth < 160 ? 8 : 10,
            decoration: BoxDecoration(
              color: _indicatorColor(),
              borderRadius: BorderRadius.circular(effectiveWidth < 160 ? 4 : 5),
              boxShadow: [
                BoxShadow(
                  color: _indicatorColor().withOpacity(0.6),
                  blurRadius: effectiveWidth < 160 ? 4 : 6,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
          // 频道信息
          Expanded(
            child: Center(
              child: Text(
                isPowerOn && channels.isNotEmpty && currentChannel > 0
                    ? 'CH $currentChannel: ${_getChannelName()}'
                    : '待机',
                style: TextStyle(
                  color: customColor ?? Colors.white.withOpacity(0.9),
                  fontSize: effectiveWidth < 160 ? 11 : 13,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          if (isPowerOn && volume == 0)
            Icon(
              Icons.volume_mute,
              size: effectiveWidth < 160 ? 10 : 12,
              color: Colors.red.withOpacity(0.8),
            ),
          if (isPowerOn && showVolume && volume > 0)
            Text(
              '$volume%',
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: effectiveWidth < 160 ? 10 : 11,
              ),
            ),
        ],
      ),
    );
  }

  Color _indicatorColor() {
    if (!isPowerOn) return Colors.red;
    if (channelLoadFailed) return Colors.yellow;
    if (isChannelLoading) return Colors.yellow;
    if (isVideoInitialized) return Colors.green;
    return Colors.yellow;
  }

  String _getChannelName() {
    if (currentChannel < 1 || currentChannel > channels.length) {
      return 'Loading...';
    }
    return channels[currentChannel - 1].name;
  }
}
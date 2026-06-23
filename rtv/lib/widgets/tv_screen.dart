import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'tv_stand.dart';
import 'status_bar.dart';
import '../models/channel.dart';

/// 电视边框渐变绘制器
class TvBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Colors.white.withOpacity(0.18),
        Colors.white.withOpacity(0.10),
        Colors.white.withOpacity(0.06),
      ],
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final paint = Paint()
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..shader = shader;

    final rect = Rect.fromLTWH(1.75, 1.75, size.width - 3.5, size.height - 3.5);
    canvas.drawRect(rect, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 电视屏幕 + 状态栏 组合组件
/// 状态栏固定在电视屏幕下方20px处
class TvScreenWithStatusBar extends StatelessWidget {
  final bool isPowerOn;
  final bool isVideoInitialized;
  final bool isChannelLoading;
  final bool channelLoadFailed;
  final VideoPlayerController? videoController;
  final int currentChannel;
  final List<Channel> channels;
  final int volume;
  final bool showVolume;
  final GlobalKey? tvFrameKey;
  final bool landscape;
  const TvScreenWithStatusBar({
    Key? key,
    required this.isPowerOn,
    required this.isVideoInitialized,
    this.isChannelLoading = false,
    this.channelLoadFailed = false,
    this.videoController,
    required this.currentChannel,
    required this.channels,
    this.volume = 50,
    this.showVolume = false,
    this.tvFrameKey,
    this.landscape = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = MediaQuery.of(context).size.width;
        final maxWidth = landscape ? screenWidth : (screenWidth > 600 ? 700.0 : screenWidth - 80);
        final topMargin = landscape ? 0.0 : (screenWidth < 400 ? 60.0 : (screenWidth < 600 ? 80.0 : 100.0));

        return landscape
            ? Padding(
                padding: const EdgeInsets.all(29),
                child: Container(
                  key: tvFrameKey,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.5),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: CustomPaint(
                    painter: TvBorderPainter(),
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: Stack(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.grey[900]!.withOpacity(0.8),
                                  Colors.black,
                                ],
                              ),
                            ),
                          ),
                          if (isPowerOn && isVideoInitialized && videoController != null)
                            Positioned.fill(
                              child: RepaintBoundary(
                                child: VideoPlayer(videoController!),
                              ),
                            ),
                          if (isPowerOn && isChannelLoading)
                            const Positioned.fill(
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: Colors.white70,
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                          if (isPowerOn && channelLoadFailed)
                            Positioned.fill(
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.signal_wifi_off, size: 40, color: Colors.white.withOpacity(0.4)),
                                    const SizedBox(height: 12),
                                    Text('当前频道暂无信息', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 14)),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
            : Center(
          child: Column(
            children: [
              // 电视框架
              Container(
                key: tvFrameKey,
                margin: EdgeInsets.only(top: topMargin),
                constraints: BoxConstraints(maxWidth: maxWidth),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.zero,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: CustomPaint(
                  painter: TvBorderPainter(),
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.grey[900]!.withOpacity(0.8),
                                Colors.black,
                              ],
                            ),
                          ),
                        ),
                        // 视频播放区域
                        if (isPowerOn && isVideoInitialized && videoController != null)
                          Positioned.fill(
                            child: RepaintBoundary(
                              child: VideoPlayer(videoController!),
                            ),
                          ),
                        // 纯音频频道提示
                        if (isPowerOn && isVideoInitialized && videoController != null &&
                            videoController!.value.size == Size.zero)
                          Positioned.fill(
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.music_note,
                                    size: 40,
                                    color: Colors.white.withOpacity(0.4),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '音频频道',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.4),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        // 频道加载中动画
                        if (isPowerOn && isChannelLoading)
                          const Positioned.fill(
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Colors.white70,
                                strokeWidth: 2,
                              ),
                            ),
                          ),
                        // 频道无信号提示
                        if (isPowerOn && channelLoadFailed)
                          Positioned.fill(
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.signal_wifi_off,
                                    size: 40,
                                    color: Colors.white.withOpacity(0.4),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    '当前频道暂无信息',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.5),
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
              // 电视支架（独立组件，位于电视框架下方）
              TvStand(tvWidth: maxWidth),
              // 状态栏：固定在电视屏幕下方20px处
              SizedBox(height: 20),
              StatusBar(
                isPowerOn: isPowerOn,
                isVideoInitialized: isVideoInitialized,
                isChannelLoading: isChannelLoading,
                channelLoadFailed: channelLoadFailed,
                currentChannel: currentChannel,
                channels: channels,
                volume: volume,
                showVolume: showVolume,
              ),
            ],
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'dart:async';

import '../core/constants.dart';
import '../models/channel.dart';
import '../services/iptv_service.dart';
import '../services/favorites_service.dart';
import '../widgets/widgets.dart';

/// 遥控器主页面
class RemoteControlPage extends StatefulWidget {
  const RemoteControlPage({super.key});

  @override
  State<RemoteControlPage> createState() => _RemoteControlPageState();
}

class _RemoteControlPageState extends State<RemoteControlPage> with WidgetsBindingObserver {
  final GlobalKey _tvFrameKey = GlobalKey();
  static const _pipChannel = MethodChannel('com.example.rtv/pip');

  // 电源状态
  bool _isPowerOn = false;

  // 频道相关
  int _currentChannel = 1;
  List<Channel> _channels = [];
  bool _isLoading = true;
  String? _loadError;

  // 音量
  int _volume = 50;
  bool _showVolume = false;
  Timer? _volumeTimer;

  // 收藏（从持久化存储加载）
  Set<int> _favorites = {};
  List<int> _colorFavorites = [0, 0, 0, 0];
  bool _showFavorites = false;

  // 频道列表弹窗
  bool _showChannelList = false;

  // 设置
  bool _showSettings = false;
  String _customIptvUrl = AppConstants.iptvUrl;

  // 视频播放器
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;
  bool _isChannelLoading = false;
  bool _channelLoadFailed = false;
  Timer? _channelLoadTimer;

  // 服务
  IptvService _iptvService = IptvService();
  final FavoritesService _favoritesService = FavoritesService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadSettings();
    _loadFavorites();
    _loadChannels();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _channelLoadTimer?.cancel();
    _videoController?.dispose();
    super.dispose();
  }

  /// 加载设置
  Future<void> _loadSettings() async {
    final customUrl = await _favoritesService.getIptvUrl();
    if (customUrl != null && mounted) {
      setState(() {
        _customIptvUrl = customUrl;
        _iptvService = IptvService(url: customUrl);
      });
    }
  }

  /// 加载持久化收藏数据
  Future<void> _loadFavorites() async {
    final data = await _favoritesService.loadFavorites();
    if (mounted) {
      setState(() {
        _colorFavorites = data['colorFavorites'] ?? [0, 0, 0, 0];
        _favorites = (data['favorites']?.toSet() ?? {}).cast<int>();
      });
    }
  }

  /// 保存收藏数据到持久化存储
  Future<void> _saveFavorites() async {
    await _favoritesService.saveAll(
      colorFavorites: _colorFavorites,
      favorites: _favorites,
    );
  }

  /// 更换 IPTV 源
  Future<void> _changeIptvUrl(String url) async {
    setState(() {
      _customIptvUrl = url;
      _iptvService = IptvService(url: url);
      _isLoading = true;
      _channels = [];
    });
    await _loadChannels();
  }

  Future<void> _loadChannels() async {
    debugPrint('_loadChannels started');
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    
    try {
      final channels = await _iptvService.loadChannels();
      debugPrint('_loadChannels completed: ${channels.length} channels');
      if (mounted) {
        setState(() {
          _channels = channels;
          _isLoading = false;
          _isChannelLoading = false;
          _channelLoadFailed = false;
        });
        if (channels.isNotEmpty) {
          _playChannel(0);
        }
      }
    } catch (e, stackTrace) {
      debugPrint('_loadChannels error: $e');
      debugPrint('Stack trace: $stackTrace');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _loadError = e.toString();
        });
      }
    }
  }

  void _playChannel(int index) {
    if (index >= _channels.length || index < 0) return;

    _videoController?.dispose();
    _channelLoadTimer?.cancel();
    _isVideoInitialized = false;
    _channelLoadFailed = false;

    final channel = _channels[index];
    debugPrint('Playing channel: ${channel.name}');
    debugPrint('URL: ${channel.url}');

    setState(() {
      _isChannelLoading = true;
      _currentChannel = index + 1;
    });

    _channelLoadTimer = Timer(const Duration(seconds: 15), () {
      if (mounted) {
        setState(() {
          _channelLoadFailed = true;
          _isChannelLoading = false;
        });
      }
    });

    _videoController = VideoPlayerController.networkUrl(
      Uri.parse(channel.url),
      videoPlayerOptions: VideoPlayerOptions(
        mixWithOthers: true,
        allowBackgroundPlayback: true,
      ),
    );

    _videoController!.initialize().then((_) {
      _channelLoadTimer?.cancel();
      if (!mounted) return;
      if (!_isPowerOn) {
        _videoController?.pause();
        _videoController?.dispose();
        _videoController = null;
        _isVideoInitialized = false;
        _isChannelLoading = false;
        return;
      }
      debugPrint('Video initialized: ${_videoController!.value}');
      _isVideoInitialized = true;
      _isChannelLoading = false;
      _channelLoadFailed = false;
      _videoController!.play();
      setState(() {});
    }).catchError((e) {
      _channelLoadTimer?.cancel();
      debugPrint('Video initialization error: $e');
      debugPrint('Channel URL: ${channel.url}');
      debugPrint('Channel name: ${channel.name}');
      if (mounted) {
        setState(() {
          _channelLoadFailed = true;
          _isChannelLoading = false;
        });
      }
    });
  }

  void _changeChannel(int delta) {
    if (_channels.isEmpty) return;
    int newIndex = _currentChannel - 1 + delta;
    if (newIndex < 0) newIndex = _channels.length - 1;
    if (newIndex >= _channels.length) newIndex = 0;

    setState(() {
      _isChannelLoading = true;
      _channelLoadFailed = false;
    });
    _playChannel(newIndex);
  }

  void _changeVolume(int delta) {
    _volumeTimer?.cancel();
    const MethodChannel('com.example.rtv/pip').invokeMethod('setVolume', {'delta': delta}).then((result) {
      if (result is Map) {
        final current = result['current'] as int;
        final max = result['max'] as int;
        if (mounted) {
          setState(() {
            _volume = max > 0 ? (current * 100 ~/ max) : 0;
            _showVolume = true;
          });
        }
      }
    });
    _volumeTimer = Timer(const Duration(seconds: 1), () {
      if (mounted) setState(() => _showVolume = false);
    });
  }

  void _togglePower() {
    if (!_isPowerOn) { WakelockPlus.enable(); } else { WakelockPlus.disable(); }
    setState(() {
      _isPowerOn = !_isPowerOn;
      if (_isPowerOn && _channels.isNotEmpty) {
        _isChannelLoading = false;
        _channelLoadFailed = false;
        _playChannel(_currentChannel - 1);
      } else {
        _channelLoadTimer?.cancel();
        _videoController?.pause();
        _videoController?.dispose();
        _videoController = null;
        _isVideoInitialized = false;
        _isChannelLoading = false;
        _channelLoadFailed = false;
      }
    });
  }

  void _handleFavoriteTap(int index) {
    WakelockPlus.enable();
    setState(() {
      _isPowerOn = true;
    });
    _playChannel(index);
  }

  Future<void> _handleFavoriteLongPress(int colorIndex) async {
    setState(() {
      _colorFavorites[colorIndex] = _currentChannel;
    });
    await _saveFavorites();
  }

  void _handleChannelSelect(int index) {
    setState(() {
      _isPowerOn = true;
    });
    _playChannel(index);
    if (mounted) setState(() => _showFavorites = false);
  }

  void _handleChannelListSelect(int index) {
    WakelockPlus.enable();
    setState(() => _isPowerOn = true);
    _playChannel(index);
    if (mounted) setState(() => _showChannelList = false);
  }

  /// 切换收藏状态（添加/移除收藏）
  void _toggleFavorite() {
    if (_currentChannel < 1) return;
    setState(() {
      if (_favorites.contains(_currentChannel)) {
        _favorites.remove(_currentChannel);
      } else {
        _favorites.add(_currentChannel);
      }
      _saveFavorites();
    });
  }

  void _enterPip() {
    if (_videoController != null && _isVideoInitialized) {
      _videoController!.play();
      setState(() {});
    }
    Future.delayed(const Duration(milliseconds: 100), () {
      _pipChannel.invokeMethod('enterPip');
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && _isPowerOn) {
      _enterPip();
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent || event is KeyRepeatEvent) {
      if (event.logicalKey == LogicalKeyboardKey.audioVolumeUp) {
        _changeVolume(5);
        return KeyEventResult.handled;
      }
      if (event.logicalKey == LogicalKeyboardKey.audioVolumeDown) {
        _changeVolume(-5);
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1a1a1a), Color(0xFF0a0a0a)],
          ),
        ),
        child: Stack(
          children: [
            // 顶部栏：横屏隐藏
            if (MediaQuery.of(context).orientation == Orientation.portrait)
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      RoundButton(
                        size: 44,
                        icon: Icons.menu,
                        onPressed: () => setState(() => _showChannelList = true),
                      ),
                      Text(
                        'Rtv',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white.withOpacity(0.9),
                          letterSpacing: 2,
                        ),
                      ),
                      RoundButton(
                        size: 44,
                        icon: Icons.settings,
                        onPressed: () => setState(() => _showSettings = true),
                      ),
                    ],
                  ),
                ),
              ),
            OrientationBuilder(
              builder: (context, orientation) {
                return orientation == Orientation.landscape
                    ? _buildLandscapeContent()
                    : _buildPortraitContent();
              },
            ),
            if (_showFavorites)
              FavoritesModal(
                channels: _channels,
                favorites: _favorites,
                onChannelSelect: _handleChannelSelect,
                onClose: () => setState(() => _showFavorites = false),
              ),
            if (_showChannelList)
              ChannelListModal(
                channels: _channels,
                currentChannelIndex: _currentChannel - 1,
                onChannelSelect: _handleChannelListSelect,
                onClose: () => setState(() => _showChannelList = false),
              ),
            if (_showSettings)
              SettingsDialog(
                currentIptvUrl: _customIptvUrl,
                onUrlChanged: _changeIptvUrl,
                onClose: () => setState(() => _showSettings = false),
              ),
          ],
        ),
      ),
    ),
  );
  }

  Widget _buildPortraitContent() {
    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 10),
          Expanded(
            child: Center(
              child: _isLoading
                  ? _buildLoadingWidget()
                  : (_channels.isEmpty ? _buildNoChannelsWidget() : TvScreenWithStatusBar(
                      isPowerOn: _isPowerOn,
                      isVideoInitialized: _isVideoInitialized,
                      isChannelLoading: _isChannelLoading,
                      channelLoadFailed: _channelLoadFailed,
                      videoController: _videoController,
                      currentChannel: _currentChannel,
                      channels: _channels,
                      volume: _volume,
                      showVolume: _showVolume,
                      tvFrameKey: _tvFrameKey,
                    )),
            ),
          ),
          _buildControlButtons(),
          const SizedBox(height: 0),
        ],
      ),
    );
  }

  Widget _buildLandscapeContent() {
    return _isLoading
        ? Center(child: _buildLoadingWidget())
        : (_channels.isEmpty
            ? Center(child: _buildNoChannelsWidget())
            : TvScreenWithStatusBar(
                isPowerOn: _isPowerOn,
                isVideoInitialized: _isVideoInitialized,
                isChannelLoading: _isChannelLoading,
                channelLoadFailed: _channelLoadFailed,
                videoController: _videoController,
                currentChannel: _currentChannel,
                channels: _channels,
                volume: _volume,
                showVolume: _showVolume,
                tvFrameKey: _tvFrameKey,
                landscape: true,
              ));
  }

  Widget _buildLoadingWidget() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircularProgressIndicator(color: Colors.white),
        const SizedBox(height: 20),
        Text(
          '加载中...',
          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildNoChannelsWidget() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.tv,
          size: 80,
          color: Colors.white.withOpacity(0.3),
        ),
        const SizedBox(height: 20),
        Text(
          _loadError != null ? '加载失败' : '无频道',
          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 18),
        ),
        if (_loadError != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              _loadError!,
              style: TextStyle(color: Colors.red.withOpacity(0.8), fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: _loadChannels,
          child: const Text('重试'),
        ),
      ],
    );
  }

  Widget _buildControlButtons() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = MediaQuery.of(context).size.width;
        // 响应式间距计算：限制最大间距，避免大屏overflow
        final isSmallScreen = screenWidth < 400;
        final horizontalPadding = isSmallScreen ? 20.0 : 30.0;
        final buttonSpacing = isSmallScreen ? 20.0 : 30.0;
        final buttonSize = isSmallScreen ? 55.0 : 62.5;
        
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 彩色收藏按钮
                ColorFavoriteButtons(
                  isPowerOn: _isPowerOn,
                  colorFavorites: _colorFavorites,
                  channels: _channels,
                  onFavoriteTap: _handleFavoriteTap,
                  onFavoriteLongPress: _handleFavoriteLongPress,
                ),
                SizedBox(height: isSmallScreen ? 10 : 15),
                // 控制按钮
                Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: isSmallScreen ? 20.0 : 30.0,
                    ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // 频道控制
                      ChannelButtons(
                        isPowerOn: _isPowerOn,
                        onChannelChange: _changeChannel,
                        buttonSize: buttonSize,
                        spacing: buttonSpacing,
                      ),
                      SizedBox(width: buttonSpacing),
                      // 电源按钮
                      PowerButton(
                        isPowerOn: _isPowerOn,
                        onPressed: _togglePower,
                        size: buttonSize + 10,
                      ),
                      SizedBox(width: buttonSpacing),
                      // 音量控制
                      VolumeButtons(
                        isPowerOn: _isPowerOn,
                        onVolumeChange: _changeVolume,
                        buttonSize: buttonSize,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
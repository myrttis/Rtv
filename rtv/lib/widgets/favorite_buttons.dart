import 'package:flutter/material.dart';
import '../models/channel.dart';
import 'base/base.dart';
import '../../core/constants.dart';

/// 彩色收藏快捷按钮行
class ColorFavoriteButtons extends StatelessWidget {
  final bool isPowerOn;
  final List<int> colorFavorites;
  final List<Channel> channels;
  final Function(int index) onFavoriteTap;
  final Function(int index) onFavoriteLongPress;

  const ColorFavoriteButtons({
    Key? key,
    this.isPowerOn = false,
    required this.colorFavorites,
    required this.channels,
    required this.onFavoriteTap,
    required this.onFavoriteLongPress,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 固定布局：四个收藏按钮固定宽度，不随屏幕尺寸变化
    const buttonSpacing = 6.0;
    const buttonWidth = 60.0;
    const totalWidth = buttonWidth * 4 + buttonSpacing * 3; // 固定总宽度
    
    return Center(
      child: SizedBox(
        width: totalWidth,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(4, (index) {
            final color = AppConstants.colorPalette[index];
            final hasFavorite = colorFavorites[index] > 0;
            return ColorFavoriteButton(
              isPowerOn: isPowerOn,
              color: color,
              width: AppConstants.favoriteButtonWidth,
              height: AppConstants.favoriteButtonHeight,
              hasFavorite: hasFavorite,
              onTap: () {
                if (!isPowerOn) return;
                if (hasFavorite && channels.isNotEmpty) {
                  final targetIdx = colorFavorites[index] - 1;
                  if (targetIdx >= 0 && targetIdx < channels.length) {
                    onFavoriteTap(targetIdx);
                  }
                }
              },
              onLongPress: () {
                if (!isPowerOn) return;
                if (channels.isNotEmpty) {
                  onFavoriteLongPress(index);
                }
              },
            );
          }),
        ),
      ),
    );
  }
}

/// 收藏弹窗
class FavoritesModal extends StatelessWidget {
  final List<Channel> channels;
  final Set<int> favorites;
  final Function(int index) onChannelSelect;
  final VoidCallback onClose;

  const FavoritesModal({
    Key? key,
    required this.channels,
    required this.favorites,
    required this.onChannelSelect,
    required this.onClose,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final favoriteChannels = channels
        .asMap()
        .entries
        .where((entry) => favorites.contains(entry.key + 1))
        .map((entry) => entry.value)
        .toList();

    if (favoriteChannels.isEmpty) {
      return _buildEmptyState();
    }

    return Stack(
      children: [
        ModalBarrier(
          color: Colors.black.withOpacity(0.6),
          dismissible: true,
          onDismiss: onClose,
        ),
        Center(
          child: LayoutBuilder(
            builder: (context, constraints) {
              // 响应式宽度：最大350，但根据可用空间调整
              final modalWidth = constraints.maxWidth > 0 
                  ? (constraints.maxWidth < 350 ? constraints.maxWidth * 0.9 : 350.0)
                  : 350.0;
              
              return GlassCard(
                width: modalWidth,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '收藏频道',
                            style: TextStyle(
                              fontSize: modalWidth < 300 ? 20 : 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.white),
                            onPressed: onClose,
                            iconSize: modalWidth < 300 ? 20 : 24,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: favoriteChannels.map((channel) {
                          final index = channels.indexOf(channel);
                          return SmallFavButton(
                            icon: Icons.bookmark,
                            onPressed: () {
                              onChannelSelect(index);
                              if (Navigator.of(context).canPop()) {
                                Navigator.of(context).pop();
                              }
                            },
                            label: channel.name.length > 12
                                ? channel.name.substring(0, 12) + '...'
                                : channel.name,
                            size: AppConstants.smallFavButtonSize,
                            color: const Color(0xFF3498DB),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Stack(
      children: [
        ModalBarrier(
          color: Colors.black.withOpacity(0.6),
          dismissible: true,
          onDismiss: onClose,
        ),
        Center(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final modalWidth = constraints.maxWidth > 0 
                  ? (constraints.maxWidth < 350 ? constraints.maxWidth * 0.9 : 350.0)
                  : 350.0;
              
              return GlassCard(
                width: modalWidth,
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.bookmark_border,
                        size: modalWidth < 300 ? 50 : 60,
                        color: Colors.white.withOpacity(0.3),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        '暂无收藏',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.6),
                          fontSize: modalWidth < 300 ? 16 : 18,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '点击频道旁的书签图标添加收藏',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.4),
                          fontSize: modalWidth < 300 ? 12 : 13,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
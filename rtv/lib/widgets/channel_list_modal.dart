import 'package:flutter/material.dart';
import '../models/channel.dart';

/// 频道列表弹窗组件
class ChannelListModal extends StatefulWidget {
  final List<Channel> channels;
  final int currentChannelIndex;
  final Function(int index) onChannelSelect;
  final VoidCallback onClose;

  const ChannelListModal({
    super.key,
    required this.channels,
    required this.currentChannelIndex,
    required this.onChannelSelect,
    required this.onClose,
  });

  @override
  State<ChannelListModal> createState() => _ChannelListModalState();
}

class _ChannelListModalState extends State<ChannelListModal> {
  final ScrollController _scrollController = ScrollController();
  String _searchQuery = '';

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  List<Channel> get _filteredChannels {
    if (_searchQuery.isEmpty) {
      return widget.channels;
    }
    return widget.channels
        .where((c) => c.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    // 限制最大宽度，避免大屏overflow
    final modalWidth = screenWidth < 600 ? screenWidth * 0.8 : 380.0;
    final modalHeight = screenHeight * 0.75;

    return Stack(
      children: [
        ModalBarrier(
          color: Colors.black.withOpacity(0.7),
          dismissible: true,
          onDismiss: widget.onClose,
        ),
        Align(
          alignment: Alignment.center,
          child: Container(
            width: modalWidth.clamp(280.0, 380.0),
            constraints: BoxConstraints(maxHeight: modalHeight),
            decoration: BoxDecoration(
              color: const Color(0xFF1a1a1a),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withOpacity(0.15),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                // 标题栏
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.tv, color: Colors.white.withOpacity(0.8), size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '频道列表',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        '${widget.channels.length} 个频道',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 12),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: widget.onClose,
                      ),
                    ],
                  ),
                ),
                // 搜索框
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: '搜索频道...',
                      hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
                      prefixIcon: Icon(Icons.search, color: Colors.white.withOpacity(0.5)),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.05),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Colors.white),
                      ),
                    ),
                    style: const TextStyle(color: Colors.white),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                  ),
                ),
                // 频道列表
                Expanded(
                  child: _filteredChannels.isEmpty
                      ? Center(
                          child: Text(
                            _searchQuery.isEmpty
                                ? '暂无频道'
                                : '未找到匹配的频道',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.4),
                              fontSize: 14,
                            ),
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: _filteredChannels.length,
                          itemBuilder: (context, index) {
                            final channel = _filteredChannels[index];
                            final isSelected = channel.index == widget.currentChannelIndex;
                            return _buildChannelItem(channel, isSelected);
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChannelItem(Channel channel, bool isSelected) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: isSelected
            ? const Color(0xFF2196F3)
            : Colors.white.withOpacity(0.1),
        child: Text(
          '${channel.index + 1}',
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white.withOpacity(0.6),
            fontSize: 12,
          ),
        ),
      ),
      title: Text(
        channel.name,
        style: TextStyle(
          color: isSelected ? const Color(0xFF2196F3) : Colors.white,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        channel.url.length > 50 ? '${channel.url.substring(0, 50)}...' : channel.url,
        style: TextStyle(
          color: Colors.white.withOpacity(0.4),
          fontSize: 11,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: isSelected
          ? Icon(Icons.check, color: const Color(0xFF2196F3), size: 20)
          : null,
      onTap: () {
        widget.onChannelSelect(channel.index);
      },
      selected: isSelected,
      selectedTileColor: Colors.white.withOpacity(0.08),
      tileColor: Colors.transparent,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    );
  }
}
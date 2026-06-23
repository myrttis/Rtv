/// 频道数据模型
class Channel {
  final String name;
  final String url;
  final int index;

  const Channel({
    required this.name,
    required this.url,
    required this.index,
  });

  factory Channel.fromMap(Map<String, String> map, int index) {
    return Channel(
      name: map['name'] ?? '未知频道',
      url: map['url'] ?? '',
      index: index,
    );
  }

  Map<String, String> toMap() {
    return {'name': name, 'url': url};
  }

  @override
  String toString() => 'Channel(name: $name, url: $url, index: $index)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Channel && runtimeType == other.runtimeType && index == other.index;

  @override
  int get hashCode => index.hashCode;
}
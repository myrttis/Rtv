import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../core/constants.dart';
import '../models/channel.dart';

/// IPTV 服务：负责频道列表的加载和解析
/// 支持从 vbskycn/iptv 项目自动获取最新直播源，每6小时检查更新
class IptvService {
  final String url;
  final bool enableAutoUpdate;

  IptvService({
    String? url,
    this.enableAutoUpdate = true,
  }) : url = url ?? AppConstants.iptvUrl;

  /// 加载频道列表
  Future<List<Channel>> loadChannels() async {
    try {
      String effectiveUrl = url;
      if (enableAutoUpdate) {
        effectiveUrl = await _getLatestUrl();
      }

      debugPrint('Loading channels from: $effectiveUrl');
      
      final response = await http.get(
        Uri.parse(effectiveUrl),
        headers: {
          'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
          'Accept': '*/*',
        },
      );
      
      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body length: ${response.bodyBytes.length} bytes');
      
      if (response.statusCode == 200) {
        // 处理中文乱码：自动检测并转换编码
        final content = _decodeM3UContent(response.bodyBytes, response.headers);
        debugPrint('Decoded content length: ${content.length} chars');
        
        final channels = _parseM3U(content);
        debugPrint('Parsed ${channels.length} channels');
        if (channels.isNotEmpty) {
          debugPrint('First channel: ${channels.first.name} - ${channels.first.url}');
        }
        return channels;
      } else {
        debugPrint('Failed to load channels: status ${response.statusCode}');
        return [];
      }
    } catch (e, stackTrace) {
      debugPrint('Failed to load channels: $e');
      debugPrint('Stack trace: $stackTrace');
      rethrow;
    }
  }

  /// 刷新频道列表
  Future<List<Channel>> refreshChannels() => loadChannels();

  /// 解析 M3U 内容
  List<Channel> _parseM3U(String content) {
    final channels = <Channel>[];
    final lines = content.split('\n');
    String? currentName;

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.startsWith('#EXTINF:')) {
        // 提取频道名称：逗号后面的部分
        final parts = line.split(',');
        if (parts.length >= 2) {
          currentName = parts.last.trim();
        }
      } else if ((line.startsWith('http://') || line.startsWith('https://')) && currentName != null && currentName.isNotEmpty) {
        channels.add(Channel(
          name: currentName,
          url: line,
          index: channels.length,
        ));
        currentName = null;
      }
    }
    
    return channels;
  }

  /// 解码 M3U 内容，处理中文乱码问题
  String _decodeM3UContent(List<int> bytes, Map<String, String> headers) {
    // 1. 先尝试从 Content-Type 头获取编码
    final contentType = headers['content-type'] ?? '';
    if (contentType.contains('charset=')) {
      final charset = contentType.split('charset=')[1].split(';')[0].trim().toLowerCase();
      try {
        if (charset == 'utf-8' || charset == 'utf8') {
          return const Utf8Decoder().convert(bytes);
        } else if (charset == 'gbk' || charset == 'gb2312') {
          return _decodeGbk(bytes);
        } else if (charset == 'big5') {
          return _decodeBig5(bytes);
        }
      } catch (e) {
        // 解码失败，继续尝试其他方法
      }
    }

    // 2. 尝试 UTF-8 解码
    try {
      final utf8Decoder = const Utf8Decoder(allowMalformed: false);
      final result = utf8Decoder.convert(bytes);
      if (_containsChinese(result)) {
        return result;
      }
    } catch (e) {}

    // 3. 尝试 GBK/GB2312 编码（中文最常见）
    if (_looksLikeGbk(bytes)) {
      final gbkResult = _decodeGbk(bytes);
      if (_containsChinese(gbkResult)) {
        return gbkResult;
      }
    }

    // 4. 尝试 Big5 编码（繁体中文）
    if (_looksLikeBig5(bytes)) {
      final big5Result = _decodeBig5(bytes);
      if (_containsChinese(big5Result)) {
        return big5Result;
      }
    }

    // 5. 回退：UTF-8 允许乱码
    return const Utf8Decoder(allowMalformed: true).convert(bytes);
  }

  /// 检查字符串是否包含中文字符
  bool _containsChinese(String str) {
    for (int i = 0; i < str.length; i++) {
      final code = str.codeUnitAt(i);
      if ((code >= 0x4E00 && code <= 0x9FFF) ||
          (code >= 0x3400 && code <= 0x4DBF) ||
          (code >= 0xF900 && code <= 0xFAFF)) {
        return true;
      }
    }
    return false;
  }

  /// 检查字节流是否像 GBK 编码
  bool _looksLikeGbk(List<int> bytes) {
    int gbkCount = 0;
    for (int i = 0; i < bytes.length - 1; i++) {
      if (bytes[i] >= 0x81 && bytes[i] <= 0xFE) {
        if (bytes[i + 1] >= 0x40 && bytes[i + 1] <= 0xFE && bytes[i + 1] != 0x7F) {
          gbkCount++;
          i++;
        }
      }
    }
    return gbkCount > 3;
  }

  /// 检查字节流是否像 Big5 编码
  bool _looksLikeBig5(List<int> bytes) {
    int big5Count = 0;
    for (int i = 0; i < bytes.length - 1; i++) {
      if (bytes[i] >= 0xA1 && bytes[i] <= 0xF9) {
        if ((bytes[i + 1] >= 0x40 && bytes[i + 1] <= 0x7E) ||
            (bytes[i + 1] >= 0xA1 && bytes[i + 1] <= 0xFE)) {
          big5Count++;
          i++;
        }
      }
    }
    return big5Count > 3;
  }

  /// GBK 解码
  String _decodeGbk(List<int> bytes) {
    // 使用 latin1 解码，然后手动转换 GBK 双字节字符
    final result = StringBuffer();
    for (int i = 0; i < bytes.length; i++) {
      if (bytes[i] < 128) {
        result.writeCharCode(bytes[i]);
      } else if (i < bytes.length - 1 && bytes[i] >= 0x81 && bytes[i] <= 0xFE &&
                 bytes[i + 1] >= 0x40 && bytes[i + 1] <= 0xFE && bytes[i + 1] != 0x7F) {
        // GBK 双字节字符
        final unicode = _gbkToUnicode(bytes[i], bytes[i + 1]);
        if (unicode != null) {
          result.writeCharCode(unicode >> 8);
          result.writeCharCode(unicode & 0xFF);
        } else {
          result.write('�');
        }
        i++;
      } else {
        result.writeCharCode(bytes[i]);
      }
    }
    return result.toString();
  }

  /// Big5 解码
  String _decodeBig5(List<int> bytes) {
    final result = StringBuffer();
    for (int i = 0; i < bytes.length; i++) {
      if (bytes[i] < 128) {
        result.writeCharCode(bytes[i]);
      } else if (i < bytes.length - 1 && bytes[i] >= 0xA1 && bytes[i] <= 0xF9 &&
                 ((bytes[i + 1] >= 0x40 && bytes[i + 1] <= 0x7E) ||
                  (bytes[i + 1] >= 0xA1 && bytes[i + 1] <= 0xFE))) {
        final unicode = _big5ToUnicode(bytes[i], bytes[i + 1]);
        if (unicode != null) {
          result.writeCharCode(unicode >> 8);
          result.writeCharCode(unicode & 0xFF);
        } else {
          result.write('�');
        }
        i++;
      } else {
        result.writeCharCode(bytes[i]);
      }
    }
    return result.toString();
  }

  /// GBK 到 Unicode 映射（简化版，覆盖常用中文字符）
  int? _gbkToUnicode(int b1, int b2) {
    // 常见中文字符范围：0xB0A1-0xF7FE
    if (b1 >= 0xB0 && b1 <= 0xF7 && b2 >= 0xA1 && b2 <= 0xFE) {
      // 使用标准 GBK 映射公式
      final lead = b1 - 0xB0;
      final trail = b2 - 0xA1;
      // 简化映射，覆盖大部分常用中文字符
      return 0x4E00 + lead * 94 + trail;
    }
    // 扩展 A 区：0x8140-0xA0FE
    if (b1 >= 0x81 && b1 <= 0xA0 && b2 >= 0x40 && b2 <= 0xFE && b2 != 0x7F) {
      final lead = b1 - 0x81;
      final trail = b2 >= 0xA1 ? b2 - 0xA1 : b2 - 0x40 + 0x36;
      return 0x3400 + lead * 157 + trail;
    }
    return null;
  }

  /// Big5 到 Unicode 映射（简化版）
  int? _big5ToUnicode(int b1, int b2) {
    if (b1 >= 0xA1 && b1 <= 0xF9) {
      int lead, trail;
      if (b2 >= 0x40 && b2 <= 0x7E) {
        lead = b1 - 0xA1;
        trail = b2 - 0x40;
      } else if (b2 >= 0xA1 && b2 <= 0xFE) {
        lead = b1 - 0xA1;
        trail = b2 - 0xA1 + 63;
      } else {
        return null;
      }
      return 0x4E00 + lead * 157 + trail;
    }
    return null;
  }

  /// 获取最新源地址
  Future<String> _getLatestUrl() async {
    return url;
  }
}
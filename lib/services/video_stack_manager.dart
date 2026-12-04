import 'package:flutter/foundation.dart';

import 'package:PiliPlus/services/logger.dart';

/// 追踪当前栈内视频页面数量，用于判断播放器实例是否可被安全释放。
class VideoStackManager {
  static int _videoPageCount = 0;

  static void increment() {
    _videoPageCount++;
    _log('increment: count = $_videoPageCount');
  }

  static void decrement() {
    if (_videoPageCount > 0) {
      _videoPageCount--;
      _log('decrement: count = $_videoPageCount');
    }
  }

  static int getCount() => _videoPageCount;

  static bool isReturningToVideo() {
    final result = _videoPageCount > 1;
    if (result) {
      _log('isReturningToVideo check: true (count = $_videoPageCount)');
    }
    return result;
  }

  static void _log(String msg) {
    if (!kDebugMode) return;
    logger.i('[VideoStackManager] $msg');
  }

  static String _keyPart(Object? value) => value?.toString() ?? '';

  /// 生成视频上下文 key，用于换视频/换 P 时重置临时播放设置。
  static String? buildVideoContextKey({
    Object? videoType,
    Object? bvid,
    Object? cid,
    Object? epId,
    Object? seasonId,
  }) {
    if (bvid == null &&
        cid == null &&
        epId == null &&
        seasonId == null &&
        videoType == null) {
      return null;
    }
    return [
      _keyPart(videoType),
      _keyPart(bvid),
      _keyPart(cid),
      _keyPart(epId),
      _keyPart(seasonId),
    ].join('|');
  }

  static String? contextKeyFromArgs(Map? args) {
    if (args == null) {
      return null;
    }
    return buildVideoContextKey(
      videoType: args['videoType'],
      bvid: args['bvid'],
      cid: args['cid'],
      epId: args['epId'],
      seasonId: args['seasonId'],
    );
  }
}

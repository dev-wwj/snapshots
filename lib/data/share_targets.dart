import 'package:flutter/services.dart';

class ShareTarget {
  const ShareTarget({required this.id, required this.title, this.icon});

  final String id;
  final String title;
  final Uint8List? icon;
}

const shareChannel = MethodChannel('snapshots/share');

Future<List<ShareTarget>> loadShareTargets({
  String? imagePath,
  String text = '',
}) async {
  try {
    final raw = await shareChannel.invokeMethod<List<dynamic>>('list', {
      'paths': [?imagePath],
      'text': text,
    });
    final targets = <ShareTarget>[];
    for (final item in raw ?? const <dynamic>[]) {
      if (item is! Map) continue;
      final id = item['id'];
      final title = item['title'];
      if (id is! String || title is! String || title.trim().isEmpty) continue;
      final icon = item['icon'];
      targets.add(
        ShareTarget(
          id: id,
          title: title.trim(),
          icon: icon is Uint8List ? icon : null,
        ),
      );
    }
    targets.sort((a, b) {
      final rank = _rank(a).compareTo(_rank(b));
      if (rank != 0) return rank;
      return a.title.compareTo(b.title);
    });
    return targets;
  } on MissingPluginException {
    return const [];
  } on PlatformException {
    return const [];
  }
}

Future<bool> shareToTarget(
  ShareTarget target, {
  String? imagePath,
  String text = '',
}) async {
  try {
    final opened = await shareChannel.invokeMethod<bool>('share', {
      'id': target.id,
      'paths': [?imagePath],
      'text': text,
    });
    return opened ?? false;
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}

int _rank(ShareTarget target) {
  final hay = '${target.id} ${target.title}'.toLowerCase();
  if (_has(hay, const ['mail', 'gmail', 'outlook', '邮件'])) return 0;
  if (_has(hay, const ['message', 'sms', 'mms', 'imessage', '信息', '短信'])) {
    return 1;
  }
  if (_has(hay, const [
    'weixin',
    'wechat',
    '微信',
    'qq',
    'weibo',
    '微博',
    'twitter',
    'facebook',
    'telegram',
    'whatsapp',
    'airdrop',
    '隔空',
  ])) {
    return 2;
  }
  if (_has(hay, const ['note', '备忘', 'remind', '提醒', 'keep', 'files', '文件'])) {
    return 3;
  }
  return 4;
}

bool _has(String hay, List<String> keys) => keys.any(hay.contains);

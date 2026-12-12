import 'dart:async';

import 'package:flutter/services.dart';
import 'package:live_activity/src/live_activities.dart';

/// [LiveActivities] over the plugin's method channel.
class ChannelLiveActivities implements LiveActivities {
  /// [channelId] and [channelName] are the Android notification channel the
  /// activities are posted on (the name is visible in system settings, so
  /// pass it localized); iOS has no use for them.
  ChannelLiveActivities({
    MethodChannel channel = const MethodChannel(_name),
    String channelId = 'activity',
    String channelName = 'Activity',
  }) : _channel = channel,
       _channelId = channelId,
       _channelName = channelName;

  static const _name = 'live.iajaykumar.live_activity';

  final MethodChannel _channel;
  final String _channelId;
  final String _channelName;
  late final _presses =
      StreamController<({String id, String action})>.broadcast(
        onListen: _listen,
        onCancel: () => _channel.setMethodCallHandler(null),
      );

  @override
  Stream<({String id, String action})> get presses => _presses.stream;

  @override
  Future<bool> isSupported() async =>
      await _invoke<bool>('isSupported') ?? false;

  @override
  Future<void> show(LiveActivityContent content) => _invoke<void>('show', {
    'id': content.id,
    'title': content.title,
    'detail': content.detail,
    'mode': content.paused != null
        ? 'paused'
        : content.endsAt != null
        ? 'countdown'
        : 'countUp',
    'startedAt': content.startedAt?.millisecondsSinceEpoch,
    'endsAt': content.endsAt?.millisecondsSinceEpoch,
    'pausedSeconds': content.paused?.inSeconds,
    'actions': [
      for (final button in content.buttons)
        {'id': button.id, 'label': button.label},
    ],
    'channelId': _channelId,
    'channelName': _channelName,
  });

  @override
  Future<void> end(String id) => _invoke<void>('end', id);

  /// Takes presses from the platform from now on, starting with the one
  /// that opened the app (the platform keeps it until this call).
  Future<void> _listen() async {
    _channel.setMethodCallHandler((call) async => _add(call.arguments));
    try {
      _add(await _invoke<Object?>('listen'));
    } on LiveActivityException catch (error, stackTrace) {
      _presses.addError(error, stackTrace);
    }
  }

  void _add(Object? press) {
    if (press case {
      'id': final String id,
      'action': final String action,
    } when id.isNotEmpty && action.isNotEmpty) {
      _presses.add((id: id, action: action));
    }
  }

  Future<T?> _invoke<T>(String method, [Object? arguments]) async {
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } on PlatformException catch (error, stackTrace) {
      Error.throwWithStackTrace(
        LiveActivityException(method, error),
        stackTrace,
      );
    } on MissingPluginException catch (error, stackTrace) {
      Error.throwWithStackTrace(
        LiveActivityException(method, error),
        stackTrace,
      );
    }
  }
}

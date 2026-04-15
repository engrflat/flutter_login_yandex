import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_login_yandex_updated/flutter_login_yandex.dart';
import 'package:flutter_login_yandex_updated/flutter_login_yandex_platform_interface.dart';
import 'package:flutter_login_yandex_updated/flutter_login_yandex_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockFlutterLoginYandexPlatform
    with MockPlatformInterfaceMixin
    implements FlutterLoginYandexPlatform {
  @override
  Future<Map<Object?, Object?>?> signIn({
    YandexAuthStrategy strategy = YandexAuthStrategy.defaultStrategy,
  }) =>
      Future.value({'token': '42'});

  @override
  Future<Map<Object?, Object?>?> handleOpenUrl(String url) {
    return Future.value({'token': url});
  }

  @override
  Future<Map<Object?, Object?>?> signOut() {
    return Future.value(null);
  }
}

void main() {
  final FlutterLoginYandexPlatform initialPlatform =
      FlutterLoginYandexPlatform.instance;

  test('$MethodChannelFlutterLoginYandex is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelFlutterLoginYandex>());
  });

  test('signIn proxies to the platform implementation', () async {
    final flutterLoginYandexPlugin = FlutterLoginYandex();
    final fakePlatform = MockFlutterLoginYandexPlatform();
    FlutterLoginYandexPlatform.instance = fakePlatform;

    expect(await flutterLoginYandexPlugin.signIn(), {'token': '42'});
  });

  test('handleOpenUrl proxies to the platform implementation', () async {
    final flutterLoginYandexPlugin = FlutterLoginYandex();
    final fakePlatform = MockFlutterLoginYandexPlatform();
    FlutterLoginYandexPlatform.instance = fakePlatform;

    expect(
      await flutterLoginYandexPlugin.handleOpenUrl('yandexlogin://callback'),
      {'token': 'yandexlogin://callback'},
    );
  });
}

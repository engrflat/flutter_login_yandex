import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_login_yandex_updated/flutter_login_yandex_method_channel.dart';

void main() {
  final platform = MethodChannelFlutterLoginYandex();
  const MethodChannel channel = MethodChannel('flutter_login_yandex');
  final log = <MethodCall>[];

  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    channel.setMockMethodCallHandler((MethodCall methodCall) async {
      log.add(methodCall);
      return {'token': '42'};
    });
  });

  tearDown(() {
    channel.setMockMethodCallHandler(null);
    log.clear();
  });

  test('signIn invokes the native signIn method', () async {
    expect(await platform.signIn(), {'token': '42'});
    expect(log.single.method, 'signIn');
    expect(log.single.arguments, {'strategy': 'default'});
  });

  test('handleOpenUrl invokes the native handleOpenUrl method', () async {
    expect(
      await platform.handleOpenUrl('yandexlogin://callback'),
      {'token': '42'},
    );
    expect(log.single.method, 'handleOpenUrl');
    expect(log.single.arguments, {'url': 'yandexlogin://callback'});
  });
}

import 'flutter_login_yandex_platform_interface.dart';

enum YandexAuthStrategy {
  defaultStrategy,
  webOnly,
}

class FlutterLoginYandex {
  Future<Map<Object?, Object?>?> signIn({
    YandexAuthStrategy strategy = YandexAuthStrategy.defaultStrategy,
  }) {
    return FlutterLoginYandexPlatform.instance.signIn(strategy: strategy);
  }

  Future<Map<Object?, Object?>?> handleOpenUrl(String url) {
    return FlutterLoginYandexPlatform.instance.handleOpenUrl(url);
  }

  Future<Map<Object?, Object?>?> signOut() {
    return FlutterLoginYandexPlatform.instance.signOut();
  }
}

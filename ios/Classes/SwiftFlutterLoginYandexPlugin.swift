import Flutter
import UIKit
import YandexLoginSDK

enum PluginMethod: String {
    case signIn
    case handleOpenUrl
    case signOut
}

enum InitSdkArg: String {
    case clientId
}

enum SignInArg: String {
    case strategy
}

enum HandleOpenUrlArg: String {
    case url
}

enum StrategyArg: String {
    case `default` = "default"
    case webOnly = "webOnly"
}

public class SwiftFlutterLoginYandexPlugin: NSObject, FlutterPlugin {

    private lazy var _loginDelegate = LogInDelegate()

    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "flutter_login_yandex", binaryMessenger: registrar.messenger())
        let instance = SwiftFlutterLoginYandexPlugin()
        let clientId = Bundle.main.object(forInfoDictionaryKey: "YAClientId") as? String
        do {
            try YandexLoginSDK.shared.activate(with: clientId!)
        } catch let error {
            print("err YandexLoginSDK: \(error.localizedDescription)")
        }
        registrar.addMethodCallDelegate(instance, channel: channel)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let method = PluginMethod(rawValue: call.method) else {
            result(FlutterMethodNotImplemented)
            return
        }

        switch method {
            case .signIn:
                logIn(call: call, result: result)
            case .handleOpenUrl:
                handleOpenUrl(call: call, result: result)
            case .signOut:
                logOut(result: result)
        }
    }

    public func application(
        _ app: UIApplication,
        open url: URL,
        options: [UIApplication.OpenURLOptionsKey : Any] = [:]
    ) -> Bool {
          return YandexLoginSDK.shared.tryHandleOpenURL(url)
    }

    func application(
        _ application: UIApplication,
        continue userActivity: NSUserActivity,
        restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void
    ) -> Bool {
          return YandexLoginSDK.shared.tryHandleUserActivity(userActivity)
    }

    private func logIn(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let viewController = UIApplication.shared.keyWindow?.rootViewController else {
        result(nil)
        return
    }

    let args = call.arguments as? [String: Any]
    let strategyRaw = args?[SignInArg.strategy.rawValue] as? String ?? "default"

    _loginDelegate.startLogin(result: result)

    do {
        switch StrategyArg(rawValue: strategyRaw) ?? .default {
        case .default:
            try YandexLoginSDK.shared.authorize(with: viewController)
        case .webOnly:
            try YandexLoginSDK.shared.authorize(
                with: viewController,
                authorizationStrategy: .webOnly
            )
        }
    } catch {
        _loginDelegate.failSignIn(with: error.localizedDescription)
    }
}

    private func handleOpenUrl(call: FlutterMethodCall, result: @escaping FlutterResult) {
        let args = call.arguments as? [String: Any]
        guard let urlRaw = args?[HandleOpenUrlArg.url.rawValue] as? String,
              let url = URL(string: urlRaw) else {
            result(["error": "Invalid URL"])
            return
        }

        _loginDelegate.attachOpenUrl(result: result)

        do {
            try YandexLoginSDK.shared.handleOpenURL(url)
        } catch {
            _loginDelegate.failLatestOpenUrl(with: error.localizedDescription)
        }
    }
    
    private func logOut(result: @escaping FlutterResult) {
        do {
          try YandexLoginSDK.shared.logout()
          result(nil)
        } catch {
          result(nil)
        }
        YandexLoginSDK.shared.remove(observer: _loginDelegate)
    }
}

class LogInDelegate : NSObject, YandexLoginSDKObserver {

    private var _pendingLoginResult: FlutterResult?
    private var _pendingOpenUrlResults: [FlutterResult] = []
    private var _isObserving = false

    private func ensureObserving() {
        guard !_isObserving else {
            return
        }

        YandexLoginSDK.shared.add(observer: self)
        _isObserving = true
    }

    private func stopObservingIfNeeded() {
        guard _isObserving,
              _pendingLoginResult == nil,
              _pendingOpenUrlResults.isEmpty else {
            return
        }

        YandexLoginSDK.shared.remove(observer: self)
        _isObserving = false
    }

    public func startLogin(result: @escaping FlutterResult) {
        if let prevResult = _pendingLoginResult {
            prevResult(["error": "Interrupted by another login call"])
        }

        _pendingLoginResult = result
        ensureObserving()
    }

    public func attachOpenUrl(result: @escaping FlutterResult) {
        _pendingOpenUrlResults.append(result)
        ensureObserving()
    }

    public func failSignIn(with message: String) {
        guard let pendingResult = _pendingLoginResult else {
            stopObservingIfNeeded()
            return
        }

        _pendingLoginResult = nil
        pendingResult(["error": message])
        stopObservingIfNeeded()
    }

    public func failLatestOpenUrl(with message: String) {
        guard !_pendingOpenUrlResults.isEmpty else {
            stopObservingIfNeeded()
            return
        }

        let pendingResult = _pendingOpenUrlResults.removeLast()
        pendingResult(["error": message])
        stopObservingIfNeeded()
    }

    public func didFinishLogin(with result: Result<LoginResult, Error>) {
        let payload: [String: String]
        switch result {
        case .success(let loginResult):
            payload = [
                "token": loginResult.token,
            ]
        case .failure(let error):
            payload = [
                "error": error.localizedDescription,
            ]
        }

        if let pendingResult = _pendingLoginResult {
            _pendingLoginResult = nil
            pendingResult(payload)
        }

        for pendingResult in _pendingOpenUrlResults {
            pendingResult(payload)
        }
        _pendingOpenUrlResults.removeAll()
        stopObservingIfNeeded()
    }
}
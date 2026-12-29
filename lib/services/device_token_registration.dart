import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import '../helpers/LanguageManager.dart';
import '../helpers/SessionManager.dart';

/// Optional push synchronization never owns or changes the login/logout flow.
class DeviceTokenRegistration with WidgetsBindingObserver {
  DeviceTokenRegistration({
    String? Function()? sessionId,
    String Function()? baseUrl,
    String Function()? language,
    Listenable? languageChanges,
    Future<String?> Function()? readToken,
    Future<String?> Function()? readVersion,
    Future<Map<String, dynamic>?> Function(Uri, Map<String, dynamic>)? post,
    String? Function()? platform,
    bool Function()? firebaseReady,
    Stream<String>? tokenRefresh,
  })  : _readSession = sessionId ?? (() => SessionManager().sessionId),
        _readBaseUrl = baseUrl ?? (() => SessionManager().baseUrl),
        _readLanguage = language ?? (() => LanguageManager().odooLanguageCode),
        _languageChanges = languageChanges ?? LanguageManager().changes,
        _readToken = readToken ?? _firebaseToken,
        _readVersion = readVersion ?? _packageVersion,
        _post = post ?? _postJson,
        _platform = platform ?? _mobilePlatform,
        _firebaseReady = firebaseReady ?? (() => Firebase.apps.isNotEmpty),
        _tokenRefresh = tokenRefresh;

  static String? _lastSentSession;
  static String? _lastSentToken;
  static String? tokenForLogout(String sessionId) =>
      _lastSentSession == sessionId ? _lastSentToken : null;

  final String? Function() _readSession;
  final String Function() _readBaseUrl;
  final String Function() _readLanguage;
  final Listenable _languageChanges;
  final Future<String?> Function() _readToken;
  final Future<String?> Function() _readVersion;
  final Future<Map<String, dynamic>?> Function(Uri, Map<String, dynamic>) _post;
  final String? Function() _platform;
  final bool Function() _firebaseReady;
  final Stream<String>? _tokenRefresh;
  StreamSubscription<String>? _refresh;
  bool _active = false;
  bool _listening = false;
  bool _syncing = false;
  bool _syncAgain = false;
  String? _sessionId;
  String? _baseUrl;
  String? _registeredToken;
  String? _registeredLanguage;
  String? _registeredVersion;

  static String? _mobilePlatform() => kIsWeb
      ? null
      : switch (defaultTargetPlatform) {
          TargetPlatform.iOS => 'ios',
          TargetPlatform.android => 'android',
          _ => null,
        };

  static Future<String?> _packageVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (info.version.trim().isEmpty) return null;
    return info.buildNumber.trim().isEmpty
        ? info.version.trim()
        : '${info.version.trim()}+${info.buildNumber.trim()}';
  }

  static Future<String?> _firebaseToken() async {
    final messaging = FirebaseMessaging.instance;
    final settings = await messaging.getNotificationSettings();
    if (settings.authorizationStatus == AuthorizationStatus.denied ||
        settings.authorizationStatus == AuthorizationStatus.notDetermined) {
      return null;
    }
    if (_mobilePlatform() == 'ios') {
      for (var attempt = 0;; attempt++) {
        if (await messaging.getAPNSToken() != null) break;
        if (attempt == 9) return null;
        await Future<void>.delayed(const Duration(seconds: 1));
      }
    }
    return messaging.getToken();
  }

  static Future<Map<String, dynamic>?> _postJson(
    Uri url,
    Map<String, dynamic> payload,
  ) async {
    final client = http.Client();
    try {
      final response = await client
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return null;
      final value = jsonDecode(response.body);
      return value is Map<String, dynamic> ? value : null;
    } finally {
      client.close();
    }
  }

  bool _begin() {
    final session = _readSession();
    final url = _readBaseUrl();
    final uri = Uri.tryParse(url);
    if ((session ?? '').isEmpty ||
        !_firebaseReady() ||
        !const ['ios', 'android'].contains(_platform()) ||
        uri == null ||
        !uri.hasAuthority ||
        !const ['https', 'http'].contains(uri.scheme)) {
      return false;
    }
    _sessionId = session;
    _baseUrl = url.endsWith('/') ? url : '$url/';
    _active = true;
    return true;
  }

  void start() {
    if (_active || !_begin()) return;
    _listening = true;
    WidgetsBinding.instance.addObserver(this);
    _languageChanges.addListener(_changed);
    _refresh =
        (_tokenRefresh ?? FirebaseMessaging.instance.onTokenRefresh).listen(
      (_) => _changed(),
      onError: (Object _) {},
    );
    unawaited(synchronize());
  }

  /// Preserve legacy login callers, while using the same metadata contract.
  static Future<void> sendCurrentToken(String token) async {
    final registration = DeviceTokenRegistration();
    if (!registration._begin()) return;
    try {
      await registration._send(token);
    } catch (_) {
      // Optional device registration must not fail a successful login.
    } finally {
      registration.dispose();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _changed();
  }

  void _changed() {
    if (_syncing) {
      _syncAgain = true;
    } else {
      unawaited(synchronize());
    }
  }

  /// Also exposed for deterministic tests; all failures stay outside auth.
  Future<void> synchronize() async {
    if (!_active || _syncing) return;
    _syncing = true;
    try {
      final token = await _readToken();
      if (token != null && token.isNotEmpty) await _send(token);
    } catch (_) {
      // Retry on language/token changes or resume, without logging tokens.
    } finally {
      _syncing = false;
      if (_active && _syncAgain) {
        _syncAgain = false;
        await synchronize();
      }
    }
  }

  Future<void> _send(String token) async {
    String? version;
    try {
      version = await _readVersion();
    } catch (_) {/* Keep push optional. */}
    if (!_active || _readSession() != _sessionId) return;
    final platform = _platform();
    if (!const ['ios', 'android'].contains(platform)) return;
    final language = _readLanguage();
    if (token == _registeredToken &&
        language == _registeredLanguage &&
        version == _registeredVersion) {
      return;
    }
    _lastSentSession = _sessionId;
    _lastSentToken = token;
    final response = await _post(Uri.parse('${_baseUrl}B2bSale/SetFcmToken'), {
      'token': token,
      'sessionId': _sessionId,
      'lang': language,
      'platform': platform,
      if (version != null && version.isNotEmpty) 'appVersion': version,
      'includeSyncStatus': true,
    });
    // HTTP 200 alone is not an acknowledgment. Old APIs omit this optional
    // detail; keep registration retryable without affecting their response.
    final data = response?['Data'];
    if (_active &&
        _readSession() == _sessionId &&
        response?['Control'] == 1 &&
        data is Map &&
        data['OdooSynced'] == true) {
      _registeredToken = token;
      _registeredLanguage = language;
      _registeredVersion = version;
    }
  }

  void dispose() {
    _active = false;
    if (_listening) {
      WidgetsBinding.instance.removeObserver(this);
      _languageChanges.removeListener(_changed);
      _listening = false;
    }
    unawaited(_refresh?.cancel());
    _refresh = null;
  }
}

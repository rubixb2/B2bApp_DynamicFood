import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:odoosaleapp/helpers/LanguageManager.dart';
import 'package:odoosaleapp/helpers/SessionManager.dart';
import 'package:odoosaleapp/services/UserService.dart';
import 'package:odoosaleapp/services/device_token_registration.dart';

class Harness {
  String? session = 'session-one';
  String language = 'en_GB';
  String? token = 'test-token';
  String? version = '1.2.3+42';
  String? platform = 'android';
  bool ready = true;
  bool failVersion = false;
  bool failPost = false;
  final changes = ChangeNotifier();
  final refresh = StreamController<String>.broadcast(sync: true);
  final requests = <Map<String, dynamic>>[];
  final urls = <Uri>[];
  Map<String, dynamic>? response = {
    'Control': 1,
    'Data': {'OdooSynced': true},
  };
  Completer<void>? gate;
  late DeviceTokenRegistration registration;

  Harness({bool packageVersion = false, bool realLanguageManager = false}) {
    registration = DeviceTokenRegistration(
      sessionId: () => session,
      baseUrl: () => 'https://example.invalid/Api',
      language: realLanguageManager ? null : () => language,
      languageChanges: realLanguageManager ? null : changes,
      readToken: () async => token,
      readVersion: packageVersion
          ? null
          : () async {
              if (failVersion) throw StateError('metadata unavailable');
              return version;
            },
      platform: () => platform,
      firebaseReady: () => ready,
      tokenRefresh: refresh.stream,
      post: (url, body) async {
        requests.add(Map<String, dynamic>.from(body));
        urls.add(url);
        if (gate != null) await gate!.future;
        if (failPost) throw StateError('offline');
        return response;
      },
    );
  }

  Future<void> dispose() async {
    registration.dispose();
    await refresh.close();
    changes.dispose();
  }
}

void main() {
  for (final platform in ['ios', 'android']) {
    testWidgets('sends current language, $platform and package version',
        (tester) async {
      PackageInfo.setMockInitialValues(
          appName: 'B2B',
          packageName: 'test.b2b',
          version: '1.2.3',
          buildNumber: '42',
          buildSignature: '');
      final h = Harness(packageVersion: true)..platform = platform;
      addTearDown(h.dispose);
      h.registration.start();
      await tester.pump();
      expect(h.requests.single, {
        'sessionId': 'session-one',
        'token': 'test-token',
        'lang': 'en_GB',
        'platform': platform,
        'appVersion': '1.2.3+42',
        'includeSyncStatus': true,
      });
      expect(h.urls.single.path, '/Api/B2bSale/SetFcmToken');
    });
  }

  testWidgets('language change registers again, unchanged resume deduplicates',
      (tester) async {
    final h = Harness();
    addTearDown(h.dispose);
    h.registration.start();
    await tester.pump();
    h.language = 'fr_BE';
    h.changes.notifyListeners();
    await tester.pump();
    expect(h.requests.map((r) => r['lang']), ['en_GB', 'fr_BE']);
    h.registration.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await tester.pump();
    expect(h.requests, hasLength(2));
  });

  testWidgets(
      'saved English to default Dutch notifies the actual language manager',
      (tester) async {
    SharedPreferences.setMockInitialValues(
        {'selectedLanguage': 'AppLanguage.english'});
    await LanguageManager().loadLanguage();
    final h = Harness(realLanguageManager: true);
    addTearDown(h.dispose);
    h.registration.start();
    await tester.pump();
    await LanguageManager().setLanguage(AppLanguage.dutch);
    await tester.pump();
    expect(h.requests.map((r) => r['lang']), ['en_GB', 'nl_BE']);
  });

  testWidgets('token rotation registers even when language is unchanged',
      (tester) async {
    final h = Harness();
    addTearDown(h.dispose);
    h.registration.start();
    await tester.pump();
    h.token = 'rotated-token';
    h.refresh.add(h.token!);
    await tester.pump();
    expect(h.requests.map((r) => r['token']), ['test-token', 'rotated-token']);
  });

  for (final response in <Map<String, dynamic>?>[
    null,
    {'Control': 0},
    {'Control': 1},
    {
      'Control': 1,
      'Data': {'OdooSynced': false}
    },
  ]) {
    testWidgets('unacknowledged registration stays retryable: $response',
        (tester) async {
      final h = Harness()..response = response;
      addTearDown(h.dispose);
      h.registration.start();
      await tester.pump();
      h.response = {
        'Control': 1,
        'Data': {'OdooSynced': true}
      };
      h.registration.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await tester.pump();
      expect(h.requests, hasLength(2));
      await h.registration.synchronize();
      expect(h.requests, hasLength(2));
    });
  }

  testWidgets('offline failure never escapes and can be retried',
      (tester) async {
    final h = Harness()..failPost = true;
    addTearDown(h.dispose);
    h.registration.start();
    await tester.pump();
    h.failPost = false;
    await h.registration.synchronize();
    expect(h.requests, hasLength(2));
  });

  testWidgets(
      'language changes during a request are serialized with latest language',
      (tester) async {
    final h = Harness()..gate = Completer<void>();
    addTearDown(h.dispose);
    h.registration.start();
    await tester.pump();
    h.language = 'fr_BE';
    h.changes.notifyListeners();
    h.language = 'nl_BE';
    h.changes.notifyListeners();
    await tester.pump();
    expect(h.requests, hasLength(1));
    h.gate!.complete();
    await tester.pump();
    expect(h.requests.map((r) => r['lang']), ['en_GB', 'nl_BE']);
  });

  testWidgets('session switch prevents writes for the previous session',
      (tester) async {
    final h = Harness();
    addTearDown(h.dispose);
    h.registration.start();
    h.session = 'session-two';
    await tester.pump();
    expect(h.requests, isEmpty);
  });

  testWidgets('dispose removes language and token listeners', (tester) async {
    final h = Harness();
    addTearDown(h.dispose);
    h.registration.start();
    await tester.pump();
    h.registration.dispose();
    h.language = 'fr_BE';
    h.changes.notifyListeners();
    h.refresh.add('new');
    h.registration.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await tester.pump();
    expect(h.requests, hasLength(1));
  });

  testWidgets('missing token skips registration', (tester) async {
    final h = Harness()..token = null;
    addTearDown(h.dispose);
    h.registration.start();
    await tester.pump();
    expect(h.requests, isEmpty);
  });

  testWidgets(
      'version metadata failure omits optional field without breaking registration',
      (tester) async {
    final h = Harness()..failVersion = true;
    addTearDown(h.dispose);
    h.registration.start();
    await tester.pump();
    expect(h.requests.single.containsKey('appVersion'), isFalse);
    expect(h.requests.single['platform'], 'android');
  });

  testWidgets('changed installed version is registered on resume',
      (tester) async {
    final h = Harness();
    addTearDown(h.dispose);
    h.registration.start();
    await tester.pump();
    h.version = '1.2.4+43';
    await h.registration.synchronize();
    expect(h.requests.last['appVersion'], '1.2.4+43');
    expect(h.requests, hasLength(2));
  });

  testWidgets(
      'unsupported platforms and uninitialized Firebase do not register',
      (tester) async {
    final unsupported = Harness()..platform = null;
    addTearDown(unsupported.dispose);
    unsupported.registration.start();
    await tester.pump();
    expect(unsupported.requests, isEmpty);
    final notReady = Harness()..ready = false;
    addTearDown(notReady.dispose);
    notReady.registration.start();
    await tester.pump();
    expect(notReady.requests, isEmpty);
  });
  testWidgets('logout forwards only the token belonging to its session',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await SessionManager().init();
    await SessionManager().setBaseUrl('https://example.invalid/Api/');
    final h = Harness();
    addTearDown(h.dispose);
    h.registration.start();
    await tester.pump();
    final payloads = <Map<String, dynamic>>[];
    await http.runWithClient(() async {
      final user = UserService();
      final result = await user.logout('session-one', 73);
      expect(result?['Control'], 1);
      await user.logout('different-session', 74);
    },
        () => MockClient((request) async {
              expect(request.url.path, '/Api/B2bSale/Logout');
              payloads.add(jsonDecode(request.body) as Map<String, dynamic>);
              return http.Response('{"Control":1}', 200);
            }));
    expect(payloads.first['fcmToken'], 'test-token');
    expect(payloads.first['sessionId'], 'session-one');
    expect(payloads.first['customerId'], 73);
    expect(payloads.last.containsKey('fcmToken'), isFalse);
  });
}

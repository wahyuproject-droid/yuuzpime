import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tako_play/helpers/update_manager.dart';
import 'package:tako_play/services/request_service.dart';
void main() {
  Map<String,dynamic> release(String version, {String url = 'https://yuuzpime.vercel.app/updates/YuuZPime.apk'}) => {'available': true, 'version': version, 'apkUrl': url, 'sha256': List.filled(64,'a').join(), 'size': 1000, 'package': 'com.yuuzstudio.yuuzpime'};
  Future<UpdateStatus> status(Map<String,dynamic> manifest) async {
    final svc = RequestService(client: MockClient((_) async => http.Response(jsonEncode(manifest),200)));
    final m = UpdateManager(requestService: svc, platform: TargetPlatform.android);
    await m.checkForUpdate(); svc.close(); return m.status;
  }
  test('newer official APK is accepted', () async => expect(await status(release('2.0.0')), UpdateStatus.available));
  test('old version does not trigger update', () async => expect(await status(release('1.9.2')), UpdateStatus.current));
  test('untrusted download rejected', () async => expect(await status(release('2.0.0',url:'https://example.com/app.apk')), UpdateStatus.failed));
  test('unpublished manifest does not report current', () async => expect(await status({'available':false}), UpdateStatus.failed));
  test('network failure is not presented as current', () async {
    final svc = RequestService(client: MockClient((_) async => http.Response('Unavailable',503)));
    final m = UpdateManager(requestService:svc,platform:TargetPlatform.android);
    await m.checkForUpdate(); expect(m.status,UpdateStatus.failed); expect(m.downloadLink,isNull); svc.close();
  });
}
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../services/request_service.dart';
import '../utils/constants.dart';

enum UpdateStatus { unknown, checking, current, available, failed }
class UpdateManager extends GetxController {
  UpdateManager({RequestService? requestService, TargetPlatform? platform})
      : _requestService = requestService, _platform = platform ?? defaultTargetPlatform;
  final RequestService? _requestService;
  final TargetPlatform _platform;
  UpdateStatus _status = UpdateStatus.unknown;
  String? _downloadLink, _newVersion, _sha256;
  int? _apkSize;
  UpdateStatus get status => _status;
  String? get downloadLink => _downloadLink;
  String? get newVersion => _newVersion;
  String? get sha256 => _sha256;
  int? get apkSize => _apkSize;
  bool get usesApkDownload => _downloadLink != null;
  bool get isUpdateAvailable => _status == UpdateStatus.available;
  static List<int>? _parts(Object? tag) {
    if (tag is! String) return null;
    final m = RegExp(r'^(?:yuuzpime-tako-v)?(\d+)\.(\d+)\.(\d+)$').firstMatch(tag);
    return m == null ? null : [for (var i = 1; i <= 3; i++) int.parse(m.group(i)!)];
  }
  static int _compare(List<int> a, List<int> b) {
    for (var i = 0; i < 3; i++) { final c = a[i].compareTo(b[i]); if (c != 0) return c; }
    return 0;
  }
  static bool trustedApk(Uri? uri) {
    if (uri == null || uri.scheme != 'https' || uri.userInfo.isNotEmpty || uri.hasPort && uri.port != 443) return false;
    return (uri.host == 'yuuzpime.vercel.app' && uri.path.startsWith('/updates/') || uri.host.endsWith('.public.blob.vercel-storage.com')) && uri.path.endsWith('.apk');
  }
  Future<void> checkForUpdate() async {
    if (_status == UpdateStatus.checking) return;
    _status = UpdateStatus.checking;
    _downloadLink = null; _newVersion = null; _sha256 = null; _apkSize = null;
    update();
    try {
      if (_platform != TargetPlatform.android) { _status = UpdateStatus.current; return; }
      final response = await (_requestService ?? Get.find<RequestService>()).requestAppUpdate(latestRelease);
      final item = jsonDecode(response.body);
      if (item is! Map || item['available'] != true) throw const FormatException('Public update not published');
      final tag = item['version'];
      final numbers = _parts(tag);
      if (numbers == null) throw const FormatException('Invalid version');
      if (_compare(numbers, _parts(displayVersion)!) <= 0) { _status = UpdateStatus.current; return; }
      final url = item['apkUrl'], hash = item['sha256'], size = item['size'];
      if (url is! String || !trustedApk(Uri.tryParse(url)) || hash is! String || !RegExp(r'^[a-f0-9]{64}$').hasMatch(hash) || size is! int || size <= 0 || size > 500 * 1024 * 1024 || item['package'] != 'com.yuuzstudio.yuuzpime') {
        throw const FormatException('Invalid update metadata');
      }
      _downloadLink = url; _newVersion = tag as String; _sha256 = hash; _apkSize = size;
      _status = UpdateStatus.available;
    } catch (_) { _status = UpdateStatus.failed; }
    finally { update(); }
  }
}
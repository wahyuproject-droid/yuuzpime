import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../helpers/update_manager.dart';
import '../utils/constants.dart';

class UpdateAlertDialog extends StatefulWidget {
  const UpdateAlertDialog({super.key, required this.downloadLink, this.isDirectApkDownload = false});
  final String downloadLink;
  final bool isDirectApkDownload;
  @override
  State<UpdateAlertDialog> createState() => _UpdateAlertDialogState();
}
class _UpdateAlertDialogState extends State<UpdateAlertDialog> {
  final _client = http.Client();
  bool _busy = false;
  double _progress = 0;
  String? _message;
  @override
  void dispose() { _client.close(); super.dispose(); }
  Future<void> _download() async {
    if (_busy) return;
    final m = Get.find<UpdateManager>();
    final uri = Uri.tryParse(widget.downloadLink);
    final hash = m.sha256, size = m.apkSize;
    if (!UpdateManager.trustedApk(uri) || hash == null || size == null || m.downloadLink != widget.downloadLink) {
      setState(() => _message = 'Metadata pembaruan belum tersedia.'); return;
    }
    setState(() { _busy = true; _progress = 0; _message = null; });
    File? file; IOSink? sink;
    bool verified = false;
    try {
      final cache = await getTemporaryDirectory();
      final dir = await Directory('${cache.path}/yuuz_updates').create(recursive: true);
      file = File('${dir.path}/YuuZPime-update.apk');
      final req = http.Request('GET', uri!)..followRedirects = false;
      final response = await _client.send(req).timeout(const Duration(seconds: 30));
      if (response.statusCode != 200 || (response.contentLength != null && response.contentLength != size)) throw StateError('Unduhan tidak valid.');
      final output = file.openWrite(); sink = output;
      var received = 0;
      await for (final chunk in response.stream.timeout(const Duration(seconds: 30))) {
        received += chunk.length;
        if (received > size) throw StateError('Ukuran APK tidak sesuai.');
        output.add(chunk);
        if (mounted) setState(() => _progress = received / size);
      }
      await output.flush(); await output.close(); sink = null;
      if (received != size) throw StateError('Unduhan belum lengkap.');
      if (!mounted) return;
      setState(() => _message = 'Memverifikasi APK...');
      await const MethodChannel('yuuzpime/update').invokeMethod<bool>('install', {'path': file.path, 'sha256': hash});
      verified = true;
      if (mounted) setState(() => _message = 'Konfirmasi pembaruan di pemasang Android.');
    } on PlatformException catch(e) {
      if (mounted) setState(() => _message = e.message ?? 'Instalasi gagal.');
    } catch (_) {
      if (mounted) setState(() => _message = 'Unduhan gagal atau tidak lengkap. Coba lagi.');
    } finally {
      try { await sink?.close(); } catch (_) {}
      if (!verified && file != null) { try { if (await file.exists()) await file.delete(); } catch (_) {} }
      if (mounted) setState(() => _busy = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    final m = Get.find<UpdateManager>();
    return PopScope(canPop: !_busy, child: AlertDialog(
      scrollable: true, backgroundColor: tkSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26), side: const BorderSide(color: tkSurfaceBorder)),
      icon: const Icon(Icons.system_update_alt_rounded, size: 38, color: Colors.white),
      title: const Text('Pembaruan YuuZPime'),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Versi ${m.newVersion ?? ""}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 12),
        const Text('Unduh pembaruan di dalam aplikasi. Android akan memeriksa tanda tangan dan meminta konfirmasi instalasi.', style: TextStyle(color: tkMutedText)),
        if (_busy) ...[const SizedBox(height: 18), LinearProgressIndicator(value: _progress, color: Colors.white), const SizedBox(height: 8), Text('${(_progress * 100).round()}%')],
        if (_message != null) ...[const SizedBox(height: 12), Text(_message!, style: const TextStyle(color: tkMutedText))],
      ]),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.of(context).pop(), child: const Text('Nanti')),
        FilledButton.icon(onPressed: _busy ? null : _download, style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black), icon: const Icon(Icons.download_rounded), label: const Text('Unduh & pasang')),
      ],
    ));
  }
}
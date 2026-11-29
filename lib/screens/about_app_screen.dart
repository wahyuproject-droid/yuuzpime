import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../helpers/update_manager.dart';
import '../utils/constants.dart';
import '../widgets/tako_scaffold.dart';
import '../widgets/yuuz_brand.dart';
import '../widgets/update_alert_dialog.dart';

class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});
  Future<void> _support() async {
    try { if (!await launchUrl(Uri.parse(yuuzSupport), mode: LaunchMode.externalApplication)) throw StateError('Unavailable'); }
    catch (_) { Get.snackbar('YuuZPime', 'SociaBuzz tidak dapat dibuka.'); }
  }
  Future<void> _license(BuildContext context) async {
    String terms;
    try { terms = await rootBundle.loadString('LICENSE'); }
    catch (_) { terms = 'Required Notice: Copyright (c) 2021 Kaung Satt Hein\nPolyForm Noncommercial License 1.0.0\nhttps://polyformproject.org/licenses/noncommercial/1.0.0/'; }
    if (!context.mounted) return;
    await showDialog<void>(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: tkSurface, title: const Text('Lisensi YuuZPime'),
      content: SizedBox(width: double.maxFinite, child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('YuuZ Studio — branding dan modifikasi oleh YuuZGilakPrompt. Ketentuan komponen sumber tetap berlaku.'),
        const SizedBox(height: 16), SelectableText(terms, style: const TextStyle(fontSize: 12, height: 1.5, color: tkMutedText)),
      ]))), actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Tutup'))],
    ));
  }
  Future<void> _check() async {
    final m = Get.find<UpdateManager>();
    if (m.status == UpdateStatus.checking) return;
    await m.checkForUpdate();
    if (m.isUpdateAvailable && m.downloadLink != null) {
      await Get.dialog(UpdateAlertDialog(downloadLink: m.downloadLink!, isDirectApkDownload: true), barrierDismissible: false);
    } else {
      Get.snackbar('YuuZPime', m.status == UpdateStatus.failed ? 'Server pembaruan belum tersedia.' : 'Versi terbaru sudah terpasang.');
    }
  }
  Widget _card(List<Widget> children) => Container(decoration: BoxDecoration(color: tkSurface, borderRadius: BorderRadius.circular(22), border: Border.all(color: tkSurfaceBorder)), child: Column(children: children));
  Widget _label(String text) => Padding(padding: const EdgeInsets.fromLTRB(4, 25, 4, 9), child: Text(text, style: const TextStyle(fontSize: 11, color: tkMutedText, fontWeight: FontWeight.w800, letterSpacing: 1.5)));
  Widget _tile(IconData icon, String title, String subtitle, VoidCallback onTap) => ListTile(leading: Container(width: 40, height: 40, decoration: BoxDecoration(color: tkGrey, borderRadius: BorderRadius.circular(13)), child: Icon(icon, size: 21)), title: Text(title), subtitle: Text(subtitle, style: const TextStyle(color: tkMutedText)), trailing: const Icon(Icons.chevron_right_rounded, color: tkMutedText), onTap: onTap);
  @override
  Widget build(BuildContext context) => TakoScaffoldWithBackButton(appBarTitle: 'Tentang YuuZPime', body: ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 36), children: [
    Container(padding: const EdgeInsets.all(25), decoration: BoxDecoration(gradient: const LinearGradient(colors: [tkGrey, tkSurface], begin: Alignment.topLeft, end: Alignment.bottomRight), border: Border.all(color: tkSurfaceBorder), borderRadius: BorderRadius.circular(26)), child: Column(children: [
      const YuuzMark(size: 72), const SizedBox(height: 16),
      Text('YuuZPime', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900, fontSize: 30)),
      const SizedBox(height: 5), const Text('Versi $displayVersion · Android', style: TextStyle(color: tkMutedText)),
      const SizedBox(height: 12), const Text('YUUZ STUDIO', style: TextStyle(letterSpacing: 3, fontSize: 11)),
    ])),
    _label('DEVELOPER'), _card([const ListTile(leading: YuuzMark(size: 44), title: Text('YuuZGilakPrompt'), subtitle: Text('YuuZ Studio · Branding & modifikasi', style: TextStyle(color: tkMutedText)))]),
    _label('APLIKASI'), _card([
      _tile(Icons.description_outlined, 'Lisensi YuuZPime', 'Ketentuan penggunaan dan lisensi komponen', () => _license(context)),
      const Divider(height: 1, indent: 16, endIndent: 16),
      GetBuilder<UpdateManager>(builder: (m) => _tile(Icons.system_update_alt_rounded, 'Cek pembaruan', m.status == UpdateStatus.checking ? 'Memeriksa versi...' : 'Update dari dalam aplikasi', _check)),
    ]),
    _label('SUPPORT'), _card([_tile(Icons.favorite_border_rounded, 'Support SociaBuzz', 'Dukung kreator secara sukarela', _support)]),
  ]));
}
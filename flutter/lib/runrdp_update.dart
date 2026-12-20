// RunRDP - zorunlu güncelleme kontrolü
//
// Uygulama açıldığında ve her 3 saatte bir GitHub Releases üzerindeki son
// sürümü kontrol eder. Daha yeni bir sürüm varsa ekranın altında bir uyarı
// şeridi gösterir ve uygulamanın geri kalanını kilitler; kullanıcı yeni
// sürümü indirmeden devam edemez.
//
// Sürüm numarası: kRunRdpVersion. Yeni sürüm çıkarmak için `scripts/release.sh`
// kullanın; bu dosyadaki sürümü günceller ve aynı isimli etiketi (tag) atar.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

/// RunRDP sürümü (RustDesk çekirdek sürümünden bağımsızdır).
const String kRunRdpVersion = '1.0.0';

const String kRunRdpRepo = 'mehmetgunhann/RunRDP';
const String kRunRdpReleasesPage = 'https://github.com/$kRunRdpRepo/releases/latest';
const String _kLatestApi = 'https://api.github.com/repos/$kRunRdpRepo/releases/latest';

class RunRdpRelease {
  final String version;
  final String pageUrl;
  final String? downloadUrl;
  final String? fileName;
  RunRdpRelease(this.version, this.pageUrl, this.downloadUrl, this.fileName);
}

/// "1.2.3" / "v1.2.3" -> [1,2,3]
List<int> _parseVersion(String v) {
  final clean = v.trim().replaceFirst(RegExp(r'^[vV]'), '').split('-').first;
  return clean
      .split('.')
      .map((e) => int.tryParse(e) ?? 0)
      .toList()
    ..addAll([0, 0, 0]);
}

/// a > b ise true
bool isNewerVersion(String a, String b) {
  final x = _parseVersion(a), y = _parseVersion(b);
  for (var i = 0; i < 3; i++) {
    if (x[i] != y[i]) return x[i] > y[i];
  }
  return false;
}

/// Çalıştığı platforma uygun indirme dosyasını seçer.
Map<String, dynamic>? _pickAsset(List assets) {
  bool ends(Map a, String s) =>
      (a['name'] as String? ?? '').toLowerCase().endsWith(s);
  bool has(Map a, String s) =>
      (a['name'] as String? ?? '').toLowerCase().contains(s);
  final list = assets.whereType<Map<String, dynamic>>().toList();
  Map<String, dynamic>? first(bool Function(Map<String, dynamic>) f) {
    for (final a in list) {
      if (f(a)) return a;
    }
    return null;
  }

  if (Platform.isAndroid) {
    return first((a) => ends(a, '.apk') && has(a, 'universal')) ??
        first((a) => ends(a, '.apk') && has(a, 'aarch64')) ??
        first((a) => ends(a, '.apk'));
  }
  if (Platform.isWindows) {
    return first((a) => ends(a, '.exe') && has(a, 'x86_64')) ??
        first((a) => ends(a, '.exe')) ??
        first((a) => ends(a, '.msi'));
  }
  if (Platform.isLinux) {
    final arm = Platform.version.contains('arm64') ||
        Platform.version.contains('aarch64');
    final arch = arm ? 'aarch64' : 'x86_64';
    return first((a) => ends(a, '.appimage') && has(a, arch)) ??
        first((a) => ends(a, '.deb') && has(a, arch)) ??
        first((a) => ends(a, '.appimage'));
  }
  return null;
}

Future<RunRdpRelease?> fetchLatestRelease() async {
  try {
    final resp = await http.get(Uri.parse(_kLatestApi), headers: {
      'Accept': 'application/vnd.github+json',
      'User-Agent': 'RunRDP/$kRunRdpVersion',
    }).timeout(const Duration(seconds: 15));
    if (resp.statusCode != 200) return null;
    final j = jsonDecode(resp.body) as Map<String, dynamic>;
    if (j['draft'] == true || j['prerelease'] == true) return null;
    final tag = (j['tag_name'] as String?) ?? '';
    if (tag.isEmpty) return null;
    final asset = _pickAsset((j['assets'] as List?) ?? const []);
    return RunRdpRelease(
      tag.replaceFirst(RegExp(r'^[vV]'), ''),
      (j['html_url'] as String?) ?? kRunRdpReleasesPage,
      asset?['browser_download_url'] as String?,
      asset?['name'] as String?,
    );
  } catch (_) {
    // İnternet yoksa / GitHub'a erişilemiyorsa kullanıcıyı engellemiyoruz.
    return null;
  }
}

/// Uygulamanın tamamını sarar; yeni sürüm varsa kilitler ve alt şeritte uyarır.
class RunRdpUpdateGate extends StatefulWidget {
  final Widget child;
  const RunRdpUpdateGate({Key? key, required this.child}) : super(key: key);

  @override
  State<RunRdpUpdateGate> createState() => _RunRdpUpdateGateState();
}

class _RunRdpUpdateGateState extends State<RunRdpUpdateGate> {
  RunRdpRelease? _newRelease;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), _check);
    _timer = Timer.periodic(const Duration(hours: 3), (_) => _check());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _check() async {
    final r = await fetchLatestRelease();
    if (!mounted || r == null) return;
    if (isNewerVersion(r.version, kRunRdpVersion)) {
      setState(() => _newRelease = r);
    }
  }

  Future<void> _download() async {
    final r = _newRelease;
    if (r == null) return;
    final url = r.downloadUrl ?? r.pageUrl;
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final r = _newRelease;
    // Ağaç yapısı hep aynı kalsın diye (uygulama durumu sıfırlanmasın)
    // Stack her zaman kullanılır; yalnızca kilit/uyarı katmanları eklenir.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Uygulama arkada görünür ama tıklanamaz.
          AbsorbPointer(absorbing: r != null, child: widget.child),
          if (r != null)
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.55)),
          ),
          if (r != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Material(
              color: const Color(0xFFC62828),
              elevation: 12,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: LayoutBuilder(builder: (context, c) {
                    final info = Row(
                      children: [
                        const Icon(Icons.system_update,
                            color: Colors.white, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Yeni RunRDP sürümü yayınlandı: v${r.version}',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Kullandığınız sürüm (v$kRunRdpVersion) artık desteklenmiyor. '
                                'Devam etmek için güncel sürümü indirip kurun.',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                    final buttons = Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextButton(
                          onPressed: () => launchUrl(Uri.parse(r.pageUrl),
                              mode: LaunchMode.externalApplication),
                          child: const Text('Sürüm notları',
                              style: TextStyle(color: Colors.white)),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFFC62828),
                          ),
                          onPressed: _download,
                          icon: const Icon(Icons.download),
                          label: const Text('Güncel sürümü indir'),
                        ),
                      ],
                    );
                    if (c.maxWidth >= 720) {
                      return Row(children: [
                        Expanded(child: info),
                        const SizedBox(width: 12),
                        buttons,
                      ]);
                    }
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [info, const SizedBox(height: 8), buttons],
                    );
                  }),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

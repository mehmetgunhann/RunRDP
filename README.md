<p align="center"><img src="res/logo.svg" width="120" alt="RunRDP"></p>

<h1 align="center">RunRDP</h1>
<p align="center"><b>Ücretsiz uzak masaüstü uygulaması</b> — Windows · Linux · Android<br>
TeamViewer / AnyDesk alternatifi, açık kaynak.</p>

<p align="center">
  <a href="https://github.com/mehmetgunhann/RunRDP/releases/latest"><b>⬇ Son sürümü indir</b></a>
</p>

---

## İndirme

[Releases](https://github.com/mehmetgunhann/RunRDP/releases/latest) sayfasından platformunuza uygun dosyayı seçin:

| Platform | Dosya | Açıklama |
|---|---|---|
| Windows | `RunRDP-x.y.z-windows-x86_64-portable.exe` | **Kurulumsuz (portable)** çalışır. İsterseniz uygulama içindeki **Kur** düğmesiyle bilgisayara kurabilirsiniz. |
| Windows | `RunRDP-x.y.z-windows-x86_64-setup.msi` | Klasik kurulum paketi (şirket içi dağıtım için). |
| Linux | `RunRDP-x.y.z-linux-x86_64.AppImage` | **Kurulumsuz (portable)**: `chmod +x` yapıp çalıştırın. |
| Linux | `RunRDP-x.y.z-linux-x86_64.deb` / `.rpm` | Debian/Ubuntu ve Fedora/openSUSE kurulum paketleri. ARM64 (`aarch64`) sürümleri de vardır. |
| Android | `RunRDP-x.y.z-android-universal.apk` | Tüm telefonlarda çalışan APK. (`aarch64`, `armv7`, `x86_64` için daha küçük APK'lar da vardır.) |

## Özellikler

- Uzak ekran görüntüleme ve kontrol, dosya aktarımı, sohbet, ses, TCP tünelleme
- Uçtan uca şifreli bağlantı, kimlik (ID) + şifre ile bağlanma
- Kurulumsuz (portable) kullanım; isteğe bağlı kurulum
- Tamamen **ücretsiz**
- **Zorunlu güncelleme:** Yeni sürüm yayınlandığında uygulamanın alt kısmında uyarı çıkar; güncel sürüm indirilmeden uygulama kullanılamaz.

## Yeni sürüm yayınlama (geliştirici)

```bash
scripts/release.sh 1.0.1
```

Betik sürüm numarasını `flutter/lib/runrdp_update.dart` içine yazar, `v1.0.1` etiketini atar ve gönderir.
GitHub Actions Windows, Linux ve Android dosyalarını derleyip Releases'e yükler (yaklaşık 1–1,5 saat).
Tüm dosyalar yüklenince sürüm **Latest** olur ve eski sürümü kullanan herkes güncellemeye yönlendirilir.

Gerekli GitHub Secrets (Android imzası için): `ANDROID_SIGNING_KEY`, `ANDROID_ALIAS`, `ANDROID_KEY_STORE_PASSWORD`, `ANDROID_KEY_PASSWORD`.

## Lisans ve kaynak

RunRDP, açık kaynak [RustDesk](https://github.com/rustdesk/rustdesk) projesi üzerine kurulmuştur ve
**GNU AGPL-3.0** lisansıyla dağıtılır (bkz. [LICENCE](LICENCE)). RunRDP, RustDesk ekibiyle bağlantılı değildir.
Bağlantılar şu an RustDesk'in ücretsiz genel sunucuları üzerinden kurulur.

Geliştiren: [Gunhan Consulting](https://gunhan.net) — Mehmet GÜNHAN

#!/usr/bin/env bash
# RunRDP yeni sürüm çıkarma
# Kullanım: scripts/release.sh 1.0.1
# - flutter/lib/runrdp_update.dart içindeki kRunRdpVersion değerini günceller
# - commit + v1.0.1 etiketi atar ve GitHub'a gönderir
# GitHub Actions Windows/Linux/Android dosyalarını derler; bitince sürüm "Latest"
# olur ve eski sürümü kullanan herkes zorunlu güncelleme uyarısı görür.
set -euo pipefail
v="${1:-}"
if [[ ! "$v" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Kullanım: $0 X.Y.Z   (örn: $0 1.0.1)"; exit 1
fi
cd "$(dirname "$0")/.."
f=flutter/lib/runrdp_update.dart
sed -i.bak -E "s/^const String kRunRdpVersion = '[0-9.]+';/const String kRunRdpVersion = '$v';/" "$f" && rm -f "$f.bak"
grep -q "kRunRdpVersion = '$v'" "$f" || { echo "Sürüm yazılamadı"; exit 1; }
git add "$f"
git commit -m "RunRDP v$v"
git tag "v$v"
git push origin HEAD
git push origin "v$v"
echo "v$v gönderildi. Derleme: https://github.com/mehmetgunhann/RunRDP/actions"

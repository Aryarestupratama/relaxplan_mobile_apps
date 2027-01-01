# Rilis APK lewat website

Keputusan founder (2027-01-01): Relaxplan didistribusikan sebagai APK dari website utama, bukan lewat Play Store. Bagian dokumen lain yang menyebut Play Store untuk distribusi digantikan oleh dokumen ini.

## Sekali saja
1. Keystore `relaxplan-release.jks` disimpan di luar repo dan dicadangkan di dua tempat.
2. Salin `android/key.properties.example` menjadi `android/key.properties`, lalu isi.
3. Daftarkan nama paket `id.my.relaxboss.relaxplan` dan kunci tanda tangan di Android Developer Console.

## Setiap rilis
1. Naikkan `version` di `pubspec.yaml` (angka setelah `+` harus selalu naik).
2. Build:
   `flutter build apk --release --flavor prod -t lib/main_prod.dart --dart-define=API_BASE_URL=https://DOMAIN_API`
3. Hasil: `build/app/outputs/flutter-apk/app-prod-release.apk`. Ganti nama menjadi `relaxplan-<versi>.apk`.
4. Uji pasang baru dan pembaruan di HP asli.
5. Ambil checksum: `certutil -hashfile relaxplan-<versi>.apk SHA256`.
6. Unggah ke website bersama versi, ukuran, Android minimal 8.0, checksum, dan kebijakan privasi.

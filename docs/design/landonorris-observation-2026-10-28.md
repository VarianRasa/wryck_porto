# Catatan pengamatan tambahan

Rekaman browser disimpan di `reference-assets/landonorris/research-2026-10-28-recordings/desktop.webm` dan `mobile.webm`. Rekaman ini untuk referensi internal, bukan aset portofolio.

## Diamati

- Desktop 1440 × 900 menampilkan potret besar di tengah, garis kontur halus pada latar terang, dan elemen visual berbentuk helm yang menutupi sebagian potret.
- Menu desktop membuka panel gelap dengan kisi foto di kiri dan navigasi tipografi besar di kanan.
- Pada viewport 390 × 844, potret memenuhi sebagian besar layar, nama berada di atasnya, dan tersedia kontrol bertuliskan `TAP TO LOCK`.
- Sesi desktop merekam scroll beranda serta kunjungan singkat ke `/on-track`, `/off-track`, dan `/calendar`. Sesi mobile merekam beranda dan menu.

## Batas pengamatan

- Rekaman belum membuktikan semua state, transisi, dan perilaku sentuh. Satu tap pada emulator bukan pengujian gesture drag pada perangkat nyata.
- Pembelian, formulir, tautan eksternal, aksesibilitas keyboard, reduced motion, serta isi mendalam halaman internal belum diuji dalam sesi ini.
- Laporan otomatis menyebut beberapa interaksi yang tidak benar-benar diuji. Klaim tersebut tidak dipakai sebagai bukti.

## Penerapan yang disarankan

- Pertahankan identitas dan foto pemilik, serta renderer Flutter/WebGL yang ada. Jangan mengambil merek, foto, model, atau kode situs referensi.
- Uji prototipe interaksi siluet terhadap rekaman sebelum menentukan bentuk akhir. Pastikan fallback, reduced motion, dan scroll sentuh tetap berfungsi.

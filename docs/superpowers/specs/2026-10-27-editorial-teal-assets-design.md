# Editorial Teal Asset Pack

Status: brief produksi disetujui pengguna pada 2026-10-27.

## Tujuan

Menyiapkan aset untuk redesign portfolio Flutter sebelum perubahan UI/kode aplikasi. Referensi komposisi dan motion: `docs/design/landonorris-ui-ux-study.md`, tanpa menyalin identitas atau aset Lando.

## Arah yang dipilih

- Editorial teal dengan identitas portfolio sendiri.
- Charcoal `#172321`, off-white `#F3F0E7`, teal `#0F766E`, mint `#5EEAD4` untuk aksen pada latar gelap.
- Portrait 2D berlapis dipilih sebagai pendekatan produksi yang direkomendasikan; model wajah 3D ditunda.
- Dibanding produksi 3D, 2D berlapis lebih langsung berguna untuk reveal, masking, dan parallax Flutter tanpa rekonstruksi wajah dari satu foto.

## Sumber dan batasan

- Gunakan `assets/images/profile_portrait.png` untuk wajah, serta `assets/images/profile_line_art.png` sebagai referensi line art yang sudah ada.
- Pertahankan wajah, rambut, pakaian, dan proporsi. Tidak melakukan generative fill untuk mengarang wajah/tubuh atau mengirim foto ke layanan generatif eksternal.
- Jangan menimpa file asli, mengubah `pubspec.yaml`/kode aplikasi, memasang paket, deploy, atau commit.
- Tidak membuat logo, tanda tangan palsu, statistik, atau proyek rekaan.
- Cover proyek ditunda sampai screenshot karya asli dipilih.
- Jangan menimpa dokumen desain/proyek lain yang terbuka di aplikasi MCP.

## Keluaran

Root: `assets/redesign/editorial_teal/`, dengan folder `portraits/`, `vectors/`, `motion/`, `sources/`, `previews/`.

1. Portrait transparan warna dan monokrom, dengan alignment sama.
2. Line art bersih untuk latar terang dan gelap.
3. Crop desktop/mobile tanpa upscale berlebihan.
4. Frame galeri dan reveal mask SVG.
5. Aksen garis/coretan abstrak, bukan signature.
6. Preview motion pendek line art menjadi portrait, plus fallback statis.
7. Asset sheet, manifest dimensi/kegunaan dan sumber editable.

Preview motion adalah referensi timing/komposisi, bukan implementasi scroll interaktif atau integrasi Rive/Flutter.

## Validasi

- Periksa hasil masking pada background charcoal dan off-white: rambut tidak terpotong, kemeja tidak ikut hilang, halo tidak mencolok.
- Bandingkan alignment portrait warna/monokrom/line art agar transisi tidak meloncat.
- Pastikan wajah tidak berubah atau terdistorsi oleh crop.
- Periksa SVG, alpha gambar, ukuran, dan file sumber yang dapat dibuka.
- Periksa preview motion pada awal, tengah, akhir; fallback menunjukkan komposisi akhir tanpa gerak.
- Semua asset dilabeli berdasarkan kesiapan; jangan menyebut model 3D atau cover proyek sudah dibuat.

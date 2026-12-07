# Portrait toga v4

Sumber: gambar edit AI yang dibuat pengguna di luar sesi Droid, lalu dilampirkan pada 2026-10-27. Ini bukan foto dokumentasi wisuda asli. Identitas model dan proses generasi eksternal tidak diverifikasi.

## Aset

- `portrait-toga-user.jpeg`: salinan byte-for-byte unggahan pengguna, 768 × 1024, latar putih. SHA-256 `0a618a193e4ec5f07c89b1f784c013ceb377586be80d3759a7a4ef2b989cdf3e`.
- `portrait-toga.png`: cutout RGBA pada canvas 1086 × 1448. SHA-256 `ed1aa2eacd74448402e9c5b853e54ed31c7b70020e43f45224eae26039c19f61`.
- `qa-run.log`: output runner pengujian lokal; bukan aset runtime.

Latar dihapus lokal memakai System.Drawing: flood fill dari tepi untuk piksel hampir putih (minimum kanal >225, rentang kanal <25), lalu interpolasi bicubic ke ukuran canvas portrait. Mask dikikis hingga dua piksel output pada batas transparan untuk mengurangi halo putih JPEG. Batas halus rambut/rumbai tetap dibatasi kompresi sumber, bukan hasil segmentasi rambut berbasis model.

Ukuran dinaikkan dari 768 × 1024 ke 1086 × 1448 untuk registrasi tekstur. Ini interpolasi, bukan penambahan detail atau peningkatan kualitas AI. Tidak ada perubahan bentuk wajah, retouch, pemindaian atau generasi gambar baru di tahap lokal. Posisi dinormalisasi pada canvas 3:4 yang sama; keselarasan wajah diperiksa secara visual, bukan registrasi landmark anatomis.

Warna turquoise, oranye dan emas dipertahankan sebagai bagian pakaian yang dikirim pengguna, bukan perluasan warna komponen UI. Toga menggantikan kacamata sesuai revisi pengguna. Foto jas, SVG kacamata dan preview lama tidak ditimpa.

## Pemakaian

Shader memakai crossfade dua portrait dengan alpha premultiplied pada perhitungan campuran, kemudian mengembalikan straight alpha ke canvas. Saat toga penuh, siluet jas hilang, termasuk daerah jas yang tidak tertutup siluet toga. Mode statis menyembunyikan jas dan menampilkan cutout toga, bukan menumpuk keduanya.

Depth map tetap estimasi artistik lama, bukan kedalaman topi/jubah yang akurat. Hover mengikuti mask gambar aktif agar topi/rumbai tidak kehilangan reveal hanya karena berada di luar siluet jas. Tombol **Tampilkan toga/Kembali ke jas**, G dan Escape tetap tersedia. Liquid mempertahankan reveal parsial saat idle, dengan tombol jeda dan reduced motion.

Framing mobile diperkecil agar ujung topi tidak terpotong. Tidak ada unggahan jaringan, paket baru, integrasi Flutter atau deployment dalam revisi lokal ini.

## Bukti verifikasi

Runner `../verify-toga-v4.mjs` dan harness `../verify-toga-v4.html` terpisah dari revisi historis. Laporan `../verification-toga-v4.json`: 93 lulus, 0 gagal pada Chrome headless SwiftShader.

Termasuk 89 regresi sebelumnya yang disesuaikan untuk kontrol toga, ditambah pemeriksaan alpha siluet jas hilang, area topi/jubah menjadi opaque, topi mobile muat, dan mode statis benar-benar mengganti jas. Runner tidak menulis laporan v3 atau preview kacamata lama.

Satu run antara menemukan live reduced-motion tidak menyinkronkan renderer. Guard di awal frame kini menyinkronkan state jika preferensi reduced motion terdeteksi. Run lengkap setelah perubahan lulus; penyebab keterlambatan event media belum dipastikan.

Batas browser/perangkat: visibilitas memakai override `document.hidden`, bukan tab OS native; belum ada tes perangkat fisik, Safari/iOS, screen reader, zoom 200% atau benchmark GPU/FPS. Pengguna tetap perlu menyetujui kecocokan wajah dan hasil visual transisi.

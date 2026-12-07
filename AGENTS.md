# wryck_porto

## Referensi untuk redesign berikutnya

- Pengguna meminta studi UI/UX `https://landonorris.com/` disimpan sedetail mungkin untuk redesign portfolio ini (2026-10-27).
- Sebelum merencanakan atau mengimplementasikan redesign, baca `docs/design/landonorris-ui-ux-study.md` dan lihat screenshot di `docs/design/reference-assets/landonorris/`.
- Studi tersebut adalah referensi pengamatan, bukan spesifikasi final atau izin menyalin merek, foto, font, model 3D, kode, maupun konten Lando Norris.
- Pertahankan pelajaran utamanya: komposisi editorial, hierarki tipografi yang kuat, ritme antarbagian, motion yang terkoordinasi, serta adaptasi mobile yang disengaja. Jangan mereduksinya menjadi warna neon dan fade-up seragam.
- Identitas portfolio, palet final, struktur final, aset, tingkat motion, dan cakupan 3D masih perlu disepakati. Jangan menganggap semuanya sudah dipilih.
- Proyek saat ini menggunakan Flutter. Belum ada keputusan migrasi ke React/Next.js atau penambahan renderer 3D. Jangan mengubah stack atau memasang paket hanya karena situs referensi menggunakannya.
- Bedakan bukti visual, detail dari kode publik, interpretasi desain, dan usulan adaptasi. Jangan mengklaim setiap animasi atau state situs referensi sudah diuji.

## Batasan pekerjaan

- Periksa status Git sebelum mengedit dan pertahankan perubahan pengguna.
- Baca `README.md` serta `pubspec.yaml` untuk konteks aplikasi dan dependensi.
- Dalam redesign, inventarisasi dan pertahankan fungsi yang ada kecuali pengguna menyetujui penghapusannya: konten portfolio, navigasi/tab, pencarian/filter proyek, deep link, ID/EN, tema, kontak/CV, preview lampiran, dan panel admin.
- Referensi desain tidak mengizinkan deploy, commit, perubahan Firebase, atau penggantian data portfolio.
- Uji layout berdasarkan lebar jendela, mouse/touch/keyboard, fokus, reduced motion, serta loading/error/fallback. Jadikan catatan masalah aksesibilitas situs referensi sebagai hal yang diperbaiki, bukan ditiru.

## Memori proyek

- Dokumentasi dalam repository adalah rujukan utama, bukan ingatan percakapan.
- Jika memory MCP tersedia, cari namespace `wryck_porto`; gunakan memori sebagai penunjuk lalu periksa dokumen terkini.

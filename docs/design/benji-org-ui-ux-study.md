# Studi UI/UX Benji.org

Tanggal observasi: 2026-11-19.

## Cakupan dan bukti

Sitemap publik memuat beranda dan delapan artikel. Teks serta struktur tautan diperiksa untuk semua sembilan URL; DOM, ukuran elemen, gaya terhitung, dan screenshot diperiksa pada beranda desktop dan mobile serta artikel `/stageshow` desktop.

Screenshot tersimpan di `docs/design/reference-assets/benji/`:

- `home-desktop.png` — beranda lebar.
- `home-mobile-390.png` — beranda pada viewport 390 px.
- `stageshow-desktop.png` — halaman artikel dengan daftar isi di sisi kiri.

Observasi ini tidak mengklaim semua media, animasi, atau interaksi di seluruh artikel telah diuji.

## Peta halaman

| URL | Isi yang diamati |
| --- | --- |
| `/` | Profil singkat dan indeks tulisan berdasarkan tahun. |
| `/stageshow` | Artikel panjang tentang proses, layout, motion, dan contoh antarmuka. |
| `/drawesome` | Artikel alat gambar dan konfigurasi toolbar. |
| `/liveline` | Artikel komponen grafik realtime dan opsi tampilannya. |
| `/agentation` | Artikel alat feedback visual dan contoh interaksi. |
| `/annotating` | Artikel tentang memberi arahan visual untuk agen. |
| `/morphing-icons-with-claude` | Artikel animasi transformasi ikon. |
| `/honkish` | Artikel tentang karakter dan detail interaksi Honk. |
| `/family-values` | Artikel nilai desain Family: simplicity, fluidity, dan delight. |

## Pola visual yang teramati

- Kolom baca berpusat dengan lebar sekitar 550 px. Beranda desktop mulai sekitar 80 px dari atas; beranda mobile memakai ruang tepi 24 px dan mulai sekitar 32 px dari atas.
- Inter dipakai dengan skala rapat. Teks utama 14 px dengan line-height 20 px; nama halaman 14 px, weight 500. Metadata dan label bagian lebih redup.
- Latar hampir putih `#fdfdfc`, teks `#111111`, serta divider tipis abu-abu. Tautan tetap berupa teks dengan garis bawah.
- Indeks tulisan memakai baris sekitar 41 px, tahun di kiri, judul di tengah, tanggal di kanan. Tahun menjadi kelompok, bukan kartu.
- Artikel mempertahankan kolom baca yang sama, dengan tautan kembali dan daftar isi pada sisi kiri desktop. Gambar dan contoh produk mengalir dalam artikel saat dibutuhkan.
- Spasi muncul di antara paragraf dan bagian; permukaan dekoratif, bayangan, serta warna aksen tidak mendominasi.

## Adaptasi untuk portfolio

Implementasi mempertahankan identitas, isi, foto, dan data milik portfolio; pola yang diadaptasi adalah kolom baca, tipografi, warna netral, divider, indeks berdasarkan tahun, serta daftar isi detail. Benji.org tidak dipakai sebagai sumber foto, merek, tulisan, kode, atau aset produksi.

Pencarian/filter, navigasi bagian, ID/EN, tema, kontak/CV, preview lampiran, deep link, dan admin tetap bagian dari aplikasi. Aksesibilitas portfolio memakai target interaksi yang layak untuk keyboard/touch dan kontras teks yang terbaca; pembatasan zoom dari metadata referensi tidak diadopsi.

### Adaptasi portfolio terbaru (2026-11-19)

Tautan teks eksternal pada portfolio mencerah saat hover/fokus dan mendapat garis bawah yang sangat tipis; bidang warna di belakangnya tetap dihilangkan. Indeks proyek menampilkan judul pada baris dengan divider tipis, serta label `New` untuk proyek terbaru. Label kategori tampil pada detail proyek. Halaman detail menyajikan lampiran yang dapat di-embed langsung dengan tautan sumber sebagai fallback. Footer menampilkan waktu Jakarta yang diperbarui setiap menit dan ilustrasi wajah kecil dengan gerak lembut yang berhenti saat reduced motion aktif. Identitas, foto, isi, dan aset produksi tetap milik portfolio.

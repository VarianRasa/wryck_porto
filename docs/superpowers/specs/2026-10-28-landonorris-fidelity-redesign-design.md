# Rancangan redesign: replika sistem visual landonorris.com

**Tanggal:** 2026-10-28
**Status:** arah disetujui pengguna ("persis seperti web landonorris"), rincian di bawah menunggu eksekusi.
**Baseline:** redesign editorial teal yang sudah ada di working tree (belum di-commit).

## 1. Tujuan

Membuat portofolio ini terasa seperti pengalaman membuka `landonorris.com`: editorial, berani, dan hidup. Yang direplikasi adalah **sistem visual dan perilakunya**, bukan aset atau identitas Lando Norris.

Ukuran keberhasilan:

1. Dalam 5 detik pertama, halaman terasa mahal dan spesifik — bukan template portfolio.
2. Setiap bab punya komposisi yang berbeda; tidak ada section yang terasa diulang.
3. Scroll terasa punya ritme: padat → lapang → padat, terang → gelap → lime.
4. Di mobile, layout punya keputusan sendiri, bukan desktop yang ditumpuk.
5. Semua fungsi lama tetap berjalan.

## 2. Batas

**Disalin (prinsip, bukan aset):** komposisi asimetris, skala tipografi ekstrem, campuran sans/serif, ritme warna, garis kontur, frame berlekuk, menu fullscreen, motion terikat scroll.

**Tidak disalin:** foto Lando, font Brier, logo/nama Lando, model 3D, kode produksi, teks situs. Tidak ada deploy, commit, atau perubahan Firebase dalam pekerjaan ini.

**Pengganti:** portrait milik pemilik, Mona Sans (sudah ada), serif editorial berlisensi OFL, hero berlapis 2D + shader portrait yang sudah ada (`web/portrait`), konten dari `lib/data/portfolio_content.dart`.

## 3. Bukti

- Studi: `docs/design/landonorris-ui-ux-study.md`
- Capture 2026-10-28: `docs/design/reference-assets/landonorris/live-2026-10-28/` (43 file)
- Batasan: tidak ada rekaman video (`ffmpeg` tidak terpasang); timing motion adalah usulan, bukan hasil pengukuran ulang.

## 4. Token desain

### Warna

| Peran | Nilai | Pemakaian |
|---|---|---|
| Paper | `#F4F4ED` | latar utama terang |
| Ink | `#111112` | teks, band hitam |
| Olive | `#282C20` | band manifesto, menu, footer |
| Lime | `#D2FF00` | aksen, highlighter, CTA, garis footer |
| Lime off | `#B2C73A` | aksen sekunder, hover |
| Sage | `#B4B8A5` | metadata di latar gelap |
| Cream | `#EFEFE5` | panel terang di dalam band gelap |
| Hairline | `ink @ 18%` / `paper @ 22%` | garis 1 px |

Aturan: lime tidak pernah menjadi latar satu halaman penuh kecuali CTA band dan splash. Lime bekerja karena langka.

### Tipografi

Mona Sans variable (200–900) untuk semua teks. Serif editorial untuk aksen kata/frasa, bukan heading penuh.

| Peran | Desktop | Mobile | Line-height | Tracking | Weight |
|---|---|---|---|---|---|
| Display XL | 148 | 64 | 0.86 | -0.04em | 800 |
| Display L | 104 | 52 | 0.90 | -0.035em | 800 |
| Display M | 72 | 40 | 0.94 | -0.03em | 750 |
| Heading | 44 | 30 | 1.02 | -0.02em | 700 |
| Body L | 22 | 18 | 1.35 | -0.01em | 400 |
| Body | 16 | 15 | 1.55 | 0 | 400 |
| Meta | 11 | 10 | 1.2 | 0.14em | 600, uppercase |

Serif: **Instrument Serif** (OFL) — di-bundle lokal, bukan fetch runtime. Fallback: Georgia.

### Grid dan spasi

- Maksimum konten 1440 px; margin 48 px desktop, 20 px mobile; gutter 24/16.
- Skala spasi 8 px: 8, 16, 24, 32, 48, 64, 96, 128, 160.
- Padding section: 128–160 px desktop, 64–88 px mobile.
- Sudut: 0–4 px untuk elemen editorial; 28 px hanya untuk panel footer.
- Garis: 1 px, bukan shadow. Shadow hanya untuk elemen mengambang (menu, dialog).

## 5. Peta bab

Anchor lama dipertahankan: `home`, `projects`, `about`, `skills`, `career`, `contact`.

| # | Bab | Anchor | Latar | Fungsi |
|---|---|---|---|---|
| 0 | Splash | — | Lime | Identitas + transisi masuk |
| 1 | Hero | `home` | Paper | Wajah, nama, status, pekerjaan terbaru |
| 2 | Marquee | — | Paper | Jembatan tipografi |
| 3 | Manifesto | `about` | Olive | Siapa, dengan highlighter lime |
| 4 | Galeri | (dalam `about`) | Paper | Momen personal, caption lokasi/tahun |
| 5 | Dua pintu | — | Olive | KARYA → projects, PERSONAL → galeri |
| 6 | Featured work | — | Paper | 2 proyek unggulan, full-bleed |
| 7 | Koleksi proyek | `projects` | Paper | 9 proyek, frame berlekuk, filter + search |
| 8 | Statistik | — | Black | Angka raksasa |
| 9 | Toolkit | `skills` | Cream | Marquee tools + klaster skill |
| 10 | Karier | `career` | Paper | Timeline bergaris |
| 11 | CTA | — | Lime | CV + kontak |
| 12 | Footer | `contact` | Olive | Slogan raksasa, kontak, sosial |

Alasan tetap satu halaman: deep link, tab, dan panel admin yang ada bergantung pada anchor. Multi-halaman ala referensi bisa dipertimbangkan terpisah, tetapi bukan bagian pekerjaan ini.

## 6. Spesifikasi per bab

### 0. Splash

- Latar lime penuh, wordmark `WRYCK` di tengah, label `MEMUAT PORTOFOLIO` / `LOADING PORTFOLIO`.
- Durasi 900 ms, lalu wipe ke atas. `prefers-reduced-motion` → langsung hilang.
- Tidak ada spinner generik.

### 1. Hero

Desktop:

- Grid 12 kolom. Kiri 5 kolom: meta kecil (`JAKARTA, ID` / `TERBUKA UNTUK KERJA`), nama `MUHAMMAD VARIAN WARRICK` dalam 3 baris Display XL, satu baris ringkas Body L, dua CTA (Lihat karya, Unduh CV).
- Kanan 7 kolom: portrait stage dengan shader liquid yang sudah ada, tinggi 78–86 vh, dipotong tepi kanan.
- Di belakang portrait: 2–3 garis kontur lime tipis dan satu lingkaran besar.
- Bawah: strip metadata (`TERBARU — SMART EMPLOYEE JSC REDESIGN`, `2026`, `SCROLL ↓`).

Mobile:

- Nama Display XL 64 px, 4 baris, menempel kiri.
- Portrait di bawah nama, tinggi 52 vh, bleed kanan.
- CTA menjadi dua tombol penuh lebar.

Motion: nama masuk per baris (translateY 40 → 0, 700 ms, stagger 90 ms). Portrait fade + scale 1.04 → 1 dalam 1200 ms. Pointer parallax maksimum 12 px.

### 2. Marquee

- Satu baris Display L uppercase, 28 detik linear, berulang.
- Isi: `INFORMATION SYSTEMS · UI/UX · MOBILE · WEB · DATA · JAKARTA ·`
- Pemisah berupa titik lime.
- Berhenti saat `prefers-reduced-motion`; pause saat hover/focus.

### 3. Manifesto

- Band olive penuh, teks paper.
- 3–4 baris Display M, kata kunci diberi highlighter lime (bukan warna teks).
- Kata yang disorot: `user-centered`, `data-driven`, `UI/UX`.
- Satu inset portrait kecil (240×300) menempel kanan bawah, caption `UPNVJ, 2026`.
- Signature/coretan SVG di kiri bawah.

Motion: highlighter tumbuh dari kiri (width 0 → 100%, 500 ms) saat baris masuk viewport; teks naik 24 px.

### 4. Galeri

- 6–8 gambar, tinggi dan lebar tidak seragam, offset vertikal 0–120 px.
- Caption meta kecil di bawah setiap gambar: lokasi + tahun.
- Desktop: dua baris asimetris + satu gambar full-bleed.
- Mobile: satu kolom dengan dua gambar saling tumpang tindih 24 px.
- Placeholder sampai foto baru dikirim: crop portrait yang ada + screenshot proyek, ditandai `FOTO SEMENTARA` di caption.

Motion: tiap gambar reveal 700 ms, stagger 80 ms; parallax ringan 0.06.

### 5. Dua pintu

- Dua panel berdampingan, tinggi 70 vh.
- Kiri: `01 / KARYA` — daftar proyek, latar paper, hover menampilkan thumbnail.
- Kanan: `02 / PERSONAL` — latar olive, hover menampilkan portrait.
- Klik: KARYA → `projects`; PERSONAL → galeri.
- Di mobile: dua panel bertumpuk, masing-masing 45 vh.

### 6. Featured work

- Dua entri, bergantian kiri/kanan.
- Gambar 7 kolom, teks 4 kolom; judul Display L, kategori meta, satu paragraf Body.
- Nomor proyek raksasa (120 px) di belakang gambar, warna hairline.

### 7. Koleksi proyek

- Header: `KARYA / 09` + filter chips + search (fungsi lama).
- Grid 3 kolom desktop, 2 tablet, 1 mobile.
- Setiap kartu: frame outline dengan lekukan 14 px di sudut kanan bawah (CustomPainter), gambar 4:3, judul Heading, tahun + kategori meta.
- Hover: gambar scale 1.03, frame berubah lime, judul bergeser 4 px.
- Fokus keyboard: outline lime 2 px, bukan hover-only.
- Empty state dan error state dipertahankan.

### 8. Statistik

- Band hitam, 4 angka Display XL: `09` proyek, `01` internship, `03` sertifikasi, `04` tahun.
- Label meta di bawah angka, garis pemisah vertikal hairline.
- Angka menghitung naik 900 ms saat masuk viewport (reduced motion: langsung).

### 9. Toolkit

- Marquee besar nama tools (Figma, Flutter, Dart, Python, SQL, Firebase, Git, ...).
- Di bawahnya 3 kolom klaster: Design, Build, Data.
- Tag skill sebagai outline chip, bukan pill penuh.

### 10. Karier

- Baris bergaris, tahun Display M di kiri, peran + organisasi di kanan.
- Hover: baris bergeser 8 px, garis menjadi lime.
- Data dari entri pendidikan, internship, volunteering.

### 11. CTA

- Band lime penuh. `PUNYA IDE?` Display XL, subjek Body L.
- Dua tombol: `Mulai percakapan` (ink) dan `Unduh CV` (outline ink).
- Kontak cepat: email + LinkedIn.

### 12. Footer

- Panel olive dengan sudut atas 28 px dan garis lime 2 px di tepi atas.
- Slogan `LET'S BUILD SOMETHING.` Display L.
- Kolom: navigasi, kontak, sosial.
- Baris bawah: copyright, `Dibuat dengan Flutter`, kembali ke atas.
- Helm dekoratif diganti potongan portrait line-art.

## 7. Motion

| Elemen | Durasi | Easing | Catatan |
|---|---|---|---|
| Splash | 900 ms | `easeInOutCubic` | wipe, bukan fade |
| Menu buka | 620 ms | `[0.76, 0, 0.24, 1]` | ellipse clip dari tombol |
| Menu tutup | 420 ms | `easeInCubic` | reverse |
| Reveal teks | 700 ms | `easeOutCubic` | stagger 80–90 ms |
| Highlighter | 500 ms | `easeOutCubic` | width 0 → 100% |
| Marquee | 28 s | linear | pause on hover/focus |
| Hover kartu | 220 ms | `easeOut` | scale 1.03 |
| Angka | 900 ms | `easeOutCubic` | count-up |
| Parallax | — | lerp 0.08 | maksimum 12 px |

Semua motion dimatikan atau dipersingkat di `MediaQuery.disableAnimations`.

## 8. Foto yang dibutuhkan

Kirim 8–15 file, sisi terpanjang minimal 2000 px, JPG/PNG, tanpa filter berat.

1. Portrait close-up, latar polos, landscape 3:2 (hero alternatif)
2. Portrait setengah badan, vertikal 4:5
3. Portrait duduk di meja kerja, 3:2
4. Detail tangan di keyboard / laptop
5. Meja kerja lebar
6. Whiteboard / sketsa / diagram
7. Jalanan Jakarta / commute
8. Momen tim / kolaborasi
9. Layar berisi desain Figma
10. Tekstur (kertas, beton, kain)
11. Candid / tertawa
12. Portrait cahaya keras, profil samping

Sampai foto dikirim, slot galeri memakai crop portrait yang ada dan diberi caption `FOTO SEMENTARA`.

## 9. Fungsi yang wajib tetap jalan

- Navigasi/tab dan anchor
- Pencarian + filter proyek
- Deep link ke detail proyek
- ID/EN
- Tema terang/gelap
- Kontak, WhatsApp, email, LinkedIn, CV
- Preview lampiran
- Panel admin
- Loading/error/empty state
- Keyboard, fokus, reduced motion

## 10. Aksesibilitas

Referensi punya cacat yang tidak boleh ditiru:

- Menu **harus** tertutup dengan Escape dan mengembalikan fokus ke pemicu.
- Semua baris/tombol harus bisa difokus dan diaktifkan keyboard.
- Metadata minimum 12 px di web (bukan 8–10 px).
- Kontras teks di atas lime: ink, bukan putih.
- Gambar dekoratif `aria-hidden`; gambar bermakna punya alt.
- Target sentuh minimum 44×44 px.
- Skip link ke konten utama.

## 11. Performa

- Shader portrait dipertahankan tetapi dibatasi DPR 2 dan di-pause saat keluar viewport.
- `RepaintBoundary` pada marquee dan shader.
- Tidak ada blur besar atau shadow berlapis.
- Gambar `cacheWidth` sesuai ukuran render.
- Target: tidak ada jank saat scroll di laptop kelas menengah.

## 12. Kriteria selesai

1. Semua bab di atas ada dan dapat dicapai dari menu.
2. Tidak ada section yang memakai komposisi identik.
3. Mobile 390 px tidak overflow dan punya layout sendiri.
4. Keyboard: menu, filter, kartu proyek, CTA dapat dioperasikan tanpa mouse.
5. Reduced motion: tidak ada animasi yang tersisa selain perubahan state.
6. `flutter analyze` bersih, seluruh test lulus.
7. Screenshot desktop + mobile disimpan ke `assets/redesign/editorial_teal/previews/`.

## 13. Terbuka

- Foto final dari pemilik.
- Apakah Instrument Serif disetujui sebagai pengganti Brier (lisensi OFL, di-bundle lokal).
- Apakah halaman terpisah ala referensi diinginkan nanti; bukan bagian pekerjaan ini.

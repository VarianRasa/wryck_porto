# DESIGN.md

> **Judul:** Minimal Editorial Portfolio — UI/UX Blueprint  
> **Referensi utama:** https://benji.org/  
> **Tanggal riset:** 10 November 2026  
> **Tujuan:** Panduan bagi desainer dan AI coding agent untuk membangun situs personal, portofolio, atau blog editorial yang mengambil prinsip desain dari benji.org tanpa menyalin identitas, konten, maupun aset milik pemiliknya.  
> **Status:** Research-informed design specification, bukan salinan kode/CSS asli.

---

## 1. Ringkasan eksekutif

Benji.org adalah contoh **minimal editorial / content-first personal website**. Situs menggunakan komposisi satu kolom yang ramping, latar sangat terang, teks sans-serif sederhana, sedikit elemen dekoratif, dan hirarki visual melalui tipografi serta ruang kosong. Homepage mengenalkan pemilik situs melalui paragraf singkat, lalu menampilkan daftar tulisan berdasarkan tahun. Halaman detail berfungsi sebagai artikel editorial yang dapat menampung dokumentasi, kode, ilustrasi, demo interaktif, dan catatan kaki.

**Karakter desain:** tenang · presisi · sederhana · personal · teknis · elegan · tipografis.

**Arah desain yang diadopsi:** bangun pengalaman yang membuat konten, tulisan, dan karya menjadi pusat perhatian. Prioritaskan keterbacaan serta kemudahan berpindah dari indeks tulisan ke artikelnya.

**Bukan arah desain:** hero raksasa, foto profil dominan, gradient besar, efek glassmorphism, kartu tiga dimensi, animasi berlebihan, navigasi kompleks, atau CTA mencolok di homepage.

## 2. Metode, bukti, dan batasan

### 2.1 Yang teramati / terverifikasi

| Temuan | Dasar pengamatan | Tingkat keyakinan |
|---|---|---|
| Homepage mengenalkan profil lewat teks dan paragraf, diikuti bagian `Writing` | Halaman live https://benji.org/ | Tinggi |
| Artikel dikelompokkan berdasarkan tahun, dengan judul dan tanggal ringkas | Screenshot arsip 27 Okt 2026 + konten halaman live | Tinggi |
| Layout sempit, terpusat, dominan latar off-white dan whitespace | Screenshot arsip https://media.arche.directory/shots/benji-full.webp?v=065e704c93 | Tinggi |
| Palet monokrom dan font Inter | Analisis https://arche.directory/sites/benji | Tinggi untuk kategori; menengah untuk perincian warna |
| Warna latar pertama sekitar `#FCFCFB` | Pengamatan pihak ketiga pada Arche Directory | Menengah |
| Halaman artikel memiliki tautan `Index`, judul, tanggal, konten panjang dan demo | https://benji.org/drawesome, https://benji.org/liveline | Tinggi |
| Beberapa artikel berisi heading, code block, divider, footnotes | Halaman artikel yang dirujuk | Tinggi |
| Intro, hover, easing, stagger disebut sebagai teknik | Klasifikasi Arche Directory | Menengah; durasi/kurva tidak terverifikasi |
| Next.js/React, Framer Motion, Radix UI, Inter dilaporkan sebagai stack | https://save.design/analyze/benji-org | Menengah; informasi pihak ketiga |

### 2.2 Hal yang **bukan** hasil ekstraksi CSS aktual

Ukuran font, `max-width`, breakpoints, ukuran grid, warna teks, radius, durasi animasi, shadow, dan perilaku hover spesifik pada dokumen ini adalah **usulan desain yang diinspirasi referensi**, kecuali secara eksplisit diberi label terverifikasi. Situs tidak diaudit melalui DevTools maupun tangkapan layar interaksi langsung pada setiap viewport. Oleh karena itu, jangan menyebut nilai token ini sebagai nilai CSS resmi benji.org.

### 2.3 Perbedaan snapshot

Screenshot arsip bertanggal **27 Oktober 2026**; homepage live yang diperiksa pada **10 November 2026** memuat tulisan **Stageshow (31 Oktober 2026)**. Daftar artikel dapat berubah, sehingga gunakan model data dinamis, bukan daftar hard-coded.

---

## 3. Prinsip UI/UX

1. **Content over chrome.** Konten harus terlihat sebelum dekorasi. Kurangi elemen UI yang tidak diperlukan.
2. **A narrow, readable measure.** Baris teks dan indeks artikel tetap nyaman dibaca; jangan memaksa konten melebar mengikuti layar.
3. **Whitespace is hierarchy.** Bedakan blok konten dengan jarak, bukan kartu dan warna tambahan.
4. **Editorial, not promotional.** Halaman terasa seperti halaman pribadi yang dirawat, bukan landing page penjualan.
5. **Text links are the interface.** Navigasi dibangun terutama dengan tautan teks yang jelas dan responsif.
6. **Progressive complexity.** Homepage sederhana; elemen kompleks hanya hadir ketika artikel memang membutuhkan demo atau interaksi.
7. **Motion with purpose.** Animasi mengkomunikasikan perubahan keadaan atau kontinuitas, tidak menjadi pusat perhatian.
8. **Calm defaults, accessible states.** Tampilan default tenang; hover, fokus keyboard, error, loading, dan reduced-motion tetap jelas.

---

## 4. Information architecture

```text
/
├─ Identitas personal
│  ├─ Nama
│  ├─ Tanggal pembaruan (opsional)
│  ├─ Narasi perkenalan / pekerjaan / pengalaman
│  └─ Tautan inline untuk proyek, sosial, kontak
├─ Writing
│  ├─ 2026
│  │  ├─ Artikel terbaru
│  │  └─ Artikel lainnya
│  ├─ 2025
│  └─ 2024
└─ Footer
   └─ Informasi mikro / waktu lokal (opsional)

/[article-slug]
├─ Tautan kembali: Index
├─ Judul artikel
├─ Tanggal publikasi
├─ Lead / pengantar
├─ Konten editorial
│  ├─ Section / subsection
│  ├─ Media atau demo (jika relevan)
│  ├─ Kode / tabel / list (jika relevan)
│  └─ Catatan kaki / referensi
└─ Navigasi kembali ke indeks
```

**Sasaran pengguna:** perekrut, sesama desainer, developer, pembaca, atau calon kolaborator yang ingin dengan cepat memahami profil pemilik dan membaca tulisannya.

**Tugas pengguna utama:** memahami siapa pemilik situs; membuka karya/artikel; menghubungi pemilik situs; kembali ke indeks setelah selesai membaca.

---

## 5. Homepage — struktur layar

### 5.1 Kontainer

- Satu kolom utama, **terpusat secara horizontal** pada desktop.
- Usulan lebar maksimal konten homepage: `560px`.
- Latar halaman `#FCFCFB` sebagai perkiraan yang didukung sumber sekunder.
- Konten dimulai cukup jauh dari tepi atas, namun tanpa hero full-height.
- Perataan teks **rata kiri** dalam kontainer, bukan teks terpusat.
- Tidak perlu header navigasi global jika tidak terdapat lebih dari satu area tingkat atas.

### 5.2 Header identitas

- Nama dalam ukuran body yang tegas dan ringkas, bukan display heading superbesar.
- Metadata pembaruan berada tepat di bawah nama dengan warna lebih redup.
- Rangkaian paragraf intro menjelaskan lokasi, peran, pengalaman, proyek, dan tautan kontak.
- Tautan berada di dalam kalimat, sehingga paragraf tetap mengalir secara natural.
- Jarak sebelum Writing lebih besar daripada jarak antarparagraf.

### 5.3 Indeks tulisan

- Heading kecil `Writing` dengan warna sekunder.
- Data dibagi per tahun, dikelompokkan dari terbaru ke terlama.
- Setiap baris secara konseptual memiliki tiga area: **tahun**, **judul**, **tanggal**.
- Tahun dapat muncul hanya pada baris pertama dari kelompok; ruang berikutnya tetap selaras dengan kolom judul.
- Judul adalah area interaksi utama, sedangkan tanggal adalah metadata.
- Divider tipis dapat memisahkan baris. Hindari borders tebal, badges besar, dan card shadows.
- Untuk tulisan terbaru, indikator `New` opsional, tetapi jangan sampai merusak keseimbangan visual.

### 5.4 Footer kecil

- Beri jarak dari indeks dengan divider atau whitespace.
- Keterangan waktu lokal seperti `10:42 AM in [City]` dapat dipakai bila relevan.
- Fungsinya memberi sentuhan personal, bukan menjadi elemen utama.
- Jika diimplementasikan, lokasi harus berasal dari profil publik yang dipilih pemilik situs, bukan geolokasi pengunjung.

### 5.5 Wireframe konseptual (bukan pengukuran piksel)

```text
                ┌───────────────────────────────────────┐
                │ Your Name                             │
                │ Updated Nov 10, 2026                 │
                │                                       │
                │ I design and build digital products.  │
                │ More about my work and approach...    │
                │                                       │
                │ I've worked on projects such as       │
                │ Project A, Project B, and Project C.  │
                │                                       │
                │ Find me on GitHub or email me.        │
                │                                       │
                │ Writing                               │
                │ ───────────────────────────────────── │
                │ 2026    Article title           10/11│
                │         Another article         02/10│
                │ 2025    Selected notes          14/06│
                │ 2024    Early experiments       08/07│
                │                                       │
                │ ───                                   │
                │ 6:10 PM in Jakarta                   │
                └───────────────────────────────────────┘
```

**Catatan:** isi wireframe hanya contoh untuk proyek baru; jangan gunakan biografi, kontak, atau nama produk milik Benji sebagai identitas baru.

---

## 6. Template artikel

Halaman artikel di benji.org menunjukkan bahwa bahasa visual sederhana dapat hidup berdampingan dengan eksperimen UI yang kompleks. Artikel Drawesome dan Liveline menggunakan pola editorial yang konsisten: tautan `Index`, judul, tanggal, lead, section, divider, blok kode, demo, dan catatan kaki. Referensi: https://benji.org/drawesome dan https://benji.org/liveline.

### 6.1 Struktur yang direkomendasikan

1. **Back link:** `← Index` atau `Index` pada bagian atas, selalu dapat dijangkau keyboard.
2. **Article title:** judul yang lebih besar daripada identitas di homepage, maksimal satu `h1`.
3. **Published date:** menggunakan elemen `<time datetime="...">`.
4. **Lead paragraph:** 1–3 kalimat yang menjawab isi tulisan.
5. **Article body:** heading bertingkat (`h2`/`h3`), paragraf, list, quote, gambar, tabel, kode.
6. **Interactive demo (conditional):** jika membantu mengomunikasikan suatu ide; pastikan fallback statis dan kontrol yang accessible.
7. **Footnotes/references:** anchor dua arah yang membawa pembaca ke catatan dan kembali ke tempat semula.
8. **Return action:** tautan kembali ke indeks atau artikel terkait.

### 6.2 Lebar dan ritme baca

- Usulan lebar maksimal teks artikel: `640px` (boleh dinaikkan ke `680px` jika media interaktif memerlukan ruang).
- Lebar demo atau gambar dapat lebih besar melalui varian `wide` yang tetap punya batas dan tidak menyebabkan horizontal scrolling.
- Body paragraph: sekitar `15–16px` dengan `line-height: 1.65–1.75` (rekomendasi untuk keterbacaan).
- Margin antarparagraf lebih kecil dari jarak sebelum judul section.
- Konten dokumentasi panjang membutuhkan hirarki heading yang jelas; jangan hanya menandalkan perbedaan warna.

### 6.3 Media dan demo interaktif

- Jelaskan tujuan demo dengan satu caption yang singkat.
- Demo tidak boleh menghalangi scroll utama, menyalakan audio otomatis, atau mencuri fokus keyboard.
- Sediakan `Pause` / `Replay` jika animasi berulang atau berjalan lama; gunakan reduced-motion.
- Kode yang cukup panjang memiliki affordance copy yang tidak mengganggu.
- Untuk proyek visual, demo boleh menggunakan warna/efek yang berbeda **di dalam area demo**, sementara chrome editorial tetap netral.

---

## 7. Navigasi dan user flows

### Flow A — Mengenal pemilik

`Open homepage → baca identitas → scan pengalaman / karya → buka tautan proyek atau kontak`.

**Kriteria:** identitas mudah dipahami tanpa scroll panjang; kontak berupa tautan nyata dengan label yang dapat dipahami.

### Flow B — Membaca tulisan

`Open homepage → temukan Writing → pilih tahun / judul → baca artikel → gunakan Index untuk kembali`.

**Kriteria:** posisi tulisan mudah dikenali; tanggal tidak disalahartikan sebagai judul; area klik sesuai dengan label; kembali ke indeks mudah.

### Flow C — Pengunjung mobile

`Open homepage pada 360–390px → baca teks tanpa zoom → scan daftar → pilih artikel → kembali`.

**Kriteria:** tidak ada horizontal overflow; judul artikel panjang dapat wrapping; elemen sentuh tidak saling bertabrakan.

---

## 8. Responsiveness

| Viewport | Perlakuan layout yang direkomendasikan |
|---|---|
| `320–479px` | Padding horizontal `20–24px`; kolom satu; tahun dan tanggal tetap dapat terbaca; judul panjang wrap; jika sempit, metadata tanggal berpindah ke baris kedua |
| `480–767px` | Padding horizontal `28px`; satu kolom; indeks tetap terstruktur |
| `768–1199px` | Kontainer terpusat dengan max-width `560px`; whitespace horizontal luas |
| `≥1200px` | Tetap gunakan kolom sempit; **jangan** mengubah homepage menjadi grid multi-kolom hanya karena viewport besar |

**Aturan:** layout didasarkan pada konten, bukan jumlah kolom dekoratif. Kolom tahun dan tanggal tidak boleh mengambil ruang dari judul sampai terpotong secara tidak wajar.

---

## 9. Interaction & motion behavior

| Komponen | Default | Hover / Focus | Aktivasi |
|---|---|---|---|
| Inline link | Teks utama dengan affordance underline / treatment halus | Underline lebih jelas; fokus keyboard terlihat | Navigasi URL yang relevan |
| Article row | Judul utama + metadata tanggal | Teks/underline atau tint latar sangat lembut | Buka detail artikel |
| Back to index | Label singkat, tidak seperti tombol promosi | Penegasan underline/focus | Navigasi ke `/` |
| Demo controls | Kontrol terbatas sesuai kebutuhan | Target fokus jelas, tooltip bila perlu | Ubah state demo secara nyata |
| Footnote | Nomor kecil yang bisa diklik | Underline / focus | Scroll ke catatan dan sebaliknya |

**Motion yang direkomendasikan (bukan durasi yang diekstraksi dari situs):**

- Link hover: `120–160ms`, `ease-out`.
- Intro opsional: opacity `0 → 1` dan translasi `4–8px` selama `180–260ms`.
- Stagger halus: selisih `30–50ms` untuk blok utama, bukan setiap kata atau baris.
- Reduced motion: matikan translasi dan animasi dekoratif; jangan menggantung konten di opacity `0`.
- Hindari scroll hijacking, parallax berlebihan, bouncing UI, dan reveal yang menghalangi interaksi.

---

## 10. Content design & microcopy

**Tone:** langsung, manusiawi, presisi, ringkas. Tulis dalam orang pertama bila situs adalah portofolio personal.

- Identitas: `Your Name` — tanpa slogan bombastis.
- Metadata: `Updated Nov 10, 2026` — hanya tampil bila benar-benar dipelihara.
- Pengalaman: 3–5 paragraf ringkas yang menghubungkan peran, pengalaman, dan hasil nyata.
- Index label: `Writing` atau `Notes` — gunakan terminologi yang konsisten.
- Date format: konsisten per konteks. Contoh indeks `31/10`; detail `31 October, 2026`.
- `New`: tampil hanya untuk konten yang baru diterbitkan dalam jangka waktu yang ditentukan (misalnya 14 hari); jangan hard-code permanen.
- External link: label harus menginformasikan tujuan; ikon external jika dibutuhkan, tapi bukan satu-satunya sinyal.
- Empty state: `No writing published yet.` lebih baik daripada baris kosong atau data palsu.

---

## 11. Accessibility, performance, SEO

### Aksesibilitas (target WCAG 2.2 AA)

- Gunakan elemen semantik: `<main>`, `<header>`, `<section>`, `<article>`, `<footer>`, `<nav>` jika memang ada navigasi.
- `h1` mewakili judul dokumen; heading level berikutnya tidak meloncat tanpa alasan.
- Kontras teks normal minimal **4.5:1**; teks besar minimal **3:1**.
- Jangan gunakan grey terlalu pucat pada informasi penting. Rekomendasi `#737373` pada `#FCFCFB` mencapai sekitar **4.62:1**.
- Fokus keyboard wajib terlihat, misalnya ring biru `2px` dengan offset; aksen ini dibenarkan untuk aksesibilitas meski gaya utama monokrom.
- Target pointer ideal minimal `24 × 24px` dengan jarak memadai (WCAG 2.2 AA); untuk kontrol sentuh, target `44 × 44px` lebih nyaman.
- Hormati `prefers-reduced-motion`.
- Setiap gambar dan video memiliki alternatif teks / caption; elemen dekoratif tidak dibacakan.
- Anchor footnote dan tombol demo harus dapat dioperasikan lewat keyboard.
- Konten tidak boleh hilang atau rusak saat zoom 200–400%.

### Performance

- Tidak perlu library animasi berat untuk hover/fade sederhana.
- Muat font efisien (subsetting, `font-display: swap`, fallback yang baik).
- Prioritaskan HTML hasil server/static generation untuk indeks dan artikel.
- Lazy-load demo berat dan gambar di bawah viewport, bukan teks utama.
- Tetapkan dimensi media untuk mengurangi layout shift.

### SEO & metadata

- Judul halaman unik, description ringkas, canonical URL, Open Graph.
- Artikel menggunakan `article`, `time`, structured metadata bila sesuai.
- Buat sitemap dan RSS/feed bila akan rutin menerbitkan tulisan.
- Tanggal pembaruan profil tidak boleh keliru dengan tanggal publikasi artikel.

---

## 12. Engineering implementation guide

**Stack tidak harus sama dengan situs referensi.** Jika proyek web memakai React/Next.js, pendekatan berikut cocok:

```text
app/
  page.tsx                   # Home / index
  [slug]/page.tsx            # Article detail
components/
  identity-header.tsx
  prose.tsx
  writing-index.tsx
  article-row.tsx
  local-time.tsx
  article-layout.tsx
  demo-frame.tsx
styles/
  tokens.css
  globals.css
content/
  articles/                  # MDX / Markdown
lib/
  articles.ts                # Metadata, grouping, sorting
```

**Model data artikel:** `title`, `slug`, `publishedAt` (ISO 8601), `year` (derived), `summary?`, `isFeatured?`, `content`. Kelompokkan tahun secara dinamis. Gunakan locale untuk memformat tanggal, bukan substring string lokal.

**Motion:** CSS transitions untuk link dan baris; motion library hanya untuk demo yang membutuhkannya. Jika menggunakan Next.js App Router, konten utama tetap server-rendered dan interaksi berada pada client island.

**Tradeoff:** Tidak perlu Radix UI untuk homepage sederhana. Gunakan komponen aksesibel yang sesuai ketika ada popover, dialog, atau kontrol kompleks di artikel.

---

## 13. Kriteria penerimaan (definition of done)

- [ ] Homepage terlihat seperti dokumen editorial, bukan dashboard atau landing page pemasaran.
- [ ] Lebar kolom desktop tetap sempit dan terpusat.
- [ ] Identitas, bio, tautan inline, writing index, dan footer memiliki hirarki yang jelas.
- [ ] Tahun, judul dan tanggal pada writing index selaras dan tidak overflow.
- [ ] Semua tautan berfungsi dan keyboard focus terlihat.
- [ ] Template artikel mendukung prose, kode, media, demo, serta footnotes.
- [ ] Semua breakpoints utama diuji (320, 390, 768, 1440px).
- [ ] Kontras dan reduced-motion lulus review.
- [ ] Tidak ada konten milik Benji Taylor yang dipakai sebagai konten proyek baru tanpa izin.
- [ ] Data tulisan dinamis; karya baru tidak memerlukan perubahan struktur UI.
- [ ] Nilai implementasi bersumber dari `DESIGN_SYSTEM.md`, bukan nilai acak per komponen.

---

## 14. Instruksi singkat untuk AI coding agent

> Implementasikan website portofolio editorial berdasarkan `DESIGN.md` dan `DESIGN_SYSTEM.md`. Ambil prinsip **minimal monochrome, narrow centered column, content-first biography, year-grouped writing index, and rich article detail**. Jangan menyalin nama, teks, kontak, maupun aset dari benji.org. Prioritaskan semantic HTML, responsive layout, focus-visible, kontras WCAG AA, dan prefers-reduced-motion. Ikuti design tokens yang didefinisikan di dokumen. Hindari gradient, card-heavy UI, dan animasi berlebihan. Verifikasi homepage dan artikel pada 390px serta 1440px sebelum selesai.

---

## 15. Sumber referensi

1. Live homepage: https://benji.org/ (diakses 10 Nov 2026)
2. Screenshot arsip 27 Okt 2026: https://media.arche.directory/shots/benji-full.webp?v=065e704c93
3. Design classification: https://arche.directory/sites/benji
4. Stack detection pihak ketiga: https://save.design/analyze/benji-org
5. Article page — Drawesome: https://benji.org/drawesome
6. Article page — Liveline: https://benji.org/liveline
7. Article page — Morphing icons with Claude: https://benji.org/morphing-icons-with-claude
8. WCAG 2.2: https://www.w3.org/TR/WCAG22/

*Catatan: semua nama proyek dan aset referensi dimiliki pemiliknya. Dokumen ini untuk pembelajaran dan inspirasi desain, bukan representasi resmi design system benji.org.*

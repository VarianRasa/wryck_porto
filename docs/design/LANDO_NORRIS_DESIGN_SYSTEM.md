# Lando Norris Website — Design System & AI Agent Guide

> **Tujuan:** acuan implementasi bagi AI agent untuk membuat situs baru dengan bahasa visual, hirarki, ritme editorial, dan karakter motion yang searah dengan situs resmi Lando Norris. Dokumen ini merangkum observasi situs hidup; bukan spesifikasi internal, source code, atau klaim bahwa seluruh efek dapat direplikasi tanpa aset dan lisensi terkait.
>
> **Situs rujukan:** https://landonorris.com/  
> **Cakupan inspeksi:** halaman Home, `/on-track`, `/off-track`, `/calendar`; DOM, CSS terpasang, token yang dapat dibaca, font, media, dan penanda runtime.

## Instruksi untuk AI agent

1. Sebelum coding, periksa stack, struktur proyek, komponen, token, aset, dan cara menjalankan tes. Ikuti arsitektur repo; jangan menambahkan framework atau dependency baru tanpa kebutuhan nyata.
2. Gunakan dokumen ini sebagai kontrak desain. Terapkan pola visualnya pada konten dan brand proyek target—jangan menyalin identitas, logo, tulisan, foto, ilustrasi, font proprietari, atau aset resmi Lando tanpa hak/persetujuan.
3. Dahulukan komposisi editorial, tipografi display, foto berkualitas, ruang kosong, dan transisi konteks. Hindari layout dashboard generik, grid kartu seragam, glow, shadow tebal, gradient dekoratif, dan radius besar di semua elemen.
4. Buat versi responsif serta state keyboard/touch sejak awal. Gerakan dekoratif tidak boleh menghambat baca, navigasi, scroll, atau performa.
5. Jika referensi tidak memberi kepastian (misalnya detail timeline atau source animasi), tandai sebagai keputusan implementasi—jangan klaim itu fakta tentang source situs.
6. Setelah perubahan, jalankan tes proyek dan periksa tampilan di browser pada mobile dan desktop. Laporkan tes/route yang benar-benar diverifikasi, bukan yang diasumsikan.

## Ringkasan arah desain

Situs terasa seperti **editorial olahraga berenergi tinggi**, bukan katalog produk: hero sinematik layar penuh, kata-kata display yang dominan, foto personal/race besar, teks editorial singkat, pergantian bidang terang-gelap, aksen lime, lalu elemen teknis F1 yang tertata. Gaya menggabungkan presisi olahraga dengan kehangatan personal.

- **Kata kunci:** athletic, premium, tactile, editorial, bold, playful terkendali, cinematic.
- **Kontras:** bidang gelap hijau zaitun ↔ bidang putih hangat; lime tajam untuk fokus/aksi; teks besar ↔ metadata kecil.
- **Komposisi:** grid editorial 4 kolom pada desktop, alignment tegas, foto crop yang ekspresif, margin dan whitespace lebar.
- **Bentuk khas:** bentuk oval/elliptical, mask melengkung, crop dramatis, frame dan garis tipis; bukan sistem card bertumpuk.
- **Konten:** biarkan foto, visual balap, statistik, dan headline menjadi pusat. Copy singkat; angka/label membantu pemindaian.

## Token visual yang teramati

Nilai berikut dibaca dari CSS situs. Pakai sebagai titik awal, lalu sesuaikan dengan produk dan kontras aksesibilitas.

### Warna

| Token usulan | Nilai teramati | Pemakaian |
|---|---:|---|
| `--color-dark-green` | `#282c20` | Latar gelap utama; memberi kesan hijau-abu, bukan hitam polos |
| `--color-black` | `#111112` | Bidang hitam, galeri helm/media |
| `--color-white` | `#f4f4ed` | Putih hangat; teks pada bidang gelap dan bidang terang |
| `--color-cream` | `#efefe5` | Permukaan hangat alternatif |
| `--color-lime` | `#d2ff00` | CTA, highlight, aksen brand, selection |
| `--color-lime-muted` | `#b2c73a` | Lime lebih tenang untuk highlight teks |
| `--color-green-off-white-1` | `#dde1d2` | Teks/permukaan sage terang |
| `--color-green-off-white-2` | `#b4b8a5` | Teks sekunder di latar gelap |
| `--color-grey-on-track` | `#b9bbad` | Teks pendukung di bagian track |
| `--color-dark-green-tint-1` | `#3b3c38` | Tint/garis/teks pada permukaan gelap |
| `--color-dark-green-tint-2` | `#535450` | Teks muted dan detail |
| `--color-grey-1` | `#ebeee0` | Abu hangat terang |
| `--color-grey-2` | `#c8cbbd` | Abu netral sekunder |
| `--color-orange` | `#ff6b00` | Token aksen kecil; bukan warna utama homepage |

**Aturan warna:** gunakan gelap hijau, putih hangat, lime, dan muted sage sebagai palet inti. Batasi lime pada tindakan/penekanan; jangan mengubah semua teks menjadi neon. Pastikan contrast WCAG AA untuk teks penting. Setiap section boleh mengubah theme, termasuk warna logo/nav, secara halus dan konsisten.

### Tipografi

- **Sans utama yang teramati:** `Mona Sans Variable`, font variable dengan rentang weight `200–900`. Fallback di situs: Arial/sans-serif.
- **Display/aksen yang teramati:** `Brier` Bold, dipakai selektif untuk kata atau frasa berdampak.
- Jangan mengandalkan font tersebut sebelum memeriksa lisensi. Pilih alternatif berlisensi yang memiliki sans variable tegas dan display face berkarakter serupa.
- Heading utama umumnya **uppercase**, berat, condensed/rapat secara optik, letter-spacing negatif, line-height rendah. Teks display dapat memecah ke beberapa baris yang disengaja.
- Body lebih kecil, tidak uppercase, ringkas dan mudah dibaca. Eyebrow/metadata memakai uppercase kecil dengan bobot kuat.
- Gunakan kontras skala yang jelas: display sangat besar; title section menengah; body ringkas; label/angka kecil.
- Situs mengatur banyak ukuran relatif `rem` dan scaling fluid. Nilai dasar CSS yang terlihat termasuk `--text--impact: 7.9375rem`, `--text--h1: 4rem`, `--text--h2: 4.5rem`, `--text--h3: 2rem`, `--text--h4: 1.5rem`, `--text--h5: 1.2rem`, `--text--h6: 1rem`, `--text--eyebrow: .578125rem`. Ukuran rendered berubah dengan viewport; jangan salin sebagai pixel tetap.
- Sampel runtime pada viewport desktop 1264px: headline impact kira-kira 82px; section title kira-kira 53px; body kira-kira 15px; label kecil kira-kira 10px. Perlakukan ini sebagai ukuran observasi, bukan breakpoint universal.
- Gunakan `clamp()`/fluid type, `font-variation-settings` bila font mendukung, dan wrapping yang disengaja. Hindari headline yang terpotong atau melebar keluar viewport.

### Grid, spacing, bentuk

- Grid utama desktop menggunakan **4 kolom** dan satu gap bersama (`--gap: 1.25rem` teramati); layout CSS menggunakan kolom sekitar `23.55%` tiap kolom. Adaptasikan ke grid 12 kolom atau CSS grid proyek, tetapi pertahankan rasa editorial 4 bidang.
- Padding container teramati sekitar `1.25rem` pada beberapa aturan dan token `--container-padding: 2rem`; gunakan nilai responsif, bukan hardcode satu ukuran untuk semua perangkat.
- Skala spacing teramati: `1rem`, `1.25rem`, `2rem`, `3rem`, `4rem`, `5rem`; section padding memakai kalkulasi berbasis gap. Gunakan skala teratur.
- CTA utama: tinggi sekitar `3rem`, padding horizontal `1rem`, border lime 1px, fill lime, teks hijau gelap, radius sekitar `.54rem`.
- Tombol nav: sekitar `3.75rem` tinggi; hamburger berbentuk kotak lembut dengan radius `.74rem`.
- Komponen foto biasanya persegi atau lebar, edge-to-edge, dibatasi crop/mask. Radius jangan ditambahkan secara default.
- Token radius global tersedia di CSS, tetapi bentuk halaman tidak memakai radius besar secara seragam. Pakai radius secukupnya pada tombol, bukan sebagai gaya semua section.

## Navigasi dan perubahan theme

- Header fixed, tinggi sekitar 73px pada viewport inspeksi 1264×569. Logo/identitas kiri, tombol Store, dan hamburger; pada kondisi tertentu label/pusat brand tampil.
- Menu terbuka menjadi bidang penuh warna dark-green, menampilkan navigasi, imagery, dan tautan sosial. Navigasi utama: Home, On Track, Off Track, Calendar; Store merupakan tujuan eksternal.
- DOM menandai target theme per section dengan `data-nav-theme-target` (`dark`/`light`). Saat scroll melewati target, warna brand, hamburger, dan elemen nav beradaptasi terhadap latar.
- Rekonstruksi dengan menu accessible: tombol native, `aria-expanded`, Escape untuk menutup, focus management, link jelas, scroll lock hanya saat menu terbuka, dan theme yang tetap kontras.
- Jangan mengubah navigasi menjadi hamburger tanpa label yang bisa dipahami atau membuat kontrol tidak terjangkau keyboard/touch.

## Peta halaman & ritme konten

### Home `/`

1. **Hero viewport penuh:** canvas visual utama dari WebGL/Three.js; logo/headline dan label “2025 McLaren Formula 1 Driver”; kartu “Next Race” di sudut bawah. Hero memberi kesan 3D, interaktif, dan branded. Runtime memuat canvas WebGL (`three.js r174`) serta Rive canvases.
2. **Marquee pesan:** frasa/message dari Lando bergulir besar sebagai transisi dari hero ke cerita.
3. **Pernyataan impact:** copy centered, headline uppercase besar; kata highlight memakai warna lime-muted/display font; ruang kosong vertikal luas.
4. **Photo story horizontal:** beberapa foto personal/race dan caption berurutan. Desktop memberi kesan scroll horizontal yang terikat pada scroll vertikal; pertahankan konten dapat dibaca tanpa efek pin di touch/reduced-motion.
5. **On Track / Off Track:** dua jalur editorial berbasis gambar, judul dua baris besar, deskripsi singkat, tombol panah/CTA.
6. **Helmet Hall of Fame:** bidang gelap, judul besar, intro, grid helm per musim/desain. Hover mengungkap foto/warna melalui mask dan zoom kecil.
7. **Store CTA:** foto/produk + eyebrow “LANDO STORE”, headline penghargaan, copy ringkas, tombol lime.
8. **Partners & campaigns:** judul split dan visual kolaborasi/marquee animasi.
9. **Socials:** panel foto/visual dan link platform sebagai editorial callout.
10. **Footer:** bentuk top-edge bertopeng/oval, menu halaman, sosial, CTA business, legal; latar terang di luar dan dark-green panel bermask.

### On Track `/on-track`

- Hero menampilkan status “On Track”, portrait/imagery, umur/lokasi, statement pengantar, dan race context.
- Blok impact memberi transisi ke angka karier.
- Statistik karier dan tabel musim/hasil menggunakan label konsisten, pemisah/garis, angka menonjol, bukan kartu dashboard tebal.
- Hasil balapan menjadi highlight/table; photo story menyambung ke pre-F1 career timeline.
- Countdown, jadwal, kalender dan visual sirkuit memberi karakter teknis; helmet gallery/social/footer mengikat kembali ke sistem global.
- Angka, tanggal, posisi, dan race update bersifat dinamis. Ambil dari data/API atau content model proyek; jangan hardcode angka tahun situs rujukan.

### Off Track `/off-track`

- Hero ber-headline tipografi sangat besar dan susunan foto personal.
- Cerita campaign/lifestyle (contoh pada saat inspeksi: personal projects, padel, photography & film, LEGO, golf), dipisah oleh photo stories, caption dan judul editorial.
- Ritme section lebih naratif dan media-led daripada statistik; jangan ubah menjadi daftar kartu produk monoton.
- Konten halaman bisa berubah. Jadikan kategori dan media data-driven, bukan bergantung pada teks contoh.

### Calendar `/calendar`

- Hero ringkas, judul display “Upcoming / Calendar”, penjelasan dan standing/round.
- Kontrol switch antara visual track/track visualiser dan calendar list.
- Detail race memadukan metadata (tanggal, panjang sirkuit, laps, jarak) dengan deskripsi, jadwal sesi dan hasil.
- Daftar race berbaris rapat dengan kolom header yang jelas, state hasil, dan penanda sesi; season results/countdown melengkapi halaman.
- Pastikan tabel/list dapat dipakai di mobile (stack/scroll region dengan affordance), accessible, dan tanggal/waktu punya zona waktu yang jelas.

## Komponen yang perlu dibangun ulang

Implementasikan versi proyek sendiri, bukan salinan struktur Webflow. Pecah logika dan presentasi ke komponen yang berfokus:

- `SiteHeader` + `FullScreenNavigation` — fixed header, responsive menu, section theme.
- `HeroStage` — visual/loop/canvas, headline accessible, metadata next race; fallback image/static design jika WebGL tidak tersedia.
- `Eyebrow`, `ImpactHeading`, `SectionHeading`, `BodyCopy`, `MetadataLabel` — type primitives dengan semantic HTML.
- `PrimaryButton`, `IconLink`, `TextHoverLink` — CTA, arrow, hover/focus states.
- `Marquee` — pesan/partner ticker; duplikasi konten dekoratif disembunyikan dari screen reader.
- `PinnedPhotoStory` — scroll progress → horizontal translate pada desktop, dengan alternatif alur natural di mobile.
- `EditorialFeaturePair` — On/Off Track teaser berbasis foto.
- `HelmetGallery` + `HelmetItem` — gallery data-driven dengan focus/hover reveal.
- `StatGroup`, `ResultsTable`, `RaceSchedule`, `CircuitVisualiser`, `Countdown` — komponen data-driven untuk track/calendar.
- `SocialCallout`, `MaskedFooter` — penutup khas; footer tetap dapat dinavigasi tanpa animasi.

Komponen harus memiliki empty/loading/error state jika bergantung pada data jarak jauh; jangan biarkan canvas/media gagal membuat halaman kosong.

## Motion & transisi

### Bukti teknis yang terlihat

- CSS menyetel default motion `0.75s cubic-bezier(0.65, 0.05, 0, 1)`.
- Smooth scrolling memakai Lenis (runtime `lenisVersion`, `lenis` terdeteksi).
- Runtime memiliki GSAP-related globals (`gsapVersions`, `themeScrollTriggers`) dan penanda `data-rive-*`; hero memakai canvas Three.js r174. Itu bukti library/asset dimuat, bukan lisensi atau kewajiban memilih stack yang sama.
- Teks memiliki penanda animasi arah/warna seperti `data-anim-high="right, lime"` dan aturan split line/clip-path.
- Marquee CSS bergerak linear 30 detik dan loop; aturan awal mengatur play state paused.
- Beberapa elemen memakai oval/ellipse masks. Kartu helmet mengungkap gambar dari clip-path ellipse dan mengubah skala gambar pada hover.
- Nav memiliki animasi warna/border; hero next-race panel memakai clip-path; footer menggunakan SVG mask.
- DOM memiliki `.transition-w` page-transition wrapper; detail timing/trigger page transition tidak diklaim tanpa pengujian navigasi khusus.

### Bahasa motion yang disarankan

- Gunakan easing cepat-mulai, smooth berhenti; durasi ~0.75s untuk mask/reveal dan hover besar. Hover kecil lebih cepat (~150–250ms), bukan 750ms untuk semua feedback.
- Kombinasikan **clip-path/mask, opacity, transform, text reveal, scroll-linked movement** secara hemat.
- Gerakkan foto sedikit (scale sekitar 1.05–1.1), reveal dari ellipse/shape, jangan menambahkan parallax agresif di semua media.
- Section reveal: kata/baris masuk dari sisi atau mask; urutan stagger pendek. Jangan mengunci teks sampai animation selesai.
- Marquee hanya dekoratif, tidak mengganggu pembaca; sediakan pause/fallback, jangan membuat keyboard focus berpindah.
- Horizontal story: pin hanya bila implementasi stabil; progress harus terhubung mulus ke scroll, tidak mencuri scroll wheel, dan tetap punya alur linear tanpa JS.
- Sinkronkan warna nav dengan theme section menggunakan observer/scroll trigger, bukan banyak handler scroll mahal.
- Hindari layout thrash: utamakan `transform` dan `opacity`; ukur efek di perangkat lemah.

### Reduced motion & aksesibilitas

- Hormati `prefers-reduced-motion: reduce`: matikan smooth scroll, pinning, parallax, marquee otomatis, dan entrance movement; tampilkan konten final statis.
- Jangan menyampaikan informasi hanya lewat animasi, warna, hover, atau canvas. Sediakan judul/teks alternatif.
- Animasi tidak boleh menyebabkan perubahan layout atau fokus yang mengejutkan.
- Semua hover reveal harus punya padanan focus-visible/touch; video/canvas dekoratif tidak boleh menangkap pointer.

## Breakpoint & responsive behavior

Breakpoint yang tampak dalam CSS: `991px`, `767px`, dan `479px`; ada pula utilitas tersembunyi di bawah `497px`. CSS skala fluid menggunakan rentang lebar desktop mulai sekitar 992px. Perlakukan sebagai petunjuk titik perubahan, bukan kebutuhan salin nilai mentah.

- **Desktop (>991px):** header horizontal, grid editorial 4 kolom, hero visual besar, horizontal pinned photo narrative, tabel multi-kolom.
- **Tablet (768–991px):** sederhanakan grid, kurangi skala display dan panjang pin, atur ulang statistik/media.
- **Mobile landscape (480–767px):** komposisi lebih vertikal, kurangi media parallax, pertahankan caption dan kontrol.
- **Mobile portrait (≤479px):** satu kolom/stack, headline tetap display tetapi wrapping terkendali; gunakan `svh/dvh` untuk hero; galeri dan CTA tidak overflow; menu penuh layar; photo story kembali menjadi scroll linear/swipe yang jelas.
- Uji minimal 320, 390, 768, 1024, dan 1440px. Pastikan orientasi, notches/safe area, dan font load tidak merusak layout.

## Media, performa, dan degradasi aman

- Situs rujukan sangat bergantung pada portrait/race photography, video, WebGL, Rive, mask, dan animated branding. Visual-media berkualitas adalah bagian dari desain—placeholder generik mengubah hasil secara drastis.
- Gunakan hanya aset yang disediakan/berlisensi proyek. Tetapkan `alt`, rasio aspek, focal point, `loading="lazy"` untuk konten di bawah fold, ukuran responsive, dan poster untuk video.
- Lazy-load 3D/Rive/video non-kritis setelah hero/viewport bila memungkinkan. Hindari memuat beberapa canvas berat sekaligus pada mobile.
- `HeroStage` wajib punya fallback statis (gambar/poster dan teks) bila WebGL/canvas gagal atau reduced-motion aktif.
- Jaga LCP pada poster/foto hero; tetapkan dimensi/aspect ratio agar tidak terjadi layout shift; kompres dan gunakan format modern.
- Jangan paksa hide scrollbar bila membuat posisi scroll tidak terlihat atau menyulitkan navigasi.

## Batas interpretasi

- Halaman hidup bergantung pada kalender, hasil, foto, dan campaign yang dapat berubah. Konten contoh dalam dokumen ini adalah kategori/struktur, bukan sumber data terkini.
- CSS/DOM yang terlihat menunjukkan font, warna, ukuran, data attributes, dan beberapa efek; animasi yang dikendalikan script belum semuanya diukur frame-by-frame.
- Jangan menganggap semua route memakai section identik, semua motion aktif di setiap breakpoint, atau semua elemen dapat diklik hanya dari visualnya.
- Website mengandung branding resmi. Untuk proyek non-resmi, buat desain “terinspirasi bahasa visual editorial olahraga” dengan identitas, copy, dan media orisinal.

## Checklist implementasi & review

- [ ] Halaman terasa editorial dan berorientasi foto, bukan dashboard/kartu generik.
- [ ] Palet gelap hijau–putih hangat–lime, text hierarchy, dan spacing konsisten.
- [ ] Hero memiliki fallback dan konten semantic yang tetap tersedia tanpa canvas.
- [ ] Header/menu bekerja dengan keyboard, touch, Escape, dan state expanded.
- [ ] Theme nav berubah sesuai latar tanpa kehilangan kontras.
- [ ] Marquee/scroll story/hover reveal memiliki mode mobile dan reduced-motion.
- [ ] Hasil, statistik, kalender, dan gallery memakai data/komponen yang sesuai, bukan teks hardcode di komponen presentasi.
- [ ] Tidak ada horizontal overflow, CLS, media broken, atau console errors.
- [ ] Focus-visible, alt text, heading order, label form, dan table semantics diperiksa.
- [ ] Browser review dilakukan pada minimal 390px dan desktop 1440px; tes dan hasil aktual dilaporkan.
- [ ] Aset/font/logo/copy proyek memiliki hak penggunaan yang sesuai.

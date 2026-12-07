# Studi UI/UX landonorris.com untuk redesign wryck_porto

## 1. Tujuan, status, dan cara memakai

**Tanggal pencatatan:** 2026-10-27. Nama screenshot mempertahankan timestamp UTC 2026-10-26 dari sesi browser.

Pengguna meminta seluruh pembelajaran UI/UX dari landonorris.com disimpan secara terperinci agar dapat digunakan pada redesign portfolio Flutter ini.

Dokumen ini menyimpan hasil studi, bukan spesifikasi implementasi yang telah disetujui. Redesign belum dimulai. Tidak ada keputusan untuk memigrasikan stack, memakai seluruh warna referensi, menyalin komposisi persis, atau membuat aset 3D.

Sebelum redesign:

1. Baca dokumen ini dan screenshot pendamping.
2. Inventarisasi konten serta fitur portfolio saat itu dari source terbaru.
3. Sepakati identitas, prioritas pengunjung, palet, aset, dan tingkat motion.
4. Pilih pola referensi yang membantu konten portfolio, bukan semua efek sekaligus.
5. Buat rancangan dan prototipe perilaku paling berisiko sebelum implementasi luas.
6. Validasi fungsi yang dipertahankan, mobile, keyboard, reduced motion, dan performa.

### Klasifikasi bukti

- **OBS:** dilihat melalui browser, screenshot, DOM, computed style, atau interaksi langsung pada sesi studi.
- **CODE:** dibaca dari JavaScript publik yang disajikan situs pada sesi tersebut. Menunjukkan implementasi yang tersedia, bukan bukti semua cabang pernah dijalankan.
- **INTERPRETASI:** pembacaan tujuan dan karakter desain, bukan pernyataan resmi pembuat situs.
- **USULAN:** kemungkinan adaptasi untuk portfolio; belum menjadi requirement yang disetujui.
- **BELUM DIUJI:** tidak boleh dipresentasikan sebagai perilaku terverifikasi.

Situs dan skripnya dapat berubah. Verifikasi ulang detail yang akan menjadi acuan implementasi.

## 2. Cakupan dan sumber

### Halaman yang ditelusuri

| Halaman | URL | Fokus |
|---|---|---|
| Home | https://landonorris.com/ | Hero, manifesto, galeri, On/Off Track, helm, merchandise, kolaborasi, sosial, footer |
| On Track | https://landonorris.com/on-track | Karier, statistik, hasil, galeri, sirkuit, jadwal, helm |
| Off Track | https://landonorris.com/off-track | Identitas personal, proyek/hobi, fotografi editorial |
| Calendar | https://landonorris.com/calendar | Visualisasi sirkuit, jadwal, pemilihan race, hasil |
| Partnerships | https://landonorris.com/partnerships | Rute diperiksa, mengembalikan HTTP 404 pada sesi studi |

Viewport utama: desktop 1440 x 900 dan mobile 390 x 844 melalui browser Chromium/Playwright. Ada pengamatan awal pada 924 x 869. Viewport mobile bukan pengujian pada perangkat fisik.

Sumber implementasi publik yang dibaca:

https://lando.itsoffbrand.io/dev-js/lando-by-OFF+BRAND.05.js

Skrip publik ini tidak dipin ke commit atau hash versi oleh studi ini. Angka timing di bawah berasal dari respons pada sesi pengamatan.

### Tidak termasuk

- Audit menyeluruh semua tombol, state, breakpoint, browser, atau teknologi bantu.
- Checkout toko eksternal dan seluruh halaman media sosial.
- Audit konten legal, keamanan, SEO, atau kepatuhan aksesibilitas penuh.
- Pengukuran FPS, Core Web Vitals, CPU/GPU, konsumsi memori, atau benchmark perangkat.
- Verifikasi kebenaran statistik olahraga, hasil race, dan klaim promosi.
- Pembuktian semua efek tersembunyi/easter egg. Cabang disco ditemukan dalam kode, tetapi tidak diaktifkan dan diuji.

## 3. Inti arah visual

**INTERPRETASI:** motorsport yang teknis dan cepat, dipadukan dengan editorial fashion serta kepribadian personal.

Pembacaan dials referensi: **ENERGY 3 / RHYTHM 3 / MOTION 3**. Ini bukan otomatis dials portfolio final.

Pelajaran yang perlu dipertahankan:

- Ada satu pusat perhatian yang dominan pada setiap komposisi.
- Identitas dibangun oleh hubungan foto, tipografi, bentuk, warna, dan gerak.
- Skala berubah secara berani: portrait besar, angka raksasa, metadata kecil.
- Ruang kosong memberi jeda setelah bagian yang padat atau bergerak.
- Bagian tidak memakai template komposisi yang sama berulang kali.
- Motion terikat pada navigasi, pointer, dan progres scroll.
- Pergantian latar membantu menandai bab cerita, bukan sekadar dekorasi.
- Pengalaman mobile mempunyai keputusan layout sendiri.

**Jangan menyederhanakan referensi menjadi:** lime + background hitam + font besar + semua elemen fade-up.

## 4. Sistem warna

**OBS:** nilai berikut dibaca dari CSS custom properties yang disajikan situs.

| Token referensi | Nilai | Pembacaan penggunaan |
|---|---|---|
| `--color--lime` | `#D2FF00` | Identitas kuat, CTA, highlight, frame dan penanda interaksi |
| `--color--dark-green` | `#282C20` | Latar olive gelap, termasuk menu |
| `--color--black` | `#111112` | Bagian gelap seperti koleksi helm dan data |
| `--color--white` | `#F4F4ED` | Off-white, bukan putih murni |
| `--color--lime-off` | `#B2C73A` | Lime yang lebih tenang |
| `--color--green-off-white-1` | `#DDE1D2` | Netral dengan bias hijau |
| `--color--green-off-white-2` | `#B4B8A5` | Sage/olive muda |
| `--color--cream` | `#EFEFE5` | Netral hangat |
| `--color--grey-on-track` | `#B9BBAD` | Netral bagian data/On Track |
| `--color--grey-1` | `#EBEEE0` | Netral terang |
| `--color--grey-2` | `#C8CBBD` | Netral menengah |
| `--color--dark-green-tint-1` | `#3B3C38` | Variasi gelap |
| `--color--dark-green-tint-2` | `#535450` | Variasi gelap sekunder |
| `--color--orange` | `#FF6B00` | Token tersedia; bukan bukti warna utama semua halaman |

**INTERPRETASI:** netral ikut memiliki nuansa hijau sehingga foto, lime, dan background terasa satu keluarga. Lime terasa kuat karena berhadapan dengan area gelap dan netral luas.

**USULAN:** ambil prinsip kontras dan konsistensi keluarga warna. Palet identitas portfolio harus dipilih bersama pengguna, bukan otomatis memakai lime Lando.

## 5. Tipografi, hierarki, dan copy

**OBS:** font yang dimuat adalah `Mona Sans Variable` (rentang weight terdaftar 200-900) dan `Brier` (700). Ada font ikon Webflow, bukan font teks utama.

- Mona Sans Variable digunakan pada navigasi, metadata, banyak heading, body, angka, dan tabel.
- Brier memberi kontras serif/editorial pada sejumlah judul, kata penekanan, dan callout.
- Kombinasi sans dan serif terjadi dalam satu bagian/judul, bukan selalu dipisahkan menurut halaman.
- Uppercase kuat pada label, navigasi, statistik, dan sebagian judul.
- Angka statistik menjadi elemen komposisi, bukan angka kecil dalam kartu generik.
- Metadata lokasi/tahun menjaga foto tetap kontekstual.
- Tanda tangan/coretan menambahkan ekspresi personal yang berbeda dari font UI.

Contoh computed style pada viewport mobile 390 px:

- Link menu Mona Sans sekitar 40.08 px dengan line-height 37.68 px.
- Eyebrow sekitar 8.67 px.
- Body besar yang diperiksa sekitar 24.38 px dengan line-height 26.81 px.
- Salah satu angka statistik sekitar 420.33 px dengan line-height 357.28 px.

Nilai tersebut adalah bukti skala ekstrem, **bukan ukuran yang harus disalin**. Sejumlah heading semantik mempunyai salinan visual untuk animasi. Jangan menghitung salinan `aria-hidden` sebagai konten editorial terpisah.

**INTERPRETASI:** sans membawa sisi performa/teknis; serif memberi sisi personal dan editorial. Copy pendek dan spesifik membiarkan gambar serta angka berbicara.

## 6. Layout, bentuk, dan ritme

- **OBS:** portrait dan headline bisa mendominasi satu viewport.
- Galeri memakai ukuran, posisi, dan ruang antar-foto yang tidak seragam.
- Desktop memiliki bagian sticky serta lintasan horizontal yang dikendalikan scroll vertikal.
- Bagian informasi padat dipisahkan dari bagian fotografi yang lapang.
- Koleksi helm menggunakan frame outline dengan lekukan/potongan khas di sisi bawah, bukan rounded rectangle biasa.
- Tombol umumnya kompak dan cukup tegas; bukan semua komponen berbentuk pill.
- Garis tipis, outline, nomor, dan metadata memberi bahasa teknis.
- Logo, signature, coretan, bentuk sirkuit, dan pola kontur memperkuat identitas.

**INTERPRETASI:** arah mata ditentukan oleh skala dan penempatan sebelum dekorasi. Variasi komposisi mengikuti cerita, bukan random masonry.

## 7. Peta Home

1. **Hero:** portrait interaktif, wireframe/helm, identitas Lando, informasi race berikutnya, grafis dan metadata.
2. **Marquee/identitas:** tipografi/wordmark berskala besar yang terkait dengan pengalaman awal scroll.
3. **Manifesto:** pernyataan personal besar dengan penekanan kata tertentu.
4. **Galeri editorial:** momen balapan dan kehidupan personal, caption lokasi/tahun, kutipan serta signature.
5. **On Track / Off Track:** dua pintu masuk yang membedakan sisi kompetisi dan personal.
6. **Helmets Hall of Fame:** koleksi helm lintas musim dengan nama dan tahun.
7. **Callout ke On Track:** menghubungkan koleksi visual dengan halaman yang lebih lengkap.
8. **Store:** promosi merchandise dengan judul besar dan CTA eksternal.
9. **Partners & campaigns:** konteks kolaborasi.
10. **Socials:** penghubung ke kanal sosial.
11. **Footer:** navigasi, kontak bisnis, slogan besar, signature/identitas, hak cipta dan legal.

Dalam observasi desktop, panjang halaman sekitar 13.6 ribu CSS px; mobile sekitar 10.1 ribu CSS px. Angka berubah menurut viewport dan inisialisasi layout, bukan target panjang portfolio.

## 8. Inventaris motion dan interaksi

### 8.1 Loading dan transisi halaman

- **OBS:** layar lime, logo LN di tengah, label `Load Norris`.
- Loading adalah bagian identitas, bukan spinner generik.
- Ada mask/lapisan pembuka sebelum komposisi final terlihat.
- Navigasi Home ke On Track melalui menu berhasil.
- **BELUM DIUJI:** semua variasi transisi antar-route, fallback kegagalan asset, dan durasi loading pada jaringan lambat.

### 8.2 Hero WebGL

- **OBS:** portrait, wireframe, dan helm/lapisan visual menjadi pusat pengalaman.
- **CODE:** geometri, material, shader uniforms, eased pointer, dan transisi berdasarkan scroll dipakai dalam sistem visual.
- Gerakan pointer mempunyai smoothing, bukan perpindahan kaku satu banding satu.
- Scroll mengubah framing/posisi, filter, ukuran area render, dan intensitas respons pointer pada bagian tertentu.
- Ada trigger khusus hover helm.
- **CODE:** hover helm masuk 1.5 detik dengan `expo.inOut`; keluar 1 detik dengan `expo.inOut`. Nilai reveal juga dianimasikan menggunakan `power1.inOut`.
- **BELUM DIUJI:** seluruh variasi helm, semua gesture, semua detail model, dan semua mode tersembunyi.

### 8.3 Kontrol mobile hero

- **OBS:** ada tombol `tap to lock` / `Back to scroll`.
- Klik pertama mengubah `aria-pressed` dari false menjadi true dan `data-scroll-disabled` menjadi true.
- Label aksesibel berubah dari `Disable smooth scrolling and scroll to top` ke `Enable smooth scrolling`.
- Klik berikutnya mengembalikan state.
- **CODE:** mode lock memanggil penghentian Lenis dan scroll ke atas; mode unlock memulai Lenis kembali.
- Pergantian label memakai animasi vertikal 0.3 detik dengan `power2.out`.
- **INTERPRETASI:** menghindari konflik gesture antara eksplorasi hero dan navigasi halaman.
- **BELUM DIUJI:** gesture drag pada perangkat sentuh fisik. Klik state bukan pembuktian keseluruhan pengalaman touch.

### 8.4 Menu fullscreen

- **OBS:** menu overlay gelap dengan Home, On Track, Off Track, Calendar; Store tetap menonjol.
- Desktop menyertakan dua kolom gambar. Mobile menyederhanakan presentasi.
- Halaman aktif diberi coretan; logo/hamburger memiliki grafis animasi.
- **CODE:** panel memakai `clipPath: ellipse(...)`.
- Pembukaan panel: 0.8 detik, `power3.out`.
- Foto: 0.8 detik, stagger 0.06 detik.
- Link: 0.6 detik, stagger 0.08 detik, `back.out(1.2)`.
- Dua kolom foto merespons posisi vertikal pointer dengan gerakan berlawanan; tween 2 detik, `power2.out`.
- Penutupan menjalankan timeline terbalik pada `timeScale(1.5)`.
- Animasi Rive menu mempunyai progres terpisah, sehingga durasi pembukaan panel bukan durasi seluruh koreografi.

### 8.5 Hover tautan dan tombol

- **OBS:** banyak tautan punya lapisan teks normal dan salinan visual per karakter.
- Ada perubahan warna menuju lime/muted lime serta perpindahan lapisan teks.
- Panah tombol memakai Rive, bukan semuanya ikon statis.
- Salah satu animasi teks menu yang tertangkap browser berdurasi 600 ms dengan `cubic-bezier(0.19, 1, 0.22, 1)`.
- Nilai tersebut milik animasi yang teramati, bukan token universal semua hover.

### 8.6 Reveal teks dan highlighter

- **OBS:** blok warna menyapu area teks, lalu menarik diri sehingga teks terbaca.
- **CODE:** pemisahan teks per baris/karakter; clipping dan lapisan `high-line-reveal`.
- Pada fungsi reveal caption galeri yang diperiksa: reveal 0.6 detik, penarikan blok 0.6 detik, stagger baris 0.15 detik.
- Easing mencakup `power2.out` dan `power2.inOut`.
- Trigger disesuaikan dengan arah pergerakan kontainer horizontal.
- **INTERPRETASI:** motif highlighter menyatukan motion dengan coretan dan warna identitas.

### 8.7 Smooth scroll, sticky, dan galeri horizontal

- **OBS:** galeri desktop bergeser horizontal ketika halaman di-scroll vertikal.
- Foto, caption, dan kutipan tidak diposisikan sebagai deretan kartu identik.
- **CODE:** GSAP ScrollTrigger memakai progres scroll dan `scrub`; caption mempunyai trigger mengikuti animasi kontainer.
- Aktivasi fungsi horizontal yang diperiksa dibatasi `window.innerWidth >= 992`.
- Angka 992 adalah batas fungsi tersebut, bukan bukti semua breakpoint situs sama.
- Mobile mengalirkan konten galeri secara vertikal.

### 8.8 On Track / Off Track di Home

- **OBS:** dua sisi membentuk satu komposisi, dengan judul besar dan portrait berbeda.
- Link menuju `/on-track` dan `/off-track`.
- **INTERPRETASI:** pembagian ini adalah arsitektur informasi personal, bukan section features biasa.
- **USULAN:** portfolio dapat memakai pemisahan karya/proses atau profesional/personal jika kontennya mendukung; nama dan struktur belum dipilih.

### 8.9 Helmets Hall of Fame

- **OBS:** koleksi 2019-2025 dengan nama, tahun, gambar helm, frame berlekuk, dan lapisan gambar kontekstual.
- Hover memperlihatkan gambar kontekstual dan aksen outline lime.
- Ada pergeseran vertikal elemen mengikuti scroll.
- Mobile menggunakan dua kolom.
- Klik kartu Discoball yang dicoba tidak menavigasi ke detail. Jangan menganggap semua kartu sebagai tautan produk.
- DOM menyediakan gambar helm dan gambar konteks terpisah.
- **USULAN:** adaptasi untuk proyek bisa menggabungkan thumbnail karya dan foto/mockup konteks. Tidak perlu menyalin bentuk helm.

### 8.10 Statistik dan hasil

- **OBS:** angka podium berukuran sangat besar, kelompok statistik sekunder, hasil per tahun dan highlight race.
- Status/posisi memakai hierarki ukuran, warna, nomor dan simbol yang dekat dengan bahasa motorsport.
- **CODE:** ada pemformatan posisi ordinal dan round dengan leading zero.
- **BELUM DIUJI:** semua animasi angka, semua hasil historis, dan keakuratan data.
- **USULAN:** hanya gunakan angka portfolio yang nyata, dapat dijelaskan, dan disetujui. Jangan menciptakan metrik demi meniru komposisi.

### 8.11 Calendar dan visualisasi sirkuit

- **OBS:** sirkuit 3D dengan nomor tikungan, penanda DRS, nama lokasi dan detail race.
- Informasi mencakup tanggal, panjang, jarak race, lap, pengalaman Lando di sirkuit, serta jadwal sesi.
- Ada countdown dan anchor ke visualisasi/list.
- Pemilihan Brazil berhasil mengganti active row Mexico menjadi Brazil, state sirkuit `mexico-city` menjadi `sao-paulo`, serta detail dan jadwal menjadi São Paulo.
- Hover row Brazil saja tidak mengganti active race pada pemeriksaan tersebut. Klik yang mengganti pemilihan.
- Detail panjang yang diperiksa berubah dari 4.304 menjadi 4.309 km.
- Ini adalah demonstrasi hubungan kontrol dan data, bukan verifikasi statistik olahraga.
- **USULAN:** untuk portfolio, ambil prinsip selected item mengendalikan panel preview/detail; tidak perlu membuat sirkuit tanpa alasan konten.

### 8.12 Signature, ilustrasi, dan sosial

- **OBS/CODE:** Rive dipakai untuk hamburger, logo, grafis sirkuit, tanda tangan, panah, serta ilustrasi/phrases.
- Beberapa grafis terikat scroll, beberapa memakai state machine/play.
- Signature dan coretan berfungsi sebagai motif personal.
- Social links menghubungkan ke kanal eksternal; studi tidak menguji seluruh tujuan eksternal.
- **USULAN:** gunakan identitas dan signature milik pemilik portfolio atau aset yang disetujui, bukan milik Lando.

## 9. Halaman internal secara lebih terperinci

### On Track

Alur yang ditemukan: hero identitas pembalap, pengantar karier, race previous/next, manifesto, angka/statistik karier, hasil per musim, highlight race, galeri horizontal, karier sebelum F1, detail sirkuit dan jadwal, upcoming calendar, koleksi helm, sosial, CTA dan footer.

**INTERPRETASI:** pembuktian kompetensi dibuat lewat data dan perjalanan karier, tetapi presentasinya tetap editorial.

### Off Track

Bagian personal projects memuat padel, photography & film, LEGO, dan golf. Fotografi memakai ukuran campuran, caption lokasi/tahun, ruang kosong, serta kutipan serif dan signature.

Desktop memakai rangkaian horizontal; mobile menjadi komposisi vertikal yang tetap mempertahankan variasi ukuran dan penempatan foto.

**INTERPRETASI:** sisi personal dibangun lewat bukti visual aktivitas, bukan daftar sifat generik.

### Calendar

Judul besar dan pengantar diikuti standing/round, kontrol anchor, visualizer, hasil race, jadwal berikutnya, hasil per tahun, countdown, serta footer.

Mobile merangkum kolom yang terlihat. Tidak adanya overflow dokumen tidak otomatis membuktikan seluruh angka/label tabel selalu terbaca.

## 10. Responsif dan input

**OBS:**

- Home, On Track, Off Track, Calendar pada viewport 390 px mempunyai `documentElement.scrollWidth` 390 px.
- Home: galeri vertikal dan helm dua kolom.
- Off Track: foto tetap asimetris tetapi dialirkan ke bawah.
- Menu mobile mengurangi kompleksitas gambar desktop.
- Calendar mempertahankan visualizer dan menyederhanakan data dalam baris.
- Hero menyediakan state lock/unlock untuk penggunaan mobile.

**Batas bukti:** belum diuji 320/360/768 px, landscape, zoom 200%, iOS Safari, Android fisik, trackpad, screen reader, atau navigasi keyboard menyeluruh.

**USULAN Flutter:** keputusan layout berdasarkan constraints `LayoutBuilder`, bukan deteksi nama perangkat. Pertahankan UX inti saat efek horizontal/3D dinonaktifkan.

## 11. Catatan masalah dan hal yang tidak ditiru

1. **OBS:** Escape tidak menutup menu yang terbuka pada percobaan desktop. Tombol close dapat menutupnya.
2. **OBS:** setelah menu mobile dibuka, Tab sempat menuju tautan logo `.nav-middle` dengan opacity 0. Pengelolaan fokus perlu ditinjau.
3. **OBS:** sejumlah row Calendar interaktif berupa `div`/`role=listitem` tanpa `tabindex`; jangan menganggap seluruh operasi sudah aksesibel dengan keyboard.
4. **OBS:** media preference reduced motion berhasil diemulasikan, tetapi beberapa instance Rive masih melaporkan playing. Ini sinyal pemeriksaan tambahan, bukan bukti semua animasi mengabaikan preferensi tersebut.
5. **CODE:** string `prefers-reduced-motion` tidak ditemukan pada bundle utama yang dibaca. Ini tidak membuktikan tidak ada dukungan pada CSS, bundle lain, atau runtime.
6. **OBS:** `/partnerships` mengembalikan 404; referensi menuju rute tersebut ditemukan pada link tersembunyi. Jangan menyebutnya tombol navbar aktif yang rusak.
7. **OBS:** label metadata mobile sangat kecil dan tabel padat. Keterbacaan harus diprioritaskan saat adaptasi.
8. **BELUM DIUJI:** FPS, budget loading, dan dampak GPU. Banyak canvas/3D adalah alasan mengukur, bukan dasar menyimpulkan situs lambat.
9. Snapshot selama animasi bisa memperlihatkan mask atau layer yang belum selesai. Jangan meniru keadaan transisi sebagai layout final.
10. Salinan teks animasi tidak otomatis berarti screen reader membaca konten ganda; sebagian salinan memang ditandai `aria-hidden`.

## 12. Implementasi referensi dan konsekuensi Flutter

**OBS/CODE:** Webflow, GSAP 3.13.0, ScrollTrigger 3.13.0, Lenis 1.1.20, canvas Three.js r174, dan Rive teridentifikasi. Ini bukan inventaris lengkap semua dependensi.

Manifest proyek saat pencatatan menunjukkan aplikasi `wryck_porto` menggunakan Flutter. Rive dan renderer 3D belum tercantum sebagai dependency langsung dalam `pubspec.yaml` yang diperiksa.

| Pola referensi | Kandidat Flutter, belum keputusan implementasi |
|---|---|
| Layout dan tipografi | Widget, custom font berlisensi, LayoutBuilder, constraints |
| Menu fullscreen | Stack, AnimationController, stagger, custom clip |
| Reveal teks | Pemisahan teks, clipping, controller; tangani wrapping dan semantics |
| Galeri horizontal terkait scroll | ScrollController, transform, sliver/custom layout |
| Sticky/pinned content | Sliver atau layout khusus dengan progres scroll |
| Hover/fokus | MouseRegion disertai Focus/Actions dan state touch |
| Frame khas | CustomPainter atau CustomClipper |
| Grafis stateful | Evaluasi Rive setelah asset dan lisensi disetujui |
| 3D/shader setara hero | Evaluasi renderer khusus/interop JavaScript-WebGL dan fallback |
| Detail yang mengikuti selection | State aplikasi dan panel preview, tanpa wajib 3D |

`Transform` dengan perspektif bukan pengganti renderer 3D untuk model, lighting, material, dan shader.

GSAP/ScrollTrigger tidak otomatis mengendalikan widget Flutter. Integrasi DOM/canvas eksternal menambah persoalan fokus, pointer, semantics, lifecycle, layering, dan ukuran viewport.

Flutter memungkinkan visual/motion yang kuat. Website publik tetap perlu perhatian pada SEO, initial payload, aksesibilitas, scroll, seleksi teks, serta performa. Tidak ada benchmark yang mendasari janji hasil identik atau sama cepatnya.

Belum ada persetujuan migrasi stack, pemasangan paket, pembelian font, pembuatan model, atau penggunaan hybrid renderer.

## 13. Kaitan dengan portfolio saat ini

**Sumber konteks:** `README.md` dan `pubspec.yaml` pada tanggal pencatatan; bukan audit lengkap implementasi.

README mendeskripsikan:

- Tab skills, projects, about, career.
- Side panel dengan navigasi, pencarian/filter proyek, locale dan tema.
- Deep link proyek.
- ID/EN, light/dark, kontak dan CV.
- Preview lampiran/link dengan fallback open-in-new-tab.
- Panel admin untuk pembaruan konten dan media.
- Backend Firebase.
- Tampilan awal neumorphic dengan blue-gray/teal.

**Batas redesign:** jangan menghilangkan fitur itu hanya untuk memperoleh tampilan referensi. Verifikasi behavior dan tests saat implementasi, lalu mintakan persetujuan bila struktur/fungsinya ingin diubah.

### Kandidat adaptasi yang masuk akal

- Hero personal milik pemilik portfolio, bukan portrait Lando.
- Karya unggulan sebagai pusat cerita, bukan koleksi helm fiktif.
- Galeri yang menampilkan hasil kerja beserta konteks/proses.
- Tipografi kontras untuk membedakan karakter personal dan informasi teknis.
- Navigasi yang mempertahankan keterjangkauan CV, kontak, project detail, locale, dan tema.
- Hover menjadi pelengkap; informasi penting tetap tersedia lewat tap dan keyboard.
- Motion budget: pilih sedikit momen kuat dan tenangkan area yang perlu dibaca.
- Alternatif statis/ringan untuk perangkat terbatas dan reduced motion.

Ini daftar kemungkinan, bukan layout atau fitur final.

### Keputusan yang masih terbuka

- Audiens utama portfolio dan tindakan utama yang diharapkan.
- Identitas visual sendiri, palet, pasangan font dan lisensi.
- Struktur halaman dibanding tab sekarang.
- Konten dan media yang siap dipakai.
- Tingkat motion per bagian dan kebutuhan 3D yang nyata.
- Batas ukuran asset dan target performa.
- Perilaku ID/EN dan tema dalam komposisi baru.
- Strategi SEO, deep link, dan fallback renderer.

## 14. Bukti interaksi yang dicatat

| Tindakan | Hasil sesi |
|---|---|
| Buka menu desktop/mobile | Overlay tampil; label menjadi Close menu dan expanded true |
| Hover On Track pada menu | State visual/warna dan animasi teks teramati |
| Tekan Escape saat menu desktop terbuka | Menu tetap expanded true |
| Tutup melalui hamburger | Menu tertutup |
| Klik menu On Track | Berpindah ke `/on-track` |
| Scroll Home desktop | Galeri horizontal, bagian sticky dan perubahan komposisi teramati |
| Hover/klik kartu Discoball | Interaksi kartu diperiksa; klik tidak berpindah ke halaman detail |
| Klik Calendar list | URL mendapat `#calendar-upcoming` |
| Hover row Brazil | Row hover, active selection tetap Mexico saat diperiksa |
| Klik row Brazil | Active selection, visual sirkuit, detail dan jadwal berubah |
| Klik hero lock/unlock mobile | State atribut dan label berubah lalu kembali |
| Tab setelah buka menu mobile | Fokus sempat ke logo transparan |
| Aktifkan reduced motion | Media query true; beberapa Rive tetap playing |
| Buka `/partnerships` | HTTP 404 |

Gate studi: referensi dan keterbatasan dicatat; keputusan final tidak direkayasa; tidak ada klaim audit lengkap. Ini bukan sertifikasi PASS untuk aksesibilitas, performa, atau semua kontrol situs.

## 15. Screenshot referensi yang disimpan

Folder: `docs/design/reference-assets/landonorris/`.

Screenshot adalah bukti penelitian visual, **bukan asset produksi yang boleh langsung dipakai**. Hak merek, foto, dan karya tetap milik pihak terkait. Tidak ada video motion yang direkam; gerakan tidak dapat direkonstruksi hanya dari satu frame.

| File | Konteks |
|---|---|
| `desktop-home-hero.jpeg` | Portrait dan lapisan visual hero |
| `desktop-navigation.jpeg` | Menu fullscreen dan komposisi desktop |
| `desktop-manifesto.jpeg` | Tipografi manifesto dan ruang |
| `desktop-editorial-gallery.jpeg` | Galeri foto dan kutipan dalam lintasan horizontal |
| `desktop-on-off-track.jpeg` | Pembagian dua sisi On/Off Track |
| `desktop-helmets.jpeg` | Presentasi koleksi dan frame |
| `desktop-footer.jpeg` | Navigasi, slogan dan penutupan |
| `desktop-calendar.jpeg` | Hierarki Calendar desktop |
| `mobile-navigation.jpeg` | Komposisi menu mobile; frame dapat memuat reveal yang berjalan |
| `mobile-helmets.jpeg` | Grid dua kolom dan konteks hover yang tertangkap |
| `mobile-calendar.jpeg` | Visualizer dan kontrol Calendar mobile |
| `mobile-off-track-gallery.jpeg` | Galeri personal vertikal dan tipografi |

Pemetaan timestamp sumber ada di `reference-assets/landonorris/capture-manifest.json`.

## 16. Checklist untuk sesi redesign berikutnya

- [ ] Baca studi dan screenshot; periksa ulang situs bila timing/perilaku kritis.
- [ ] Konfirmasi brief pengguna, identitas sendiri, dan batas kemiripan.
- [ ] Inventarisasi fitur/source/tests terbaru tanpa menimpa perubahan pengguna.
- [ ] Tentukan hierarchy konten nyata dan CTA utama.
- [ ] Sepakati dials dan alasan motion per bagian.
- [ ] Konfirmasi sumber/lisensi aset, font, foto, signature, dan model.
- [ ] Rancang desktop serta mobile sebagai komposisi, bukan sekadar scaling.
- [ ] Prototipe hero/scroll paling berisiko; putuskan kebutuhan 3D berdasarkan bukti.
- [ ] Pertahankan fungsi portfolio yang disepakati.
- [ ] Sediakan keyboard/fokus, Escape, touch, reduced motion, fallback statis.
- [ ] Uji loading, error, konten panjang, ID/EN, tema, dan link/deep link.
- [ ] Ukur performa pada perangkat target sebelum menerima efek mahal.
- [ ] Catat hasil verifikasi dan batas yang tersisa.

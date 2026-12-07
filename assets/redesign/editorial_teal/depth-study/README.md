# Studi portrait 2.5D

Tanggal: 2026-10-27. Prototipe lokal untuk review arah visual, bukan implementasi Flutter atau desain final yang sudah disetujui.

## Revisi aktif: penyempurnaan hero v5

Lingkup tetap prototipe terpisah. Arah portrait-led editorial teal untuk rekruter/calon klien dipertahankan: ENERGY 3 / RHYTHM 3 / MOTION 2. Aset toga tetap memakai sumber v4 yang dipilih pengguna, bukan generasi foto baru.

- Transisi jas/toga memakai crossfade dan sapuan yang bisa dibalik sebelum selesai. Full reveal mengganti alpha siluet jas; Escape mengembalikan jas.
- Liquid idle berada di tepi portrait agar identitas wajah tetap terbaca. Piksel area tengah wajah terbukti identik ketika waktu liquid terus berjalan. Trail memberi respons pointer, lalu melemah; hover pada kontrol tidak memicu reveal, pose atau trail.
- Mobile memakai dock setelah wilayah framing portrait, bukan tombol di atas wajah/jubah. Bagian bawah gambar sengaja terpotong sesuai framing, bukan klaim seluruh foto tampil.
- Desktop pendek (lebar di atas 760 px dan tinggi maksimal 700 px) memakai portrait lebih kecil dan dock dalam alur dokumen. Pada 1024×600 dan 844×390, batas bawah gambar dan awal dock sama-sama 714 px dari atas dokumen. Kontrol dapat dicapai dengan scroll dan diuji setelah scroll.
- Reduced motion dan mode statis mengganti gambar tanpa transisi. Tombol Liquid dan Gerak tetap memberi pilihan jeda efek atau semua motion.

### Bukti dan cara menguji v5

Run Chrome headless lokal dengan SwiftShader dan input/media native CDP: **115 lulus, 0 gagal**, exit 0. Bukti final ada di `hero-v5-final/verification-hero-v5.json`; preview final ada di folder yang sama. Laporan `verification-hero-v5.json` dan preview v5 pada folder induk adalah run terdahulu (111 pemeriksaan), tidak ditimpa.

Dengan server lokal pada bagian “Buka preview” aktif:

```powershell
node 'C:\Users\MP2N2\Flutter Projek\wryck_porto\assets\redesign\editorial_teal\depth-study\verify-hero-v5.mjs'
```

Runner memperbarui folder `hero-v5-final/`. Harness `verify-hero-v5.html` menjalankan regresi terdahulu dengan idle liquid dinonaktifkan hanya untuk perbandingan piksel; pengujian liquid dan transisi berikutnya memakai halaman normal.

| Kontrol/interaksi | Hasil teruji |
|---|---|
| Tema | Mengganti terang/gelap; kontras token dan layout di 320/390/760/1024/1440 px lulus |
| Gerak | Mematikan seluruh motion dan menampilkan foto statis; aktif kembali berhasil |
| Demo | Mulai melalui Enter, berhenti, dan selesai sekali tanpa loop |
| Toga | Hover, tombol, G/Escape, Tab/Enter/Space; reveal melewati frame antara, bisa dibalik, dan mengembalikan piksel jas tepat ketika liquid dijeda |
| Liquid | Mouse serta Space/Enter menjeda/melanjutkan waktu dan kedua buffer piksel |
| Identitas/footer | Menuju bagian portrait yang nyata |
| Depth map | Membuka SVG lokal yang tersedia |
| Retry | Memuat ulang dokumen pada skenario portrait gagal |
| Touch | Swipe native menggulir tanpa pose/trail atau penguncian scroll |

Preview yang ditinjau: desktop, mobile dock, mobile gelap bertoga, reduced motion, serta capture halaman penuh `hero-v5-short-1024x600.png` dan `hero-v5-short-844x390.png`. Pemeriksaan geometri memakai tinggi grid terhitung, bukan parsing custom property yang masih berupa ekspresi `clamp()`.

Delivery gate v5 (lingkup prototipe lokal):
- Hard gate PASS: aset sesuai pilihan pengguna dan berlabel edit AI, tanpa klaim/konten fiktif; kontrol di tabel, loading/error/retry, keyboard, reduced motion dan fallback teruji. Tidak ada overflow pada viewport yang diuji; tombol minimal 44 px. Kontras teks 14,19:1, teal 4,80:1, mint 10,93:1; petunjuk dan tombol memakai latar solid.
- Purpose gate PASS: sapuan menunjukkan pergantian outfit; perlindungan wajah mempertahankan identitas; dock memisahkan kontrol dari portrait. Warna, tipografi dan ruang editorial mengikuti alasan pada bagian “Keputusan visual”, tanpa menambah ikon, kartu atau glow.
- Liveliness PASS untuk studi hero: dials dipertahankan, portrait menjadi fokus, aksen teal terarah, ruang samping struktural, dan nama besar memberi perubahan skala.
- Craftsmanship PASS: 115 assertion lulus, termasuk perubahan piksel/alpha, interupsi reveal dan kontrol setelah scroll; tidak ada uncaught exception, `console.error`, atau request eksternal. Preview historis dan sumber asli dipertahankan.

Batas: visibilitas memakai override `document.hidden`, bukan background tab OS. Kontras otomatis mengukur token solid, bukan setiap piksel field transparan. Belum diuji pada perangkat fisik, Safari/iOS, Firefox, screen reader, zoom 200%, atau benchmark GPU/FPS/frame pacing. Tidak ada build Flutter karena tidak ada integrasi aplikasi.

Belum ada persetujuan visual final, commit atau deploy. Review pengguna tetap diperlukan sebelum integrasi.

## Riwayat: toga v4

Pengguna mengganti pilihan kacamata dengan toga, lalu mengirim gambar edit AI. Aset tersimpan di `toga-v4/`, termasuk JPEG unggahan dan PNG transparan. Detail provenance, metode cutout, hash, keterbatasan resolusi dan alpha compositing ada di [README aset toga](toga-v4/README.md).

Design read tetap portrait-led editorial teal untuk rekruter/calon klien, ENERGY 3 / RHYTHM 3 / MOTION 2. Toga menghubungkan identitas profesional dengan cerita wisuda yang dipilih pengguna; liquid menjadi penghubung kedua portrait, bukan dekorasi baru. Turquoise/oranye/emas berasal dari pakaian sumber, bukan aksen UI tambahan.

Kontrol aktif sekarang **Tampilkan toga/Kembali ke jas** (`#toga-toggle`). Hover, G dan Escape mengganti jas/toga. Liquid idle memperlihatkan fragmen siluet toga; full reveal mengganti alpha jas, bukan hanya overlay. Pada fallback dan reduced motion, gambar toga statis tetap tersedia. Panggung mobile disesuaikan agar topi muat.

`verify-toga-v4.mjs`: **93 lulus, 0 gagal**, exit 0. Pemeriksaan mencakup piksel idle, jeda, native pointer/touch/keyboard, kedua tema, lebar 320/390/760/1024/1440, reduced motion awal/runtime, loading/error/retry, kehilangan context serta alpha pergantian siluet. Tidak ada uncaught exception, `console.error` atau request HTTP eksternal. Sintaks `study.js` lulus.

Click-through revisi: Tema mengganti terang/gelap; Gerak mengganti statis/aktif; Demo mulai/berhenti/selesai sekali; Toga mengganti gambar lewat mouse, tap, Tab/Enter/Space, G/Escape; Liquid menjeda dan melanjutkan waktu/piksel; identitas/footer menuju portrait; depth map membuka SVG lokal; Retry memuat ulang pada portrait gagal. Rincian assertion ada di `verification-toga-v4.json`.

Preview review: `toga-v4-hover-toga.png`, `toga-v4-mobile-cap-fit.png`, `toga-v4-mobile-dark.png`, `toga-v4-reduced-toga.png`, dan `toga-v4-dark.png`. Bagian kacamata/v3 di bawah adalah riwayat, bukan deskripsi UI aktif.

Delivery gate v4:
- Hard gate PASS: gambar diotorisasi dan jelas berlabel hasil edit AI; kontrol/keyboard/fallback diuji, tanpa konten atau klaim fiktif. Layout tanpa overflow dan target minimal 44 px; kontras token teks 14,19:1, teal 4,80:1, mint 10,93:1. Preview terang/gelap menjaga keterbacaan, dengan latar solid pada petunjuk dan tombol.
- Purpose gate PASS: alasan toga, liquid dan framing mobile tertulis; tidak ada penambahan ikon, kartu, glow atau animasi template.
- Liveliness PASS untuk studi hero: wajah tetap fokus, nama besar memberi transisi skala, ruang samping struktural dan aksen teal konsisten. Preview desktop/mobile serta reduced motion diperiksa.
- Craftsmanship PASS untuk lingkup lokal: 93 assertion lulus termasuk perubahan alpha nyata; source asli dan preview historis dipertahankan. Belum ada klaim sertifikasi perangkat fisik atau performa produksi.

Tidak ada perubahan Flutter, Firebase, data portfolio, commit atau deploy. Persetujuan visual pengguna tetap diperlukan sebelum integrasi.

## Riwayat: liquid v3

`liquid.js` menyediakan field prosedural original, dievaluasi pada koordinat panggung yang sama oleh canvas latar dan shader portrait. Ini adaptasi, bukan salinan shader, model, atau aset Lando.

- Liquid idle menyatukan foto dan bidang belakang sebagai satu permukaan. Refraksi foto dibatasi sekitar 1,4 piksel sumber per sumbu, ditambah depth warp yang sudah ada.
- Trail enam titik menghubungkan respons visual langsung dengan gerakan pointer. Energinya melemah saat mouse diam, dan dibersihkan ketika pointer keluar. Touch tidak mengaktifkan trail atau mengunci scroll.
- Ghost kacamata memakai aksesori editorial/kasual yang dipilih pengguna, bukan helm Lando. Reveal idle parsial berbeda dari kacamata penuh yang dipicu hover, tombol, atau G.
- **Liquid aktif/dijeda** menghentikan field liquid saja; **Gerak aktif/nonaktif** menghentikan seluruh motion portrait. Reduced motion memakai foto dan aksesori statis tanpa liquid.
- Halaman tersembunyi atau panggung offscreen menghentikan animasi. Kegagalan liquid menyisakan depth portrait; kegagalan depth memakai foto statis dan menonaktifkan liquid.
- Warna teal dengan opacity rendah mengikat efek pada palet editorial tanpa menutupi wajah. Field bergerak terus saat idle sesuai permintaan pengguna, dengan kontrol jeda dan reduced motion sebagai batasnya.

Bukti referensi: enam frame dan metadata ada di `docs/design/reference-assets/landonorris/liquid-review-*`. Sebagian capture headless hanya menampilkan latar. Pengamatan ini tidak membuktikan seluruh mekanika liquid/helm situs referensi.

Runner revisi memakai `verify-liquid-v3.mjs`, preview `liquid-v3-*`, dan laporan `verification-liquid-v3.json`. Berkas verifikasi dan preview versi sebelumnya tetap historis, bukan bukti otomatis untuk revisi ini.

### Hasil v3 dan delivery gate

Run Chrome standalone terakhir pada 2026-10-27: **89 lulus, 0 gagal**, exit code 0, termasuk 59 regresi sebelumnya. Jalankan dengan server lokal aktif:

```powershell
node 'C:\Users\MP2N2\Flutter Projek\wryck_porto\assets\redesign\editorial_teal\depth-study\verify-liquid-v3.mjs'
```

Preview acuan run ini: `liquid-v3-idle.png`, `liquid-v3-hover-glasses.png`, `liquid-v3-mobile-glasses.png`, `liquid-v3-dark.png`, dan `liquid-v3-reduced-glasses.png`. Preview bersufiks lain adalah percobaan harness terdahulu, bukan acuan hasil akhir.

| Kontrol/interaksi | Bukti hasil |
|---|---|
| Liquid, mouse dan Tab/Space/Enter | Jeda membekukan waktu serta dua pixel buffer; lanjut menggerakkan waktu kembali; outline fokus terlihat |
| Gerak | Foto statis saat nonaktif; liquid berhenti; kembali aktif berhasil |
| Tema | Gelap/terang bekerja; layout 320/390/760/1024/1440 px tanpa overflow, tinggi tombol minimal 44 px |
| Demo | Mulai lewat Enter, berhenti lewat tombol yang sama, selesai sekali tanpa loop |
| Kacamata | Hover native, tombol, G, Escape, Tab/Enter/Space; piksel berubah dan kembali ketika liquid dijeda |
| Identitas/footer | Anchor menuju bagian portrait yang nyata |
| Depth map | Tautan membuka SVG lokal |
| Retry | Memuat ulang dokumen pada skenario portrait gagal |

- Hard gate PASS untuk prototipe: source/aset diotorisasi; tanpa konten atau statistik fiktif; loading dan kegagalan media diuji; kontrol di tabel bekerja; keyboard/reduced motion dan fallback lulus. Kontras token teks 14,19:1, teal 4,80:1, mint 10,93:1. Inspeksi preview terang/gelap memastikan field transparan tidak menutupi teks; petunjuk dan tombol berlatar solid.
- Purpose gate PASS: liquid menyatukan foto/latar, trail menunjukkan respons pointer, ghost kacamata memakai identitas aksesori yang dipilih; alasan warna, tipografi, framing dan motion tercatat. Tidak ada penambahan glow, glass, kartu, ikon atau dekorasi generik.
- Liveliness PASS dalam lingkup studi hero: ENERGY 3 / RHYTHM 3 / MOTION 2; portrait tetap fokus, ruang samping struktural, aksen teal terarah, skala nama menjadi transisi editorial. Inspeksi desktop idle/hover, mobile berkacamata, gelap dan reduced motion selesai.
- Craftsmanship PASS untuk run standalone: perubahan piksel idle foto/latar, trail menguat/melemah, native touch scroll, offscreen pause, kegagalan liquid/depth dan context loss teruji; 0 uncaught exception, 0 `console.error`, 0 request eksternal. `node --check study.js` dan `node --check liquid.js` lulus.

Percobaan QA melalui transport Playwright sebelumnya menghasilkan lima kegagalan/pemeriksaan terputus (demo, restorasi piksel aksesori, live reduced motion, touch). Hasil tersebut tidak direproduksi pada run CDP Chrome standalone lengkap di atas; jangan memakai percobaan transport itu sebagai laporan akhir.

Batas: visibilitas memakai override `document.hidden` dan handler `visibilitychange`, bukan tab OS yang benar-benar dibawa ke latar. Native reduced-motion diuji saat load dan saat runtime. Belum ada benchmark GPU/FPS, pengujian Safari/iOS, screen reader, atau perangkat sentuh fisik. Ini lulus gate prototipe lokal, bukan persetujuan desain final atau sertifikasi produksi.

## Riwayat: kacamata hitam

Pengguna memilih kacamata hitam editorial/kasual untuk transformasi hover. Versi saat ini menambahkan aksesori acetate charcoal original tanpa logo:

- `sunglasses.svg`: layer editable transparan, terdaftar pada canvas portrait 1086 × 1448. Refleksi lensa adalah ilustrasi, bukan rekonstruksi lingkungan asli.
- `portrait-sunglasses-v2.png`: komposit PNG transparan berukuran sumber, dibuat dari cutout asli dan SVG aksesori. Tidak mengubah berkas foto asli.
- `sunglasses-v2-hover-glasses.png`: preview hover desktop; `sunglasses-v2-mobile-glasses.png`: preview tombol pada mobile; `sunglasses-v2-reduced-glasses.png`: mode statis reduced motion.
- Preview revisi ini memakai awalan `sunglasses-v2-`. Preview lama, termasuk berkas yang berubah dari luar sesi, tidak ditimpa.
- `verification-sunglasses-v2.json`: laporan revisi kacamata sebelum liquid, **59 pemeriksaan lulus**, tanpa uncaught exception atau `console.error` aplikasi. `verification.json` adalah laporan historis sebelum aksesori.

Pointer yang mengenai piksel opaque pada portrait memunculkan kacamata; area transparan tidak memicunya. Saat pointer keluar, kacamata menghilang kecuali dipertahankan dengan tombol **Pakai kacamata**. Tombol itu juga menjadi kontrol tap dan dapat dioperasikan dengan Tab/Enter/Space. Saat portrait mendapat fokus, **G** mengganti aksesori dan **Escape** melepasnya.

Pada WebGL, SVG dipakai sebagai tekstur tambahan dan disampel dengan koordinat depth yang sama seperti foto. Opacity diinterpolasi secara terbatas, bukan loop. Pada fallback tanpa WebGL, layer SVG tetap dapat dipakai di atas foto statis. Reduced motion meniadakan transisi, tetapi tidak menghilangkan kontrol aksesori. Jika SVG gagal dimuat, hanya kontrol aksesori yang dinonaktifkan; depth portrait tetap berjalan.

Pemeriksaan tambahan membuktikan tombol aksesori mengubah piksel canvas, lalu mengembalikannya tepat ke keadaan sebelumnya. Hover native, pengabaian area transparan, G/Escape, Tab/Enter/Space native, tombol mobile, reduced-motion native tanpa transisi, serta fallback aksesori diuji. Inspeksi visual dilakukan pada komposit sumber, hover desktop, dan mobile.

Delivery gate revisi: hard gate PASS (aset sesuai pilihan eksplisit, source asli dipertahankan, kontrol dan fallback diuji); purpose gate PASS (kacamata mendukung karakter editorial/kasual yang dipilih, tanpa merek); liveliness PASS untuk studi hero (transformasi fokus pada portrait, bukan dekorasi halaman); craftsmanship PASS untuk lingkup prototipe (59 pemeriksaan dan preview tercatat). Batas perangkat/browser di bagian akhir tetap berlaku.

Satu percobaan runner sempat timeout akibat proses server lama yang kehilangan kanal output setelah launcher dihentikan. Proses server milik pengujian dihentikan bersama turunannya dan dijalankan ulang sebelum verifikasi akhir. Ini bukan kegagalan shader. Assertion reduced-motion juga dipisahkan antara stub JavaScript dan media emulation native, karena stub tidak mengubah CSS media query.

## Buka preview

Dari PowerShell, jalankan:

```powershell
py -m http.server 8766 --bind 127.0.0.1 --directory 'C:\Users\MP2N2\Flutter Projek\wryck_porto\assets\redesign\editorial_teal'
```

Buka `http://127.0.0.1:8766/depth-study/`. Hentikan server dengan Ctrl+C. Jangan membuka HTML langsung melalui `file://`, karena pemuatan tekstur WebGL dapat diblokir browser.

- Pointer mouse: respons halus dan terbatas, kembali ke tengah ketika meninggalkan portrait.
- Keyboard: Tab menuju portrait, tombol panah mengubah pose, Home kembali ke tengah.
- **Putar demo sekali**: lintasan demonstrasi 5,2 detik, bukan animasi berulang. Tombol yang sama menghentikannya.
- **Gerak aktif/nonaktif**: beralih antara WebGL dan foto statis.
- **Tema gelap/terang**: kedua tema tersedia.
- Layar sentuh: tidak ada kontrol drag, sensor perangkat, atau penguncian scroll. Metadata profesional berada setelah portrait pada mobile.
- Reduced motion: foto statis, tanpa pemuatan depth map saat pembukaan awal.

## Teknik dan sumber

`depth-map.svg` adalah estimasi kedalaman artistik yang ditulis lokal dengan bentuk dan gradasi halus. Ini bukan prediksi model AI, bukan depth hasil kamera, dan bukan geometri wajah yang akurat. Bagian wajah, hidung, rambut, leher, dan jas diberi kedalaman kasar untuk menguji kesan volume.

Shader di `study.js` menggeser koordinat sampel foto menggunakan depth map. Tidak ada rekonstruksi wajah, inpainting, atau generasi sisi wajah baru. Revisi liquid menambahkan refraksi dan tint teal ringan pada hasil render, bukan mengubah berkas foto sumber. Jangan menyatakan piksel hasil render identik dengan sumber.

Pergeseran depth dibatasi oleh `pose × (0.014, 0.009) × (depth − 0.32)` dalam koordinat tekstur. Translasi lapisan tambahan maksimal 9 px horizontal, 5 px vertikal; framing scroll maksimal 12 px. Ini bukan rotasi kepala bebas atau sistem pencahayaan 3D.

Foto: `../portraits/portrait-color.png`, turunan yang sudah dibuat dari `assets/images/profile_portrait.png`. Hash kedua sumber asli dan cutout tetap cocok dengan manifest paket sebelumnya. Tidak ada unggahan foto, panggilan model eksternal, pemasangan paket, atau perubahan izin MCP.

EffectCraft diperiksa, tetapi tidak dipakai untuk menyimpan proyek ini karena batas root baca/tulis skill yang aktif. Tidak ada upaya melewati batas tersebut. Sumber editable prototipe adalah HTML/CSS/JS dan SVG lokal, bukan proyek EffectCraft/FigCraft.

## Keputusan visual

Design read: portrait-led editorial portfolio untuk rekruter dan calon klien. ENERGY 3 / RHYTHM 3 / MOTION 2. Ini studi hero dan transisi identitas, bukan klaim bahwa seluruh portfolio sudah selesai.

- Portrait besar di tengah mempertahankan hierarki v2 dan membuat identitas pemilik menjadi fokus.
- Warna off-white, charcoal, dan teal berasal dari arah editorial teal yang telah dipilih. Tidak memakai lime atau merek Lando.
- Bingkai lengkung memberi batas panggung bagi portrait; tidak mengikuti wajah dan tidak diklaim sebagai wireframe 3D.
- Arial tebal dipakai untuk identitas yang mudah dipindai tanpa font baru; Georgia hanya menjadi kontras editorial pendukung.
- Nama besar berada setelah portrait, agar wajah tidak tertutup headline.
- Pada mobile, metadata samping dihilangkan dari panggung; fokus profesional tetap ditampilkan di bawah nama. Petunjuk memiliki latar solid agar terbaca di depan jas.
- Motion awal menguji kedalaman portrait dan framing scroll. Revisi liquid menambahkan aliran idle berulang sesuai permintaan pengguna, dengan alasan dan kontrol di bagian revisi v3.

## Berkas

- `index.html`, `study.css`, `study.js`: prototipe editable tanpa dependensi.
- `depth-map.svg`: depth map editable berukuran 1086 × 1448.
- `preview-desktop.png`, `preview-dark.png`: viewport 1440 × 900.
- `preview-mobile.png`, `preview-mobile-dark.png`: viewport 390 × 844.
- `preview-pose-left.png`, `preview-pose-right.png`: bukti dua pose pointer.
- `preview-static-fallback.png`: komposisi reduced motion 1440 × 900. Pada runtime fallback memakai cutout sumber, bukan screenshot ini.
- `verify.html`: pengujian browser same-origin. Bagian reduced-motion di sini menggunakan stub eksplisit.
- `verify.mjs`: runner Node standar yang membuka Chrome headless lokal, mengirim input/media emulation native melalui CDP, menyimpan screenshot dan laporan.
- `verification.json`: hasil pengujian terakhir. Bukan laporan performa atau sertifikasi aksesibilitas.
- `capture.html`: pembungkus capture manual; bukan bagian aplikasi.

## Verifikasi

Dengan server lokal aktif, jalankan:

```powershell
node 'C:\Users\MP2N2\Flutter Projek\wryck_porto\assets\redesign\editorial_teal\depth-study\verify.mjs'
```

Runner memakai Chrome yang sudah terpasang, Node dengan WebSocket bawaan, dan profile sementara baru di folder Temp. Tidak memasang dependensi. Runner menutup Chrome miliknya setelah selesai; profile sementara tetap di Temp, tidak menghapus folder pengguna.

42 pemeriksaan lulus pada pengujian versi awal sebelum aksesori, rinciannya tersimpan dalam `verification.json`. Laporan revisi aktif dijelaskan di bagian v5 di atas; daftar berikut adalah bukti versi awal:

- WebGL berjalan; tombol panah mengubah piksel canvas, bukan hanya atribut.
- Pointer native mengubah pose ke kiri dan kanan; Home dan pointer leave kembali ke tengah.
- Demo mulai, berhenti, dan selesai sekali tanpa loop.
- Toggle motion dan kedua tema bekerja.
- Tab native mencapai identitas, tema, motion, portrait, demo dengan outline terlihat. Enter native mengaktifkan demo.
- Scroll desktop mengubah framing. Event touch sintetis tidak memutar portrait; `touch-action: pan-y` tidak mengunci scroll.
- Lebar 320, 390, 760, 1024 dan 1440 px tidak memiliki overflow horizontal; tinggi tombol minimal 44 px.
- Reduced motion diuji dengan stub unit dan media emulation native Chrome. Pada mode ini tidak meminta depth map saat load awal.
- Depth gagal, WebGL tidak tersedia, dan context loss mempertahankan foto. Portrait gagal menampilkan pesan jujur dan tombol retry yang memuat ulang.
- Link depth membuka SVG asli; link kembali menuju bagian portrait yang nyata.
- Tidak ada uncaught JavaScript exception atau `console.error` aplikasi. HTTP 404 hanya berasal dari skenario missing-media yang disengaja dan favicon saat membuka SVG langsung.
- Tidak ada permintaan media keluar dari origin lokal.
- Kontras charcoal/off-white 14,19:1; mint/charcoal 10,93:1; teal/off-white 4,80:1.
- `node --check study.js` lulus. Hash sumber asli dan cutout tidak berubah.

Pengujian awal menemukan assertion overflow yang keliru menghitung scrollbar, harness browser yang tersembunyi sehingga motion memang berhenti, dan format pengiriman Enter CDP yang belum menyertakan karakter. Runner terisolasi dan assertion diperbaiki sebelum hasil akhir dicatat. Layout mobile juga diperbaiki setelah inspeksi screenshot: portrait dinaikkan, petunjuk diberi latar solid, dan metadata tidak lagi bertumpuk di panggung.

### Delivery gate

- Hard gate PASS untuk lingkup studi: aset diotorisasi, sumber nyata, tanpa klaim/metrik palsu; keyboard, fallback, reduced motion, dan breakpoint didukung bukti pengujian di atas.
- Purpose gate PASS: warna, bingkai, hierarki nama, tipografi, dan batas motion memiliki alasan tertulis.
- Liveliness PASS untuk studi hero: satu portrait dominan, aksen teal, peralihan skala ke nama besar, serta gerak terbatas yang benar-benar mengubah render.
- Craftsmanship PASS untuk lingkup prototipe: seluruh kontrol dan tautan memiliki aksi yang diuji; tidak ada navigasi portfolio palsu atau formulir tiruan.

### Belum diverifikasi

Belum diuji pada perangkat sentuh fisik, Safari/iOS, Firefox, screen reader, zoom 200%, GPU perangkat pengguna, frame pacing, atau metrik performa produksi. SVG depth adalah estimasi artistik yang masih memerlukan persetujuan visual pengguna. Tidak ada klaim kemiripan 3D anatomis atau rotasi kepala nyata.

Tidak ada tes/build Flutter karena `lib/`, `web/`, `pubspec.yaml`, Firebase, data portfolio, dan deployment tidak diubah oleh pekerjaan ini. Integrasi Flutter menunggu review prototipe.

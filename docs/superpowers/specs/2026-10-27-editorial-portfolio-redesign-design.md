# Redesign portfolio editorial teal

Tanggal: 2026-10-27.
Status: rancangan untuk tinjauan teknis dan persetujuan pengguna, belum izin implementasi.

## Keputusan pengguna dan tujuan

Pengguna meminta kelanjutan redesign portfolio berdasarkan studi Lando Norris. Arah awal memilih **beranda editorial + tab lengkap**. Audiens dari brief sebelumnya adalah rekruter dan calon klien. Tujuan: identitas cepat terbaca, bukti karya mudah ditemukan, dan kontak/CV tetap mudah dicapai.

Arah yang sudah dipilih: editorial teal, portrait milik pemilik portfolio, dan transformasi jas/toga dari prototipe v5. Persetujuan struktur tidak otomatis menjadi persetujuan seluruh detail dokumen ini.

Design read: portfolio portrait-led untuk rekruter/calon klien, editorial teal, ENERGY 3 / RHYTHM 3 / MOTION 2.

“Sempurna” diterjemahkan menjadi kriteria penerimaan yang dapat diuji, bukan janji semua browser/perangkat bebas masalah.

### Keputusan revisi pengguna

Pengguna kemudian mengganti struktur tab dengan satu halaman panjang yang dapat discroll. Semua bagian publik, termasuk Projects, About, Skills, Career, dan Contact, tampil berurutan dalam halaman yang sama. Menu kanan atas membuka navigasi anchor ke bagian-bagian itu. Pencarian/filter proyek, ID/EN, tema, CV, kontak, deep link, dan admin tetap tersedia. Admin tetap menjadi route terpisah.

Logo splash memakai file kiriman pengguna `assets/images/portfolio-mark.jpeg`. Implementasi Flutter memiliki reveal/scale/fade 1,45 detik, tombol lewati, dan bypass reduced-motion. Komposisi EffectCraft 2,4 detik saat ini hanya ada di sesi MCP, memakai bentuk vektor rekonstruksi, dan belum diekspor atau diintegrasikan. Animasi produksi karena itu bukan output EffectCraft.

## Sumber

- `docs/design/landonorris-ui-ux-study.md` beserta screenshot referensi: pengamatan, bukan aset produksi.
- `assets/redesign/editorial_teal/previews/ui-v2-review-board.png`: draft portrait-led, bukan persetujuan seluruh mockup v2.
- `assets/redesign/editorial_teal/depth-study/README.md`: prototipe jas/toga v5, 115 pemeriksaan lokal lulus sebelum integrasi.
- `assets/redesign/editorial_teal/depth-study/toga-v4/README.md`: provenance edit AI kiriman pengguna dan batas resolusi.
- `README.md`, `pubspec.yaml` dan kode Flutter terkini: kontrak fungsi aplikasi.

## Alternatif yang dibahas

1. **Beranda editorial + tab lengkap, dipilih pengguna.** Mengubah pengalaman awal dan ritme halaman, sambil mempertahankan tab untuk konten rinci. Memerlukan integrasi hero, navigasi beranda/tab dan pengujian regresi.
2. **Susunan tab lama dengan perubahan visual saja.** Lebih sempit risikonya, tetapi tidak memberi alur editorial yang diminta.
3. Pilihan “tentukan detailnya dan langsung kerjakan” tidak dipilih; rancangan tetap diajukan sebelum implementasi.

Migrasi React/Next.js, pemasangan renderer 3D dan penyalinan situs Lando bukan alternatif dalam lingkup ini.

## Batas

- Tetap Flutter Web dan dependensi yang sudah ada. Tidak memasang paket/font baru tanpa izin.
- Tidak mengubah schema, data, autentikasi atau konfigurasi Firebase. Panel admin tetap berfungsi.
- Tidak deploy, commit, membeli aset, atau mengirim foto/source ke layanan eksternal.
- Semua perubahan pengguna dalam working tree dipertahankan, termasuk `home_screen.dart` serta perbaikan preview lampiran.
- Tidak membuat proyek, testimonial, statistik, jabatan, signature atau gambar karya fiktif.
- Tidak menggunakan font, merek, foto, model, shader atau kode Lando sebagai aset produksi.
- Prototipe historis tetap terpisah. Hasil tes prototipe bukan pengganti tes integrasi Flutter.

## Arsitektur informasi

### Beranda baru

1. Header ringkas: identitas teks, akses karya, CV dan menu; bahasa/tema tersedia langsung atau di menu pada ruang sempit.
2. Hero portrait terpusat: jas awal, transformasi toga, metadata profesional dari konten aktif. Wajah tidak ditutup headline atau kontrol.
3. Nama berskala besar setelah portrait sebagai perpindahan ritme, bukan marquee berulang.
4. Pengantar singkat dari profil yang ada; CTA spesifik “Lihat karya” menuju koleksi proyek dan “Buka CV” membuka preview yang ada.
5. Karya pilihan dari pengaturan featured aktif. Ukuran media dan teks bervariasi menurut hierarki, bukan kartu identik.
6. Ringkasan pendekatan dan pengalaman dari konten yang sudah tersedia; navigasi menuju anchor About/Career, tanpa mengarang hasil kerja.
7. Kontak/footer: tindakan kontak yang ada, CV, LinkedIn dan kembali ke awal.

Semua bagian publik berada di satu alur scroll. Skills, Projects, About, dan Career tetap menampilkan isi lengkap, bukan hanya ringkasan beranda.

Tab tidak dipakai sebagai navigasi publik pada desain terbaru. Konten dan aksi tetap sama; setiap bagian menjadi komposisi editorial yang sesuai dengan jenis isinya.

### Navigasi satu halaman

- Menu menavigasi anchor Beranda, Projects, About, Skills, Career, dan Contact; tidak ada tab untuk berpindah bagian.
- “Lihat semua karya” menggulir ke bagian Projects.
- Pencarian/filter berada dalam koleksi Projects atau panel kontrolnya. Hasil kosong menyebut pencarian/filter dan menyediakan reset.
- Menu berisi tujuan yang benar-benar tersedia; jangan menambah route fiktif.
- Menu dapat ditutup tombol, Escape, dan pemilihan tujuan. Fokus kembali ke pemicu; elemen tersembunyi tidak menerima fokus.
- Deep link detail proyek tetap memakai kontrak route yang sudah ada. Kembali dari detail harus menuju aplikasi yang dapat digunakan, bukan halaman kosong.
- ID/EN, tema dan state pencarian tidak direset hanya karena pindah tampilan.

### Detail proyek

Judul besar, kategori/periode yang benar-benar tersedia, pengantar, lalu isi dan lampiran. Media nyata mendapat ruang utama; tanpa media, komposisi tipografi tetap layak tanpa screenshot palsu.

Pertahankan semua isi dan tujuan link. Preview PDF, Figma, gambar, video dan website mempertahankan fallback buka tab baru jika embedding ditolak. Judul panjang, URL panjang dan daftar lampiran harus reflow.

### Admin

Pertahankan route, login, editor, unggahan dan tindakan simpan yang ada. Styling boleh mengikuti token bersama hanya jika tidak mengubah perilaku atau memperburuk keterbacaan. Pengujian redesign tidak mengirim simpan/unggahan ke backend nyata.

## Sistem visual

- Off-white `#F3F0E7`: bidang baca utama, memberi kontras dengan foto dan karya.
- Charcoal `#172321`: teks serta bagian identitas berkontras tinggi.
- Teal `#0F766E`: aksi/fokus di latar terang; mint `#5EEAD4` untuk aksen di bidang gelap.
- Warna pakaian dan screenshot adalah isi, bukan tambahan warna UI.
- Sans tebal dari font berlisensi yang sudah tersedia untuk nama/judul; body yang terbaca dan aksen serif sistem jika tersedia. Jangan menambah ketergantungan font jaringan.
- Permukaan utama datar, outline selektif, sudut kecil pada kontrol. Gaya neumorphic lama tidak menjadi permukaan default halaman publik baru.
- Ruang besar memisahkan cerita, ruang rapat mengelompokkan metadata. Tidak semua bagian memiliki ukuran/gap sama.
- Tanpa deretan metrik dekoratif, grid latar generik, glow atau ikon yang tidak membantu tindakan.
- Kedua tema mempertahankan hierarki dan kontras, bukan sekadar inversi seluruh gambar.

## Hero dan motion

### Perilaku yang dipertahankan

- Foto jas awal dan toga edit AI sesuai sumber yang dipilih. Sebutan “edit AI” tersedia dalam keterangan aksesibel/informasi portrait, bukan diklaim dokumentasi wisuda asli.
- Hover fine-pointer mengungkap toga; tombol menyediakan padanan touch/keyboard.
- Transisi dapat dibalik, Escape kembali ke jas, gambar tidak bertumpuk menjadi siluet ganda.
- Liquid tepi memberi hubungan visual dua outfit; area tengah wajah terlindungi.
- Gerak dapat dijeda; reduced motion menampilkan gambar tanpa animasi. Informasi portfolio tidak bergantung pada efek.
- Mouse memberi kedalaman terbatas, bukan rotasi kepala anatomis atau model 3D.
- Touch menggulir halaman normal, tanpa lock atau drag yang wajib.

### Usulan integrasi teknis

Gunakan widget hero dengan kontrak state kecil: bahasa, tema, motion/reduced motion, outfit dan ketersediaan renderer. Kontrol aksesibel dimiliki Flutter. Renderer WebGL lokal menjadi adapter khusus web di belakang conditional import; jangan menyisipkan seluruh halaman studi atau UI prototipe ke beranda.

Utamakan canvas DOM lokal tanpa iframe bersarang agar tidak membuat halaman scroll terpisah. Pisahkan engine dari query DOM kontrol prototipe sebelum reuse. Tidak memakai pesan lintas-origin, CDN, eval atau injeksi HTML konten portfolio.

Fallback gambar Flutter harus terlihat bila renderer gagal, context hilang, aset gagal, atau runtime bukan web. Kegagalan efek tidak menggagalkan navigasi/kontak. Foto gagal menunjukkan pesan yang jelas; tidak membiarkan area interaktif kosong.

Hanya satu instance renderer aktif. Resize mengikuti constraints hero; offscreen, tab tersembunyi dan route tidak aktif menjeda loop. Dispose melepaskan listener, animation frame, context/texture yang dimiliki instance. Tema/bahasa tidak boleh membuat loop ganda.

Detail adapter adalah usulan teknis yang harus dikonfirmasi melalui pemetaan source. Jika integrasi tanpa paket tidak mempertahankan input/fallback dengan benar, jangan diam-diam mengganti efek dengan animasi lain atau memasang paket; laporkan blocker.

### Motion halaman

- Menu memakai satu transisi terkoordinasi, bukan stagger panjang setiap kontrol.
- Reveal teks/media hanya untuk memperkenalkan bagian; isi tidak tertahan pada opacity nol jika animasi gagal.
- Pilih progres scroll ringan untuk perubahan skala/framing, tanpa mengganti scroll browser atau memaksa horizontal wheel.
- Galeri karya tetap dapat digunakan lewat scroll normal dan keyboard. Mobile vertikal; tidak wajib pinning horizontal desktop.
- Tidak ada intro wajib yang menahan akses portfolio, autoplay video, atau animasi semua elemen secara bersamaan.
- Durasi/easing akhir ditentukan saat implementasi; reduced motion meniadakan transform/reveal non-esensial.

## Responsif dan aksesibilitas

Layout berdasarkan ruang yang tersedia, bukan nama perangkat:

- Sempit: satu kolom, header/menu ringkas, CTA dan kontrol portrait setelah bidang gambar; karya vertikal.
- Menengah: karya dua kolom bila judul/media cukup ruang; header tidak dipaksakan menjadi baris padat.
- Lebar: portrait dominan di tengah, metadata samping terbatas, galeri editorial asimetris dan ruang baca terkendali.
- Desktop pendek/landscape: perkecil framing portrait atau alirkan kontrol di bawahnya; jangan menutup wajah atau memaksa tinggi satu viewport.
- Uji 320, 390, 760, 1024 dan 1440 px, termasuk tinggi 568/667/390/600 px serta teks diperbesar.
- Tombol minimal 44×44 px, jarak target jelas, fokus terlihat, urutan Tab logis, Enter/Space bekerja.
- Heading/nama tersedia sebagai teks semantik sekali, bukan hanya canvas atau salinan animasi yang terbaca berulang.
- Kontras AA untuk pasangan teks nyata di kedua tema; hindari teks pada media tanpa bidang pelindung.
- Konten panjang ID/EN, link panjang, proyek tanpa lampiran dan filter tanpa hasil tidak overflow.

## Data, keadaan dan privasi

Gunakan controller/model yang ada. Jangan menduplikasi konten admin ke string hardcoded untuk mengejar mockup.

Loading backend, konten cadangan, error, hasil kosong dan media gagal harus dibedakan. Pertahankan perilaku fallback yang sudah ada; jangan menyebut data cadangan sebagai perubahan tersimpan.

Karya pilihan memakai featured aktif, koleksi lengkap memakai pencarian/filter aktif. Jika sumber tidak memiliki gambar karya yang layak, tampilkan komposisi teks dan lampiran yang tersedia. Pemilihan screenshot eksternal baru memerlukan sumber/izin yang jelas.

Untuk menjaga kontrak yang ada, beranda dan Projects sama-sama memakai `visibleFeaturedProjects`, yang sudah diiris dengan hasil pencarian/filter. Jika tidak ada hasil, tampilkan keterangan filter aktif serta reset/menuju koleksi, bukan mengambil proyek di luar filter secara diam-diam.

Kontak tetap melalui mekanisme aplikasi saat ini. QA tidak mengirim pesan, formulir kontak, analytics buatan atau perubahan admin atas nama pengguna.

## Kriteria penerimaan dan bukti

1. Analyze dan tes relevan lulus; kegagalan baseline dipisahkan dari regresi redesign.
2. Build web lokal berhasil tanpa deploy dan tanpa pemasangan paket baru.
3. Browser lokal menampilkan halaman scroll, anchor navigasi, detail proyek, menu, ID/EN dan kedua tema.
4. Pencarian/filter/reset, deep link, CV, kontak dan preview lampiran mempertahankan kontrak fungsinya. QA menguji pembukaan/validasi tanpa mengirim tindakan eksternal.
5. Hero teruji di Flutter: jas/toga, pause/resume, keyboard, touch scroll, reduced motion, resize, offscreen dan fallback. 115 tes studi bukan bukti otomatis integrasi.
6. Tidak ada overflow/layout exception pada matriks ukuran dan konten panjang; screenshot desktop/mobile/gelap diperiksa.
7. Tidak ada error JavaScript/Dart yang tidak dijelaskan pada skenario biasa. Missing-media yang sengaja dipicu dicatat.
8. Gate antislop dicatat dengan bukti: hard gate, purpose, liveliness dan craftsmanship.
9. Audit request/payload dan observasi kelancaran lokal dicatat; jangan mengklaim skor/FPS/perangkat fisik tanpa pengukuran.
10. Dokumentasi menyebut file berubah, langkah menjalankan, hasil tes dan batas yang belum diuji.

Tidak diperlukan persetujuan deploy untuk QA lokal; deploy tetap di luar cakupan. Hasil akhir harus menyebut bila Safari/iOS, screen reader atau perangkat fisik belum diuji.

## Tahapan implementasi yang diusulkan

1. Catat baseline source/tes dan lindungi perubahan pengguna.
2. Terapkan token/editorial shell serta navigasi satu halaman tanpa mengubah data.
3. Bangun beranda, detail proyek dan komposisi koleksi menggunakan konten aktif.
4. Integrasikan renderer hero/fallback melalui adapter yang terisolasi.
5. Uji alur lengkap dan perbaiki layout/interaksi; perbarui bukti serta dokumentasi.

Urutan file/simbol dan pembagian pengujian akan ditulis pada implementation plan setelah rancangan disetujui.

## Tinjauan teknis

Pemetaan read-only telah selesai:

- `main.dart` memiliki satu controller bersama dan route `/`, `/admin`, `/projects/:slug`, `/detail/:slug`. Route tidak diganti. Detail menerima `?lang=en` sebagai parameter terpisah; redesign tidak mengubah kontrak locale URL sebagai efek samping.
- `HomeScreen` menambahkan ID `home` sebagai pilihan awal. ID `skills`, `projects`, `about`, `experience` dan reset shared scroll pada `_switchTab()` dipertahankan. Hero besar hanya ada di Beranda; tab rinci tidak mengulang hero.
- `DocumentShell` saat ini membatasi content 980 px dan outer 1280 px. Tambahkan mode editorial opt-in atau shell terpisah untuk home, tanpa memperlebar detail/admin secara global.
- `PortfolioController` memulai dari data lokal lalu memuat remote. Redesign tidak memperbaiki pola merge remote-only atau schema sebagai pekerjaan sampingan. Gunakan `isBusy`/`statusMessage` untuk indikator nonblokir yang terbaca pada compact maupun desktop.
- Getter pencarian dan featured tetap digunakan. Featured mengikuti urutan `featuredProjectSlugs` serta irisan `visibleProjects`; jangan mengubahnya untuk memenuhi komposisi.
- Token aktual masih pink dengan Nunito/JetBrains Mono, meski README menyebut teal. Tambahkan tema editorial terlingkup pada home/detail, termasuk dialog publiknya. Admin tetap memakai tema lama untuk membatasi risiko; bukan redesign admin penuh.
- `motion.dart` memiliki `reducedMotion()`/`motionDuration()`. Gunakan untuk animasi publik baru dan animasi lama yang ikut disentuh; durasi tetap pada switcher/entry tidak otomatis dianggap patuh.
- `ProfileQuoteBubble` dipertahankan sebagai blok pendukung di About, tidak di atas wajah. Perilaku sumber/fallback yang ada tidak diganti atau ditambah endpoint. Rotasi/reveal mengikuti pause/reduced motion jika komponen itu diubah.
- Paket `web` dan pola conditional import sudah tersedia. Adapter hero lokal tetap menjadi usulan untuk mempertahankan liquid v5; perlu spike integrasi dalam tahap implementasi sebelum memoles halaman. Jika spike gagal, minta keputusan pengguna sebelum menurunkan kesetaraan efek atau menambah paket.
- Daftarkan hanya PNG/runtime renderer yang dipakai di asset bundle, bukan screenshot, dokumen sumber dan harness QA.

`git status` telah diperiksa. Diff pengguna yang bersinggungan meliputi home, preview lampiran dan tes mobile. Perubahan tersebut harus dibaca sebelum edit dan dipertahankan; statistik diff bukan izin menulis ulang file.

Tes yang menjadi landasan: `widget_test.dart`, `mobile_layout_test.dart`, `document_shell_test.dart`, `moru_responsive_test.dart`, `moru_reduced_motion_test.dart`, `portfolio_content_test.dart`, `link_preview_test.dart`, `link_preview_dialog_test.dart`, serta token/theme/shadow tests. Ekspektasi visual lama boleh diperbarui secara sengaja, tetapi coverage fungsional tidak dihapus.

Builder check menemukan satu ambiguitas cakupan tab. Dokumen telah memperjelas bahwa seluruh tab publik ikut didesain ulang; admin tetap pengecualian. Tidak ada keputusan produk baru yang diperlukan dari temuan tersebut.

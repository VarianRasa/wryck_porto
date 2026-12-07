# Editorial Portfolio Redesign Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Mengintegrasikan beranda editorial teal dan hero jas/toga, lalu mendesain ulang empat tab serta detail tanpa kehilangan fungsi portfolio.

**Architecture:** Pertahankan controller, model, route dan backend. Tambahkan tema publik terlingkup serta shell editorial opt-in, komponen beranda terpisah, dan adapter canvas web khusus visual dengan kontrol Flutter/fallback. Admin tetap memakai tema lama.

**Tech Stack:** Flutter/Dart, HTML canvas/WebGL lokal, `package:web` dan JS interop bawaan; tanpa paket baru.

**Spec:** `docs/superpowers/specs/2026-10-27-editorial-portfolio-redesign-design.md`, disetujui pengguna pada 2026-10-27.

## Global Constraints

- Tidak memasang paket/font baru tanpa izin.
- Tidak mengubah schema, data, autentikasi atau konfigurasi Firebase.
- Tidak deploy, commit, membeli aset, atau mengirim foto/source ke layanan eksternal.
- Pertahankan perubahan pengguna, termasuk perbaikan preview dan posisi quote; baca diff sebelum edit.
- Warna: off-white `#F3F0E7`, charcoal `#172321`, teal `#0F766E`, mint `#5EEAD4`.
- ENERGY 3 / RHYTHM 3 / MOTION 2. Tanpa konten/metrik/media fiktif.
- Seluruh tab publik ikut editorial; admin tetap tema lama.
- Hero liquid v5 bukan model 3D. Tidak menurunkan kesetaraan efek atau menambah paket diam-diam jika spike gagal.
- Jalankan perintah dari root repository; gunakan `--no-pub` untuk Flutter. Build hanya lokal.

## Review Focus

- Filter aktif dengan nol featured: beranda menjelaskan keadaan dan reset, tidak menampilkan proyek di luar filter.
- Menu/dialog di atas canvas: kontrol Flutter tetap menerima pointer/fokus, canvas tidak menangkap input ketika tertutup.
- Pergantian route/tema berulang: satu loop renderer, dispose bersih, tidak ada listener/context bocor.
- ID/EN panjang dan text scale 2: semua tab/detail reflow tanpa kontrol terpotong.
- Remote error/context loss/reduced motion: isi dan navigasi tetap tersedia, efek tidak menjadi syarat membaca.

## File boundaries

- Create `lib/theme/editorial_theme.dart`: tema publik dan marker extension, tidak mengganti token admin.
- Modify `lib/main.dart`: bungkus route home/detail dengan tema publik yang mengikuti brightness; admin tidak berubah.
- Modify `lib/widgets/document_shell.dart`: opsi `editorial = false`, full-width hanya saat true, scroll key tetap.
- Create `lib/widgets/editorial/editorial_home.dart`: komposisi beranda dari model/controller yang diberikan.
- Create `lib/widgets/editorial/editorial_hero.dart`: state, controls dan semantics portrait.
- Create `lib/widgets/editorial/portrait_renderer.dart`, `_stub.dart`, `_web.dart`: adapter conditional khusus visual.
- Create `web/portrait/renderer.js`, `liquid.js`: engine lokal refactor dari studi, tidak berisi UI studi.
- Modify `web/index.html`: muat script lokal renderer; tidak mengubah Firebase/metadata di luar kebutuhan ini.
- Modify `pubspec.yaml`: daftar hanya dua portrait PNG runtime. Shader/depth lokal web di `web/portrait/`, tidak bundle QA.
- Modify `lib/screens/home_screen.dart`: tab home, reuse handler/action/controller dan ekstraksi bagian editorial.
- Modify `lib/widgets/portfolio_section_view.dart`, `entry_detail_view.dart`, `screens/detail_screen.dart`: tampilan publik editorial.
- Modify preview/contact dialog hanya untuk tema/focus bila perlu; pertahankan diff fungsional pengguna.
- Tests baru `test/editorial_theme_test.dart`, `editorial_home_test.dart`, `editorial_hero_test.dart`; update tes lama yang sengaja mengunci visual/default tab.
- QA browser lokal `tool/verify_editorial_web.mjs` dan bukti `output/editorial-redesign/`.

## Task 1: Baseline dan tema publik terisolasi

- [ ] Baca diff file yang akan disentuh; catat baseline `flutter analyze --no-pub` dan `flutter test --no-pub` ke `output/editorial-redesign/`. Jangan memperbaiki kegagalan unrelated diam-diam.
- [ ] Tambah tes `editorial theme has exact light/dark tokens and flat controls`, `admin retains Moru theme`, dan `editorial shell is full width without changing default reading shell`.
- [ ] Jalankan tes baru dan pastikan gagal karena API belum ada.
- [ ] Implementasikan `EditorialTheme.build(Brightness brightness) -> ThemeData` dan `EditorialStyle extends ThemeExtension<EditorialStyle>` untuk warna/marker publik. Gunakan font lokal/sistem, body 16 px, fokus kontras, target minimum 44×44. Hindari Google Fonts fetch baru.
- [ ] Bungkus home/detail pada `_generateRoute()` dalam widget scope yang membangun tema berdasarkan brightness context. Jangan mengubah kontrak locale atau route.
- [ ] Tambah `bool editorial` pada `DocumentShell` dan `_PageContent`; lebar/padding penuh hanya pada true. Pertahankan scroll, panel, keys dan reduced motion.
- [ ] Jalankan tes baru, `document_shell_test.dart`, `moru_responsive_test.dart`, `moru_theme_test.dart`, dan `moru_tokens_test.dart`; hasil harus lulus atau baseline failure dijelaskan.

## Task 2: Spike hero terintegrasi dan fallback

**Interfaces**

`EditorialHero({required PortfolioLanguage language, required Brightness brightness, required bool active})` memiliki state motion/outfit di Flutter.

`PortraitRenderState` immutable: `bool active`, `bool motion`, `bool reducedMotion`, `bool toga`, `bool dark`, `Offset pose`.

`PortraitRenderer({required PortraitRenderState state, required ValueChanged<bool> onReady, required VoidCallback onFailure})` adalah visual tanpa kontrol/fokus sendiri. Stub memakai gambar Flutter; web memakai canvas transparan lokal. Jangan memberi callback dalam build secara sinkron.

JS factory lokal `window.WryckPortrait.create(element, options)` menghasilkan handle `update(state)`, `resize(width,height)`, `dispose()`. Hanya data fixed state, bukan HTML atau konten admin.

- [ ] Tambah tes hero untuk `toga toggles with button and Escape`, `reduced motion disables animation but keeps outfit action`, `renderer failure shows static portrait`, `missing portrait offers retry`, dan `long localized controls fit at 320px`.
- [ ] Jalankan tes dan pastikan gagal karena widget belum ada.
- [ ] Pisahkan engine shader/liquid studi ke file runtime baru, tanpa mengedit artefak historis. Gunakan sumber gambar/depth lokal yang didaftarkan secara eksplisit; tidak ada request eksternal.
- [ ] Implementasikan conditional adapter, Flutter semantics/Actions/Focus dan pointer layering. Visual canvas aria-hidden; foto semantik memiliki label outfit dan provenance edit AI.
- [ ] Offscreen, app hidden, active=false dan reduced motion menghentikan loop. Dispose melepas listener/frame/texture/context. Batasi satu canvas per hero.
- [ ] Buktikan spike dalam build web lokal: outfit, tepi liquid, wajah terlindungi, pause/resume, resize dan fallback. Buka overlay Flutter di atas canvas, uji klik serta Tab/Escape.
- [ ] Jika tidak bisa memenuhi spike tanpa paket: berhenti pada blocker, minta keputusan. Jangan lanjut memoles integrasi yang tidak layak.
- [ ] Jalankan tes hero dan `node --check` pada dua engine runtime; simpan bukti awal di `output/editorial-redesign/`.

## Task 3: Beranda editorial dan navigasi lengkap

**Interfaces**

`EditorialHome({required PortfolioController controller, required VoidCallback onViewProjects, required VoidCallback onViewAbout, required VoidCallback onViewCareer, required VoidCallback onOpenCv, required VoidCallback onContact, required VoidCallback onCopyEmail, required VoidCallback onOpenLinkedIn})`.

Gunakan `visibleFeaturedProjects`, profile aktif dan helper ID/EN; jangan menduplikasi data dalam widget.

- [ ] Tambah tes `home is default and all four tabs remain reachable`, `tab switch resets shared scroll`, `search/filter survives tab changes`, `filtered empty featured offers reset`, `menu Escape restores trigger focus`.
- [ ] Jalankan tes baru untuk melihat kegagalan sebelum mengubah home.
- [ ] Tambah `home` pada pilihan tab; hero besar hanya pada home. Ekstrak komposisi hero/nama/pengantar/karya/pendekatan/kontak ke file baru, bukan menambah semua isi ke file home besar.
- [ ] Pertahankan `_copyEmail`, `_openCv`, `_openLinkedIn`, `_contactMe` dan route entry. “Lihat karya” membuka Projects, “Buka CV” memakai preview lama.
- [ ] Pertahankan quote pada About, isi Skills/About/Career dan CTA lama. Pada quote yang disentuh, pause/reduced motion menghentikan rotasi tanpa menghapus sumber/fallback.
- [ ] Menu berisi Beranda dan empat tab, bahasa, tema, kontrol relevan; focus traversal terkurung saat terbuka dan kembali ke pemicu saat ditutup. Search/filter tetap tersedia pada Projects.
- [ ] Tampilkan `isBusy`/`statusMessage` nonblokir di compact dan desktop, memakai fake backend untuk tes error; tidak mengubah merge remote.
- [ ] Jalankan tes baru dan `widget_test.dart`; perbarui ekspektasi default tab/visual lama secara sengaja, jangan menghapus tes fungsi.

## Task 4: Empat tab, koleksi dan detail editorial

- [ ] Tambah tes `all entry kinds retain detail routes`, `project media failure retains text and attachment actions`, `empty project list can reset filters`, `long ID/EN detail fits 320px at text scale 2`.
- [ ] Jalankan tes baru dan catat kegagalan.
- [ ] Terapkan marker `EditorialStyle` pada komponen section/entry: judul besar, metadata tenang, garis selektif dan media nyata. Pertahankan rendering lama untuk admin bila komponen digunakan bersama.
- [ ] Projects memakai featured terurut dan seluruh hasil controller. Tanpa gambar, gunakan teks/metadata nyata; jangan membuat screenshot placeholder realistis.
- [ ] Skills menata kemampuan/sertifikasi; About pengantar/proses/pendidikan; Career pengalaman kronologis. Tidak semua menjadi kartu identik.
- [ ] Detail memakai lebar baca, judul/media editorial, semua paragraf/lampiran lama dan not-found/back tetap bekerja.
- [ ] Tema dialog publik mengikuti scope tanpa mengubah aturan sandbox/provider/fallback. Pertahankan perbaikan pengguna pada link preview.
- [ ] Jalankan `portfolio_content_test.dart`, `link_preview_test.dart`, `link_preview_dialog_test.dart`, `contact_form_dialog_test.dart`, `widget_test.dart` dan tes baru.

## Task 5: Responsif, motion dan regresi integrasi

- [ ] Tambah matriks tes home/tab/detail pada 320/390/760/1024/1440 serta 844×390, 1024×600 dan text scale 2; gunakan pump terbatas ketika liquid aktif, bukan `pumpAndSettle()` yang tak berakhir.
- [ ] Tambah tes `menu and preview remain usable above renderer`, `repeated theme and route changes dispose previous renderer`, `busy/error data preserves navigation`, `reduced motion keeps every action`.
- [ ] Jalankan tes; perbaiki sumber kegagalan. Gunakan `motionDuration()` untuk switcher/reveal yang tersentuh. Konten tidak tertahan opacity nol bila animasi dimatikan.
- [ ] Jalankan analyze dan seluruh tes `--no-pub`; laporkan baseline terpisah. Build `flutter build web --release --no-pub --output build/editorial-validation`.
- [ ] Sajikan build hanya di loopback. QA dengan browser lokal, tanpa submit kontak/login admin/save/upload, tanpa deploy.
- [ ] Runner browser merekam tab/menu, kedua tema, bahasa, filter/reset, deep link/back, pembukaan CV/preview fallback, keyboard, touch-scroll, reduced motion dan context loss.
- [ ] Rekam request/payload lokal dan screenshot. Jika FPS tidak diukur, jangan membuat klaim FPS. Hentikan server/browser milik sesi setelah selesai.

## Task 6: Review dan handoff

- [ ] Review diff seluruh perubahan intended; pastikan perubahan pengguna, Firebase, data dan admin tidak ditimpa.
- [ ] Jalankan `git diff --check` dan pemeriksaan sintaks JS runtime.
- [ ] Minta satu review independen read-only atas correctness/lifecycle/regresi; perbaiki temuan terverifikasi dan ulangi tes yang relevan.
- [ ] Perbarui README dengan struktur baru, cara QA lokal, daftar bukti dan batas browser/perangkat.
- [ ] Catat gate antislop per blok dengan evidence, tanpa klaim produksi sempurna. Sampaikan perubahan, hasil tes, kegagalan baseline dan yang belum diuji. Tidak commit/deploy.

## Self-review rencana

Seluruh cakupan spec dipetakan: tema/shell (1), hero (2), beranda/navigasi/data (3), tab/detail/preview (4), responsif/motion/QA (5), bukti dan handoff (6). Lima review focus memiliki tes pada task 2–5. Tidak ada perubahan schema/router atau pemasangan paket tersembunyi.

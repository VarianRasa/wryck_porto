# DESIGN_SYSTEM.md

> **Nama internal:** Quiet Editorial Design System  
> **Inspirasi visual:** https://benji.org/  
> **Versi:** 1.0.0 • 10 November 2026  
> **Lingkup:** Homepage identitas personal, writing index, dan halaman artikel/editorial.  
> **Penting:** Ini adalah **design system turunan/rekomendasi**, **bukan token CSS resmi** benji.org.

---

## 1. Design DNA

**Keywords:** off-white, near-black, neutral greys, compact typography, restrained spacing, centered measure, hairline separators, subtle interactions.

**Prinsip:**

- 90% desain berasal dari kualitas teks, komposisi, dan jarak.
- Warna netral adalah default; gunakan aksen hanya untuk kebutuhan fungsional (contoh fokus keyboard) atau demo interaktif.
- Bentuk dasar berupa teks dan garis, bukan card/elevation.
- Utamakan konsistensi dan keterbacaan sebelum ekspresi visual.
- Artikel boleh memiliki komponen kaya, tetapi kontainer editorial tetap tenang.

### Confidence legend

- **[O] Observed:** pola visual/struktur teramati pada situs atau arsip.
- **[R] Recommended:** spesifikasi praktis yang dipilih untuk implementasi; bukan hasil inspeksi CSS asli.
- **[S] Secondary-source:** diidentifikasi oleh direktori/alat pihak ketiga.

---

## 2. Foundation: color tokens

Arche Directory menyebut background sekitar `#FCFCFB` **[S]** dan menggolongkan situs sebagai monokrom **[S]**. Warna lain di bawah merupakan **[R]**, dipilih agar kontras dan semantik UI lebih dapat diprediksi.

| Token | Hex | Peran | Asal |
|---|---|---|---|
| `--color-canvas` | `#FCFCFB` | Latar utama | [S] |
| `--color-surface` | `#FFFFFF` | Surface demo/kode bila diperlukan | [R] |
| `--color-text-primary` | `#151515` | Nama, paragraf, judul, link | [R] |
| `--color-text-secondary` | `#5E5E5E` | Label dan metadata penting | [R] |
| `--color-text-muted` | `#737373` | Date, updated date, informasi tersier | [R] |
| `--color-border-subtle` | `#ECECEB` | Divider / row separators | [R] |
| `--color-hover` | `#F3F3F1` | Hover tint yang sangat halus | [R] |
| `--color-selection` | `#E8E8E4` | Text selection | [R] |
| `--color-focus` | `#315DDB` | Keyboard focus ring saja | [R] |
| `--color-code-bg` | `#F4F4F2` | Latar blok kode | [R] |
| `--color-overlay` | `#1515151A` | Overlay minimal (opsional) | [R] |

**Kontras pada `#FCFCFB`** (dihitung secara lokal dari formula WCAG):

- `#151515` ≈ **17.79:1**.
- `#5E5E5E` ≈ **6.32:1**.
- `#737373` ≈ **4.62:1**.

> **Do not:** menggunakan grey `#9A9A9A` untuk body text normal (kontrasnya hanya ~2.74:1 di atas latar ini). Grey sangat muda boleh digunakan untuk garis/dekorasi non-informatif.

### Color usage

- **Homepage:** canvas + text-primary + text-secondary/muted + hairline border.
- **Article:** sama dengan homepage; code/demo dapat memakai surface tambahan.
- **Focus state:** warna `focus` digunakan secara sengaja untuk orientasi keyboard, meski tidak sepenuhnya monokrom.
- **Status warna:** jangan membuat warna merah/hijau tanpa kebutuhan state nyata.
- **Dark mode:** tidak ditetapkan sebagai karakter utama berdasarkan bukti yang tersedia. Tambahkan hanya jika produk memerlukan dan telah didesain serta diuji secara terpisah.

---

## 3. Foundation: typography

Analisis pihak ketiga mengidentifikasi **Inter** **[S]**. Skala berikut **[R]** demi keterbacaan dan implementasi konsisten.

**Font stack:** `Inter, ui-sans-serif, system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif`.

| Token | Font size | Line height | Weight | Penggunaan |
|---|---:|---:|---:|---|
| `type-xs` | `12px` | `18px` | 400 | Metadata kecil, footer, date |
| `type-sm` | `13px` | `20px` | 400 | Label bagian, caption |
| `type-body` | `15px` | `24px` | 400 | Homepage bio, link dan indeks |
| `type-body-lg` | `16px` | `27px` | 400 | Paragraf artikel |
| `type-section` | `18px` | `28px` | 550/600 | Heading section artikel |
| `type-article-title` | `32px` | `39px` | 600 | `h1` halaman artikel |
| `type-display` | `40px` | `48px` | 600 | Hanya bila perlu pada page khusus |
| `type-code` | `13px` | `21px` | 400 | Inline/code block dengan font mono |

### Typography rules

- Gunakan `font-feature-settings: "cv11" 1` hanya jika font build mendukung dan efeknya disetujui desain.
- Letter spacing default `0` atau sedikit negatif pada heading (`-0.015em`).
- Body teks rata kiri, bukan justified.
- Jangan menempatkan long-form article dalam ukuran 12–13px.
- Label `Writing`, tanggal dan footer tidak harus teriak; gunakan ukuran kecil dan warna yang tetap accessible.
- Judul homepage boleh sekecil body (`15px`, weight `500–600`), sesuai kepribadian editorial **[O]**.
- Judul artikel jelas lebih besar daripada homepage name **[O]**.

---

## 4. Foundation: spacing & layout

### Spacing scale [R]

| Token | Nilai | Kegunaan |
|---|---:|---|
| `space-0` | 0 | Reset |
| `space-1` | 4px | Icon / micro gap |
| `space-2` | 8px | Label–metadata |
| `space-3` | 12px | Inter-item micro |
| `space-4` | 16px | Gutter mobile, list |
| `space-5` | 20px | Padding viewport mobile |
| `space-6` | 24px | Jarak paragraf/section kecil |
| `space-8` | 32px | Group gap |
| `space-10` | 40px | Section gap |
| `space-12` | 48px | Intro–Writing |
| `space-16` | 64px | Top/bottom desktop |
| `space-20` | 80px | Vertical whitespace besar |
| `space-24` | 96px | Page spacing khusus |

### Layout tokens [R]

| Token | Nilai | Keterangan |
|---|---:|---|
| `--layout-home-width` | `560px` | Batas lebar homepage |
| `--layout-article-width` | `640px` | Lebar teks artikel |
| `--layout-media-width` | `800px` | Media demo yang sedikit lebih lebar, bila dibutuhkan |
| `--layout-page-inline` | `24px` | Padding samping default |
| `--layout-page-block` | `64px` | Padding atas desktop |
| `--layout-page-block-mobile` | `32px` | Padding atas mobile |
| `--layout-year-col` | `64px` | Kolom tahun writing index |
| `--layout-date-col` | `64px` | Kolom tanggal writing index |
| `--layout-row-gap` | `12px` | Jarak antar kolom indeks |

**Grid:** homepage adalah satu kolom pusat; daftar tulisan boleh memakai CSS Grid internal (`year | title | date`). Jangan gunakan grid multi-kolom untuk keseluruhan halaman.

**Containers:**

```css
.container-home {
  width: min(100% - 2 * var(--layout-page-inline), var(--layout-home-width));
  margin-inline: auto;
}
.container-article {
  width: min(100% - 2 * var(--layout-page-inline), var(--layout-article-width));
  margin-inline: auto;
}
```

---

## 5. Foundation: borders, radii, elevations

| Token | Nilai | Penggunaan |
|---|---|---|
| `--border-hairline` | `1px solid #ECECEB` | Divider, row separation |
| `--radius-none` | `0px` | Writing index, teks, layout utama |
| `--radius-sm` | `4px` | Code inline, tooltip, focus affordance |
| `--radius-md` | `8px` | Demo frame/button pada artikel saja |
| `--shadow-none` | `none` | Default semua komponen editorial |
| `--shadow-demo` | `0 8px 28px rgba(0,0,0,0.06)` | Demo floating opsional |

**Rule:** jika suatu informasi bisa ditampilkan sebagai teks dengan jarak dan divider, jangan langsung mengubahnya menjadi card.

---

## 6. Foundation: motion tokens

Klasifikasi pihak ketiga menyebut intro, hover, easing, dan stagger **[S]**, tetapi durasinya tidak diketahui. Angka di bawah semuanya **[R]**.

| Token | Nilai | Use case |
|---|---|---|
| `--motion-fast` | `120ms` | Hover/underline |
| `--motion-base` | `180ms` | Opacity, tint, icon micro |
| `--motion-slow` | `260ms` | Page intro |
| `--motion-stagger` | `40ms` | Jeda elemen utama, opsional |
| `--ease-standard` | `cubic-bezier(.22, 1, .36, 1)` | Enter/ease out |
| `--ease-linear` | `linear` | Progress indicator nyata |

**Motion contracts:**

- Entrance tidak menghambat pembacaan; konten ada dalam DOM dan terbaca tanpa JS.
- Hover tidak menggeser layout (hindari perubahan font-weight yang menyebabkan reflow).
- Hanya transform dan opacity bila memungkinkan.
- Reduced motion: nonaktifkan translasi, stagger, dan looping dekoratif.
- Animasi panjang di komponen demo butuh pause/replay bila diperlukan untuk kontrol pengguna.

---

## 7. Responsive design

**Breakpoints rekomendasi**, bukan yang terukur dari referensi:

| Nama | Lebar | Perilaku |
|---|---:|---|
| `compact` | `<480px` | padding `20px`; title wrap; tanggal index boleh turun ke baris kedua |
| `mobile` | `480–767px` | padding `24px`; kolom tetap satu |
| `tablet` | `768–1199px` | kontainer pusat pada max-width-nya |
| `desktop` | `≥1200px` | lebih banyak negative space, bukan lebih banyak kolom |

Jika tahun + tanggal + judul berkompetisi pada 320px, utamakan informasi semantik: judul dapat dua baris, tanggal dapat dipindahkan ke bawah judul menggunakan CSS grid areas.

---

## 8. Component inventory

### 8.1 `IdentityHeader`

**Purpose:** identitas dan tanggal pembaruan tanpa header promosi.

- **Anatomy:** Name (`h1` pada homepage), Updated (`time`, opsional).
- **Visual:** dua baris, gap `2–4px`, teks primary + muted.
- **Behavior:** statis. Jangan animasikan per huruf.
- **A11y:** `h1` unik, tanggal ditandai dengan `<time>`.

### 8.2 `BioProse`

**Purpose:** narasi profil berbentuk 2–5 paragraf.

- **Anatomy:** `<p>` berurutan dengan tautan inline.
- **Layout:** body `15px/24px`, paragraph gap `14–18px`.
- **Rules:** jangan otomatis mengubah nama perusahaan/proyek menjadi badge atau logo grid.
- **States:** inline link default, hover, focus-visible.

### 8.3 `TextLink`

**Purpose:** navigasi ringan, internal/eksternal.

- **Default:** teks primary, underline dapat halus.
- **Hover:** underline opacity/thickness bertambah tanpa reflow.
- **Focus-visible:** outline `2px solid var(--color-focus)`; offset `3px`.
- **Visited:** boleh sama dengan default untuk konsistensi editorial, tetapi jangan membuat perubahan ambigu.
- **A11y:** jangan memakai `href="#"` untuk dummy; label menjelaskan tujuannya.

### 8.4 `WritingSection`

**Purpose:** pembungkus heading `Writing` dan daftar artikel.

- **Anatomy:** label (`h2`), YearGroup list.
- **Spacing:** margin-top `48px`; heading ke daftar `10–14px`.
- **Semantics:** `<section aria-labelledby="writing-heading">`.

### 8.5 `YearGroup`

**Purpose:** kelompok publikasi berdasarkan tahun.

- **Data:** `year`, `articles[]` (sorting descending by ISO date).
- **Visual:** kolom tahun `64px`, konten di kolom berikutnya.
- **A11y:** tahun berupa heading/label grup (atau visually-hidden jika redundant); gunakan list item.
- **Empty:** jangan tampilkan tahun tanpa artikel.

### 8.6 `ArticleRow`

**Purpose:** judul dan tanggal sebagai entri indeks.

- **Anatomy:** `year?` · `title link` · `published date`.
- **Visual:** horizontal hairline, padding block `10–12px`, title left, date right.
- **Default:** transparan, tanpa card; date menggunakan muted.
- **Hover:** underline judul dan tint latar maksimal sangat ringan.
- **Focus:** tautan mendapat ring; seluruh row boleh clickable hanya jika semantic link mencakup area sesuai HTML, jangan nested anchors.
- **Long text:** wrap, tidak truncate secara default.
- **Small screen:** tanggal di row kedua bila diperlukan.
- **New badge:** teks `New` kecil, opsional, bukan pill warna terang.

### 8.7 `SiteFooter` / `LocalTimeLabel`

**Purpose:** penutup personal.

- **Anatomy:** divider pendek (opsional) + timezone label.
- **Visual:** ukuran `12px`, warna muted, top gap `40–48px`.
- **Data:** timezone IANA eksplisit dari pemilik situs; update tanpa flicker.
- **Progressive enhancement:** bila JS disabled, tampilkan timezone saja atau timestamp SSR yang tidak menyesatkan.
- **A11y:** jangan `aria-live` setiap menit; waktu adalah metadata dekoratif.

### 8.8 `ArticleHeader`

**Purpose:** navigasi kembali, judul, tanggal.

- **Anatomy:** `Index` link, `<h1>`, `<time>`.
- **Visual:** bagian identitas article lebih tegas tetapi tetap monokrom.
- **Spacing:** back link ke judul `28–40px`; judul ke tanggal `8–12px`.

### 8.9 `ArticleProse`

**Purpose:** long-form text dan struktur konten.

- **Elements:** `p`, `h2`, `h3`, `ul`, `ol`, `blockquote`, `hr`, `pre`, `code`, `a`, `figure`, `figcaption`, `table`.
- **Visual:** line-height legible, line length terbatas, heading memiliki ruang sebelum/ sesudah berbeda.
- **Rules:** heading tidak berubah menjadi accordion kecuali benar-benar dibutuhkan; external links konsisten.

### 8.10 `DemoFrame`

**Purpose:** tempat demo komponen interaktif dalam artikel.

- **Variants:** `plain`, `subtle-surface`, `wide`.
- **Defaults:** tetap di dalam editorial container; tidak semua artikel perlu frame.
- **States:** loading (label eksplisit), ready, empty/fallback, error/retry (jika data diperlukan).
- **Controls:** keyboard operable, tidak autoplay audio, ada feedback.
- **Performance:** lazy hydrate bila demo berada di bawah fold.

### 8.11 `CodeBlock` dan `InlineCode`

**Purpose:** membedakan instruksi kode dari teks biasa.

- **Font:** `ui-monospace`/font mono, 13px.
- **Background:** `--color-code-bg`, radius kecil pada inline code.
- **Overflow:** `pre` boleh scroll horizontal **di dalam blok**; halaman tidak boleh ikut overflow.
- **Control:** copy button bila diperlukan, accessible name, feedback `Copied`.

### 8.12 `Footnotes`

**Purpose:** keterangan tambahan tanpa memutus aliran membaca.

- Nomor catatan mengarah ke `#fn-1`; catatan memiliki backlink ke `#fnref-1`.
- Tetap menggunakan `<a>` dan notasi semantik.
- Scroll-margin-top untuk menghindari heading tertutup.

---

## 9. Tokens CSS — starter implementation

```css
:root {
  color-scheme: light;

  /* Colors */
  --color-canvas: #fcfcfb;
  --color-surface: #ffffff;
  --color-text-primary: #151515;
  --color-text-secondary: #5e5e5e;
  --color-text-muted: #737373;
  --color-border-subtle: #ececeb;
  --color-hover: #f3f3f1;
  --color-selection: #e8e8e4;
  --color-focus: #315ddb;
  --color-code-bg: #f4f4f2;

  /* Fonts */
  --font-sans: Inter, ui-sans-serif, system-ui, -apple-system,
    BlinkMacSystemFont, "Segoe UI", sans-serif;
  --font-mono: ui-monospace, SFMono-Regular, Menlo, Monaco,
    Consolas, "Liberation Mono", monospace;
  --text-xs: 0.75rem;
  --text-sm: 0.8125rem;
  --text-body: 0.9375rem;
  --text-article: 1rem;
  --text-section: 1.125rem;
  --text-title: 2rem;

  /* Spacing */
  --space-1: 0.25rem;
  --space-2: 0.5rem;
  --space-3: 0.75rem;
  --space-4: 1rem;
  --space-5: 1.25rem;
  --space-6: 1.5rem;
  --space-8: 2rem;
  --space-10: 2.5rem;
  --space-12: 3rem;
  --space-16: 4rem;
  --space-20: 5rem;
  --space-24: 6rem;

  /* Layout */
  --layout-home-width: 35rem;    /* 560px */
  --layout-article-width: 40rem; /* 640px */
  --layout-media-width: 50rem;   /* 800px */
  --layout-page-inline: 1.5rem;
  --layout-page-block: 4rem;
  --layout-page-block-mobile: 2rem;
  --layout-year-col: 4rem;
  --layout-date-col: 4rem;
  --layout-row-gap: 0.75rem;

  /* Border & shape */
  --border-hairline: 1px solid var(--color-border-subtle);
  --radius-sm: 4px;
  --radius-md: 8px;

  /* Motion */
  --motion-fast: 120ms;
  --motion-base: 180ms;
  --motion-slow: 260ms;
  --motion-stagger: 40ms;
  --ease-standard: cubic-bezier(0.22, 1, 0.36, 1);
}

*, *::before, *::after { box-sizing: border-box; }
html { scroll-behavior: smooth; }
body {
  margin: 0;
  color: var(--color-text-primary);
  background: var(--color-canvas);
  font-family: var(--font-sans);
  font-size: var(--text-body);
  line-height: 1.6;
  -webkit-font-smoothing: antialiased;
}
::selection { background: var(--color-selection); }
a { color: inherit; text-underline-offset: 0.16em; }
a:hover { text-decoration-thickness: 1.5px; }
:focus-visible {
  outline: 2px solid var(--color-focus);
  outline-offset: 3px;
  border-radius: var(--radius-sm);
}

.site-shell {
  width: min(calc(100% - 2 * var(--layout-page-inline)), var(--layout-home-width));
  margin-inline: auto;
  padding-block: var(--layout-page-block);
}

.writing-list { list-style: none; margin: 0; padding: 0; }
.writing-row {
  display: grid;
  grid-template-columns: var(--layout-year-col) minmax(0, 1fr) var(--layout-date-col);
  gap: var(--layout-row-gap);
  align-items: start;
  padding-block: 0.7rem;
  border-top: var(--border-hairline);
}
.writing-row__year, .writing-row__date {
  color: var(--color-text-muted);
  font-size: var(--text-sm);
}
.writing-row__date { text-align: end; font-variant-numeric: tabular-nums; }
.writing-row__title { min-width: 0; }

@media (max-width: 479px) {
  :root { --layout-page-inline: 1.25rem; }
  .site-shell { padding-block: var(--layout-page-block-mobile); }
  .writing-row {
    grid-template-columns: 3.25rem minmax(0, 1fr);
    grid-template-areas: "year title" ". date";
    column-gap: 0.75rem;
    row-gap: 0.15rem;
  }
  .writing-row__year { grid-area: year; }
  .writing-row__title { grid-area: title; }
  .writing-row__date { grid-area: date; text-align: left; }
}

@media (prefers-reduced-motion: reduce) {
  html { scroll-behavior: auto; }
  *, *::before, *::after {
    animation-duration: 0.01ms !important;
    animation-iteration-count: 1 !important;
    transition-duration: 0.01ms !important;
  }
}
```

**Penting:** Starter CSS menggunakan `writing-row__year` pada setiap baris secara struktural; pada baris setelah tahun pertama, berikan konten kosong secara visual tetapi label grup tahun harus tetap bisa dipahami screen reader. Alternatif lebih semantik adalah memisahkan `YearGroup` sebagai blok `<section>` dengan heading tahun, lalu hanya row `title | date` di dalamnya.

---

## 10. Semantic markup blueprint

Markup berikut adalah bentuk referensi **sederhana**, bukan komponen lengkap atau salinan DOM benji.org.

```html
<main class="site-shell">
  <header class="identity-header">
    <h1>Your Name</h1>
    <p class="identity-header__updated">
      Updated <time datetime="2026-11-10">Nov 10, 2026</time>
    </p>
  </header>

  <div class="bio-prose">
    <p>I design and build digital products.</p>
    <p>Read about my <a href="/work">work</a> or get in touch.</p>
  </div>

  <section aria-labelledby="writing-heading">
    <h2 id="writing-heading">Writing</h2>
    <h3 id="year-2026">2026</h3>
    <ul aria-labelledby="year-2026">
      <li>
        <a href="/example-article">A considered interface</a>
        <time datetime="2026-11-10">10/11</time>
      </li>
    </ul>
  </section>

  <footer>
    <p>Local time in Jakarta</p>
  </footer>
</main>
```

**Implementation note:** kode HTML ini sengaja tidak memaksakan layout tiga kolom; komponen semantik dapat diatur menjadi kolom yang diinginkan melalui CSS Grid. Nama, tanggal, dan tautan hanyalah placeholder.

---

## 11. UI states & interaction checklist

| Element | Default | Hover | Focus-visible | Disabled / loading |
|---|---|---|---|---|
| TextLink | Underline/treatment halus | Underline jelas | 2px outline + offset | Tidak relevan untuk anchor; jangan gunakan `disabled` pada `<a>` |
| ArticleRow | Plain white/off-white | Subtle tint/underline | Fokus pada anchor | Empty index menampilkan pesan |
| Copy button | Label Copy | Tint + cursor | Ring jelas | `Copying…`; kemudian `Copied` dengan pengumuman yang tidak berlebihan |
| Demo button | Base control | Perubahan tint | Ring jelas | Gunakan `disabled` asli saat tak dapat diaktifkan |
| Footnote link | Nomor super | Underline | Ring jelas | Tidak relevan |

**No fake interactivity:** elemen yang menyerupai tautan harus berfungsi; jangan mengubah `<div>` menjadi tombol semu. Gunakan `<button>` untuk tindakan, `<a>` untuk navigasi.

---

## 12. Component composition rules

**Home page:**

```text
PageShell
├── IdentityHeader
├── BioProse
├── WritingSection
│   └── YearGroup (repeat)
│       └── ArticleRow (repeat)
└── SiteFooter
    └── LocalTimeLabel (optional)
```

**Article page:**

```text
ArticleShell
├── BackLink
├── ArticleHeader
├── ArticleProse
│   ├── ArticleSection (repeat)
│   ├── CodeBlock (optional)
│   ├── DemoFrame (optional)
│   └── Footnotes (optional)
└── ReturnToIndex
```

**Naming:** file komponen `kebab-case.tsx`, React component `PascalCase`, CSS classes `kebab-case`/BEM, design tokens `--category-role-variant`.

---

## 13. Design QA — test matrix

| Pemeriksaan | 320px | 390px | 768px | 1440px |
|---|:---:|:---:|:---:|:---:|
| Tidak overflow horizontal | ✓ | ✓ | ✓ | ✓ |
| Reading line length nyaman | ✓ | ✓ | ✓ | ✓ |
| Year/title/date terbaca | ✓ | ✓ | ✓ | ✓ |
| Focus-visible jelas | ✓ | ✓ | ✓ | ✓ |
| Artikel dengan kode/media aman | ✓ | ✓ | ✓ | ✓ |
| Reduced motion tidak menyembunyikan konten | ✓ | ✓ | ✓ | ✓ |

**Tambahan wajib:** keyboard-only navigation; screen reader heading landmarks; zoom 200%/400%; contrast; long title; empty list; remote image failure; JS disabled where possible; mobile touch targets; browser back navigation.

---

## 14. Figma / implementation handoff

### Style names

```text
Colors/Canvas
Colors/Text/Primary
Colors/Text/Secondary
Colors/Text/Muted
Colors/Border/Subtle
Colors/Focus
Typography/Body
Typography/Body Large
Typography/Label
Typography/Article Title
Spacing/4 .. Spacing/96
Components/Identity Header
Components/Text Link
Components/Article Row
Components/Year Group
Components/Article Header
Components/Demo Frame
```

### Screens to design

1. Homepage desktop — 1440 × 900.
2. Homepage mobile — 390 × 844.
3. Article template desktop — 1440 × 900.
4. Article template mobile — 390 × 844.
5. UI states sheet — hover, focus, long title, empty, reduced motion.

**AI agent handoff:** baca `DESIGN.md` untuk intent/UX dan `DESIGN_SYSTEM.md` untuk token/komponen. Implementasikan keduanya sebagai satu kontrak. Jangan membuat token alternatif per halaman atau menambah library UI berat tanpa kebutuhan yang terukur.

---

## 15. Source & attribution

- https://benji.org/ — struktur dan konten homepage.
- https://media.arche.directory/shots/benji-full.webp?v=065e704c93 — screenshot arsip (27 Okt 2026).
- https://arche.directory/sites/benji — deskripsi gaya, klasifikasi font/background/interaksi.
- https://save.design/analyze/benji-org — indikasi teknologi (pihak ketiga, bukan audit kode mandiri).
- https://benji.org/drawesome — contoh artikel dan dokumentasi komponen.
- https://benji.org/liveline — contoh artikel dengan demo/state/code.
- https://benji.org/morphing-icons-with-claude — inspirasi motion dan interaksi.
- https://www.w3.org/TR/WCAG22/ — acuan aksesibilitas.

*Dokumen ini adalah spesifikasi independen yang mengambil pembelajaran dari referensi publik. Semua nilai bertanda [R] adalah keputusan desain baru, bukan klaim ekstraksi token milik benji.org.*

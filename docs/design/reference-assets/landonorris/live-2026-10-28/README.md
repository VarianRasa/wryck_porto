# Live capture landonorris.com — 2026-10-28

Capture ulang situs referensi untuk memastikan studi 2026-10-27 masih relevan.
Pengambilan memakai Chromium melalui `agent-browser`, bukan perangkat fisik.

## Konteks

- Desktop: 1440 x 900, halaman Home setinggi 13.576 CSS px.
- Mobile: 390 x 844, halaman Home setinggi 10.079 CSS px.
- Home desktop diambil pada 15 posisi scroll berurutan, masing-masing 900 px.
- Home mobile diambil pada 13 posisi scroll berurutan, masing-masing 760 px.
- Menu desktop dan menu mobile diambil dalam keadaan terbuka.
- Halaman dalam: `/on-track`, `/off-track`, `/calendar`, masing-masing pada posisi atas dan setelah scroll 1.400 px.

## File

| File | Isi |
|---|---|
| `desktop-01-hero.png` | Hero portrait, wireframe, katalog kecil, kontrol Store/menu |
| `desktop-02.png` | Marquee teks besar dan potret di tengah |
| `desktop-03.png` | Peralihan ke manifesto |
| `desktop-04.png` | Manifesto gelap, kata bergaris bawah lime, foto kecil |
| `desktop-05.png` | Awal galeri editorial asimetris |
| `desktop-06.png` | Galeri, kutipan, dan potret |
| `desktop-07.png` | Galeri lanjutan |
| `desktop-08.png` | Pembuka On Track / Off Track |
| `desktop-09.png` | Helm dan pembuka Helmets Hall of Fame |
| `desktop-10.png` | Grid helm |
| `desktop-11.png` | Grid helm dan transisi |
| `desktop-12.png` | Store/campaign dan statistik |
| `desktop-13.png` | Partners |
| `desktop-14.png` | Sosial dan penutup |
| `desktop-15.png` | Footer lime dengan slogan, helm, dan tautan |
| `desktop-menu.png` | Menu fullscreen desktop |
| `mobile-01-hero.png` | Hero mobile |
| `mobile-02.png` … `mobile-13.png` | Alur Home mobile |
| `mobile-menu.png` | Menu fullscreen mobile |
| `desktop-on-track-01/02.png` | On Track: hero dan blok statistik |
| `desktop-off-track-01/02.png` | Off Track: hero dan proyek personal |
| `desktop-calendar-01/02.png` | Calendar: judul, pilihan race, tabel |

## Catatan

- Rekaman video gagal karena `ffmpeg` tidak tersedia di mesin ini. Bukti gerak
  saat ini berupa rangkaian frame, bukan video.
- Nama file tidak boleh dianggap urutan section final; posisi scroll melewati
  bagian yang di-pin sehingga beberapa frame menampilkan state transisi.
- Screenshot adalah bukti penelitian, bukan aset produksi. Hak merek, foto,
  font, dan karya tetap milik pemiliknya.
- Temuan yang dikonfirmasi ulang: menu desktop tidak tertutup dengan Escape;
  label metadata kecil; beberapa kontrol Calendar berupa baris non-fokus.

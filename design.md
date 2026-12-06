# Design UI Menu Roblox

Spesifikasi desain untuk `MenuUI_v3.lua`. Gaya: sidebar bergrup, header halaman, sub-tab bergaris bawah, dan kartu dua kolom. Tema bawaan abu kebiruan gelap dengan aksen biru, datar tanpa gradien atau bayangan.

## 1. Prinsip

- **Gelap dan datar.** Kedalaman dibuat dari tingkat warna latar dan garis tepi 1 px, bukan bayangan.
- **Satu aksen.** Warna biru hanya menandai yang aktif atau terpilih: sub-tab, nilai slider, knob toggle hidup, dan teks keybind.
- **Berlapis rapi.** Jendela, sidebar, kartu, lalu kolom isian, masing-masing satu tingkat lebih gelap atau lebih terang dari induknya.
- **Menyesuaikan layar.** Ukuran jendela dihitung dari layar. Di layar sempit kartu jadi satu kolom.

## 2. Warna

| Token | Hex | RGB | Dipakai untuk |
| --- | --- | --- | --- |
| `Background` | `#242832` | 36, 40, 50 | Latar jendela |
| `Sidebar` | `#1E212A` | 30, 33, 42 | Latar sidebar |
| `Card` | `#2C303C` | 44, 48, 60 | Kartu, kartu notifikasi |
| `Stroke` | `#3E4454` | 62, 68, 84 | Garis tepi, garis pemisah, scrollbar |
| `Field` | `#1A1D25` | 26, 29, 37 | Kolom isian, dropdown, tombol, trek slider, toggle mati |
| `Hover` | `#3A4050` | 58, 64, 80 | Item sidebar aktif, hover tombol dan item dropdown |
| `Text` | `#F0F3FA` | 240, 243, 250 | Teks utama, trek toggle hidup, knob slider |
| `SubText` | `#A0A8B8` | 160, 168, 184 | Teks pendukung, item tidak aktif, judul section |
| `Accent` | `#46A0FF` | 70, 160, 255 | Garis bawah sub-tab, isi slider, knob toggle hidup, teks keybind, logo |
| `Danger` | `#EB505A` | 235, 80, 90 | Tombol tutup |

Palet alternatif biru laut (tempel ke tabel `THEME`):

| Token | Hex |
| --- | --- |
| `Background` | `#0A1622` |
| `Sidebar` | `#08121C` |
| `Card` | `#0F2234` |
| `Stroke` | `#1E405C` |
| `Field` | `#08121C` |
| `Hover` | `#163248` |
| `Text` | `#E8F5FF` |
| `SubText` | `#7DA0BC` |
| `Accent` | `#0096DC` |

Warna tipe notifikasi:

| Tipe | Hex | Simbol |
| --- | --- | --- |
| `info` | sama dengan `Accent` | `i` |
| `sukses` | `#2EC48C` | `OK` |
| `peringatan` | `#F5B041` | `!` |
| `error` | `#EB505A` | `X` |

## 3. Tipografi

| Peran | Font | Ukuran |
| --- | --- | --- |
| Judul halaman (header kanan) | Gotham Bold | 17 |
| Nama menu (header sidebar) | Gotham Bold | 15 |
| Judul kartu | Gotham Bold | 14 |
| Judul section sidebar (huruf kapital) | Gotham Bold | 11 |
| Item sidebar, sub-tab, tombol | Gotham Medium | 13 |
| Label elemen, kolom isian, item dropdown | Gotham | 13 |
| Teks keybind | Gotham Medium | 12 |
| Nilai slider, `AddLabel` | Gotham | 12 |
| Judul notifikasi | Gotham Bold | 13 |
| Isi notifikasi | Gotham | 12 |

Teks rata kiri, kecuali nilai slider dan panah dropdown (rata kanan) serta simbol ikon notifikasi (tengah).

## 4. Tata letak

### Jendela

| Properti | Nilai |
| --- | --- |
| Lebar | layar - 40, dibatasi 340 sampai 680 |
| Tinggi | layar - 40, dibatasi 260 sampai 420 |
| Radius, garis tepi | 12, 1 px `Stroke` |
| Posisi awal | tengah layar |
| Mode lebar (lebar >= 560) | sidebar 180, dua kolom kartu |
| Mode sempit (lebar < 560) | sidebar 120, satu kolom kartu |
| Diminimalkan | tinggi 52 (setinggi header), lebar tetap |

Tinggi header sidebar dan header kanan sama (52), supaya garis pemisah keduanya sejajar. Ukuran dihitung sekali saat jendela dibuat.

### Sidebar

| Bagian | Nilai |
| --- | --- |
| Header | tinggi 52, logo 28 x 28 radius 8 (huruf pertama nama menu) di x = 14, nama menu di x = 52, garis pemisah di bawahnya |
| Daftar navigasi | mulai 8 px di bawah header, padding kiri/kanan/bawah 10, jarak antar item 4 |
| Judul section | tinggi 28, huruf kapital, padding kiri 8 |
| Item halaman | tinggi 34, radius 8, label di x = 38 |
| Ikon item | gambar 18 x 18 di x = 10 (kalau `ikon` diberikan), atau titik 6 px di x = 16 |

Status item: aktif = latar `Hover`, teks `Text`. Tidak aktif = transparan, teks `SubText`. Hover (tidak aktif) = latar `Hover` transparansi 0.6.

### Sisi kanan

| Bagian | Nilai |
| --- | --- |
| Header | tinggi 52, judul halaman di x = 18, tombol di kanan |
| Tombol header | 28 x 28, radius 7. Minimize (`-`, latar `Hover`) di x = -46, tutup (`X`, latar `Danger`) di x = -12 |
| Bar sub-tab | tinggi 38, padding kiri 18, jarak antar tab 20, garis pemisah di bawahnya |
| Sub-tab | lebar mengikuti teks. Aktif: teks `Text` dan garis bawah `Accent` 2 px. Tidak aktif: teks `SubText` |
| Area konten | padding atas 14, kanan 14, bawah 14, kiri 18. Bisa digulir, scrollbar 3 px `Stroke` |
| Kolom | jarak antar kolom 12, jarak antar kartu 12 |

### Kartu

Latar `Card`, radius 10, garis tepi 1 px `Stroke`, padding 12, jarak antar isi 10. Tinggi menyesuaikan isi. Baris pertama adalah judul kartu (tinggi 22).

## 5. Elemen di dalam kartu

| Elemen | Tinggi | Struktur dan status |
| --- | --- | --- |
| `AddLabel` | 20 | Teks `SubText` ukuran 12, boleh dibungkus. |
| `AddButton` | 32 | Latar `Field`, garis tepi `Stroke`, radius 6, teks `Text`. Hover: latar `Hover`. |
| `AddToggle` | 26 | Label di kiri. Trek 40 x 20 radius 10 di kanan, knob 16 px. Hidup: trek `Text`, knob `Accent` di kanan. Mati: trek `Field`, knob `SubText` di kiri. Mengembalikan objek dengan `Set` dan `Get`. |
| `AddSlider` | 42 | Label di kiri, nilai di kanan atas (`SubText`). Trek tinggi 4 radius 2 (`Field`) di y = 30, isi `Accent`, knob lingkaran 12 px `Text`. Parameter `step` opsional (bawaan 1). Seluruh baris bisa disentuh. |
| `AddDropdown` | 52 (tertutup) | Label 18 px di atas. Kolom pilihan tinggi 30 (`Field`, radius 6) dengan nilai di kiri dan `v` di kanan. Daftar terbuka di bawahnya (`Field`, radius 6, padding 2), item tinggi 28. Memilih item menutup daftar. |
| `AddTextbox` | 52 | Label 18 px di atas. Kolom isian tinggi 30 (`Field`, radius 6, padding 10). Placeholder `SubText`. Callback dipanggil saat kolom kehilangan fokus. |
| `AddKeybind` | 28 | Label di kiri, tombol 104 x 24 radius 5 di kanan (`Field`, teks `Accent`). Setelah diklik tampil `Tekan tombol...`. Escape membatalkan. |

## 6. Notifikasi

`window:Notify(judul, isi, tipe, durasi)`. Durasi bawaan 3 detik.

| Properti | Nilai |
| --- | --- |
| Posisi | kanan bawah, jarak 16 dari tepi, bertumpuk ke atas dengan jarak 8 |
| Kartu | 290 x 66, latar `Card`, radius 8, garis tepi `Stroke` |
| Ikon | lingkaran 28 px berwarna sesuai tipe, simbol berwarna `Background` |
| Judul | x = 52, y = 8, satu baris, terpotong dengan elipsis |
| Isi | x = 52, y = 28, maksimal dua baris |
| Tombol tutup | `x` 22 x 22 di pojok kanan atas |
| Bar progres | tinggi 3 di dasar kartu, warna sesuai tipe, menyusut sesuai durasi |

## 7. Animasi

| Aksi | Durasi | Easing |
| --- | --- | --- |
| Hover, warna toggle, geser knob | 0.15 s | Quad |
| Buka atau tutup dropdown | 0.18 s | Quad |
| Minimize jendela | 0.2 s | Quad |
| Notifikasi masuk | 0.3 s | Back |
| Notifikasi keluar | 0.25 s | Quad |
| Bar progres notifikasi | sesuai durasi | Linear |

Animasi hanya mengubah warna, ukuran, dan posisi. Tidak ada animasi yang berulang terus-menerus.

## 8. Perilaku

- Jendela digeser lewat header sidebar atau header kanan (mouse dan sentuhan).
- `-` meminimalkan jendela. `X` menghapus menu.
- `RightShift` menampilkan atau menyembunyikan menu. Ganti lewat `window:SetToggleKey(key)` atau elemen Keybind.
- Selama Keybind menunggu tombol baru, pintasan menu dan pintasan lain dinonaktifkan sementara.
- Halaman pertama dan sub-tab pertama di tiap halaman terpilih otomatis. Pindah halaman membuka kembali sub-tab terakhir yang dipilih di halaman itu.
- Judul header kanan selalu mengikuti nama halaman yang aktif.

## 9. Struktur kode

```
Library:CreateWindow(judul)  -> window
  window:AddSection(nama)
  window:AddPage(nama, ikon?)   -> page      (ikon = "rbxassetid://ID")
    page:AddTab(nama)           -> tab
      tab:AddCard(judul, kolom) -> card      (kolom 1 atau 2)
        card:AddLabel(teks)
        card:AddButton(teks, callback)
        card:AddToggle(teks, default, callback)
        card:AddSlider(teks, min, max, default, callback, step?)
        card:AddDropdown(teks, daftar, default, callback)
        card:AddTextbox(teks, placeholder, callback)
        card:AddKeybind(teks, tombol, onChanged, onPressed)
  window:Notify(judul, isi, tipe, durasi)
  window:SetToggleKey(tombol)
```

Mengganti tema: ubah tabel `THEME` di bagian atas `MenuUI_v3.lua`. Warna tipe notifikasi ada di tabel `NOTIF_TYPES`. Pakai nilai dari tabel warna di atas supaya semuanya tetap serasi.

## 10. Keterbatasan yang diketahui

- Tombol header (28 px) lebih kecil dari ukuran sentuh yang nyaman (sekitar 44 px). Perbesar kalau menu banyak dipakai di HP.
- Keybind hanya bekerja di perangkat dengan keyboard.
- Ukuran jendela dan jumlah kolom dihitung sekali saat dibuat, belum menyesuaikan kalau layar berputar atau diubah ukurannya.
- Tanpa `ikon`, item sidebar memakai titik kecil sebagai penanda. Ikon butuh ID aset gambar dari Roblox.
- Panah dropdown berupa huruf `v`, bukan gambar.
- `NotifikasiUI.lua` adalah modul terpisah berpalet biru laut. `MenuUI_v3.lua` sudah punya `window:Notify` sendiri yang memakai palet menu.

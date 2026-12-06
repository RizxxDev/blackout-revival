---
trigger: always_on
description: Wajib membaca dan memelihara folder docs/ (pengetahuan modul, cara membuat fitur, arsitektur, serta catatan bug & pitfalls) pada setiap sesi pengembangan di workspace ini.
---

# Aturan Dokumentasi Proyek (`docs/`)

Proyek ini menggunakan `docs/` sebagai sumber pengetahuan utama (*living documentation*) agar setiap perubahan konsisten dan tidak mengulang kesalahan masa lalu.

## 1. Sebelum Menulis atau Mengubah Kode
- Baca `docs/README.md` untuk memahami peta dokumen proyek.
- Baca `docs/bugs-and-pitfalls.md` sebelum menambah variabel lokal, hook, remote, UI component, atau menjalankan perintah validasi agar tidak mengulang bug yang sudah pernah terjadi.
- Saat menyentuh fitur terkait remote atau module game, baca terlebih dahulu ringkasan yang relevan di `docs/game-modules/` (dan file mentah di `docs/game-modules/raw/` bila perlu detail baris asli).

## 2. Pembaruan Otomatis Setelah Perubahan
Setiap kali ada hal baru di dalam sesi, **wajib** perbarui `docs/` pada sesi yang sama:
- **Module / DataModel dump baru dari user**:
  1. Simpan source/dump mentah utuh ke `docs/game-modules/raw/<nama>.lua` (atau `.txt`) tanpa teks percakapan/prompt di awal maupun akhir.
  2. Buat atau perbarui ringkasan terstruktur di `docs/game-modules/<nama>.md` (path instance, remote + payload, atribut/tag, signature fungsi, catatan hook).
  3. Tambahkan entri di `docs/game-modules/README.md` dan `docs/README.md`.
- **Fitur baru atau perubahan perilaku fitur**:
  - Buat atau perbarui panduan cara membuat & kontraknya di `docs/features/<nama-fitur>.md`, serta perbarui `docs/architecture.md` dan changelog di `docs/README.md` bila struktur UI/test berubah.
- **Bug, error executor/Lua 5.4, atau jebakan baru yang ditemukan**:
  - Tambahkan entri baru ke `docs/bugs-and-pitfalls.md` dengan format **Gejala**, **Akar Masalah**, **Solusi / Aturan Wajib**, dan **Referensi Kode**.

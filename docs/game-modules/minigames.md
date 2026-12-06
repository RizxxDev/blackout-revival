# Module `Minigames` (`SafeUnlock` & `Lockpick`)

- **Lokasi di Game**: `Players.<LocalPlayer>.PlayerGui.Minigames.MinigameHandler.Minigames` (`ModuleScript`)
- **Arsip Mentah**: [minigames.lua](./raw/minigames.lua) (`683` baris)
- **Panduan Fitur Terkait**: [Cara Membuat Instant Lockpick & Instant Interactions](../features/instant-lockpick.md)

---

## 1. Tujuan Module

Mengelola minigame klien saat pemain membuka brankas (`SafeUnlock`) atau mencongkel kunci/gembok (`Lockpick`). Module mengembalikan tabel `t` berisi kedua metode tersebut dan melaporkan hasil menang/kalah ke server melalui `RemoteEvent`.

---

## 2. Remote & Dependensi

| Path | Tipe | Arah & Payload |
| :--- | :--- | :--- |
| `ReplicatedStorage.Events.Loot.MinigameResult` | `RemoteEvent` | Client → Server: `FireServer(token, won)` (`token` = `arg5` / `arg19`, `won` = `boolean`) |
| `ReplicatedStorage.Events.Loot.MinigameMistake` | `RemoteEvent` | Client → Server: `FireServer()` (dipanggil saat pin patah / salah di `Lockpick`) |
| `ReplicatedStorage.MinigameControls` | `BindableEvent` | Kontrol UI petunjuk input selama minigame |
| `ReplicatedStorage.DA` | `BindableEvent` | Memaksa penutupan minigame saat UI/aktivitas dibatalkan |

---

## 3. Fungsi & Signature Penting

### `t.SafeUnlock(arg4, arg5)` (`line 35`)
- **`arg4`**: Tingkat kesulitan (`difficulty`, default `5` → menghasilkan `3` angka kombinasi acak `1..arg4`).
- **`arg5`**: Token / ID sesi dari server yang diteruskan ke server saat minigame selesai.
- **Alur Asli**: Memindah model 3D `script.Safe` ke `workspace`, memasang `InputBegan` & `RenderStepped`, lalu ketika berhasil memanggil `DisableMinigame(true)` → `Events.Loot.MinigameResult:FireServer(arg5, true)`.

### `t.Lockpick(arg18, arg19)` (`line 643`)
- **`arg18`**: Tingkat kesulitan (`difficulty`).
- **`arg19`**: Token / ID sesi dari server.
- **Alur Asli**: Memanggil `StartLockpick(arg18, arg19)` yang memindah `script.Lockpick` ke `workspace`, menambah tag `Interactable` pada `Lockpick.Lock.Lock`, memutar animasi/tick sweet spot via `RenderStepped`, dan ketika terbuka memanggil `DisableMinigame_1(true)` → `Events.Loot.MinigameResult:FireServer(arg19, true)`.

---

## 4. Catatan Hook & Siklus Hidup

- **Titik Hook**: `require(mod)` mengembalikan tabel `t` yang sama dengan yang dipakai `MinigameHandler` (`LocalScript` pemanggilnya), sehingga mengganti `t.SafeUnlock` dan `t.Lockpick` langsung mengambil alih eksekusi sebelum model 3D/kamera minigame sempat dibuat.
- **Respawn / Reset PlayerGui**: Karena `Minigames` berada di dalam `PlayerGui`, object `ScreenGui`/`ModuleScript` bisa dibuat ulang ketika karakter respawn atau transition terjadi. Wajib pantau `PlayerGui.DescendantAdded` untuk me-rehook `ModuleScript` bernama `"Minigames"`.
- **Clean Restore**: Selalu simpan `OriginalMinigameFns = { SafeUnlock = tbl.SafeUnlock, Lockpick = tbl.Lockpick }` sebelum menimpanya agar bisa dipulihkan sempurna saat toggle OFF atau `fullCleanup()`.

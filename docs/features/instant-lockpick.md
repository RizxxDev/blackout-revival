# Panduan Cara Membuat: Instant Lockpick & Instant Interactions

- **Lokasi UI**: `Loot` → `Looting` → Card `Looting`
- **Flags**: `InstantLockpickToggle`, `InstantInteractionsToggle`
- **Module Game Sumber**: [minigames.md](../game-modules/minigames.md) ([minigames.lua](../game-modules/raw/minigames.lua)), [datamodel-dump.md](../game-modules/datamodel-dump.md)
- **Implementasi di Skrip**: [Blackour_revival.lua](../../Blackour_revival.lua) (`enableInstantLockpick`, `restoreInstantLockpick`, `applyInstantPrompts`, `restoreAllPrompts`)
- **Verifikasi Offline**: `Suite 3` & `Suite 7` di [verify_Blackour_revival.lua](../../verify_Blackour_revival.lua)

---

## 1. Konsep Dasar `Instant Lockpick`

Pada game asli ([minigames.lua](../game-modules/raw/minigames.lua)), saat pemain memicu `LockMinigame` prompt, `LocalScript` `MinigameHandler` memanggil salah satu dari dua fungsi di module `Minigames`:
- `tbl.SafeUnlock(difficulty, token)` → ketika brankas berhasil dibuka, game memanggil `ReplicatedStorage.Events.Loot.MinigameResult:FireServer(token, true)`.
- `tbl.Lockpick(difficulty, token)` → ketika gembok berhasil dibuka, game memanggil `ReplicatedStorage.Events.Loot.MinigameResult:FireServer(token, true)`.

Karena tabel hasil `require(MinigamesModule)` dibagi (*cached module table*) antara `MinigameHandler` dan skrip kita, **cara tercepat dan paling bersih** (0 ms tanpa UI lockpick/brankas muncul) adalah menimpa fungsi `SafeUnlock` dan `Lockpick` di tabel module tersebut.

---

## 2. Langkah Implementasi `Instant Lockpick`

### Langkah 1: Temukan Module & Remote Tujuan
1. Cari `ModuleScript` di:
   ```text
   LocalPlayer.PlayerGui.Minigames.MinigameHandler.Minigames
   ```
   Gunakan lookup berjenjang melalui variabel lokal (hindari chaining langsung `PlayerGui.Minigames.MinigameHandler.Minigames` agar tidak error saat UI belum dimuat).
2. Bind remote hasil di:
   ```text
   ReplicatedStorage.Events.Loot.MinigameResult
   ```

### Langkah 2: Simpan Fungsi Asli Sebelum Hook (`enableInstantLockpick`)
Simpan referensi fungsi asli ke `OriginalMinigameFns` dan tabelnya ke `HookedMinigameTable` supaya bisa dikembalikan kapan saja:
```lua
OriginalMinigameFns = {
    SafeUnlock = tbl.SafeUnlock,
    Lockpick = tbl.Lockpick,
}
HookedMinigameTable = tbl
```

### Langkah 3: Ganti `SafeUnlock` dan `Lockpick` (`0 ms`)
Pada fungsi pengganti:
1. Jika skrip sudah nonaktif (`not Running or not InstantLockpickEnabled or AutoFarmPaused`), teruskan ke fungsi asli `origSafe(arg4, arg5)` / `origLock(arg18, arg19)`.
2. Jika aktif, langsung tembak remote hasil ke server dengan `won = true`:
   ```lua
   ev:FireServer(token, true) -- arg5 untuk SafeUnlock, arg19 untuk Lockpick
   ```
3. Tambah statistik `Stats.MinigamesWon`, update status UI, lalu kembalikan `true`.

### Langkah 4: Tangani Reload / Respawn `PlayerGui`
Ketika pemain mati atau ganti area, `PlayerGui.Minigames` dapat dibuat ulang dengan tabel `ModuleScript` baru. Karena itu di `hookPlayerGuiCaches(playerGui)`:
- Pantau `playerGui.DescendantAdded`.
- Bila ada `ModuleScript` baru bernama `"Minigames"` masuk dan `Running and InstantLockpickEnabled`, panggil ulang `enableInstantLockpick()`.

### Langkah 5: Restore Saat Toggle OFF atau `fullCleanup()`
Di `restoreInstantLockpick()`:
```lua
if HookedMinigameTable then
    if OriginalMinigameFns.SafeUnlock ~= nil then
        HookedMinigameTable.SafeUnlock = OriginalMinigameFns.SafeUnlock
    end
    if OriginalMinigameFns.Lockpick ~= nil then
        HookedMinigameTable.Lockpick = OriginalMinigameFns.Lockpick
    end
end
HookedMinigameTable = nil
OriginalMinigameFns = {}
```

---

## 3. Cara Kerja `Instant Interactions`

- Saat `Workspace.DescendantAdded` berjalan (dan scan awal `Workspace:GetDescendants()`), semua `ProximityPrompt` dicatat di `TrackedPrompts`.
- Ketika `InstantInteractionsToggle` dinyalakan (`applyInstantPrompts()`):
  - Untuk setiap `prompt` di `TrackedPrompts`: simpan nilai asli ke `OriginalPrompts[prompt] = prompt.HoldDuration` (hanya jika belum pernah disimpan), lalu set `prompt.HoldDuration = 0`.
- Ketika dimatikan atau `fullCleanup()` dipanggil (`restoreAllPrompts()`):
  - Kembalikan setiap `prompt.HoldDuration` ke nilai di `OriginalPrompts[prompt]` dan kosongkan `OriginalPrompts`.

---

## 4. Edge Case & Poin Verifikasi (`Suite 3` & `Suite 7`)

- **Jaga `token` persis (`arg5` / `arg19`)**: Token berasal dari server; mengirim `true` tanpa token asli akan ditolak server.
- **Jangan pernah panggil `origSafe` / `origLock` saat Instant Lockpick ON**, karena fungsi asli akan memindahkan model 3D `Safe`/`Lockpick` ke `workspace` dan mengunci kamera.
- Verifikasi di `Suite 7`: `SafeUnlock(5, "tok-safe-1")` dan `Lockpick(4, "tok-lock-2")` memicu `MinigameResult:FireServer` dengan `won = true`, `origSafeCalls == 0`, `origLockCalls == 0`, dan setelah toggle OFF / `fullCleanup()`, fungsi asli terpulihkan (`minigamesModule._mockModule.SafeUnlock == origSafe`).

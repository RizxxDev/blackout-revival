# `FlashbangCore` (`PlayerGui.Flashbang.FlashbangCore`)

- **Lokasi Instance**: `Players.<LocalPlayer>.PlayerGui.Flashbang.FlashbangCore` (`LocalScript`)
- **Arsip Mentah**: [`./raw/flashbang-core.lua`](./raw/flashbang-core.lua) (`194` baris)
- **Digunakan Untuk Fitur**: [Player Suite (`No Flashbangs`)](../features/player-helper-removals.md)

---

## 1. Remote & Efek yang Ditimbulkan

Remote `ReplicatedStorage.Events.Player.Flashbang.OnClientEvent` memanggil `Flash_3(position, range)`:
- **UI Overlays** (`PlayerGui.Flashbang`):
  - `Flash.BackgroundTransparency = 0` (tween ke `1` dalam `0.5 s`)
  - `Blind.BackgroundTransparency = 0` (tween ke `1` dalam `v3 * 10 s`)
  - `Frames.Glare` diklon ke `PlayerGui.Flashbang` dan tetap terlihat hingga `v3 * 25 s`.
- **Lighting**:
  - `Lighting.FlashCC` (`Contrast`, `Saturation`, `TintColor`)
  - `Lighting.FlashBlur.Size`
- **SoundService & Audio**:
  - `FlashbangCore.Sounds.Flash` (`:Play()`) dan `Sounds.Ringing` (`:Play()`)
  - `SoundService.GeneralSoundGroup.Eq` (`Enabled = true`, `HighGain`, `MidGain`)
- *(Tambahan di [player-status.lua](./raw/player-status.lua#L241-L257))*: `MainGui.OverScreenEffects.Flash.BackgroundTransparency` dan `Lighting.Blur2.Size`.

---

## 2. Catatan Implementasi

- **`No Flashbangs`**:
  1. Matikan `PlayerGui.Flashbang.FlashbangCore` (`Enabled = false`).
  2. Bersihkan efek yang mungkin sedang aktif atau datang dari `PlayerStatus`: set `Flash`/`Blind`/`OverScreenEffects.Flash` ke `BackgroundTransparency = 1`, hapus child `"Glare"`, reset `Lighting.FlashBlur.Size = 0`, `Lighting.Blur2.Size = 0`, `Lighting.FlashCC` (`Contrast = 0`, `Saturation = 0`, `TintColor = Color3.new(1, 1, 1)`), matikan `SoundService.GeneralSoundGroup.Eq.Enabled = false`, serta panggil `:Stop()` pada suara `Flash` & `Ringing`.
  3. Kembalikan `FlashbangCore.Enabled` ke kondisi asli saat toggle OFF atau `fullCleanup()`.

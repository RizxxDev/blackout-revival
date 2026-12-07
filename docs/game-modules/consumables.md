# `Consumables` (`StarterCharacterScripts.Consumables`)

- **Lokasi Instance**: `StarterPlayer.StarterCharacterScripts.Consumables` (`LocalScript`, diklon ke `Character`)
- **Arsip Mentah**: [`./raw/consumables.lua`](./raw/consumables.lua) (`341` baris)
- **Digunakan Untuk Fitur**: [Player Suite (`No Item Use Slowdown`)](../features/player-helper-removals.md)

---

## 1. Remote & Kontrak `_G.QuickUseConsume`

- **Remote**: `ReplicatedStorage.Events.Items.Use:FireServer(true/false, targetModel)` (`lines 75, 108`).
- **Sinkronisasi Quick Use (`_G.QuickUseConsume`, `lines 161–215`)**:
  - `Consumables` TIDAK pernah memodifikasi `Humanoid.WalkSpeed` atau `JumpPower` secara langsung.
  - Namun `_G.QuickUseConsume` melakukan polling `until Character:GetAttribute("UsingItem")` lalu menunggu `until not Character:GetAttribute("UsingItem")` untuk mengetahui kapan pemakaian item selesai!
  - Slowdown saat memakai item sepenuhnya dikerjakan oleh [PlayerStatus](./raw/player-status.lua#L3161-L3176), yang membaca **`_G.CharacterStates.UsingItem`** untuk membatasi `WalkSpeed = 7` dan `JumpPower = 0`.

---

## 2. Catatan Kritis (`No Item Use Slowdown`)

- **JANGAN** mengubah atau menghapus atribut `Character:GetAttribute("UsingItem")` — menghapusnya akan merusak polling `_G.QuickUseConsume` sehingga quick-use consumable tidak bisa mendeteksi akhir animasi.
- Cukup reset **`_G.CharacterStates.UsingItem = false`** pada loop `Stepped` dan pastikan `JumpPower` tidak tertahan di `0` (`50`) serta `WalkSpeed` minimal `WalkSpeedValue`.

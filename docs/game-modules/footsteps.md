# `Footsteps` (`PlayerScripts.RbxCharacterSounds.Footsteps`)

- **Lokasi Instance**: `Players.<LocalPlayer>.PlayerScripts.RbxCharacterSounds.Footsteps` (`ModuleScript`)
- **Arsip Mentah**: [`./raw/footsteps.lua`](./raw/footsteps.lua) (`12` baris)
- **Digunakan Untuk Fitur**: [Gun Mods & Advanced ESP (`Footstep ESP`)](../features/gun-mods-and-advanced-esp.md)

---

## Ringkasan Teknis

Module ini murni mengembalikan tabel lookup suara dari `SoundService.Footsteps` berdasarkan material lantai (`t[materialName] = { soundChildren... }`). Karena tidak memancarkan remote event khusus atau menyimpan koordinat riwayat langkah, fitur **`Footstep ESP`** mendeteksi perpindahan posisi horizontal (`>= 2.5` studs) pada target Player + NPC dalam rentang `[Min Distance, Max Distance]`, lalu melakukan raycast ke bawah untuk menempatkan part `BR_Footstep` dan memudarkannya selama `Fade Time`.

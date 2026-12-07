# `HeatVisionCore` (`PlayerGui.HeatVision.HeatVisionCore`)

- **Lokasi Instance**: `Players.<LocalPlayer>.PlayerGui.HeatVision.HeatVisionCore` (`LocalScript`)
- **Arsip Mentah**: [`./raw/heat-vision-core.lua`](./raw/heat-vision-core.lua) (`193` baris)
- **Digunakan Untuk Fitur**: [Gun Mods & Advanced ESP (`Chams Thermal`, `Target Filtering`)](../features/gun-mods-and-advanced-esp.md)

---

## 1. Tag, Atribut & Filter Target

Dari fungsi `AddTarget(arg1)` (`lines 29–64`):
- Game mengelompokkan entitas karakter hidup di tag `"Hitbox"`.
- Filter target valid yang digunakan game:
  - `LocalPlayer.Character ~= arg1`
  - `not arg1:GetAttribute("ProtectFromPlayers")` *(melindungi NPC/pemain aman agar tidak ditarget)*
  - `not Humanoid:GetAttribute("Died")` *(memastikan mayat/ragdoll mati tidak ikut ditarget)*
- Atribut sight thermal senjata: `WeaponRootPart:GetAttribute("HeatVisionEnabled")`, `SightScreen:GetAttribute("HeatVision")`, `VisionFOV`, `VisionColor`, dan `VisionCornerRadius`.

---

## 2. Catatan Implementasi

- Helper `AimSuite.isEspExcludedModel(model, hum)` pada `Blackour_revival.lua` menerapkan kedua pengecualian di atas (`ProtectFromPlayers` dan `Humanoid:GetAttribute("Died")`) ke seluruh sistem ESP (`Chams`, `Boxes`, `Skeleton`, `Footsteps`, dan `Direction ESP`).
- Mode **`Chams Thermal`** menggunakan palet hangat berkilau (`RGB(255, 90..180, 35)` dengan pulse halus & `FillTransparency = 0.25`) melalui `Highlight` bersama (`<= 25`).

# `Bash` (`StarterCharacterScripts.Bash`)

- **Lokasi Instance**: `StarterPlayer.StarterCharacterScripts.Bash` (`LocalScript`, diklon ke `Character`)
- **Arsip Mentah**: [`./raw/bash.lua`](./raw/bash.lua) (`66` baris)
- **Digunakan Untuk Fitur**: [Player Suite (`Auto Open/Bash Doors`)](../features/player-helper-removals.md)

---

## 1. Remote, Tag & Payload

- **Tag Model Pintu**: `"Doors"` (`Model:HasTag("Doors")`)
- **Atribut Pintu**:
  - `Locked` (`boolean`): `true` bila pintu terkunci (harus di-bash).
  - `Broken` (`boolean`): `true` bila pintu sudah rusak.
- **ProximityPrompt Pintu Terbuka** (dari DataModel Dump): `ProximityPrompt` bernama `"OpenDoor"` (`Enabled == true`, `HoldDuration = 0`, `MaxActivationDistance = 5`).
- **Remote Bash**:
  ```lua
  Events.Player.Bash:FireServer(doorModel, dirBool)
  ```
  - `doorModel`: ancestor `Model` pintu bertag `"Doors"`.
  - `dirBool`: boolean arah dorong dari dot product:
    ```lua
    primaryPart.CFrame.RightVector:Dot((HumanoidRootPart.Position - primaryPart.Position).Unit) > 0 and true
    ```
  - Cooldown asli di game: `1` detik per bash.

---

## 2. Catatan Implementasi

- **`Auto Open/Bash Doors`**: Pindai pintu dari `CollectionService:GetTagged("Doors")` dan `TrackedPrompts` (`Name == "OpenDoor"`) dalam radius `<= 8` studs:
  - Jika `Locked == true` dan `Broken ~= true` → hitung `dirBool` dan panggil `Events.Player.Bash:FireServer(doorModel, dirBool)` dengan cooldown `1.0 s`.
  - Jika tidak terkunci dan `Broken ~= true` → cari descendant `ProximityPrompt` bernama `"OpenDoor"` yang `Enabled == true` (wajib cek `.Enabled == true`!) lalu picu via `fireproximityprompt` dengan cooldown `0.6 s`.

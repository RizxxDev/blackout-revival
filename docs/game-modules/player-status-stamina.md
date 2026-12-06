# Module `PlayerStatus` & Mekanisme `Stamina`

- **Lokasi di Game**: `LocalScript` pada GUI `PlayerStatus` (`PlayerGui`)
- **Arsip Mentah**: [player-status.lua](./raw/player-status.lua) (`3.535` baris)
- **Panduan Fitur Terkait**: [Infinite Stamina & Busy Guards](../features/combat-player-visuals.md)

---

## 1. Tujuan Module

Mengatur seluruh HUD status pemain (`Health`, `Stamina`, `Hunger`, `Thirst`, `CombatTimer`, `LimbStatus`, `DownedFrame`), pemrosesan kamera goyang (`SH`, `TSH`, `Events.Player.CamShake`), knockback (`Events.Player.KB`), serta pembaruan atribut storage pemain.

---

## 2. Mekanisme `PLAYER_STORAGE` & `Stamina`

Pada baris 20 `player-status.lua`:
```lua
local v2 = LocalPlayer:WaitForChild(Players:GetAttribute("PLAYER_STORAGE"))
```
Game tidak menamai folder penyimpanan secara hardcode, melainkan membaca nama folder dari atribut service **`Players:GetAttribute("PLAYER_STORAGE")`** (misalnya `"Storage"` atau folder khusus role).

Di dalam folder `v2` (`LocalPlayer[PLAYER_STORAGE]`) terdapat atribut yang dibaca HUD:
- **`Stamina`** (`number`, `0..100`) — Dibaca oleh `UpdateStamina(v2:GetAttribute("Stamina"))` (`lines 2214`, `2500`, `2812`, `3235`).
- **`Level`**, **`Xp`**, **`Cash`**, **`Hunger`**, **`Thirst`**, **`CombatTimer`**, **`InDanger`**.
- Remote terkait stamina: `Events.Player.Stamina:FireServer(5)` dan `Events.Player.StaminaNeeded.OnClientEvent`.

---

## 3. Atribut State Lock Karakter (`isPlayerBusy` Guards)

Atribut penting pada `LocalPlayer` & `Character` yang digunakan oleh `player-status.lua`, `melee-main.lua`, dan `Blackour_revival.lua`:
- `LocalPlayer:GetAttribute("TaskLock")` — Menandakan player sedang dalam interaksi terkunci.
- `LocalPlayer:GetAttribute("Downed")` / `Character:GetAttribute("Downed")` — Sedang knocked down.
- `Character:GetAttribute("Carrying")` — Sedang menggendong sesuatu.
- `Character:GetAttribute("ZL")` — Sedang memakai zipline.
- `Character:GetAttribute("Stunned")` — Sedang terkena stun.
- `Character:GetAttribute("Sprinting")`, `Character:GetAttribute("Sliding")`, `Character:GetAttribute("TFERole")` (`"Survivor"` vs `"Nightbound"`).

---

## 4. Implikasi Untuk Fitur

- **Infinite Stamina**: Menjaga atribut `"Stamina"` pada `LocalPlayer:FindFirstChild(Players:GetAttribute("PLAYER_STORAGE"))` agar selalu `>= 100` baik secara reaktif (`storage:GetAttributeChangedSignal("Stamina")`) maupun backup di `RunService.Stepped`.
- **GunCache Real Location**: Folder storage yang sama (`LocalPlayer[PLAYER_STORAGE]`) juga dipakai `GunStorage.Mods.Main` untuk menyimpan `GunCache`.

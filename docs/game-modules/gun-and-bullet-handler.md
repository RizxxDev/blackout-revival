# Ekosistem Senjata Api (`GunHandler`, `GunStorage.Mods.Main` & `BulletHandler`)

Tiga file raw bekerja bersama untuk seluruh sistem senjata api & balistik proyektil berbasis **FastCast** + **PartCache**:

- **Arsip Mentah**:
  1. [gun-handler.lua](./raw/gun-handler.lua) — `ReplicatedFirst.GunHandler` (`233` baris)
  2. [gun-main.lua](./raw/gun-main.lua) — `ReplicatedStorage.GunStorage.Mods.Main` (`3.658` baris)
  3. [bullet-handler.lua](./raw/bullet-handler.lua) — `ReplicatedStorage.GunStorage.Mods.BulletHandler` (`679` baris)
- **Panduan Fitur Terkait**:
  - [On-Point Silent Aim, Always Hit, Aimbot, FOV & Whitelister](../features/silent-aim-fov-whitelist.md)
  - [Straight Bullet (No Recoil/Spread)](../features/combat-player-visuals.md)

---

## 1. Alur Bootstrapping & Jebakan `GunStorage.Mods.Main`

Pada [gun-handler.lua](./raw/gun-handler.lua) baris 7–10:
```lua
local Mods = ReplicatedStorage:WaitForChild("GunStorage"):WaitForChild("Mods")
local Main_m = require(Mods:WaitForChild("Main"))
Mods.Main:Destroy()
```
**Temuan Kritis**: `GunStorage.Mods.Main` **langsung dihancurkan (`:Destroy()`)** sesaat setelah di-`require` saat start game. Oleh karena itu:
- Skrip eksternal **tidak boleh** mengandalkan `GunStorage.Mods.Main` sebagai titik hook runtime.
- Sebaliknya, `ReplicatedStorage.GunStorage.Mods.BulletHandler` tetap bertahan di `ReplicatedStorage` selama permainan dan di-require oleh `Main_m` serta selalu dipanggil via `BulletHandler_m:Fire(...)` setiap kali senjata menembak.

---

## 2. Cache Statistik Senjata (`GetCachedGun` & `GunCache`)

Pada [gun-main.lua](./raw/gun-main.lua) baris 772–800 (`GetCachedGun`):
- Game mencari folder `"GunCache"` di dalam storage pemain (`LocalPlayer[PLAYER_STORAGE].GunCache`), lalu mencari modul berdasarkan atribut `"GunCacheId"` pada tool senjata.
- Akibatnya, fitur **Straight Bullet** (`applyStraightBulletAll`, `hookPlayerGuiCaches`) memindai **baik** `LocalPlayer[PLAYER_STORAGE].GunCache` (live game) maupun `LocalPlayer.PlayerGui.GunCache` (fallback/mock test) untuk menolkan field spread/recoil/drop/shake sambil menjaga field proteksi (`Damage`, `FireRate`, `Velocity`, `MagSize`, `Ammo`, dll.).

---

## 3. Kontrak `BulletHandler:Fire` & FastCast Homing

Pada [bullet-handler.lua](./raw/bullet-handler.lua) baris 454–672:
```lua
function t.Fire(self, origin, direction, shootId, bulletId, config)
```
Field penting di dalam tabel `config` (`arg26`):
- `Player`, `Character`, `Tool`, `GunModel`, `Replicated`, `Magazine`
- `Settings` (`Settings.Firing.Gravity`, `MaxRange`, `Velocity`, `Projectile`, `ArmingDistance`, `HitInvisible`, `LowAmmo`)
- `Events` (`OnHit(hitPart, rayResult, userData, velocity)`, `CanPierce`, `OnPierce`, `OnTerminated`)
- **`TargetInformation`** (fitur homing bawaan FastCast di `rayUpdated`, `lines 110–134`):
  - `Object`: `BasePart` target (`TargetInformation.Object.Position`)
  - `Lerp`: `NumberRange` (`Lerp.Min`, `Lerp.Max`) untuk kekuatan tracking
  - `Distance`: jarak referensi (`math.clamp(1 - (dist + 10) / TargetInformation.Distance, Lerp.Min, Lerp.Max)`)
  - `Deadzone`, `TurningDrag`, `KeepVelocity` (opsional)

### Alur Hit Server
- Di `gun-main.lua` (`lines 488, 500`), callback `config.Events.OnHit(part, rayResult, userData)` memanggil:
  ```lua
  ReplicatedStorage.GunStorage.Events.Hit:FireServer(part, userData.BulletID)
  ```
- Di `bullet-handler.lua` (`line 608`), gravitasi proyektil dibaca dari `Settings.Firing.Gravity or -25`.

---

## 4. Ringkasan Hook Silent Aim yang Aman

1. Hook `require(ReplicatedStorage.GunStorage.Mods.BulletHandler).Fire`.
2. Pastikan tembakan milik `LocalPlayer` (`config.Player == nil or config.Player == LocalPlayer`).
3. **Shallow-clone** `config`, `config.Settings`, dan `config.Settings.Firing` agar data senjata asli tidak ikut berubah.
4. Arahkan `direction` ke `(targetPart.Position - origin).Unit`, set `clonedFiring.Gravity = 0`, dan isi `clonedConfig.TargetInformation = { Object = targetPart, Lerp = NumberRange.new(1, 1), Distance = MaxDistance }`.
5. Jika `Always Hit` aktif: panggil `config.Events.OnHit` **satu kali** dengan `BulletID` yang tepat, lalu set `clonedConfig.Events = {}` saat mengirim tracer visual ke `origFire` agar tidak terjadi double-hit.

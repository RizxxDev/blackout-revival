# Panduan Cara Membuat: On-Point Silent Aim, Always Hit, Aimbot, FOV & Whitelister

- **Lokasi UI**:
  - `Combat` → `Aim & Weapon` (`Combat Features` & `Quick Settings`)
  - `Combat` → `FOV & Whitelist` (`FOV` & `Whitelister`)
- **Module Game Sumber**: [gun-and-bullet-handler.md](../game-modules/gun-and-bullet-handler.md), [datamodel-dump.md](../game-modules/datamodel-dump.md)
- **Implementasi di Skrip**: Tabel `AimSuite` & `stepAutoAim()` di [Blackour_revival.lua](../../Blackour_revival.lua)
- **Verifikasi Offline**: `Suite 5`, `Suite 5B`, `Suite 5C`, `Suite 5D` di [verify_Blackour_revival.lua](../../verify_Blackour_revival.lua)

---

## 1. Konsolidasi State (`AimSuite`)

Untuk menjaga chunk utama tetap di bawah batas 200 local Lua 5.4, seluruh state & fungsi berada di dalam satu tabel `AimSuite`:
- `AimSuite.FOV_COLORS`: preset warna (`Ocean Blue`, `Purple`, `Red`, `Green`, `Yellow`, `White`, `Cyan`).
- `AimSuite.Silent`: `IncludeAI` (`true`), `AlwaysHit` (`false`), `MaxDistance` (`200`), `HitChance` (`100`), `HookedBulletHandler`, `OrigFire`, `LockedTargetPart/Model/InFov`.
- `AimSuite.Fov`: `Enabled` (`true`), `Outline` (`true`), `AutoAdjust` (`false`), `LockCenter` (`false`), `Filled` (`true`), `Effects` (`true`), `ColorName` (`"Ocean Blue"`), `Transparency` (`20%`), `Thickness` (`2 px`), `Size` (`150 px`), `Gui`/`Circle`/`Stroke`.
- `AimSuite.Whitelist`: `Enabled` (`true`), `AutoFriends` (`false`), `Entries`, `FriendCache`, `Dropdown`, `StatusLabel`.

---

## 2. Unified Target Selection (`AimSuite.getAimCandidates` & `findBestAimTarget`)

1. **Player Musuh**: Pindai `Workspace.Chars` dan `Players:GetPlayers()`. Kecualikan:
   - `LocalPlayer.Character` / `LocalPlayer`
   - `Humanoid.Health <= 0`
   - Rekan setim / co-op (`AimSuite.isTeammateOrCoop`: `Team` sama, atribut `PartyId` sama non-kosong, atau `RushPVE == true` pada `Workspace`/`ReplicatedStorage`/`LocalPlayer`)
   - Player yang masuk whitelist (`AimSuite.isPlayerWhitelisted`: manual `Whitelist.Entries` atau `AutoFriends` via cache `LocalPlayer:IsFriendsWith(userId)`)
2. **AI / NPC**: Jika `AimSuite.Silent.IncludeAI == true`, gabungkan hasil `getZombieCandidates(rootPart)` tanpa duplikasi model.
3. **Filter & Skor (`findBestAimTarget`)**:
   - Jarak `<= AimSuite.Silent.MaxDistance`.
   - Hormati tag `BlockAimAssist` bila `RespectBlockAimTag == true`.
   - Pemilihan bone (`getAimPartForModel`): mendukung `Head`, `HumanoidRootPart`, `Torso` (fallback ke `UpperTorso`), dan `Random` (pilih acak dari part valid yang tersedia).
   - Proyeksi `cam:WorldToViewportPoint(targetPos)`: harus `onScreen` (`Z > 0`) dan jarak piksel dari `AimSuite.getFovCenter(cam)` <= `AimSuite.getEffectiveFovRadius(cam)`.
   - Opsional `WallCheckEnabled` (`Visible Check`, default `false`): raycast mengabaikan `character`, `targetModel`, `Debris`, dan `Snow`.
   - Prioritas skor: `Nearest` (`cand.dist`) atau `Lowest HP` (`cand.hum.Health`).

---

## 3. Hook `BulletHandler.Fire` (`Silent Aim` & `Always Hit`)

```lua
local bh = require(ReplicatedStorage.GunStorage.Mods.BulletHandler)
bh.Fire = function(selfArg, origin, direction, shootId, bulletId, config, ...)
```
Aturan eksekusi saat `Running and AutoAimEnabled and not AutoFarmPaused and AutoAimMode == "Silent Aim"`:
1. Abaikan tembakan non-lokal (`config.Player ~= nil and config.Player ~= LocalPlayer`).
2. Ambil `LockedTargetPart` (atau panggil `findBestAimTarget(true)` bila stale).
3. Lakukan roll `HitChance`: jika `HitChance < 100` dan `math.random(1, 100) > HitChance`, teruskan tembakan normal ke `origFire`.
4. **Shallow-clone** `config`, `config.Settings`, dan `config.Settings.Firing` agar tabel asli tidak ikut terubah:
   - Set `clonedFiring.Gravity = 0`.
   - Set `clonedConfig.TargetInformation = { Object = targetPart, Lerp = NumberRange.new(1, 1), Distance = AimSuite.Silent.MaxDistance }`.
   - Hitung arah tepat `newDir = (targetPart.Position - origin).Unit`.
5. Percabangan **`Always Hit`**:
   - **`AlwaysHit == false`**: Biarkan `clonedConfig.Events` utuh; FastCast mengirim hit otomatis saat peluru mengenai target dengan `Gravity = 0` + homing `TargetInformation`.
   - **`AlwaysHit == true`**: Panggil `config.Events.OnHit(targetPart, hitRes, { BulletID = bulletId, ShootID = shootId, Settings = clonedSettings }, Vector3.new(0, 0, 0))` secara langsung **1 kali**, lalu kosongkan `clonedConfig.Events = {}` saat memanggil `origFire` untuk tracer visual (mencegah double-hit).

### Mode Aimbot vs Silent Aim (`stepAutoAim`)
- Selama mode **`Silent Aim`**, `stepAutoAim()` mengembalikan `false` dan **tidak pernah mengubah `Camera.CFrame`**.
- Pada **`Aimbot (Hold RMB)`** (saat `RmbHeld`) atau **`Aimbot (Always)`**, kamera bergerak dengan `alpha = 1 / AimSuite.clamp(AimSmoothness, 1, 20)` (`1` = instant snap, `3` = default halus).

---

## 4. FOV Overlay (`BlackoutRevivalFovUI`)

- Dibuat sebagai `ScreenGui` terpisah dengan `IgnoreGuiInset = true` agar koordinat match `GetMouseLocation()` / tengah layar.
- `AnchorPoint = Vector2.new(0.5, 0.5)`, `UICorner (9999)`, dan `UIStroke`.
- **Center**: mengikuti `UserInputService:GetMouseLocation()` saat `FOV Lock Center == false`, atau `ViewportSize * 0.5` saat `true`.
- **Auto Adjust**: bila aktif, radius efektif = `AimFov * clamp(90 / Camera.FieldOfView, 0.4, 3.0)`.
- **Fill Transparency**: UI menampilkan slider `0–100%` (default `20%` opacity → `BackgroundTransparency = clamp(1 - (Transparency / 100), 0, 1) = 0.80`).
- **FOV Effects**: saat aktif dan `LockedTargetInFov == true`, warna ring & fill berubah menjadi `THEME.Danger` (`235, 80, 90`).

---

## 5. Whitelister Dinamis

- Dropdown `Players` diisi dari `AimSuite.getWhitelistPlayersList()` (`{ "None", <sorted names> }`). Memilih nama player akan men-toggle status whitelist player tersebut di `Whitelist.Entries` tanpa error saat `"None"` terpilih.
- `Players.PlayerAdded` & `Players.PlayerRemoving` otomatis memanggil `AimSuite.refreshWhitelistUI()` (yang menggunakan `dropObj:SetOptions(newOpts)` sehingga opsi ter-rebuild bersih sambil memutus koneksi tombol lama).
- Tombol `Clear Whitelist` mengosongkan `Whitelist.Entries`, mereset label dropdown via `SetLabelOnly("None")`, dan memperbarui status label `"Whitelisted: None"`.
- Semua koneksi & `UIState.FovGui` serta `BulletHandler.Fire` dipulihkan di `fullCleanup()`.

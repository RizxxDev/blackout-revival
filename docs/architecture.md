# Arsitektur Skrip & Pengujian Offline

Dokumen ini menjelaskan struktur internal [Blackour_revival.lua](../Blackour_revival.lua) dan harness verifikasi offline [verify_Blackour_revival.lua](../verify_Blackour_revival.lua).

---

## 1. Struktur 12-Section (`Blackour_revival.lua`)

Skrip dibangun sebagai **single-file Lua/Luau script** agar siap dieksekusi oleh executor Roblox tanpa `require` eksternal atau `game:HttpGet`, sekaligus bisa dikompilasi dan diuji di lokal memakai Lua 5.4 (`luac -p` dan `lua`).

| Section | Tanggung Jawab Utama |
| :--- | :--- |
| **1. Services** | Mengambil service Roblox (`Players`, `Workspace`, `VirtualUser`, `CollectionService`, `ReplicatedStorage`, `ProximityPromptService`, `RunService`, `UserInputService`, `VirtualInputManager`, `Lighting`, `TweenService`, `HttpService`) secara aman (`pcall` untuk service opsional). |
| **2. Constants, `THEME` & `AimSuite`** | Token warna `THEME` Biru Laut ([design.md](../design.md)), `ESP_COLORS`, batas konstanta (`MAX_HIGHLIGHTS = 25`, `MAX_NOTIFICATIONS = 5`), serta tabel konsolidasi `AimSuite` (`FOV_COLORS`, `Silent`, `Fov`, `Whitelist`). |
| **3. State & Cache** | State gameplay (`KillAura*`, `AutoAim*`, `PromptEnabled`, `InstantLockpickEnabled`, `AutoTakeLootEnabled`, `Fly*`, `Noclip*`, `Esp*`, `Fps*`), restore maps (`OriginalPrompts`, `OriginalModuleFields`, `OriginalMinigameFns`, `OriginalCanCollide`, dll.), dan `UIState`. |
| **4. Utility & Guards** | `trackConnection(conn)`, `hasTagSafe`, `parseCsvKeywords`, `isInsidePlayerCharacter`, `isWorldTransitioning`, dan `isPlayerBusy(rootPart)` (`TaskLock`, `Downed`, `Carrying`, `ZL`, `Stunned`). |
| **5. Incremental Caches** | `registerWorkspaceDescendant` & `unregisterWorkspaceDescendant` untuk melacak `ProximityPrompt`, `Humanoid`, serta menerapkan FPS/clutter cache tanpa rescan seluruh Workspace tiap frame. |
| **6. Player Targeting, Aim, FOV & Whitelist Helpers** | Helper `AimSuite.*` (whitelist, friend cache, `Team`/`PartyId`/`RushPVE`, `getAimCandidates`, `findBestAimTarget`, `updateFovOverlay`, `enableSilentAimHook`/`restoreSilentAimHook`), `stepAutoAim`, `applyStraightBulletAll`, dan `stepRecoilStabilizer`. |
| **7. Melee Kill Aura** | `ensureMeleeRemotesBound`, `isMeleeEquipped`, `canRunMeleeKillAura`, `runMeleeRemoteKillAura`, dan `stepKillAura`. |
| **8. Loot & Instant Lockpick** | `classifyLootPrompt`, `enableInstantLockpick` / `restoreInstantLockpick`, `takeAllFromLootTable`, dan `ensureLootObjectRemoteBound`. |
| **9. Movement (`Fly`, `Noclip`, `WalkSpeed`, `Infinite Stamina`)** | `stepFly`/`disableFly`, `stepNoclip`/`restoreNoclip`, `applyWalkSpeed`, `getPlayerStorage`, dan `applyInfiniteStamina`. |
| **10. ESP (`<= 25`) & FPS Booster** | `refreshHighlights` (`Highlight` disortir jarak, max `25`) serta `applyFpsBooster` / `applyClutterHider` beserta fungsi restore-nya. |
| **11. Input Hooks, Scheduler, Scanners & `fullCleanup`** | Binding `UserInputService`, `RenderStepped` (`stepAutoAim`, `stepRecoilStabilizer`, `stepFly`), `Stepped` (`stepNoclip`, `WalkSpeed`, `applyInfiniteStamina`), background task loops (`0.08 s` Kill Aura, `0.4 s` ESP/Notif/lazy hooks), scanner debug, dan `fullCleanup()`. |
| **12. Embedded `MenuUI_v3` & Config (`initMenuUIv3`)** | Pembangun UI Biru Laut, `BlackoutRevivalFovUI`, sistem notifikasi, auto JSON config `BlackoutRevivalAuto/MainConfig.json`, serta ekspor referensi test `_G.__BR_TEST_UI`. |

---

## 2. Konsolidasi State & Strategi `< 200` Locals Lua 5.4

Chunk utama `Blackour_revival.lua` sudah mendekati batas 200 variabel lokal Lua 5.4 (`~185 slots / 199 locals`). Karena itu digunakan dua pola disiplin:
1. **Satu Tabel State & Helper (`AimSuite`)**: Semua konfigurasi, state runtime, dan fungsi untuk Silent Aim, FOV, dan Whitelist ditempatkan sebagai field pada tabel `AimSuite` (`function AimSuite.findBestAimTarget(...)`, `AimSuite.Fov`, dll.), sehingga menambah fitur besar hanya memakai **1** slot lokal di level modul.
2. **Pembungkusan UI di `initMenuUIv3()`**: Seluruh fungsi pembuat komponen UI (`createNotifManager`, `createCardAPI`, `MenuUIv3:CreateWindow`, serta registrasi tab/card/control) berada di dalam `local function initMenuUIv3()` agar scope lokal terpisah dari chunk utama.

---

## 3. Arsitektur UI `MenuUI_v3`

- **Palet Biru Laut Flat (`THEME`)**: `Background (10,22,34)`, `Sidebar (8,18,28)`, `Card (15,34,52)`, `Stroke (30,64,92)`, `Field (8,18,28)`, `Hover (22,50,72)`, `Text (232,245,255)`, `SubText (125,160,188)`, `Accent (0,150,220)`, `Danger (235,80,90)`. Tanpa `UIGradient` atau shadow.
- **Responsif**:
  - Lebar window = `clamp(viewport.X - 40, 340, 680)`, tinggi = `clamp(viewport.Y - 40, 260, 420)`.
  - Wide mode (`winWidth >= 560`): sidebar `180 px`, `2` kolom card per tab.
  - Narrow mode (`winWidth < 560`): sidebar `120 px`, `1` kolom card (card kolom 2 otomatis jatuh ke kolom 1).
- **Struktur Halaman & Sub-Tab**:
  - `MAIN` → **`Combat`**:
    - `Overview`: `Live Status`, `Kill Aura`
    - `Aim & Weapon`: `Combat Features`, `Quick Settings`
    - `FOV & Whitelist`: `FOV`, `Whitelister`
  - `MAIN` → **`Loot`**:
    - `Looting`: `Looting` (`Instant Interactions`, `Instant Lockpick`, `Auto Take Loot`)
  - `UTILITY` → **`Player`**:
    - `Movement`: `Flight & Speed`, `Session QoL` (`Anti-AFK`, `Infinite Stamina`)
    - `Visuals & FPS`: `ESP`, `FPS Booster`
  - `UTILITY` → **`Settings`**:
    - `Controls`: `Menu & Config` (`RightShift` toggle keybind)
    - `Debug`: `Inspector & Scanner`, `Lifecycle` (`Delete GUI (Full Cleanup)`)
- **Overlay Terpisah**: `BlackoutRevivalFovUI` (`UIState.FovGui`) dibuat terpisah dari window utama agar lingkaran FOV tetap aktif meskipun menu utama di-minimize atau disembunyikan lewat `RightShift`.
- **Dropdown Dinamis**: `cardAPI:AddDropdown` menyediakan `:SetOptions(newOpts)` dan `:SetLabelOnly(textVal)` untuk memperbarui daftar player online tanpa memicu callback whitelist dan tanpa meninggalkan koneksi tombol usang.

---

## 4. Disiplin Siklus Hidup (`trackConnection` & `fullCleanup`)

Setiap `:Connect(...)` (workspace signals, `RunService`, `UserInputService`, `Players.PlayerAdded`/`PlayerRemoving`, `GetAttributeChangedSignal`, serta interaksi UI tombol/slider/dropdown) wajib didaftarkan ke `trackConnection(conn)`.

Saat pengguna menutup menu via tombol `X` atau tombol `Delete GUI (Full Cleanup)`, `fullCleanup()` menjamin:
1. Menghentikan semua loop (`Running = false`).
2. Memutuskan seluruh koneksi di `Connections`.
3. Mengembalikan semua hook & modifikasi game: `AimSuite.restoreSilentAimHook()` (`BulletHandler.Fire`), `restoreAllPrompts()`, `restoreAllWeaponStats()`, `restoreInstantLockpick()`, `disableFly()`, `restoreNoclip()`, `clearHighlights()`, `restoreFpsBooster()`, `restoreClutterHider()`, dan mereset `WalkSpeed = 16`.
4. Menghancurkan `UIState.FovGui`, `UIState.ScreenGui`, dan `UIState.NotifGui`.

---

## 5. Offline Verification Harness (`verify_Blackour_revival.lua`)

Pengujian dijalankan **tanpa executor Roblox** menggunakan mock engine di Lua 5.4:
- **Mock Roblox Types & Services**: `Vector3`, `Vector2`, `UDim`, `UDim2`, `Color3`, `CFrame`, `NumberRange`, `TweenInfo`, `Enum`, `Instance.new` (lengkap dengan `ScreenGui`, `Frame`, `UIStroke`, `Highlight` tracker, attribute signals), `Workspace`, `Players` (`GetPlayers`, `PlayerAdded`, `PlayerRemoving`, `IsFriendsWith`), `ReplicatedStorage` (`GunStorage.Mods.BulletHandler`, `GunStorage.Events.Hit`, `MeleeStorage`, `Events.Loot.*`), `UserInputService` (`GetMouseLocation`), dan deterministic coroutine `task.spawn`/`task.wait`.
- **Cakupan Suite**:
  - `Suite 1` & `1B`–`1D`: Audit statis anti-Rayfield/HttpGet/UIGradient, verifikasi token Biru Laut, responsif wide/narrow, sub-tab memory, slider step snapping, keybind isolation, notifikasi max-5, dan auto JSON config.
  - `Suite 2–4`: Prompt scanner, `Instant Interactions`, busy/transition guards, `Kill Aura` melee remote & backoff, multi-target cap, dan fallback klik kamera.
  - `Suite 5` & `5B`–`5D`: `Aim Modes` (`Silent Aim` / `Aimbot`), `BulletHandler.Fire` redirection + `Gravity = 0` + `TargetInformation`, `Always Hit` single-hit, `Hit Chance`, `Max Targeting Distance`, `Random` bone, `BlackoutRevivalFovUI` geometry & effects, serta `Whitelister` (`PlayerAdded`/`PlayerRemoving`, `Auto Whitelist Friends`, `Team`/`PartyId`/`RushPVE`).
  - `Suite 6–11`: `Straight Bullet` (termasuk restore), `Instant Lockpick` (`Lockpick` & `SafeUnlock` 0 ms + respawn hook), `Auto Take Loot` (`Suite 8B`), `Fly`/`Noclip`/`WalkSpeed`/`Infinite Stamina` (`Suite 9B`), `ESP <= 25`, dan `FPS Booster` + Debug Inspectors.
  - `Suite 12`: Verifikasi zero-leak (`ScreenGui`/`FovGui`/`NotifGui` hancur, semua hook & nilai asli pulih, `CountConnected() == 0` di semua signal, `#spawned == 0`).

### Perintah Validasi Standar (Windows PowerShell 5.1)
```powershell
luac -p "d:\Project\ngulik script\Blackour_revival.lua"; if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }; luac -p "d:\Project\ngulik script\verify_Blackour_revival.lua"; if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }; lua "d:\Project\ngulik script\verify_Blackour_revival.lua"
```
Output yang diharapkan: exit code `0` dan baris terakhir `ALL_TESTS_PASSED`.

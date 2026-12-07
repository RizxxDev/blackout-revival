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
| **9. Movement & Player Suite (`Fly`, `Noclip`, `WalkSpeed`, `Infinite Stamina`, `AimSuite.Player`)** | `stepFly`/`disableFly`, `stepNoclip`/`restoreNoclip`, `applyWalkSpeed`, `getPlayerStorage`, `applyInfiniteStamina`, serta `AimSuite.*` untuk `Helper` (`BetterMovement`, `AutoEquipGear`, `AutoDoors`, `resetCharacter`), `Blatant` (`GunKillAura`), `Removals` (9 toggle), dan `Underground` (`enableUnderground`/`stepUnderground`/`disableUnderground`). |
| **10. ESP (`<= 25`), Advanced ESP, `Footsteps` & `Direction ESP`** | `refreshHighlights` (kuota global `<= 25` untuk Chams + NPC Chams + World ESP), `AimSuite.stepEspOverlay` (`BlackoutRevivalEspUI`), `AimSuite.stepFootsteps` (`BR_Footstep` `<= 40`), dan `AimSuite.stepDirectionEsp`. |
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
    - `Overview`: `Live Status`, `Combat Summary`
    - `Aim & Weapon`: `Combat Features`, `Quick Settings`
    - `FOV & Whitelist`: `FOV`, `Whitelister`
    - `Gun Mods`: `Gun` (`Instant Bullets`, `No Recoil`, `Recoil Reduction`, `No Reload Slowdown`, `No Aiming Slowdown`)
    - `Melee`: `Melee Settings`, `Kill Aura` (`Only Target NPCs`, `0–1500 ms` cooldown), `Auto Parry` (`Parry Cooldown`, `Parry Delay`), `Melee Reach` (`Extended Melee Reach`)
  - `MAIN` → **`Loot`**:
    - `Looting`: `Looting` (`Instant Interactions`, `Instant Lockpick`, `Auto Take Loot`)
  - `UTILITY` → **`Player`**:
    - `Player`: `Helper` (`Infinite Stamina`, `Better Movement`, `Auto Equip Gear`, `Auto Open/Bash Doors`, `Reset Character`), `Blatant` (`No Clip`, `Fly`, `Gun Kill Aura`), `Removals` (`No Ragdoll`, `No Weight`, `No Downed`, `No Flashbangs`, `No Fall Damage`, `No Jump Cooldown`, `No Block Slowdown`, `No Item Use Slowdown`, `Character Rotate`), `Underground` (`Underground`, `Underground Depth`)
    - `Movement`: `Flight & Speed`, `Session QoL` (`Anti-AFK`, `Infinite Stamina`)
  - `UTILITY` → **`Visuals`**:
    - `ESP`: `ESP Settings`, `Chams`, `Healthbar`, `Weapons`, `Skeleton ESP`, `NPCs`, `Boxes`, `Distances`, `Names`, `Options`
    - `Footsteps & Radar`: `Footsteps`, `Direction ESP`
    - `Gun Visuals`: `Bullet tracers` (`3D Beam`), `Bullet Hit Markers` (`2D Crosshair X + Dot`)
    - `World & FPS`: `ESP (Max 25)`, `Performance / FPS`
    - `Ambient`: `Atmosphere Visuals` (`Ambient Enabled`, warna & slider `Atmosphere`), `Camera` (`Fullbright`, `No Fog`)
  - `UTILITY` → **`Settings`**:
    - `Controls`: `Keybinds` (`RightShift` Menu, `F` Kill Aura), `Hotkeys` (`G` Pause, `Y` Fly, `N` Noclip)
    - `Debug`: `Inspector & Scanner`, `Lifecycle` (`Delete GUI (Full Cleanup)`)
- **Overlay Terpisah**: `BlackoutRevivalFovUI` (`UIState.FovGui`), `BlackoutRevivalVisualsUI` (`UIState.VisualsGui`), & `BlackoutRevivalEspUI` (`UIState.EspGui`) dibuat terpisah dari window utama agar lingkaran FOV, Hit Marker, dan 2D/Direction ESP tetap aktif meskipun menu utama di-minimize atau disembunyikan lewat `RightShift`.
- **Komponen UI Baru**: `cardAPI:AddColorPicker` (swatch datar + tray ekspansi 8 preset & input Hex `#RRGGBB`, zero `UIGradient`) dan `cardAPI:AddDropdown` (`:SetOptions`, `:SetLabelOnly`).

---

## 4. Disiplin Siklus Hidup (`trackConnection` & `fullCleanup`)

Setiap `:Connect(...)` (workspace signals, `RunService`, `UserInputService`, `Players.PlayerAdded`/`PlayerRemoving`, `GetAttributeChangedSignal`, serta interaksi UI tombol/slider/dropdown) wajib didaftarkan ke `trackConnection(conn)`.

Saat pengguna menutup menu via tombol `X` atau tombol `Delete GUI (Full Cleanup)`, `fullCleanup()` menjamin:
1. Menghentikan semua loop (`Running = false`).
2. Memutuskan seluruh koneksi di `Connections`.
3. Mengembalikan semua hook & modifikasi game: `AimSuite.restoreSilentAimHook()` (`BulletHandler.Fire`), `AimSuite.restoreExtendedReachHook()` (`Hitbox.SetPoints`), `AimSuite.clearGunVisuals()`, `AimSuite.clearEspSuite()` (2D ESP + `BR_Footstep` + Direction indicators), `AimSuite.restoreAmbientLighting()` (`Lighting` & `Atmosphere` + `BR_Atmosphere`), `AimSuite.restorePlayerFeatures()` (`MovementHandler`, `RagdollClient`, `FlashbangCore`, atribut `OverWeightCapacity`/`NoJumpCooldown`, `Underground` surface Y & collision), `restoreAllPrompts()`, `restoreAllWeaponStats()`, `restoreInstantLockpick()`, `disableFly()`, `restoreNoclip()`, `clearHighlights()`, `restoreFpsBooster()`, `restoreClutterHider()`, dan mereset `WalkSpeed = 16`.
4. Menghancurkan `UIState.FovGui`, `UIState.VisualsGui`, `UIState.EspGui`, `UIState.ScreenGui`, dan `UIState.NotifGui`.

---

## 5. Offline Verification Harness (`verify_Blackour_revival.lua`)

Pengujian dijalankan **tanpa executor Roblox** menggunakan mock engine di Lua 5.4:
- **Mock Roblox Types & Services**: `Vector3`, `Vector2`, `UDim`, `UDim2`, `Color3`, `CFrame`, `NumberRange`, `TweenInfo`, `Enum`, `Instance.new` (lengkap dengan `ScreenGui`, `Frame`, `UIStroke`, `Highlight` tracker, attribute signals), `Workspace`, `Players` (`GetPlayers`, `PlayerAdded`, `PlayerRemoving`, `IsFriendsWith`), `ReplicatedStorage` (`GunStorage.Mods.BulletHandler`, `GunStorage.Events.Hit`, `MeleeStorage`, `Events.Loot.*`), `UserInputService` (`GetMouseLocation`), dan deterministic coroutine `task.spawn`/`task.wait`.
- **Cakupan Suite**:
  - `Suite 1` & `1B`–`1D`: Audit statis anti-Rayfield/HttpGet/UIGradient, verifikasi token Biru Laut, responsif wide/narrow, sub-tab memory, slider step snapping, keybind isolation, notifikasi max-5, dan auto JSON config.
  - `Suite 2–4C`: Prompt scanner, `Instant Interactions`, busy/transition guards, `Kill Aura` melee remote & backoff, `Auto Parry` multi-signal (`Swinging` attr + `Animator` track, `ParryDelay`/`ParryCooldown`/guards), `Extended Melee Reach` (`Hitbox.SetPoints` hook + swing reach fallback), dan `Only Target NPCs`.
  - `Suite 5` & `5B`–`5E`: `Aim Modes` (`Silent Aim` / `Aimbot`), `BulletHandler.Fire` redirection + `Gravity = 0` + `TargetInformation`, `Always Hit` single-hit, `Hit Chance`, `Max Targeting Distance`, `Random` bone, `BlackoutRevivalFovUI` geometry & effects, `Whitelister` (`PlayerAdded`/`PlayerRemoving`, `Auto Whitelist Friends`, `Team`/`PartyId`/`RushPVE`), serta **`Gun Visuals`** (`Suite 5E`: 3D `Beam` Bullet Tracers & 2D Bullet Hit Markers tanpa mutasi `config.Events`).
  - `Suite 6–11`: `Straight Bullet` (termasuk restore), `Instant Lockpick` (`Lockpick` & `SafeUnlock` 0 ms + respawn hook), `Auto Take Loot` (`Suite 8B`), `Fly`/`Noclip`/`WalkSpeed`/`Infinite Stamina` (`Suite 9B`), `ESP <= 25`, `FPS Booster`, Keybinds (`Y` Fly / `N` Noclip), dan Debug Inspectors.
  - `Suite 12–21`: Verifikasi zero-leak (`ScreenGui`/`FovGui`/`VisualsGui`/`EspGui`/`NotifGui` hancur, semua hook, `Lighting`/`Atmosphere`, `BR_Footstep`, `LocalScript`, atribut, & `Underground` pulih, `CountConnected() == 0`), **`Player -> Player`** (`Suite 13–16`), `AddColorPicker` + persistensi Hex (`Suite 17`), **`Combat -> Gun Mods`** (`Suite 18`), **`Visuals -> ESP`** (`Suite 19`), **`Visuals -> Footsteps & Radar`** (`Suite 20`), serta **`Visuals -> Ambient`** (`Suite 21`).

### Perintah Validasi Standar (Windows PowerShell 5.1)
```powershell
luac -p "d:\Project\ngulik script\Blackour_revival.lua"; if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }; luac -p "d:\Project\ngulik script\verify_Blackour_revival.lua"; if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }; lua "d:\Project\ngulik script\verify_Blackour_revival.lua"
```
Output yang diharapkan: exit code `0` dan baris terakhir `ALL_TESTS_PASSED`.

# Dokumentasi & Knowledge Base Proyek — Blackout: Revival (`ngulik script`)

> Dokumentasi hidup (*living documentation*) untuk proyek skrip otomasi & utilitas **Blackout: Revival** (`PlaceId: 137064773215574` | `GameId: 3326279937`). Seluruh arsitektur, hasil reverse-engineering module game, panduan pembuatan fitur, serta catatan bug & jebakan teknis dikumpulkan di folder `docs/` ini.

---

## Ringkasan File Proyek Utama

| File | Peran |
| :--- | :--- |
| [Blackour_revival.lua](../Blackour_revival.lua) | Skrip utama single-file (`MenuUI_v3` Biru Laut flat UI, kompatibel Luau + Lua 5.4). |
| [verify_Blackour_revival.lua](../verify_Blackour_revival.lua) | Suite unit & integrasi offline berbasis Lua 5.4 dengan mock Roblox API lengkap (`Suite 1–21`). |
| [design.md](../design.md) | Spesifikasi Design System `MenuUI_v3` (palet Biru Laut, dimensi komponen, animasi, aturan anti-gradient). |
| [dump_game_info.lua](../dump_game_info.lua) | Skrip dumper DataModel, `CollectionService` tags, `ProximityPrompt`, dan Remote untuk inspeksi game live. |
| [verify_dump_game_info.lua](../verify_dump_game_info.lua) | Pengujian offline untuk skrip `dump_game_info.lua`. |

---

## Peta Direktori `docs/`

### Dokumen Inti
- [Arsitektur Skrip & Pengujian](./architecture.md) — Struktur 12-section `Blackour_revival.lua`, `MenuUI_v3`, konsolidasi state (`AimSuite`), mekanisme `trackConnection`/`fullCleanup`, dan arsitektur test harness.
- [Catatan Bug, Kesalahan & Pitfalls](./bugs-and-pitfalls.md) — Daftar lengkap masalah nyata yang pernah ditemui (batas 200 locals Lua 5.4, `GunStorage.Mods.Main` yang dihancurkan, double-hit `Always Hit`, PowerShell quoting, dll.) beserta solusi wajibnya.

### Ringkasan Module Game ([`game-modules/`](./game-modules/README.md))
- [Indeks Module Game](./game-modules/README.md) — Peta semua module decompiled + tautan ke arsip mentah di [`./game-modules/raw/`](./game-modules/raw/).
- [DataModel Dump](./game-modules/datamodel-dump.md) — Peta hierarchy `Workspace`, `ReplicatedStorage`, tag `CollectionService`, atribut `LocalPlayer`/`Character`, serta daftar Remote & ModuleScript penting.
- [Minigames Module](./game-modules/minigames.md) — Kontrak `SafeUnlock`, `Lockpick`, dan `Events.Loot.MinigameResult`.
- [LootTable UI & Events](./game-modules/loot-table.md) — Mekanisme `Events.Loot.LootObject`, `ItemDatabase`, `Shared.CheckRequirements`, `Cash`, `Valuables`, dan item `Stackable`.
- [PlayerStatus & Stamina](./game-modules/player-status-stamina.md) — `Players:GetAttribute("PLAYER_STORAGE")`, atribut `Stamina`, state lock (`Downed`, `ZL`, `Stunned`), dan HUD.
- [Melee Combat (`MeleeStorage.Mods.Main`)](./game-modules/melee-combat.md) — Remote `Swing`/`Hit`, `WeaponStats`, tag `Hitbox`, dan syarat ayunan melee.
- [Gun & BulletHandler (`GunHandler` / `BulletHandler`)](./game-modules/gun-and-bullet-handler.md) — Lifecycle `GunHandler`, penghancuran `GunStorage.Mods.Main`, `GetCachedGun` (`GunCache`), serta hook `BulletHandler.Fire` (`TargetInformation`, `Gravity`, `Events.OnHit`).
- [RagdollClient (`StarterCharacterScripts.RagdollClient`)](./game-modules/ragdoll-client.md) — `Events.Player.Ragdoll`, `Events.Player.Damage`, `Events.Player.Negate`, atribut `InPhysics`/`CS`, & batas kecepatan jatuh.
- [MovementHandler (`StarterCharacterScripts.MovementHandler`)](./game-modules/movement-handler.md) — Loop `RenderStepped` inertia movement (`Humanoid:Move`) untuk `Better Movement`.
- [InventoryCore (`PlayerGui.InventoryGui.InventoryCore`)](./game-modules/inventory-core.md) — `Events.Items.EquipGear`, slot `Compatibility.Type`, `EquippedGear`, & `OverWeightCapacity`.
- [Bash (`StarterCharacterScripts.Bash`)](./game-modules/bash.md) — Tag `"Doors"`, atribut `Locked`/`Broken`, & payload `Events.Player.Bash`.
- [FlashbangCore (`PlayerGui.Flashbang.FlashbangCore`)](./game-modules/flashbang-core.md) — Handler `Events.Player.Flashbang`, overlay UI, `Lighting.FlashBlur`/`FlashCC`, & `SoundService.GeneralSoundGroup.Eq`.
- [Consumables (`StarterCharacterScripts.Consumables`)](./game-modules/consumables.md) — Kontrak `Events.Items.Use` & polling `Character:GetAttribute("UsingItem")` di `_G.QuickUseConsume`.
- [Footsteps (`PlayerScripts.RbxCharacterSounds.Footsteps`)](./game-modules/footsteps.md) — Tabel lookup suara langkah dari `SoundService.Footsteps`.
- [HeatVisionCore (`PlayerGui.HeatVision.HeatVisionCore`)](./game-modules/heat-vision-core.md) — Tag `"Hitbox"`, atribut `ProtectFromPlayers`, dan `Humanoid:GetAttribute("Died")`.

### Panduan Cara Membuat Fitur ([`features/`](./features/instant-lockpick.md))
- [Cara Membuat Instant Lockpick & Instant Interactions](./features/instant-lockpick.md) — Intercept `Minigames.Lockpick`/`SafeUnlock` (`0 ms`), `MinigameResult:FireServer`, auto-rehook `PlayerGui.DescendantAdded`, serta `ProximityPrompt.HoldDuration = 0`.
- [Cara Membuat Auto Take Loot](./features/auto-take-loot.md) — Event-driven claiming via `LootObject.OnClientEvent`, filter jarak `<= 10` studs, prioritas `Cash`/`Valuables`, `LayoutOrder`, dan `fullStack = true`.
- [Cara Membuat On-Point Silent Aim, Always Hit, Aimbot, FOV & Whitelister](./features/silent-aim-fov-whitelist.md) — Unified targeting player+AI, pengecualian `Team`/`PartyId`/`RushPVE`, non-mutating clone pada `BulletHandler.Fire`, overlay `BlackoutRevivalFovUI`, serta Whitelister dinamis.
- [Cara Membuat Melee (`Auto Parry`, `Extended Melee Reach` & `Kill Aura`)](./features/melee-parry-reach.md) — Deteksi serangan multi-signal (`Swinging` + `Animator`), `Events.Block:InvokeServer()`, hook `Hitbox.SetPoints`, dan pemisahan ketat Melee-only `Kill Aura`.
- [Cara Membuat Gun Visuals (`Bullet Tracers` & `Bullet Hit Markers`)](./features/gun-visuals.md) — Rendering 3D `Beam` tracer & 2D world-projected crosshair hit marker melalui hook `BulletHandler.Fire` + `BlackoutRevivalVisualsUI`.
- [Cara Membuat Player Suite (`Helper`, `Blatant`, `Removals`, `Underground`)](./features/player-helper-removals.md) — 16 fitur baru halaman `Player` (`Better Movement`, `Auto Equip Gear`, `Auto Open/Bash Doors`, `Reset Character`, `Gun Kill Aura`, 9 `Removals`, dan `Underground`).
- [Cara Membuat `Gun Mods`, Advanced `ESP`, `Footsteps` & `Direction ESP`](./features/gun-mods-and-advanced-esp.md) — Sub-tab `Combat → Gun Mods`, halaman baru `Visuals` (`ESP`, `Footsteps & Radar`, `Gun Visuals`, `World & FPS`), komponen `AddColorPicker`, dan `BlackoutRevivalEspUI`.
- [Cara Membuat `Visuals → Ambient` (`Atmosphere Visuals` & `Camera`)](./features/ambient-and-camera.md) — Sub-tab `Visuals → Ambient` (`Ambient Color`, `Atmosphere`, `Fullbright`, `No Fog`, kerja sama `FPS Booster`, dan `restoreAmbientLighting`).
- [Ringkasan Fitur Combat, Player QoL, ESP & FPS Booster](./features/combat-player-visuals.md) — Ringkasan teknis `Kill Aura`, `Straight Bullet`, `Infinite Stamina`, `Fly`/`Noclip`/`WalkSpeed`, `ESP` (`<= 25`), dan `FPS Booster`.

---

## Protokol Pembaruan (*Living Docs Checklist*)

Aturan ini juga ditegakkan otomatis oleh workspace rule [`.agents/rules/project-docs.md`](../.agents/rules/project-docs.md):

| Pemicu Perubahan | Tindakan Wajib pada `docs/` |
| :--- | :--- |
| **User mengirim module decompile / dump baru** | 1. Simpan teks mentah utuh ke `docs/game-modules/raw/<nama>.lua` (atau `.txt`).<br>2. Buat/perbarui ringkasan terstruktur di `docs/game-modules/<nama>.md`.<br>3. Tambahkan baris di `docs/game-modules/README.md` & tautan di `docs/README.md`. |
| **Menambah atau mengubah fitur** | 1. Buat/perbarui panduan di `docs/features/<fitur>.md` (remote, alur kerja, edge case, cleanup).<br>2. Perbarui bagian terkait di `docs/architecture.md` jika mengubah tab UI, state, atau test suite.<br>3. Tambahkan entri baru pada Changelog di bawah. |
| **Menemukan bug / error / jebakan baru** | 1. Catat **Gejala**, **Akar Masalah**, **Solusi / Aturan Wajib**, dan **Referensi Kode** di `docs/bugs-and-pitfalls.md`. |

---

## Changelog Ringkas Proyek

1. **Inisialisasi & DataModel Dump**: Pembuatan `dump_game_info.lua` dan ekstraksi struktur `Blackout: Revival` (`PlaceId 137064773215574`).
2. **Automasi Awal & Melee/Loot/ESP/FPS Booster**: Implementasi `Kill Aura` (`MeleeStorage.Events.Swing`/`Hit` + fallback klik kamera), `Instant Lockpick`, `Fly`/`Noclip`/`WalkSpeed`, `ESP` (`<= 25` `Highlight`), `FPS Booster`, serta test harness `verify_Blackour_revival.lua`.
3. **Migrasi UI ke `MenuUI_v3` ([design.md](../design.md))**: Menghapus ketergantungan Rayfield & `HttpGet`, menerapkan palet datar **Biru Laut**, layout responsif 2-kolom/1-kolom, aligned `52 px` header, sub-tab memory, notifikasi stack max-5, dan auto JSON config `BlackoutRevivalAuto/MainConfig.json`.
4. **Penyederhanaan `Loot`, `Auto Take Loot`, & `Infinite Stamina`**: Mengubah `Loot & QoL` menjadi `Loot`, menggabungkan logika prompt menjadi `Instant Interactions` dan `Instant Lockpick` (`0 ms`), menambahkan `Auto Take Loot` (`LootObject.OnClientEvent`), serta `Infinite Stamina` (`PLAYER_STORAGE` `Stamina` attribute).
5. **On-Point Silent Aim, Always Hit, FOV Overlay & Whitelister**: Menggabungkan `AimSuite` pada `Combat -> Aim & Weapon` (`Combat Features` + `Quick Settings`), menambahkan tab `Combat -> FOV & Whitelist` (`BlackoutRevivalFovUI` + Whitelister dinamis via `SetOptions` & `PlayerAdded`/`PlayerRemoving`), serta hook `BulletHandler.Fire`.
6. **Basis Pengetahuan `docs/` & Workspace Rule**: Pengarsipan 8 raw module/dump, penulisan panduan arsitektur/fitur/bugs, penambahan `.agents/rules/project-docs.md`, serta pembaruan skill `roblox-rayfield-automation`.
7. **Tab `Combat → Melee` (`Auto Parry` & `Extended Reach`), `Player → Gun Visuals` (`Tracers` & `Hit Markers`), & Keybinds `Y`/`N`**: Penambahan `AimSuite.Melee` & `AimSuite.GunVisuals`, upgrade decimal slider `AddSlider`, sub-tab baru `Melee` dan `Gun Visuals`, keybind Fly `Y` + Noclip `N`, cek `RushPVE` pada `LocalPlayer.Character`, serta Suite `4C` & `5E`.
8. **Tab `Player → Player` (`Helper`, `Blatant`, `Removals`, `Underground`) & Strict Melee-Only `Kill Aura`**: Pengarsipan 6 module baru (`RagdollClient`, `MovementHandler`, `InventoryCore`, `Bash`, `FlashbangCore`, `Consumables`), implementasi `AimSuite.Player` (16 fitur + UI sync tanpa duplikasi key), pemisahan ketat Melee `Kill Aura` vs `Gun Kill Aura`, serta `Suite 13–16`.
9. **`Combat → Gun Mods`, Halaman Baru `Visuals` (`ESP`, `Footsteps & Radar`, `Gun Visuals`, `World & FPS`) & `AddColorPicker`**: Penambahan `Instant Bullets`, `No Recoil` + `Recoil Reduction`, `No Reload/Aiming Slowdown`, komponen `AddColorPicker`, 10 card ESP lengkap (`Chams`/`Thermal`/`Boxes`/`Healthbar`/`Weapons`/`Skeleton`/`Distances`/`Names`/`Friendcheck`/`NPCs`) berbagi kuota `Highlight <= 25`, `Footsteps` (`<= 40` parts), `Direction ESP`, arsip `Footsteps`/`HeatVisionCore`, serta `Suite 17–20`.
10. **Sub-Tab `Visuals → Ambient` (`Atmosphere Visuals` & `Camera`)**: Penambahan `AimSuite.Ambient` (`Ambient Enabled`, `Ambient Color`, `Atmosphere Color`/`Decay`/`Glare`/`Haze`/`Density`, fallback `BR_Atmosphere`, `Fullbright`, `No Fog`), persistensi per-frame + kerja sama `GlobalShadows` dengan `FPS Booster`, restore di `fullCleanup()`, serta `Suite 21`.
11. **Polesan Visual & Aturan Visibilitas `Visuals → ESP`**: Upgrade `Chams Thermal` solid `Chams Fill Color` + `AlwaysOnTop`, header RichText inline `(F)`/`(E) Nama [jarak]` dengan `Enemy Color` (`#FF4444`) & outline hitam penuh, `Healthbar Gradient` 8-segmen Biru/Ungu → Merah (`0 UIGradient`) + `HealthText` hijau dinamis, sembunyikan weapon saat tangan kosong, serta tampilkan player di safe zone / `Friendcheck` dengan `isSameTeamOrParty`.

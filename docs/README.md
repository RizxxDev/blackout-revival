# Dokumentasi & Knowledge Base Proyek — Blackout: Revival (`ngulik script`)

> Dokumentasi hidup (*living documentation*) untuk proyek skrip otomasi & utilitas **Blackout: Revival** (`PlaceId: 137064773215574` | `GameId: 3326279937`). Seluruh arsitektur, hasil reverse-engineering module game, panduan pembuatan fitur, serta catatan bug & jebakan teknis dikumpulkan di folder `docs/` ini.

---

## Ringkasan File Proyek Utama

| File | Peran |
| :--- | :--- |
| [Blackour_revival.lua](../Blackour_revival.lua) | Skrip utama single-file (`MenuUI_v3` Biru Laut flat UI, kompatibel Luau + Lua 5.4). |
| [verify_Blackour_revival.lua](../verify_Blackour_revival.lua) | Suite unit & integrasi offline berbasis Lua 5.4 dengan mock Roblox API lengkap (`Suite 1–12`). |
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

### Panduan Cara Membuat Fitur ([`features/`](./features/instant-lockpick.md))
- [Cara Membuat Instant Lockpick & Instant Interactions](./features/instant-lockpick.md) — Intercept `Minigames.Lockpick`/`SafeUnlock` (`0 ms`), `MinigameResult:FireServer`, auto-rehook `PlayerGui.DescendantAdded`, serta `ProximityPrompt.HoldDuration = 0`.
- [Cara Membuat Auto Take Loot](./features/auto-take-loot.md) — Event-driven claiming via `LootObject.OnClientEvent`, filter jarak `<= 10` studs, prioritas `Cash`/`Valuables`, `LayoutOrder`, dan `fullStack = true`.
- [Cara Membuat On-Point Silent Aim, Always Hit, Aimbot, FOV & Whitelister](./features/silent-aim-fov-whitelist.md) — Unified targeting player+AI, pengecualian `Team`/`PartyId`/`RushPVE`, non-mutating clone pada `BulletHandler.Fire`, overlay `BlackoutRevivalFovUI`, serta Whitelister dinamis.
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

# DataModel Structure Dump (`PlaceId: 137064773215574`)

- **Arsip Mentah**: [datamodel-dump.txt](./raw/datamodel-dump.txt) (`915` baris)
- **Sumber**: Dihasilkan dari [dump_game_info.lua](../../dump_game_info.lua) di server live Blackout: Revival (`Nightbound PvE`).

---

## 1. Identitas & State Game

- `PlaceId`: `137064773215574`
- `GameId`: `3326279937`
- `CurrentCamera`: `CameraType = Enum.CameraType.Custom`, `FieldOfView = 90.00`
- **LocalPlayer Attributes Penting**: `DataLoaded`, `LoadedCharacterData`, `Level`, `Reputation`, `Bounty`, `TFERole = "Survivor"`, `NightboundPath`
- **Character Attributes Penting**: `RushPVE = true`, `TFERole = "Survivor"`, `Sprinting`, `Crouching`, `ServerSprinting`, `ServerCrouching`, `CombatRollCooldownUntil`, `InDanger`, `PartyColor`, `PartyIcon`

---

## 2. Folder `Workspace` Penting

- `Workspace.Chars` — Berisi model karakter player aktif (selalu cek agar tidak dianggap sebagai zombie/loot).
- `Workspace.NPCs.Custom` — Contoh spawn AI (`Nightbound Wraith`), bertag `NPC`, `ActiveCharacter`, `Hitbox`.
- `Workspace.Shops` — Model NPC merchant/shop (bertag `Merchants`), harus dikecualikan dari Kill Aura & Auto Aim.
- `Workspace.Map.Loot` — Container loot (`DuffelBag`, `CashRegister`, dll.), banyak memiliki `OpenLootTable` dan `LockMinigame` prompt (`HoldDuration = 0.50`, `MaxActivationDistance = 5`).
- `Workspace.Debris` & `Workspace.Snow` — Objek efek & visual lingkungan yang diabaikan raycast (`Visible Check`) dan disembunyikan sebagian oleh `FPS Booster` (`Hide Snow & Foliage`).

---

## 3. `CollectionService` Tags Kunci

| Tag | Peran di Game & Skrip |
| :--- | :--- |
| `ActiveCharacter`, `NPC`, `Hitbox` | Penanda NPC/AI musuh valid (`isValidZombieModel`, `Kill Aura`, `AimSuite`). |
| `BossHealthBar` | Penanda zombie boss (dipakai untuk pewarnaan `ESP_COLORS.BossZombie` ungu). |
| `BlockAimAssist` | Penanda target yang mengeblok aim assist (dihormati jika `Respect BlockAimAssist Tag` aktif). |
| `Merchants` | NPC toko non-hostile yang wajib dilewati agar tidak diserang. |
| `Loot` | Container loot di map. |
| `Leaves` | Dedaunan map (`FPS Booster` dapat menyembunyikan jika `Hide Snow & Foliage` aktif). |
| `Interactable` | Objek aktif yang sedang berinteraksi (termasuk gembok minigame saat `Lockpick` berjalan). |

---

## 4. Remote & Module Kunci (Ringkasan Dump Section 9 & 10)

### RemoteEvent & RemoteFunction
- **Loot & Minigame**:
  - `ReplicatedStorage.Events.Loot.LootObject`
  - `ReplicatedStorage.Events.Loot.Minigame`
  - `ReplicatedStorage.Events.Loot.MinigameMistake`
  - `ReplicatedStorage.Events.Loot.MinigameResult`
- **Melee Combat**:
  - `ReplicatedStorage.MeleeStorage.Events.Swing` (`RemoteFunction`)
  - `ReplicatedStorage.MeleeStorage.Events.Hit` (`RemoteEvent`)
  - `ReplicatedStorage.MeleeStorage.Events.Equip` (`RemoteFunction`), `Block` (`RemoteFunction`), `Equipped` (`RemoteEvent`)
- **Gun Combat**:
  - `ReplicatedStorage.GunStorage.Events.Equip` (`RemoteFunction`), `Reload` (`RemoteFunction`)
  - `ReplicatedStorage.GunStorage.Events.Shoot`, `Hit`, `Prepare`, `Action`, `Projectile`, `Unequip`, `GotHit` (`RemoteEvent`)
- **Minigame Bindable**: `ReplicatedStorage.MinigameControls` (`BindableEvent`)

### ModuleScript Penting
- `Players.<LocalPlayer>.PlayerGui.Minigames.MinigameHandler.Minigames`
- `ReplicatedStorage.GunStorage.Mods.BulletHandler` (+ `BulletHit`, `Overrides`, `Shared`, `Spring`)
- `ReplicatedStorage.MeleeStorage.Mods.Hitbox` (+ `Overrides`)

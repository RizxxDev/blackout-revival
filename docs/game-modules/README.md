# Indeks Module Game — Blackout: Revival

Seluruh module hasil decompile dan DataModel dump dari game **Blackout: Revival** (`PlaceId: 137064773215574` | `GameId: 3326279937`) dirangkum di folder ini, sementara file mentah lengkapnya disimpan di [`./raw/`](./raw/).

---

## Peta Module Game & Fitur Terkait

| Ringkasan Markdown | Arsip Mentah (`raw/`) | Lokasi di Game | Digunakan Untuk Fitur |
| :--- | :--- | :--- | :--- |
| [DataModel Dump](./datamodel-dump.md) | [datamodel-dump.txt](./raw/datamodel-dump.txt) | Snapshot `Workspace`, `ReplicatedStorage`, `Players`, `StarterGui` | Pemetaan seluruh Remote, Tag, Prompt, Folder NPC/Loot, & Atribut |
| [Minigames Module](./minigames.md) | [minigames.lua](./raw/minigames.lua) | `PlayerGui.Minigames.MinigameHandler.Minigames` | [Instant Lockpick & Interactions](../features/instant-lockpick.md) |
| [LootTable UI & Events](./loot-table.md) | [loot-table-ui.lua](./raw/loot-table-ui.lua) | `PlayerGui` Loot UI (`Events.Loot.LootObject`) | [Auto Take Loot](../features/auto-take-loot.md) |
| [PlayerStatus & Stamina](./player-status-stamina.md) | [player-status.lua](./raw/player-status.lua) | `PlayerGui` `PlayerStatus` (`PLAYER_STORAGE` `Stamina`) | [Infinite Stamina & Guards](../features/combat-player-visuals.md) |
| [Melee Combat](./melee-combat.md) | [melee-main.lua](./raw/melee-main.lua) | `ReplicatedStorage.MeleeStorage.Mods.Main` | [Kill Aura](../features/combat-player-visuals.md) |
| [Gun & BulletHandler](./gun-and-bullet-handler.md) | [gun-handler.lua](./raw/gun-handler.lua), [gun-main.lua](./raw/gun-main.lua), [bullet-handler.lua](./raw/bullet-handler.lua) | `ReplicatedFirst.GunHandler`, `GunStorage.Mods.Main` & `BulletHandler` | [Silent Aim, Always Hit](../features/silent-aim-fov-whitelist.md) & [Straight Bullet](../features/combat-player-visuals.md) |
| [`RagdollClient`](./ragdoll-client.md) | [ragdoll-client.lua](./raw/ragdoll-client.lua) | `StarterCharacterScripts.RagdollClient` | [Player Suite (`No Ragdoll`, `No Fall Damage`)](../features/player-helper-removals.md) |
| [`MovementHandler`](./movement-handler.md) | [movement-handler.lua](./raw/movement-handler.lua) | `StarterCharacterScripts.MovementHandler` | [Player Suite (`Better Movement`)](../features/player-helper-removals.md) |
| [`InventoryCore`](./inventory-core.md) | [inventory-core.lua](./raw/inventory-core.lua) | `PlayerGui.InventoryGui.InventoryCore` | [Player Suite (`Auto Equip Gear`, `No Weight`)](../features/player-helper-removals.md) |
| [`Bash`](./bash.md) | [bash.lua](./raw/bash.lua) | `StarterCharacterScripts.Bash` | [Player Suite (`Auto Open/Bash Doors`)](../features/player-helper-removals.md) |
| [`FlashbangCore`](./flashbang-core.md) | [flashbang-core.lua](./raw/flashbang-core.lua) | `PlayerGui.Flashbang.FlashbangCore` | [Player Suite (`No Flashbangs`)](../features/player-helper-removals.md) |
| [`Consumables`](./consumables.md) | [consumables.lua](./raw/consumables.lua) | `StarterCharacterScripts.Consumables` | [Player Suite (`No Item Use Slowdown`)](../features/player-helper-removals.md) |
| [`Footsteps`](./footsteps.md) | [footsteps.lua](./raw/footsteps.lua) | `PlayerScripts.RbxCharacterSounds.Footsteps` | [Gun Mods & Advanced ESP (`Footstep ESP`)](../features/gun-mods-and-advanced-esp.md) |
| [`HeatVisionCore`](./heat-vision-core.md) | [heat-vision-core.lua](./raw/heat-vision-core.lua) | `PlayerGui.HeatVision.HeatVisionCore` | [Gun Mods & Advanced ESP (`Chams Thermal`, Target Filter)](../features/gun-mods-and-advanced-esp.md) |

---

## Cara Menambah Module Baru

Saat user mengirim module game atau dump baru di sesi mana pun:
1. Simpan teks decompile mentah secara utuh ke `docs/game-modules/raw/<nama>.lua` (atau `.txt`), pastikan tanpa teks prompt user atau tag XML sisa.
2. Buat file ringkasan terstruktur `docs/game-modules/<nama>.md` (isi: **Lokasi Instance**, **Remote & Payload**, **Atribut/Tag**, **Signature Penting**, **Catatan Hook & Keamanan**, dan tautan ke file `./raw/`).
3. Daftarkan module tersebut di tabel pada halaman ini dan di [docs/README.md](../README.md).

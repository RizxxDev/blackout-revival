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

---

## Cara Menambah Module Baru

Saat user mengirim module game atau dump baru di sesi mana pun:
1. Simpan teks decompile mentah secara utuh ke `docs/game-modules/raw/<nama>.lua` (atau `.txt`), pastikan tanpa teks prompt user atau tag XML sisa.
2. Buat file ringkasan terstruktur `docs/game-modules/<nama>.md` (isi: **Lokasi Instance**, **Remote & Payload**, **Atribut/Tag**, **Signature Penting**, **Catatan Hook & Keamanan**, dan tautan ke file `./raw/`).
3. Daftarkan module tersebut di tabel pada halaman ini dan di [docs/README.md](../README.md).

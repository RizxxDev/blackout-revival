# Module `MeleeStorage.Mods.Main`

- **Lokasi di Game**: `ReplicatedStorage.MeleeStorage.Mods.Main` (`ModuleScript`)
- **Arsip Mentah**: [melee-main.lua](./raw/melee-main.lua) (`1.224` baris)
- **Panduan Fitur Terkait**: [Kill Aura](../features/combat-player-visuals.md)

---

## 1. Tujuan Module

Mengatur equip/unequip senjata melee (`LocalStandIn` vs `ServerMeleeModel` dengan pencocokan `EquipID`), input serangan (`t.Swing`), blokir (`t.Block`), inspeksi (`t.Inspect`), hitbox raycast berbasis titik (`MeleeStorage.Mods.Hitbox`), dan pelaporan hit ke server.

---

## 2. Remote & Dependensi

| Path | Tipe | Kontrak |
| :--- | :--- | :--- |
| `ReplicatedStorage.MeleeStorage.Events.Swing` | `RemoteFunction` | `Swing:InvokeServer(arg26, nil, targetParent)` → mengembalikan `(swingData, hitboxPoints)`. Harus dipanggil & berhasil sebelum server menerima `Hit`. |
| `ReplicatedStorage.MeleeStorage.Events.Hit` | `RemoteEvent` | `Events.Hit:FireServer(hitPart, hitPosition)` |
| `ReplicatedStorage.MeleeStorage.Events.Equip` | `RemoteFunction` | Equip senjata melee ke server |
| `ReplicatedStorage.MeleeStorage.Events.Equipped` | `RemoteEvent` | Notifikasi equip (`EquipID`) |
| `ReplicatedStorage.MeleeStorage.Events.Block` | `RemoteFunction` | Start/check block |
| `ReplicatedStorage.MeleeStorage.Mods.Hitbox` | `ModuleScript` | Hitbox raycast caster (`DetectionMode.Bypass`, `GoodSignal`) |
| `ReplicatedStorage.MeleeStorage.Mods.Overrides` | `ModuleScript` | Override statistik senjata melee |

---

## 3. Kondisi Valid Hit & Pencegahan Swing (`OnHit` & `t.Swing`)

1. **Syarat Tidak Boleh Swing** (`lines 918–933`):
   - `t.Disabled`, `t.Swinging`, `t.Blocking`, `not t.Equipped`, `t.Equipping`
   - `Character:GetAttribute("Sliding")`
   - `Character:GetAttribute("ZL")` (zipline)
   - `Character:GetAttribute("Stunned")`
2. **Syarat Target Valid di `OnHit`** (`lines 39–60`):
   - Bukan keturunan `t.Character`
   - Punya `Humanoid` dan parent bertag `"Hitbox"`, **atau** part memiliki atribut `"Breakable"`
   - Belum ada di `t.HitObjects` pada ayunan yang sama

---

## 4. Implikasi Untuk `Kill Aura`

- **Urutan Remote Wajib**: Panggil `MeleeSwingRemote:InvokeServer(nil, nil, primaryTarget.model)` lebih dulu; hanya jika sukses dan mengembalikan `swingData`, kirim `MeleeHitRemote:FireServer(hitPart, hitPart.Position)` (bisa multi-target hingga `MAX_MELEE_HITS_PER_SWING = 12` dalam satu ayunan). Jika gagal/rate-limited, pasang backoff (`0.25 s`).
- **Deteksi Melee Terpasang**: Cek `ServerMeleeModel`, `LocalMeleeModel`, atau child tool dengan `MeleeStatus` pada `Character`.
- **Mode Gun / Fallback**: Jika yang dipegang bukan melee (atau mode `"Camera Click Only"`), arahkan kamera ke `targetPart` terdekat lalu lakukan pulsa klik `mouse1click()` / `VirtualUser`.

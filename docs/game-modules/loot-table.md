# Module `LootTable` UI & `Events.Loot.LootObject`

- **Lokasi di Game**: LocalScript di dalam UI `LootFrame` / `PlayerGui` (`LootTable` handler)
- **Arsip Mentah**: [loot-table-ui.lua](./raw/loot-table-ui.lua) (`647` baris)
- **Panduan Fitur Terkait**: [Cara Membuat Auto Take Loot](../features/auto-take-loot.md)

---

## 1. Tujuan Module

Menampilkan isi kontainer loot (`Cash`, `Valuables`, daftar item) ketika server mengirim event pembukaan container, sekaligus menangani klik tombol ambil item (`Events.Loot.LootObject:FireServer`) termasuk pengambilan seluruh stack (*full stack*) untuk item `Stackable`.

---

## 2. Remote, Modul & Atribut Kunci

| Path / Symbol | Peran |
| :--- | :--- |
| `ReplicatedStorage.Events.Loot.LootObject` | **OnClientEvent(`lootTable`, ...)**: membuka UI untuk objek container `lootTable`.<br>**FireServer(`lootTable`, target, fullStack?)**: mengambil isi loot. |
| `ReplicatedStorage.Mods.ItemDatabase` | Dictionary item (`itemDb[item.Name]`), menyediakan field `Stackable` (`boolean`), `Requirements`, `Type`, `Icon`. |
| `ReplicatedStorage.Mods.ItemDatabase.Shared` | Menyediakan `Shared.CheckRequirements(localPlayer, storage, item.Requirements)` untuk mengecek apakah player memenuhi syarat (misal Level) mengambil item. |
| `Players:GetAttribute("PLAYER_STORAGE")` | Menunjuk nama folder storage di `LocalPlayer` (dipakai untuk mengecek kapasitas/level di `CheckRequirements`). |
| `lootTable` Attributes | `"Cash"` (`number`), `"Valuables"` (`number`), `"LootName"` (`string`). |
| Child Item Attributes | `"LayoutOrder"` (`number`, dipakai UI untuk urutan render). |

---

## 3. Kontrak `Events.Loot.LootObject:FireServer`

Dari pembacaan `loot-table-ui.lua` (`lines 366–374`, `580–585`):
1. **Ambil Cash**: `Events.Loot.LootObject:FireServer(lootTable, "Cash")`
2. **Ambil Valuables**: `Events.Loot.LootObject:FireServer(lootTable, "Valuables")`
3. **Ambil Item Stackable (Full Stack)**: `Events.Loot.LootObject:FireServer(lootTable, itemObjOrFirstMatch, true)` (catatan: di UI asli, argumen ke-3 bernilai `not UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)` — artinya default klik = `true` alias ambil full stack).
4. **Ambil Item Non-Stackable**: `Events.Loot.LootObject:FireServer(lootTable, itemObj)`

---

## 4. Catatan Penting

- Server memvalidasi jarak karakter terhadap container (kurang lebih sekitar `10` studs); jika player menjauh, container otomatis tertutup / request ditolak.
- Daftar anak `lootTable:GetChildren()` dapat berisi lebih dari satu instance item bernama sama bila `Stackable == true`, sehingga untuk item stackable cukup kirim **satu kali** `FireServer(lootTable, stackTarget, true)` per nama item unik.
- `LocalScript` ini juga mengatur atribut `DP` dan `NL` pada karakter serta memancarkan `ReplicatedStorage.ToggledMenu:Fire("Loot", state)` saat UI loot dibuka/ditutup.

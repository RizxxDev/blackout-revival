# Panduan Cara Membuat: Auto Take Loot

- **Lokasi UI**: `Loot` → `Looting` → Card `Looting`
- **Flag**: `AutoTakeLootToggle`
- **Module Game Sumber**: [loot-table.md](../game-modules/loot-table.md) ([loot-table-ui.lua](../game-modules/raw/loot-table-ui.lua))
- **Implementasi di Skrip**: [Blackour_revival.lua](../../Blackour_revival.lua) (`takeAllFromLootTable`, `ensureLootObjectRemoteBound`, `canTakeLootItem`, `getItemDatabases`)
- **Verifikasi Offline**: `Suite 8B` di [verify_Blackour_revival.lua](../../verify_Blackour_revival.lua)

---

## 1. Alur Kerja Event Server

Di game asli, container loot tidak perlu di-polling setiap frame. Saat player membuka kontainer, server mengirimkan event klien:
```lua
ReplicatedStorage.Events.Loot.LootObject.OnClientEvent:Connect(function(lootTable, ...)
    CurrentLootTable = lootTable
    if AutoTakeLootEnabled and not AutoFarmPaused and lootTable then
        takeAllFromLootTable(lootTable)
    end
end)
```
Menyimpan `CurrentLootTable` juga memungkinkan klaim langsung ketika user menyalakan toggle `Auto Take Loot` **saat** jendela loot sudah terlanjur terbuka (`takeAllFromLootTable(CurrentLootTable)`).

---

## 2. Urutan & Aturan Klaim Item (`takeAllFromLootTable`)

1. **Validasi Jarak (`<= 10` studs)**:
   - Ambil posisi `Character.Torso` (atau `HumanoidRootPart`) dan posisi `lootTable.Parent`.
   - Jika jarak `> 10` studs, batalkan pengambilan agar tidak ditolak server.
2. **Klaim Mata Uang Terlebih Dahulu**:
   - Jika `tonumber(lootTable:GetAttribute("Cash")) > 0` → `remote:FireServer(lootTable, "Cash")`.
   - Jika `tonumber(lootTable:GetAttribute("Valuables")) > 0` → `remote:FireServer(lootTable, "Valuables")`.
3. **Sortir Item Berdasarkan `LayoutOrder`**:
   - Urutkan `lootTable:GetChildren()` berdasarkan atribut `LayoutOrder` menaik, sama seperti urutan di UI asli.
4. **Filter Persyaratan (`canTakeLootItem`)**:
   - Muat `ReplicatedStorage.Mods.ItemDatabase` dan `ItemDatabase.Shared`.
   - Jika item punya `def.Requirements` dan `Shared.CheckRequirements(LocalPlayer, storage, def.Requirements)` mengembalikan `false` (misal level tidak cukup), **lewati** item tersebut.
5. **Ambil Item `Stackable` vs Non-Stackable**:
   - Jika `def and def.Stackable`: gunakan map `seenStackable[itemObj.Name] = true` agar hanya dikirim **1×** per nama item unik dengan flag `fullStack = true`:
     ```lua
     remote:FireServer(lootTable, lootTable:FindFirstChild(itemObj.Name) or itemObj, true)
     ```
   - Jika tidak stackable: kirim `remote:FireServer(lootTable, itemObj)`.

---

## 3. Edge Cases & Pembersihan

- Periksa `Running and AutoTakeLootEnabled and not AutoFarmPaused and lootTable.Parent` di setiap iterasi loop.
- Simpan status ke `Stats.LootTaken` dan tampilkan nama kontainer (`lootTable:GetAttribute("LootName") or lootTable.Name`) di Live Status.
- Pada `fullCleanup()`, reset `LootObjectRemote = nil`, `LootObjectBound = false`, `CurrentLootTable = nil`, `CachedItemDatabase = nil`, `CachedItemShared = nil`, dan putus koneksi `OnClientEvent`.

# `InventoryCore` (`PlayerGui.InventoryGui.InventoryCore`)

- **Lokasi Instance**: `Players.<LocalPlayer>.PlayerGui.InventoryGui.InventoryCore` (`LocalScript`)
- **Arsip Mentah**: [`./raw/inventory-core.lua`](./raw/inventory-core.lua) (`4.526` baris)
- **Digunakan Untuk Fitur**: [Player Suite (`Auto Equip Gear`, `No Weight`)](../features/player-helper-removals.md)

---

## 1. Storage, Remote & Payload

- **Folder Storage**: `storage = LocalPlayer:WaitForChild(Players:GetAttribute("PLAYER_STORAGE"))`
  - `storage.Backpack`: container item & gear yang dibawa pemain.
  - `storage.EquippedGear`: folder gear yang sedang terpasang. Setiap child membawa atribut `Type` (slot gear).
  - `EquippedGear:GetAttribute("Cooldown")`: flag cooldown pemasangan gear.
- **Database Item**: `ReplicatedStorage.Mods.ItemDatabase`
  - Struktur compat gear: `ItemDatabase[item.Name].Compatibility.Type` (mis. `"Armor"`, `"Helmet"`, `"Backpack"`, dll.).
- **Remote Terkait**:
  - `ReplicatedStorage.Events.Items.EquipGear:FireServer(item)` (`lines 869, 1432`)
  - `ReplicatedStorage.Events.Items.UnequipGear:FireServer(slotType)` (`line 1779`)
  - `ReplicatedStorage.Events.Items.Equip:FireServer(item, workspace:GetServerTimeNow())` (`line 604`)
  - `ReplicatedStorage.Events.Items.Unequip:FireServer()` (`line 638`)

---

## 2. Mekanisme `No Weight`

Pada fungsi `UpdateGear()` (`lines 1791–1799`):
```lua
local v327, v328 = Shared_m.GetWeight(LocalPlayer)
local clampedValue = math.clamp(v327 - v328, 0, 5)
v10:SetAttribute("OverWeightCapacity", clampedValue)
```
Atribut `Character:GetAttribute("OverWeightCapacity")` dan `_G.CharacterStates.OverWeightCapacity` inilah yang dikurangi langsung dari `WalkSpeed` di [PlayerStatus](./player-status-stamina.md) (`v279 -= math.abs(OverWeightCapacity)`).

---

## 3. Catatan Implementasi

- **`Auto Equip Gear`**: Pantau `storage.Backpack` (`ChildAdded` + polling periodik). Lewati bila `EquippedGear:GetAttribute("Cooldown")` aktif, item memiliki atribut `Broken`/`DoNotEquip`, atau slot `Compatibility.Type` sudah terisi di `EquippedGear`. Kirim `Events.Items.EquipGear:FireServer(item)` hanya untuk slot kosong.
- **`No Weight`**: Catat nilai awal `OverWeightCapacity` lalu paksa `Character:SetAttribute("OverWeightCapacity", 0)` dan `_G.CharacterStates.OverWeightCapacity = 0` di `Stepped`; pulihkan nilai awal saat toggle OFF atau `fullCleanup()`.

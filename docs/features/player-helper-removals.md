# Panduan Cara Membuat: Player Suite (`Helper`, `Blatant`, `Removals`, `Underground`)

- **Lokasi UI**: `Player` → `Player` *(sub-tab pertama di halaman `Player`)*
- **Cards**:
  - **Kolom 1**: `Helper`, `Blatant`
  - **Kolom 2**: `Removals`, `Underground`
- **Module Game Sumber**:
  - [`MovementHandler`](../game-modules/movement-handler.md) ([raw](../game-modules/raw/movement-handler.lua))
  - [`InventoryCore`](../game-modules/inventory-core.md) ([raw](../game-modules/raw/inventory-core.lua))
  - [`Bash`](../game-modules/bash.md) ([raw](../game-modules/raw/bash.lua))
  - [`RagdollClient`](../game-modules/ragdoll-client.md) ([raw](../game-modules/raw/ragdoll-client.lua))
  - [`FlashbangCore`](../game-modules/flashbang-core.md) ([raw](../game-modules/raw/flashbang-core.lua))
  - [`Consumables`](../game-modules/consumables.md) ([raw](../game-modules/raw/consumables.lua))
  - [`PlayerStatus`](../game-modules/player-status-stamina.md) & [`Gun/BulletHandler`](../game-modules/gun-and-bullet-handler.md)
- **Implementasi di Skrip**: `AimSuite.Player` & `AimSuite.*` helpers di [Blackour_revival.lua](../../Blackour_revival.lua)
- **Verifikasi Offline**: `Suite 12`, `Suite 13`, `Suite 14`, `Suite 15`, `Suite 16` di [verify_Blackour_revival.lua](../../verify_Blackour_revival.lua)

---

## 1. Peta Kontrol & Sinkronisasi UI

Semua kontrol ditempatkan dalam blok `do ... end` di `initMenuUIv3()` untuk menjaga batas `< 200` variabel lokal Lua 5.4:
- **Helper**: `Infinite Stamina` *(sinkron dua arah dengan `Movement -> Session QoL`)*, `Better Movement` (`BetterMovementToggle`), `Auto Equip Gear` (`AutoEquipGearToggle`), `Auto Open/Bash Doors` (`AutoDoorsToggle`), dan tombol `Reset Character`.
- **Blatant**: `No Clip` *(sinkron dua arah dengan `Movement -> Flight & Speed` & tombol `N`)*, `Fly` *(sinkron dua arah dengan `Movement -> Flight & Speed` & tombol `Y`)*, dan `Gun Kill Aura` (`GunKillAuraToggle`).
- **Removals**: `No Ragdoll`, `No Weight`, `No Downed`, `No Flashbangs`, `No Fall Damage`, `No Jump Cooldown`, `No Block Slowdown`, `No Item Use Slowdown`, `Character Rotate`.
- **Underground**: `Underground` (`UndergroundToggle`) & `Underground Depth` (`1–25`, default `7`, `UndergroundDepthSlider`).

Flag cermin (`PlayerInfiniteStaminaToggle`, `PlayerNoclipToggle`, `PlayerFlyToggle`) tidak ditulis ke `MainConfig.json` oleh `saveConfig()` agar tidak menggandakan key konfigurasi; sebagai gantinya `FlyToggle`, `NoclipToggle`, dan `InfiniteStaminaToggle` melakukan sinkronisasi lewat `AimSuite.Player.SyncingUi`.

---

## 2. Ringkasan Mekanisme Teknis

### Helper
1. **`Better Movement`**: Mematikan `Character.MovementHandler` (`Enabled = false`) saat ON dan memulihkan kondisi asli saat OFF / `fullCleanup()`.
2. **`Auto Equip Gear`**: Memindai `storage.Backpack` (reactive via `Backpack.ChildAdded` + loop `0.4 s`). Hanya memanggil `Events.Items.EquipGear:FireServer(item)` bila `EquippedGear:GetAttribute("Cooldown")` falsy dan slot `ItemDatabase[item.Name].Compatibility.Type` belum terisi di `EquippedGear`.
3. **`Auto Open/Bash Doors`**: Dalam radius `<= 8` studs pada model bertag `"Doors"` atau ber-prompt `"OpenDoor"`:
   - Jika `Locked == true` dan `not Broken` → hitung `dirFlag` via `RightVector:Dot(unit) > 0`, kirim `Events.Player.Bash:FireServer(door, dirFlag)` (cooldown `1.0 s`).
   - Jika tidak terkunci dan `not Broken` → cari `ProximityPrompt` `"OpenDoor"` yang `Enabled == true` dan picu lewat `AimSuite.triggerPromptSafe` (cooldown `0.6 s`).
4. **`Reset Character`**: Menyetel `Humanoid.Health = 0` (dengan fallback `Character:BreakJoints()`).

### Blatant — `Gun Kill Aura`
- Berjalan di scheduler `0.08 s` terpisah dari `Melee Kill Aura` (`stepKillAura`).
- Memeriksa tool ber-`GunStatus` yang dipegang dengan `Magazine > 0`, filter busy/paused, dan fire-rate senjata (`clamp(60 / RPM or FireRate, 0.08, 2.0)`).
- Memilih target terdekat via `AimSuite.getAimCandidates(rootPart, true)` (menghormati Whitelist, `Team`, `PartyId`, `RushPVE`, dan `MaxDistance`).
- Mengirim `GunStorage.Events.Shoot:FireServer(origin, aimCF, mode, fireArg, shootId, bulletId, nil)` dan `GunStorage.Events.Hit:FireServer(targetPart, bulletId)` dengan `CFrame.lookAt(origin, targetPart.Position)`, serta memicu Bullet Tracers / Hit Markers bila Gun Visuals aktif.

### Removals
- **`No Ragdoll`**: Mematikan `RagdollClient`, `HumanoidStateType.Physics`, `InPhysics`, `_G.CharacterStates.Ragdolled`, menghapus `BodyForce`, dan memaksa `GettingUp`.
- **`No Fall Damage` (terisolasi)**: Saat aktif tanpa `No Ragdoll`, membatasi `AssemblyLinearVelocity.Y >= -95` selama `Freefall`, mengirim `Events.Player.Negate:FireServer(part)` bila ada part `"FallNegate"` aktif, dan menghapus `CS`. Bila `No Ragdoll` juga aktif, `RagdollClient` dimatikan penuh.
- **`No Weight`**: Mencatat nilai awal `OverWeightCapacity`, lalu menyetel atribut `OverWeightCapacity = 0` & `_G.CharacterStates.OverWeightCapacity = 0`.
- **`No Downed`**: Menyetel `_G.CharacterStates.Downed = false`, `Character:SetAttribute("Downed", false)`, menyembunyikan `MainGui.DownedFrame`, dan mematikan `SoundService.GeneralSoundGroup.DownedEq`.
- **`No Flashbangs`**: Mematikan `PlayerGui.Flashbang.FlashbangCore`, mereset `Flash`/`Blind`/`OverScreenEffects.Flash` (`Transparency = 1`), `Lighting.FlashBlur`/`Blur2`/`FlashCC`, `SoundService.GeneralSoundGroup.Eq`, menghentikan audio `Flash`/`Ringing`, serta menghapus clone `Glare`.
- **`No Jump Cooldown`**: Menyimpan atribut awal `NoJumpCooldown`, menyetel `Character:SetAttribute("NoJumpCooldown", true)`, dan mengaktifkan `Enum.HumanoidStateType.Jumping`.
- **`No Block Slowdown`**: Mereset `_G.CharacterStates.Blocking = false` & `ServerBlocking = false` di `Stepped`, serta menjaga `JumpPower` (`50`) dan `WalkSpeed` (`>= WalkSpeedValue`).
- **`No Item Use Slowdown`**: Mereset `_G.CharacterStates.UsingItem = false` di `Stepped` **tanpa** menyentuh atribut `Character:GetAttribute("UsingItem")` (agar `_G.QuickUseConsume` tetap berjalan normal).
- **`Character Rotate`**: Menyetel `Humanoid.AutoRotate = true`, atribut `AutoRotate = true`, `RotateChar = false`, dan `_G.CharacterStates.AutoRotate = true`.

### Underground
- Saat ON: menyimpan `UndergroundBaseY`, menurunkan `HumanoidRootPart.CFrame` sebesar `UndergroundDepth` (default `7`), mengaktifkan noclip terisolasi pada `UndergroundNoclipParts` (terpisah dari `OriginalCanCollide`), serta mengunci posisi Y & menolkan `AssemblyLinearVelocity.Y` di `Stepped` agar bebas bergerak di bawah tanah tanpa jatuh ke void.
- Saat OFF atau `fullCleanup()`: mengembalikan posisi karakter ke `UndergroundBaseY` dan memulihkan `CanCollide` asli bila manual `Noclip` sedang OFF.

# Panduan Cara Membuat: `Gun Mods`, Advanced `ESP`, `Footsteps` & `Direction ESP`

- **Lokasi UI**:
  - `Combat` → **`Gun Mods`** (Card `Gun`)
  - `Visuals` → **`ESP`** (10 Cards: `ESP Settings`, `Chams`, `Healthbar`, `Weapons`, `Skeleton ESP`, `NPCs`, `Boxes`, `Distances`, `Names`, `Options`)
  - `Visuals` → **`Footsteps & Radar`** (`Footsteps` & `Direction ESP`)
  - `Visuals` → **`Gun Visuals`** & **`World & FPS`** *(dipindah dari `Player` agar seluruh fitur visual terkumpul rapi di satu halaman)*
- **Module Game Sumber**:
  - [`BulletHandler` & `GunStorage.Mods.Main`](../game-modules/gun-and-bullet-handler.md)
  - [`PlayerStatus`](../game-modules/player-status-stamina.md)
  - [`HeatVisionCore`](../game-modules/heat-vision-core.md) & [`Footsteps`](../game-modules/footsteps.md)
- **Implementasi di Skrip**: `AimSuite.GunMods`, `AimSuite.Esp`, `AimSuite.Footsteps`, `AimSuite.DirEsp`, `UIState.EspGui`, dan `cardAPI:AddColorPicker` di [Blackour_revival.lua](../../Blackour_revival.lua)
- **Verifikasi Offline**: `Suite 1B`, `Suite 12`, `Suite 17`, `Suite 18`, `Suite 19`, `Suite 20` di [verify_Blackour_revival.lua](../../verify_Blackour_revival.lua)

---

## 1. Komponen `AddColorPicker` (`MenuUI_v3`)

- Baris `28 px` dengan swatch `22 × 18 px` di kanan (`Stroke 1 px`, flat tanpa `UIGradient`).
- Klik swatch membuka tray `52 px` berisi 8 preset warna datar (`#7B6BFF`, `#FFA652`, `#FFFFFF`, `#FF5555`, `#FFA500`, `#FFFF44`, `#22FF22`, `#0096DC`) + `TextBox` input Hex `#RRGGBB` (`FocusLost`).
- `:Get()` mengembalikan string `#RRGGBB` yang otomatis tersimpan dan terpulihkan lewat `BlackoutRevivalAuto/MainConfig.json`.

---

## 2. `Combat → Gun Mods`

1. **`Instant Bullets`** (`InstantBulletsToggle`): Saat aktif pada hook `BulletHandler.Fire` (`AimSuite.enableSilentAimHook`), men-shallow-clone `config`, `Settings`, dan `Settings.Firing` (tanpa memutasi tabel caller) lalu menyetel `Velocity = 100000` dan `Gravity = 0`.
2. **`No Recoil` & `Recoil Reduction`** (`NoRecoilToggle`, `RecoilReductionSlider` `0–100%` default `100%`): Memindai `GunCache` dan tool senjata menggunakan `AimSuite.isRecoilKey`, menyimpan nilai asli ke `OriginalModuleFields` / `OriginalToolAttributes` / `OriginalValueBases`, lalu menulis `orig * (1 - pct / 100)`. Bila `StraightBulletEnabled` juga aktif, nilai tetap `0`; bila salah satu dimatikan, stats yang masih aktif otomatis diterapkan ulang.
3. **`No Reload Slowdown` & `No Aiming Slowdown`** (`AimSuite.stepGunMods` pada `Stepped`): Menghapus atribut `ReloadingMovementSpeed` / `AimingMovementSpeed` pada `Character`, membersihkan field terkait di `_G.CharacterStates`, mengaktifkan `CanSprintReload = true`, dan menjaga `JumpPower` tetap `50`.

---

## 3. Advanced `ESP`, `Footsteps`, & `Direction ESP`

- **Filter Target Global (`AimSuite.getEspTargets` & `AimSuite.isSameTeamOrParty`)**:
  - Mengecualikan `LocalPlayer.Character`, `Humanoid.Health <= 0`, dan `Humanoid:GetAttribute("Died") == true`.
  - Atribut `ProtectFromPlayers == true` hanya mengecualikan **NPC** (Player di safe zone tetap tampil).
  - `ESP Team Check` hanya menyembunyikan Player yang memiliki `Team` atau `PartyId` sama (`isSameTeamOrParty`, bukan `RushPVE`) dan tetap menampilkan teman (`Friendcheck` ON) dengan tag `(F)`.
  - Player non-friend bertag `(E)` menggunakan **`Enemy Color`** (`#FF4444`, dapat diatur di card `Options`), sedangkan teman bertag `(F)` menggunakan **`Friend Color`** (`#22FF22`).
- **Kuota Global `Highlight (<= 25)` (`refreshHighlights`)**:
  - Menyatukan `Player Chams`, `NPC Chams`, dan World ESP (`Zombies`/`Loot`/`Objectives`) dengan `DepthMode = Enum.HighlightDepthMode.AlwaysOnTop` serta batas maksimal `25` instansi `Highlight`.
  - **`Chams Thermal`**: Merender siluet solid terang (`FillTransparency = 0.05`) memakai **`Chams Fill Color`** / **`Chams Outline Color`** (tag `(F)`/`(E)` tetap pada teks nama, tanpa menimpa warna Chams).
- **2D ESP (`BlackoutRevivalEspUI`, `AimSuite.stepEspOverlay`)**:
  - Seluruh `TextLabel` memakai `Font = Enum.Font.Code`, `RichText = true`, dan outline hitam penuh (`TextStrokeTransparency = 0`, `TextStrokeColor3 = Color3.fromRGB(0, 0, 0)`).
  - `Boxes`: mendukung `Boxes Full`, `Boxes Corner`, `Boxes Animated`, dan `Boxes Gradient Enabled` dengan interpolasi warna `AimSuite.lerpColor3` (**0 `UIGradient`**).
  - `Healthbar` + `HealthText` + `Healthbar Gradient`: bar vertikal `2 px` dengan border hitam `1 px` (`HpBg`) menggunakan **8 segmen bertumpuk (`HpSeg_1..8`, 0 `UIGradient`)** gradasi Biru/Ungu (`#7B82FF` → `#A53AAF`) ke Merah (`#DC2646`) dan angka `HealthText` hijau terang (`#46FF5F`) yang mengikuti tinggi HP terkini.
  - `Names` & `Distances`: saat `Distance Position = Top`, nama dan jarak ditampilkan inline `(<tag>) <Nama> [<jarak>]` pada 1 baris di atas karakter; saat `Bottom`, jarak `[<jarak>]` tampil terpisah di bawah.
  - `Weapons Text`: mendeteksi `GunStatus`/`MeleeStatus`/`Tool` (putih ber-outline hitam di bawah kaki) dan otomatis disembunyikan saat target tidak memegang senjata.
  - `Skeleton ESP`: 5 segmen tulang R6/R15 untuk Player dan/atau NPC.
- **`Footsteps` (`AimSuite.stepFootsteps`)**: Melacak Enemy Players + NPC dalam `[Min Distance, Max Distance]`, memunculkan part `BR_Footstep` (material `Neon`/`SmoothPlastic`/`ForceField`/`Glass`) hasil raycast lantai tiap perpindahan `>= 2.5` studs, max `40` part aktif, fade-out hingga hancur dalam `Fade Time`.
- **`Direction ESP` (`AimSuite.stepDirectionEsp`)**: Memproyeksikan panah/chevron 2D + jarak (`TextSize` dapat diatur) pada keliling lingkaran berjari-jari `Direction ESP Radius` dari pusat layar (mendukung target di belakang kamera via inversi vektor saat `depth < 0`, `Hide On Screen`, `Team Check`, dan pewarnaan jarak `Close`/`Mid`/`Far`).

# Ringkasan Implementasi: Kill Aura, Straight Bullet, Infinite Stamina, Movement, ESP & FPS Booster

Panduan ringkas mekanisme fitur inti lainnya pada [Blackour_revival.lua](../../Blackour_revival.lua).

---

## 1. Kill Aura (`Combat` → `Overview`)

- **Sumber Game**: [melee-combat.md](../game-modules/melee-combat.md) (`MeleeStorage.Mods.Main`)
- **Mode**:
  1. `Auto (Melee Remote + Gun Click)` (default): bila `isMeleeEquipped(character)` true & remote terikat, jalankan jalur melee remote; bila tidak, fallback ke kamera + pulsa klik (`mouse1click` / `VirtualUser`).
  2. `Melee Remote Only`
  3. `Camera Click Only`
- **Alur Melee Remote (`runMeleeRemoteKillAura`)**:
  - Cek guard (`not MeleeSwingInFlight`, `os.clock() >= MeleeBackoffUntil`, karakter tidak `Sliding`, `ZL`, `Stunned`, atau `Blocking`).
  - Panggil `MeleeSwingRemote:InvokeServer(nil, nil, primaryTarget.model)`. Jika gagal, pasang backoff `0.25 s`.
  - Jika sukses, kirim `MeleeHitRemote:FireServer(hitPart, hitPart.Position)` hingga `MAX_MELEE_HITS_PER_SWING = 12` (bila `Multi-Target Melee Aura` aktif).

---

## 2. Straight Bullet & Recoil Stabilizer (`Combat` → `Aim & Weapon`)

- **Sumber Game**: [gun-and-bullet-handler.md](../game-modules/gun-and-bullet-handler.md) (`GunCache`)
- **Cara Kerja**:
  - Memindai `ModuleScript` di `LocalPlayer[PLAYER_STORAGE].GunCache` (live) dan `PlayerGui.GunCache` / `MeleeCache` (fallback/mock), serta `Tool` di `Character` dan `Backpack` (atribut & `NumberValue`/`IntValue`).
  - Menolkan key spread/recoil/shake/drop yang diizinkan oleh `STRAIGHT_BULLET_ALLOW_KEYS`, sambil melindungi statistik berbahaya/vital (`Damage`, `FireRate`, `Ammo`, `MagSize`, `Velocity`, `Range`, dll. di `STRAIGHT_BULLET_PROTECTED_KEYS`).
  - Menyimpan semua nilai awal di `OriginalModuleFields`, `OriginalToolAttributes`, dan `OriginalValueBases` untuk dipulihkan saat toggle OFF atau `fullCleanup()`.
  - `stepRecoilStabilizer`: menahan pitch kamera agar tidak terangkat saat menembak (`LmbHeld`) ketika `Auto Aim` tidak sedang mengunci kamera.

---

## 3. Infinite Stamina (`Player` → `Movement` → `Session QoL`)

- **Sumber Game**: [player-status-stamina.md](../game-modules/player-status-stamina.md) (`PLAYER_STORAGE`)
- **Cara Kerja (`getPlayerStorage` & `applyInfiniteStamina`)**:
  - Resolve nama storage folder secara dinamis dari `Players:GetAttribute("PLAYER_STORAGE")`.
  - Memasang listener `storage:GetAttributeChangedSignal("Stamina")` via `trackConnection(...)`: setiap kali `Stamina < 100` (atau `nil`), langsung panggil `storage:SetAttribute("Stamina", 100)`.
  - Juga dijalankan sebagai backup check setiap `RunService.Stepped`.

---

## 4. Movement (`Fly`, `Noclip`, `WalkSpeed`, `Anti-AFK`)

- **`Fly` (`stepFly` / `disableFly`)**: Membuat `BodyVelocity` (`BR_FlyVelocity`) & `BodyGyro` (`BR_FlyGyro`) di `HumanoidRootPart`, mengaktifkan `Humanoid.PlatformStand = true`, mengikuti `CurrentCamera.CFrame` berdasarkan input `WASD` + `Space`/`LeftControl`.
- **`Noclip` (`stepNoclip` / `restoreNoclip`)**: Menyimpan nilai `CanCollide` awal tiap `BasePart` karakter di `OriginalCanCollide` sebelum mengubahnya ke `false`.
- **`WalkSpeed`**: Mengembalikan ke `16` saat `fullCleanup()`.
- **`Anti-AFK`**: Menangkap `LocalPlayer.Idled` via `VirtualUser:CaptureController()` + `ClickButton2`.

---

## 5. ESP (`<= 25`) & FPS Booster (`Player` → `Visuals & FPS`)

- **ESP (`refreshHighlights`)**:
  - Mengumpulkan kandidat zombie/boss (`TrackedHumanoids`), container loot (`TrackedPrompts`: `OpenLootTable` / `LockMinigame`), serta generator/objektif.
  - Menyortir seluruh kandidat berdasarkan jarak ke `rootPart` dan membatasi rendering maksimal **`MAX_HIGHLIGHTS = 25`** instansi `Highlight` (`ESP_COLORS`) agar engine Roblox tidak kehabisan slot highlight.
- **FPS Booster**:
  - Menyimpan state awal `Lighting.GlobalShadows`, efek post-processing (`Bloom`, `Blur`, `SunRays`, `ColorCorrection`, `DepthOfField`), `ParticleEmitter`/`Trail`/`Smoke`/`Fire`/`Sparkles`, `Terrain.WaterWaveSize/Reflectance`, dan `RenderSettings.QualityLevel` agar **100% bisa dipulihkan**.
  - `Hide Snow & Foliage`: menyembunyikan objek di folder `Workspace.Snow`/`Foliage` atau tag `Leaves` (`Transparency = 1`, `CanCollide = false`) dengan backup di `OriginalClutterTransparency`.

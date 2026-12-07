# Panduan Cara Membuat: Melee (`Auto Parry`, `Extended Melee Reach`, `Kill Aura` & `Melee Settings`)

- **Lokasi UI**: `Combat` → `Melee`
- **Cards**: `Melee Settings`, `Kill Aura` (Col 1) · `Auto Parry`, `Melee Reach` (Col 2)
- **Flags**: `MeleeHitPartDropdown`, `MeleeIncludeNPCToggle`, `KillAuraRangeSlider`, `KillAuraToggle`, `KillAuraOnlyNpcsToggle`, `KillAuraModeDropdown`, `KillAuraMultiTargetToggle`, `KillAuraDelaySlider`, `AutoParryToggle`, `ParryCooldownSlider`, `ParryDelaySlider`, `ExtendedMeleeReachToggle`
- **Module Game Sumber**: [melee-combat.md](../game-modules/melee-combat.md) ([melee-main.lua](../game-modules/raw/melee-main.lua))
- **Implementasi di Skrip**: `AimSuite.Melee` & `stepKillAura` di [Blackour_revival.lua](../../Blackour_revival.lua)
- **Verifikasi Offline**: `Suite 4`, `Suite 4B`, `Suite 4C` di [verify_Blackour_revival.lua](../../verify_Blackour_revival.lua)

---

## 1. Kontrak dari `MeleeStorage`

Dari [melee-main.lua](../game-modules/raw/melee-main.lua):
- **Block / Parry**: `ReplicatedStorage.MeleeStorage.Events.Block:InvokeServer()` (`line 1106`).
- **Swing & Hit**: `MeleeStorage.Events.Swing:InvokeServer(arg26, nil, targetParent)` diikuti `MeleeStorage.Events.Hit:FireServer(hitPart, hitPos)` (`lines 60, 947`).
- **Hitbox Raycast**: `MeleeStorage.Mods.Hitbox` (`v97:SetPoints(obj, rayPoints)` di `line 974`).
- **Character State Guards**: block/swing dilarang ketika `Sliding`, `ZL`, `Stunned`, `Swinging`, `Endlag`, `Blocking`, atau `BlockingCooldown` bernilai `true`.

---

## 2. Cara Kerja `Auto Parry` (Multi-Signal)

1. **`AimSuite.canParryNow(character)`**:
   - Pastikan melee sedang terpasang (`isMeleeEquipped(character)`), remote `MeleeBlockRemote` terikat (`ensureMeleeRemotesBound()`), tidak sedang `ParryInFlight`, cooldown `(os.clock() - LastParryAt) >= ParryCooldown` terpenuhi, dan seluruh guard attribute di atas `false`.
2. **`AimSuite.isEnemySwinging(model)` (Multi-Signal)**:
   - **Sinyal 1 (Atribut)**: Cek `model:GetAttribute("Swinging") == true`, `"PreparingSwing" == true`, atau `"Attacking" == true`.
   - **Sinyal 2 (`Animator` Tracks)**: Cek `hum:FindFirstChildOfClass("Animator"):GetPlayingAnimationTracks()`. Bila ada track aktif dengan nama non-pasif (bukan `idle`, `walk`, `run`, `sprint`, `jump`, `fall`, `climb`, `sit`, `crouch`, `downed`, `equip`) dan `TimePosition < 0.35`, catat di `SeenAttackTracks` dengan dedup cooldown `0.45 s`.
3. **Scheduling `ParryDelay` & Eksekusi (`AimSuite.stepAutoParry`)**:
   - Memindai kandidat hostile dalam `AimSuite.Melee.DetectionRange` menggunakan `AimSuite.getAimCandidates(rootPart, AimSuite.Melee.IncludeNPC)` (otomatis mengecualikan teammate/party/RushPVE & player whitelist).
   - Jika `ParryDelay <= 0`, langsung panggil `AimSuite.triggerParry()` (`MeleeBlockRemote:InvokeServer()`); jika `ParryDelay > 0`, jadwalkan `PendingParryAt = os.clock() + ParryDelay` di `RenderStepped`.

---

## 3. Cara Kerja `Extended Melee Reach` (Hybrid)

1. **Jalur 1 — Hook `MeleeStorage.Mods.Hitbox` (`AimSuite.enableExtendedReachHook`)**:
   - Require `MeleeStorage.Mods.Hitbox` (cek `mod.SetPoints` atau `mod.HitboxCaster.SetPoints`).
   - Simpan `OrigHitboxSetPoints`, lalu saat `ExtendedMeleeReachToggle` ON, clone tabel `points` (jangan mutasi tabel caller!) dan tambahkan titik raycast ter-scale `clamp(DetectionRange / 5, 1.5, 8)`.
   - Kembalikan `SetPoints` asli melalui `AimSuite.restoreExtendedReachHook()` saat OFF atau `fullCleanup()`.
2. **Jalur 2 — Direct Reach Fallback (`AimSuite.stepExtendedMeleeReach`)**:
   - Saat karakter lokal mengayun (`character:GetAttribute("Swinging") == true`, throttle `0.12 s`), cari target terdekat dalam `DetectionRange` (hormati `OnlyTargetNPCs`, `IncludeNPC`, `HitPart`) lalu kirim `MeleeHitRemote:FireServer(hitPart, hitPart.Position)`.

---

## 4. Integrasi `Kill Aura` & `Melee Settings`

- **Khusus Melee (`stepKillAura`)**: `Combat -> Melee -> Kill Aura` wajib memeriksa `isMeleeEquipped(character)` pada awal eksekusi. Saat memegang senjata api (`GunStatus`) atau tangan kosong, Melee `Kill Aura` tidak akan pernah menembak/memicu klik mouse (`Gun Kill Aura` terpisah di halaman `Player -> Blatant`). Mode yang tersedia adalah `"Melee Remote Only"` (default) dan `"Melee Click Fallback"` (hanya aktif ketika melee terpasang namun remote `MeleeStorage` belum tersedia).
- `Melee Settings -> Hit Part`, `Include NPC`, dan `Detection Range` dipakai bersama oleh `Kill Aura`, `Auto Parry`, dan `Extended Melee Reach`.
- `Kill Aura -> Only Target NPCs`: bila ON hanya menyerang `getZombieCandidates(rootPart)`; bila OFF menargetkan enemy players (via `AimSuite.getAimCandidates`) + NPC sesuai status `Include NPC`.
- `Kill Aura Cooldown`: slider `0–1500 ms` (step `50 ms`, bisa diset ke `0 ms`).

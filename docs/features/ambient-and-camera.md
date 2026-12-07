# Panduan Cara Membuat: `Visuals → Ambient` (`Atmosphere Visuals` & `Camera`)

- **Lokasi UI**: `Visuals` → **`Ambient`**
  - Card kiri (`col 1`): **`Atmosphere Visuals`** (`Ambient Enabled`, `Ambient Color`, `Atmosphere Color`, `Atmosphere Decay Color`, `Atmosphere Glare`, `Atmosphere Haze`, `Atmosphere Density`)
  - Card kanan (`col 2`): **`Camera`** (`Fullbright`, `No Fog`)
- **Service Game Sumber**: `game:GetService("Lighting")` (`Ambient`, `OutdoorAmbient`, `Brightness`, `ClockTime`, `GlobalShadows`, `FogStart`, `FogEnd`, `ExposureCompensation`, serta child `Atmosphere`)
- **Implementasi di Skrip**: `AimSuite.Ambient`, `AimSuite.getLightingAtmosphere`, `AimSuite.captureLightingOriginals`, `AimSuite.applyAmbientLighting`, dan `AimSuite.restoreAmbientLighting` di [Blackour_revival.lua](../../Blackour_revival.lua)
- **Verifikasi Offline**: `Suite 1B`, `Suite 12`, dan `Suite 21` di [verify_Blackour_revival.lua](../../verify_Blackour_revival.lua)

---

## 1. Kartu `Atmosphere Visuals`

1. **`Ambient Enabled`** (`AmbientEnabledToggle`, default `false`)
   - Mengaktifkan override pencahayaan atmosfer & warna ambient pada `Lighting`.
2. **`Ambient Color`** (`AmbientColorPicker`, default `#7B6BFF`)
   - Mengatur `Lighting.Ambient` dan `Lighting.OutdoorAmbient` memakai `AimSuite.hexToColor3(...)`.
3. **`Atmosphere Color`** & **`Atmosphere Decay Color`** (`AtmosphereColorPicker`, `AtmosphereDecayColorPicker`, default `#7B6BFF`)
   - Mengatur `Atmosphere.Color` dan `Atmosphere.Decay`.
4. **Slider Atmosfer**:
   - **`Atmosphere Glare`** (`0–10`, step `0.1`, default `1`) → `Atmosphere.Glare`
   - **`Atmosphere Haze`** (`0–10`, step `0.1`, default `0`) → `Atmosphere.Haze`
   - **`Atmosphere Density`** (`0–1`, step `0.01`, default `0`) → `Atmosphere.Density` (ditimpa menjadi `0` jika **`No Fog`** aktif)
5. **Fallback `BR_Atmosphere`**:
   - Jika game belum memiliki child `Atmosphere` di `Lighting`, skrip otomatis membuat `Atmosphere` sementara bernama `BR_Atmosphere` saat `Ambient Enabled` aktif dan menghancurkannya kembali saat dimatikan atau saat `fullCleanup()`.

---

## 2. Kartu `Camera`

1. **`Fullbright`** (`FullbrightToggle`, default `false`)
   - Mengatur `Lighting.Brightness = 2`, `Lighting.ClockTime = 14`, `Lighting.GlobalShadows = false`, dan `Lighting.ExposureCompensation = 0.25`.
   - Jika `Ambient Enabled` sedang mati, juga mencerahkan `Lighting.Ambient` dan `Lighting.OutdoorAmbient` ke `Color3.fromRGB(178, 178, 178)`.
2. **`No Fog`** (`NoFogToggle`, default `false`)
   - Mengatur `Lighting.FogStart = 100000`, `Lighting.FogEnd = 100000`, dan memaksa `Atmosphere.Density = 0` (serta `Atmosphere.Haze = 0` bila `Ambient Enabled` mati).

---

## 3. Persistensi Frame, Kerja Sama `FPS Booster`, & Cleanup

- **`RenderStepped` Enforcement**: `AimSuite.applyAmbientLighting()` dijalankan di `RenderStepped` saat minimal satu toggle (`Ambient Enabled` / `Fullbright` / `No Fog`) aktif agar siklus siang/malam atau efek zona game tidak menimpa setting user.
- **Kerja Sama `FPS Booster` (`GlobalShadows`)**:
  - `captureLightingOriginals()` mengambil `OriginalLightingGlobalShadows` bila `FPS Booster` lebih dulu mematikan `GlobalShadows`.
  - `restoreFpsBooster()` tidak menyalakan kembali `GlobalShadows` jika `AimSuite.Ambient.Fullbright` masih aktif, dan sebaliknya `applyAmbientLighting()` / `restoreAmbientLighting()` tidak menyalakan kembali `GlobalShadows` jika `FpsBoostEnabled` masih aktif.
- **`fullCleanup()`**: Mematikan ketiganya, memanggil `AimSuite.restoreAmbientLighting()` untuk mengembalikan seluruh properti `Lighting` & `Atmosphere` asli, dan menghancurkan `BR_Atmosphere` jika ada.

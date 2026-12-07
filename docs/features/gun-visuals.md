# Panduan Cara Membuat: Gun Visuals (`Bullet Tracers` & `Bullet Hit Markers`)

- **Lokasi UI**: `Player` → `Gun Visuals`
- **Cards**: `Bullet tracers` (Col 1) · `Bullet Hit Markers` (Col 2)
- **Flags**: `BulletTracersToggle`, `TracerStyleDropdown`, `TracerColorDropdown`, `TracerSizeSlider`, `TracerBrightnessSlider`, `TracerTransparencySlider`, `TracerLifetimeSlider`, `HitMarkersToggle`, `MarkerBaseColorDropdown`, `MarkerTipColorDropdown`, `MarkerDotColorDropdown`, `MarkerSizeSlider`, `MarkerTransparencySlider`, `MarkerLifetimeSlider`
- **Module Game Sumber**: [gun-and-bullet-handler.md](../game-modules/gun-and-bullet-handler.md) ([bullet-handler.lua](../game-modules/raw/bullet-handler.lua))
- **Implementasi di Skrip**: `AimSuite.GunVisuals` & `AimSuite.enableSilentAimHook` di [Blackour_revival.lua](../../Blackour_revival.lua)
- **Verifikasi Offline**: `Suite 5E` & `Suite 12` di [verify_Blackour_revival.lua](../../verify_Blackour_revival.lua)

---

## 1. Integrasi dengan Hook `BulletHandler.Fire`

`AimSuite.enableSilentAimHook()` aktif otomatis setiap kali `AutoAimEnabled`, `TracersEnabled`, atau `HitMarkersEnabled` dinyalakan (dan dijaga oleh maintenance loop `0.4 s`). Pada setiap tembakan `LocalPlayer`:
1. **Bullet Tracers**: menghitung titik akhir `endPos` — memakai posisi target bila Silent Aim mengunci target, atau hasil `Workspace:Raycast` / `origin + finalDir.Unit * MaxRange` bila tembakan bebas — lalu memanggil `AimSuite.spawnBulletTracer(origin, endPos)`.
2. **Bullet Hit Markers**:
   - Pada mode **`Always Hit`**: memanggil `AimSuite.spawnHitMarker(targetPart.Position)` saat `Events.OnHit` dieksekusi langsung.
   - Pada mode **normal / non-Always Hit**: membuat **shallow-clone** `finalConfig` dan `finalConfig.Events` (tidak pernah memutasi tabel `config.Events` asli) untuk membungkus `Events.OnHit` sehingga `AimSuite.spawnHitMarker(hitPos)` terpanggil tepat saat proyektil FastCast menyentuh sasaran.

---

## 2. Rendering 3D `Beam` Bullet Tracers (`spawnBulletTracer`)

- Membuat `Part` transparan ter-anchor (`BR_TracerAnchor`, `Anchored = true`, `CanCollide = false`, `CanQuery = false`, `CanTouch = false`) di `Workspace` berisi dua `Attachment` (`origin` dan `endPos`) serta sebuah `Beam` (`BR_BulletTracer`, `FaceCamera = true`).
- Preset `Tracer Style`:
  - **`Blazing Flash`**: `Width0 = size * 0.35`, `Width1 = size * 0.05`, `LightEmission = 1`, `Brightness = brightness * 4`
  - **`Laser`**: `Width0 = Width1 = size * 0.15`, `LightEmission = 1`, `Brightness = brightness * 3`
  - **`Neon Pulse`**: `Width0 = size * 0.45`, `Width1 = size * 0.15`, `LightEmission = 0.85`, `Brightness = brightness * 3`
  - **`Solid Line`**: `Width0 = Width1 = size * 0.12`, `LightEmission = 0.2`, `Brightness = brightness * 2`
- Metadata (`anchor`, `beam`, `expiresAt = os.clock() + TracerLifetime`) disimpan di `AimSuite.GunVisuals.ActiveTracers` (tanpa menulis custom field ke `Instance` userdata) dan dibersihkan otomatis di `stepGunVisuals()` serta `clearGunVisuals()`.

---

## 3. Rendering 2D World-Projected Hit Markers (`spawnHitMarker` & `BlackoutRevivalVisualsUI`)

- Menggunakan `ScreenGui` terpisah **`BlackoutRevivalVisualsUI`** (`UIState.VisualsGui`, `IgnoreGuiInset = true`, `DisplayOrder = 998`) agar marker tetap tampil walau menu utama disembunyikan.
- Setiap hit membuat frame container `HitMarker` berukuran `MarkerSize × MarkerSize` dengan `4` lengan diagonal `X` (`MarkerBaseColorName` + `MarkerTipColorName`) dan `1` dot tengah (`MarkerDotColorName`).
- Di setiap `RenderStepped` (`AimSuite.stepGunVisuals`), posisi dunia 3D `worldPos` diproyeksikan ulang ke layar via `CurrentCamera:WorldToViewportPoint(worldPos)` dan opacity-nya memudar secara linear sampai `os.clock() >= expiresAt`.
- Pada `fullCleanup()`, seluruh tracer/marker dihapus lewat `AimSuite.clearGunVisuals()` dan `UIState.VisualsGui` dihancurkan.

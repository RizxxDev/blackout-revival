# Catatan Bug, Kesalahan & Pitfalls Teknis

> **WAJIB DIBACA** sebelum mengubah kode atau menambah fitur baru. Setiap poin di bawah adalah masalah nyata yang pernah terjadi di proyek ini beserta aturan pencegahannya agar kesalahan yang sama tidak terulang.

---

## 1. Batas `200` Variabel Lokal Lua 5.4 (`MAXVARS`)

- **Gejala**: Kompilasi `luac -p` gagal dengan pesan `too many local variables (limit is 200)` atau chunk utama hampir mentok (`199 locals`, `185 slots`).
- **Akar Masalah**: Menambahkan `local var` atau `local function` baru langsung di top-level chunk utama (`Blackour_revival.lua`) maupun menyusun seluruh elemen UI secara flat di satu scope membuat jumlah variabel lokal aktif melewati batas 200.
- **Solusi / Aturan Wajib**:
  1. Kelompokkan state dan helper baru ke dalam satu tabel namespace (contoh: `local AimSuite = { ... }` lalu `function AimSuite.namaHelper(...)`).
  2. Bungkus komponen UI di dalam `local function initMenuUIv3()` dengan sub-fungsi terpisah (`createNotifManager`, `createCardAPI`, `MenuUIv3:CreateWindow`) dan blok `do ... end` untuk variabel sementara (seperti pembuatan `fovGui`).
  3. Selalu cek ulang dengan `luac -p` setelah menambah variabel atau fungsi baru.
- **Referensi Kode**: `AimSuite` & `initMenuUIv3()` di [Blackour_revival.lua](../Blackour_revival.lua).

---

## 2. Penggunaan Syntax Luau-Only & `math.clamp`

- **Gejala**: `luac -p` mengalami syntax error atau test offline Lua 5.4 crash dengan `attempt to call a nil value (field 'clamp')`.
- **Akar Masalah**: Roblox Luau mendukung syntax yang **tidak ada** di Lua 5.4 standar (`+=`, `-=`, `*=`, `/=`, `..=`, `continue`, type annotation `x: number`, ekspresi inline `if cond then a else b`, dan `math.clamp`).
- **Solusi / Aturan Wajib**:
  - Gunakan `x = x + 1` bukan `x += 1`.
  - Gunakan helper `clampNum(val, lo, hi)` atau `AimSuite.clamp(val, lo, hi)` bukan `math.clamp`.
  - Gunakan struktur `if ... then ... else ... end` biasa atau pola `and/or` yang aman (hati-hati bila nilai truthy bisa `false`).
  - Catatan: file **raw module game** hasil decompile tetap berisi syntax Luau untuk referensi, tetapi **kode skrip kita** (`Blackour_revival.lua`, `verify_Blackour_revival.lua`) harus 100% dual-kompatibel Lua 5.4 + Luau.

---

## 3. Menulis Properti Kustom ke `Instance` Userdata Roblox

- **Gejala**: Lolos di mock test tabel Lua biasa, tetapi melempar error `<property> is not a valid member of Frame/TextButton` saat dijalankan di executor Roblox live.
- **Akar Masalah**: Di Roblox Engine, `Instance` adalah C-side userdata dengan metatable ketat, bukan plain Lua table, sehingga tidak bisa ditempeli key sembarangan (misal `card._meta = ...` atau `btn._conn = ...`).
- **Solusi / Aturan Wajib**: Simpan seluruh metadata UI (`meta`, `optButtons`, `optConns`, `namedCards`, `ConfigControls`, `OriginalPrompts`, dll.) di **tabel Lua terpisah** atau di dalam closure `createCardAPI`.

---

## 4. `GunStorage.Mods.Main` Dihancurkan Setelah `require`

- **Gejala**: Upaya mencari atau meng-hook `ReplicatedStorage.GunStorage.Mods.Main` setelah game selesai loading selalu mengembalikan `nil` atau gagal memperbarui senjata.
- **Akar Masalah**: Berdasarkan hasil inspeksi `ReplicatedFirst.GunHandler` (`line 9–10` di [gun-handler.lua](./game-modules/raw/gun-handler.lua)), client melakukan:
  ```lua
  local Main_m = require(Mods:WaitForChild("Main"))
  Mods.Main:Destroy()
  ```
  Module `Main` langsung dihancurkan tepat setelah di-require saat startup!
- **Solusi / Aturan Wajib**: Gunakan `ReplicatedStorage.GunStorage.Mods.BulletHandler` yang tetap ada di `ReplicatedStorage` selama sesi permainan sebagai titik hook Silent Aim (`BulletHandler.Fire`).

---

## 5. Mutasi Tabel `config` Asli di Hook `BulletHandler.Fire`

- **Gejala**: Mengaktifkan Silent Aim lalu mematikannya tetap meninggalkan `Gravity = 0` atau `TargetInformation` pada tembakan berikutnya atau merusak data senjata bersama.
- **Akar Masalah**: Tabel `config`, `config.Settings`, dan `config.Settings.Firing` yang dikirim ke `BulletHandler:Fire` sering berasal dari cache senjata yang dipakai berulang kali.
- **Solusi / Aturan Wajib**: Selalu lakukan **shallow-clone** berjenjang (`clonedConfig`, `clonedSettings`, `clonedFiring`) sebelum mengubah `Firing.Gravity = 0` atau menambahkan `TargetInformation`, lalu kirim `clonedConfig` ke `origFire(...)`. Jangan pernah memodifikasi argumen `config` aslinya.

---

## 6. Double-Hit pada Mode `Always Hit`

- **Gejala**: Saat `Always Hit` aktif, satu tembakan memicu server hit 2 kali (1 kali instan dari script + 1 kali lagi beberapa ms kemudian saat proyektil FastCast menyentuh target).
- **Akar Masalah**: `BulletHandler.Fire` tetap menjalankan proyektil FastCast visual; jika `clonedConfig.Events` masih menyimpan `OnHit`, fungsi `rayHit` di `BulletHandler` akan memanggil `Events.OnHit` lagi saat proyektil sampai.
- **Solusi / Aturan Wajib**: Ketika `AlwaysHit == true`:
  1. Panggil `config.Events.OnHit(targetPart, hitResult, userData, vel)` **tepat satu kali** secara langsung via `pcall`.
  2. Set `clonedConfig.Events = {}` sebelum meneruskan tracer visual ke `origFire(...)`.

---

## 7. Perbedaan Lokasi `GunCache` Antara Game Live dan Mock Test

- **Gejala**: Fitur `Straight Bullet (No Recoil/Spread)` bekerja di offline test (`PlayerGui.GunCache`) tetapi tidak menemukan modul senjata saat dimainkan di server live.
- **Akar Masalah**: Di module `GunStorage.Mods.Main` (`GetCachedGun`), cache modul senjata live disimpan di folder player storage (`LocalPlayer[Players:GetAttribute("PLAYER_STORAGE")].GunCache`), bukan di `PlayerGui.GunCache`.
- **Solusi / Aturan Wajib**: Baik `applyStraightBulletAll()` maupun `hookPlayerGuiCaches()` wajib memindai dan memasang listener pada **keduanya**: `LocalPlayer:FindFirstChild("PlayerGui")` dan `getPlayerStorage()` (`LocalPlayer:FindFirstChild(PLAYER_STORAGE)`).

---

## 8. Prompt Shadowing (`promptA or promptB`) Tanpa Cek `.Enabled`

- **Gejala**: Skrip mencoba berinteraksi dengan prompt yang sebenarnya sedang mati/terkunci dan melewatkan prompt aktif di model yang sama.
- **Akar Masalah**: `Instance` userdata di Lua **selalu truthy** walaupun `promptA.Enabled == false`. Ekspresi `promptA or promptB` tidak akan pernah fallback ke `promptB` jika `promptA` ada.
- **Solusi / Aturan Wajib**: Selalu periksa `if prompt and prompt.Parent and prompt.Enabled == true then ... end` sebelum memilih atau mengeksekusi `ProximityPrompt`.

---

## 9. Batas `Highlight` Roblox (`<= 25`) & Kebocoran Koneksi saat Rebuild UI

- **Gejala**: ESP berhenti merender objek baru ketika target ramai, atau masih meninggalkan handler aktif setelah `PlayerRemoving` / `fullCleanup()`.
- **Akar Masalah**:
  - Roblox membatasi maksimal sekitar `25–31` instansi `Highlight` aktif bersamaan di layar.
  - Dropdown dinamis (`Players` Whitelist) yang membuat ulang `TextButton` setiap kali `SetOptions` dipanggil bisa menumpuk koneksi `MouseEnter`/`MouseLeave`/`MouseButton1Click` pada tombol yang sudah dihancurkan bila tidak diputus terlebih dahulu.
- **Solusi / Aturan Wajib**:
  - Selalu sortir kandidat ESP berdasarkan jarak terdekat dan batasi `MAX_HIGHLIGHTS = 25`.
  - Daftarkan seluruh `:Connect(...)` lewat `trackConnection(conn)`, termasuk `Players.PlayerAdded`, `Players.PlayerRemoving`, dan `GetAttributeChangedSignal`.
  - Pada `AddDropdown:SetOptions`, putus semua koneksi tombol lama (`optConns`) sebelum `:Destroy()` tombol lama.

---

## 10. Larangan `UIGradient` & Drop Shadow pada `MenuUI_v3`

- **Gejala**: UI tidak sesuai dengan [design.md](../design.md) atau gagal di static audit Suite 1 (`Verify zero UIGradient`).
- **Akar Masalah**: Spesifikasi desain **Biru Laut Flat** secara eksplisit melarang `UIGradient` dan bayangan/drop shadow; kontras visual dicapai melalui perbedaan warna `Sidebar`, `Background`, `Card`, `Field`, dan garis `Stroke 1 px`.
- **Solusi / Aturan Wajib**: Jangan pernah membuat `Instance.new("UIGradient")`. Gunakan token di tabel `THEME`.

---

## 11. Jebakan Windows PowerShell 5.1 & `luac.out`

- **Gejala**: Perintah shell gagal karena syntax `&&` atau kutip ganda terhapus di `python -c`, atau muncul file sampah `luac.out` di root folder proyek.
- **Akar Masalah**:
  1. Lingkungan terminal proyek adalah **Windows PowerShell 5.1** (bukan bash dan bukan `pwsh` 7), sehingga `&&` / `||` tidak didukung.
  2. PowerShell 5.1 melepaskan tanda kutip ganda bagian dalam saat meneruskan argumen ke executable native seperti `python -c`.
  3. Menjalankan `luac -l script.lua` tanpa flag `-p` (parse-only) menyebabkan `luac` menulis bytecode output ke file default `luac.out`.
- **Solusi / Aturan Wajib**:
  - Gunakan pemisah `; if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }` sebagai pengganti `&&`.
  - Untuk script Python inline, selalu gunakan heredoc PowerShell: `@' ... '@ | python -`.
  - Selalu sertakan `-p` saat mengecek atau mendisassemble Lua: `luac -p` atau `luac -l -p`.

---

## 12. Atribut `Character:GetAttribute("UsingItem")` vs `_G.CharacterStates.UsingItem` & Restore `LocalScript`

- **Gejala**: Menghapus atribut `Character:GetAttribute("UsingItem")` untuk fitur `No Item Use Slowdown` membuat `_G.QuickUseConsume` di `Consumables` gagal mendeteksi selesainya animasi konsumsi item; atau membiarkan `MovementHandler`/`RagdollClient`/`FlashbangCore` tetap nonaktif setelah `fullCleanup()`.
- **Akar Masalah**:
  1. `StarterCharacterScripts.Consumables` (`lines 167–197`) menunggu `Character:GetAttribute("UsingItem")` untuk sinkronisasi quick-use, sementara pelambatan jalan (`WalkSpeed = 7`, `JumpPower = 0`) dikerjakan oleh `PlayerStatus` lewat **`_G.CharacterStates.UsingItem`**.
  2. Mock `makeInstance` di harness offline tidak selalu memiliki `:FindFirstChildWhichIsA("BasePart")`, melainkan `:FindFirstChildOfClass("Part")`/`MeshPart` dan iterasi `:GetChildren()`.
- **Solusi / Aturan Wajib**:
  - Untuk `No Item Use Slowdown`, reset **`_G.CharacterStates.UsingItem = false`** saja dan **jangan** ubah atribut `Character:GetAttribute("UsingItem")`.
  - Selalu simpan status asli `Enabled` setiap `LocalScript` game yang dimatikan (`MovementHandler`, `RagdollClient`, `FlashbangCore`) dan pulihkan di `AimSuite.restorePlayerFeatures()` pada `fullCleanup()`.
  - Gunakan `PrimaryPart` → `FindFirstChildOfClass` → loop `GetChildren()` `IsA("BasePart")` daripada `:FindFirstChildWhichIsA` agar kompatibel dengan mock offline.
- **Referensi Kode**: `AimSuite.stepPlayerRemovals`, `AimSuite.restorePlayerFeatures` di [Blackour_revival.lua](../Blackour_revival.lua) & [consumables.lua](./game-modules/raw/consumables.lua).

---

## Template Entri Bug Baru

Gunakan template ini saat mencatat bug atau kesalahan baru:

```markdown
## N. Judul Singkat Bug / Jebakan

- **Gejala**: ...
- **Akar Masalah**: ...
- **Solusi / Aturan Wajib**: ...
- **Referensi Kode**: ...
```

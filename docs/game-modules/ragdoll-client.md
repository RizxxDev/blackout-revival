# `RagdollClient` (`StarterCharacterScripts.RagdollClient`)

- **Lokasi Instance**: `StarterPlayer.StarterCharacterScripts.RagdollClient` (`LocalScript`, diklon ke setiap `Character`)
- **Arsip Mentah**: [`./raw/ragdoll-client.lua`](./raw/ragdoll-client.lua) (`401` baris)
- **Digunakan Untuk Fitur**: [Player Suite (`No Ragdoll`, `No Fall Damage`)](../features/player-helper-removals.md)

---

## 1. Remote & Payload

| Remote | Arah | Payload / Efek |
| :--- | :--- | :--- |
| `ReplicatedStorage.Events.Player.Ragdoll` | Server → Client (`OnClientEvent`) | Memanggil `ToggleRagdoll(enabled)`: mematikan `Humanoid.AutoRotate`, menyalakan state `Physics`, menyetel `InPhysics = true`, dan menempelkan `BodyForce(0, -300, 0)` ke `HumanoidRootPart`. |
| `ReplicatedStorage.Events.Player.Ragdoll` | Client → Server (`FireServer()`) | Dikirim saat jatuh sangat cepat (`AssemblyLinearVelocity.Y < -125`, atau `< -40` saat downed/ragdoll) atau setelah landing keras di `LandingPads`. |
| `ReplicatedStorage.Events.Player.Damage` | Client → Server (`FireServer(dmg, limbTable, isFall)`) | Dikirim saat transisi `Freefall → Landed` ketika `abs(AssemblyLinearVelocity.Y / 10) > 10` (kecepatan jatuh `< -100` stud/s) dengan tabel damage `["Right Leg"]` & `["Left Leg"]`, serta pada `CalculateLimbDamage()`. |
| `ReplicatedStorage.Events.Player.Negate` | Client → Server (`FireServer(otherPart)`) | Dikirim oleh `CalculateLimbDamage()` saat limb menyentuh part bertag `"FallNegate"` (`not Disabled`), menolkan `AssemblyLinearVelocity` & `AssemblyAngularVelocity`. |

---

## 2. Atribut & Instance Penting

- `Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)` saat init.
- `BodyForce` (`Force = Vector3.new(0, -300, 0)`) diparentkan ke `HumanoidRootPart` saat ragdoll aktif.
- `TorsoWeld` (`Weld` di `HumanoidRootPart`) & `_G.CharacterStates.Ragdolled`.
- `Character:SetAttribute("InPhysics", true/false)` & `Character:SetAttribute("CS", true/false)` (stamina/movement lock singkat saat fall damage).
- `Head.CanCollide = v1` diatur ulang di loop bawah script saat ragdoll.

---

## 3. Catatan Hook & Isolasi

- Karena `RagdollClient` adalah `LocalScript` (bukan `ModuleScript`) yang menangani **baik ragdoll maupun fall damage**:
  - **`No Ragdoll`**: Nonaktifkan `Character.RagdollClient` (`Enabled = false`), nonaktifkan `Enum.HumanoidStateType.Physics`, hapus `BodyForce` dari `HumanoidRootPart`, reset `InPhysics = false`, dan paksa `GettingUp` bila sempat masuk state `Physics`.
  - **`No Fall Damage` (terisolasi tanpa `No Ragdoll`)**: Clamp `HumanoidRootPart.AssemblyLinearVelocity.Y` ke `>= -95` selama `Freefall` (di atas ambang `-100` pada `RagdollClient`), picu `Events.Player.Negate:FireServer(part)` bila tersedia part bertag `"FallNegate"` aktif, dan bersihkan `Character:SetAttribute("CS", false)`. Bila aktif bersama `No Ragdoll`, `RagdollClient` dimatikan penuh.

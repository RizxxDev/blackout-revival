# `MovementHandler` (`StarterCharacterScripts.MovementHandler`)

- **Lokasi Instance**: `StarterPlayer.StarterCharacterScripts.MovementHandler` (`LocalScript`, diklon ke `Character`)
- **Arsip Mentah**: [`./raw/movement-handler.lua`](./raw/movement-handler.lua) (`22` baris)
- **Digunakan Untuk Fitur**: [Player Suite (`Better Movement`)](../features/player-helper-removals.md)

---

## 1. Mekanisme Asli Game

Script menempelkan handler pada `RunService.RenderStepped`:
```lua
v1 = v1:Lerp(Humanoid.MoveDirection, 9 * deltaTime)
local v3 = v1.Unit * TweenService:GetValue(
    v1.Magnitude,
    Enum.EasingStyle.Quad,
    Enum.EasingDirection.In
)
if v3 == v3 and v3.Magnitude > 0 then
    Humanoid:Move(v3)
end
```
Efek ini sengaja menciptakan **inertia / momentum berat** saat pemain mulai berjalan, berhenti, atau berganti arah strafe.

---

## 2. Catatan Hook & Keamanan

- **`Better Movement`**: Cukup menonaktifkan `Character:FindFirstChild("MovementHandler")` (`Enabled = false` / `Disabled = true`). Gerakan karakter kembali ke respon instan Roblox standar tanpa mengubah `WalkSpeed` server.
- Saat fitur dimatikan atau pada `fullCleanup()`, status `Enabled` asli harus dikembalikan (`true`), dan diterapkan ulang saat `CharacterAdded`.

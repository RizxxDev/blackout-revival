-- Script Path: game:GetService("StarterPlayer").StarterCharacterScripts.MovementHandler

local Humanoid = script.Parent:WaitForChild("Humanoid")
local v1 = Vector3.new(0, 0, 0)
local TweenService = game:GetService("TweenService")
game:GetService("RunService").RenderStepped:Connect(function(deltaTime: number) -- line: 7
    -- upvalues:
    --  [1] Humanoid (copy)
    --  [2] v1 (ref)
    --  [3] TweenService (copy)

    v1 = v1:Lerp(Humanoid.MoveDirection, 9 * deltaTime)
    local v3 = v1.Unit * TweenService:GetValue(
        v1.Magnitude,
        Enum.EasingStyle.Quad,
        Enum.EasingDirection.In
    )

    if v3 == v3 and v3.Magnitude > 0 then
        Humanoid:Move(v3)
    end
end)

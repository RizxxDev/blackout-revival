game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer = game:GetService("Players").LocalPlayer
LocalPlayer:GetMouse()
local Mods = ReplicatedStorage:WaitForChild("GunStorage"):WaitForChild("Mods")
local InputHandler_m = require(ReplicatedStorage:WaitForChild("Mods"):WaitForChild("InputHandler"))
local Main_m = require(Mods:WaitForChild("Main"))
Mods.Main:Destroy()

repeat
    task.wait(0.1)
until _G.Settings

local function Equipped(arg1) -- line: 27
    -- upvalues:
    --  [1] Main_m (copy)
    --  [2] LocalPlayer (copy)

    if arg1:GetAttribute("Tool") and arg1:FindFirstChild("GunStatus") then
        Main_m.Equip(arg1)
        local Parent = arg1.Parent

        for _ = 1, 10 do
            if
                Main_m.Equipped
                or arg1.Parent ~= Parent
                or LocalPlayer.Character ~= Parent
                or Main_m.LastRefusal == "BuildFailed"
            then
                break
            end

            task.wait(0.5)

            if arg1.Parent == Parent then
                Main_m.Equip(arg1)
            end
        end
    end
end

local function Unequipped(arg2) -- line: 41
    -- upvalues:
    --  [1] Main_m (copy)

    if Main_m.Equipped and Main_m.Tool ~= arg2 then
        return
    end

    if arg2:GetAttribute("Tool") and arg2:FindFirstChild("GunStatus") then
        Main_m.Unequip()
    end
end

InputHandler_m.RegisterKeybind(
    nil,
    "Gun_reload",
    { "Reload" },
    false,
    { "Began" },
    function() -- line: 52
        -- upvalues:
        --  [1] Main_m (copy)

        Main_m.ReloadPressed()
    end
)
InputHandler_m.RegisterKeybind(
    nil,
    "Gun_inspect",
    { "Inspect" },
    false,
    { "Began" },
    function() -- line: 53
        -- upvalues:
        --  [1] Main_m (copy)

        Main_m.Inspect(true)
    end
)
InputHandler_m.RegisterKeybind(
    nil,
    "Gun_switch_sight",
    { "Switch_sight" },
    false,
    { "Began" },
    function() -- line: 54
        -- upvalues:
        --  [1] Main_m (copy)

        Main_m.ChangeSight()
    end
)
InputHandler_m.RegisterKeybind(
    nil,
    "Gun_change_alt_firing_mode",
    { "Change_alt_firing_mode" },
    false,
    { "Began" },
    function() -- line: 55
        -- upvalues:
        --  [1] Main_m (copy)

        Main_m.ChangeProjectileMode()
    end
)
InputHandler_m.RegisterKeybind(
    nil,
    "Gun_change_firing_mode",
    { "Change_firing_mode" },
    false,
    { "Began" },
    function() -- line: 56
        -- upvalues:
        --  [1] Main_m (copy)

        Main_m.ChangeMode()
    end
)
InputHandler_m.RegisterKeybind(
    nil,
    "Gun_fire_start",
    { "M1" },
    false,
    { "Began" },
    function() -- line: 58
        -- upvalues:
        --  [1] Main_m (copy)

        Main_m.Fire(true)
    end
)
InputHandler_m.RegisterKeybind(
    nil,
    "Gun_fire_stop",
    { "M1" },
    true,
    { "Ended" },
    function() -- line: 59
        -- upvalues:
        --  [1] Main_m (copy)

        Main_m.Fire(false)
    end
)
InputHandler_m.RegisterKeybind(
    nil,
    "Gun_fire_state",
    { "M1" },
    true,
    { "Began" },
    function() -- line: 61
        -- upvalues:
        --  [1] Main_m (copy)

        if Main_m.Reloading or Main_m.SelectingProjectileType then
            Main_m.Fire(true)
        end
    end
)
InputHandler_m.RegisterKeybind(
    nil,
    "Gun_aim_stop",
    { "M2", "Aim" },
    true,
    { "Ended" },
    function() -- line: 63
        -- upvalues:
        --  [1] Main_m (copy)

        if not _G.ToggleAim then
            Main_m.Aim(false, false)
        end
    end
)
InputHandler_m.RegisterKeybind(
    nil,
    "Gun_aim_start",
    { "M2", "Aim" },
    false,
    { "Began" },
    function() -- line: 64
        -- upvalues:
        --  [1] Main_m (copy)

        local ToggleAim = _G.ToggleAim

        if ToggleAim and not Main_m.Equipped and not Main_m.HoldingAim then
            return
        end

        local v3 = not ToggleAim or not Main_m.HoldingAim
        Main_m.Aim(v3, v3)
    end
)
local t_20 = {}

local function CharacterAdded(arg3) -- line: 83
    -- upvalues:
    --  [1] t_20 (copy)
    --  [2] Main_m (copy)
    --  [3] Equipped (copy)
    --  [4] Unequipped (copy)

    if not arg3 then
        return
    end

    for _, val in pairs(t_20) do
        val:Disconnect()
    end

    table.clear(t_20)

    if Main_m.Equipped then
        pcall(Main_m.Unequip)
    end

    table.insert(t_20, arg3.ChildAdded:Connect(Equipped))
    table.insert(t_20, arg3.ChildRemoved:Connect(Unequipped))
    arg3.ChildRemoved:Connect(Unequipped)

    for _, child in arg3:GetChildren() do
        task.spawn(Equipped, child)
    end
end

LocalPlayer.CharacterAdded:Connect(CharacterAdded)
CharacterAdded(LocalPlayer.Character)
RunService.RenderStepped:Connect(Main_m.RenderSteppedUpdate)
RunService.Stepped:Connect(Main_m.SteppedUpdate)

-- Script Path: game:GetService("Players").TheGamerHI3.PlayerScripts.RbxCharacterSounds.Footsteps

local t = {}

for _, child in pairs(game:GetService("SoundService"):WaitForChild("Footsteps"):GetChildren()) do
    t[child.Name] = {}

    for key_1, val in pairs(child:GetChildren()) do
        t[child.Name][key_1] = val
    end
end

return t

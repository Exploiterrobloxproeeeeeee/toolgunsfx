local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ItemsFolder = Workspace:WaitForChild("Items")

-- Configuration Table
local SoundConfig = {
    Shoot = {Path = "Parts.Barrel.Shoot", Id = "rbxassetid://7449454513", Speed = 1, Volume = 0.345}
}

local processedItems = {}

-- This function "locks" the properties so they can't be changed by other scripts
local function enforceSound(sound, config)
    local function apply()
        if sound.SoundId ~= config.Id then sound.SoundId = config.Id end
        if sound.PlaybackSpeed ~= config.Speed then sound.PlaybackSpeed = config.Speed end
        if sound.Volume ~= config.Volume then sound.Volume = config.Volume end
    end

    -- Connect to property changes to force them back
    sound:GetPropertyChangedSignal("SoundId"):Connect(apply)
    sound:GetPropertyChangedSignal("PlaybackSpeed"):Connect(apply)
    sound:GetPropertyChangedSignal("Volume"):Connect(apply)

    -- Run once immediately
    apply()
end

local function setupSound(item, config)
    local current = item
    local segments = string.split(config.Path, ".")
    
    -- Navigate the path
    for _, name in ipairs(segments) do
        current = current:FindFirstChild(name)
        if not current then return end
    end
    
    if current:IsA("Sound") then
        enforceSound(current, config)
    end
end

-- Monitor the Items folder
RunService.Heartbeat:Connect(function()
    for _, item in pairs(ItemsFolder:GetChildren()) do
        -- Works for any model named "MP5"
        if item.Name == "Welder" and not processedItems[item] then
            for _, config in pairs(SoundConfig) do
                setupSound(item, config)
            end
            processedItems[item] = true
            
            -- If the gun system clones new parts/sounds into the gun later, 
            -- this listener ensures they get caught too.
            item.DescendantAdded:Connect(function()
                for _, config in pairs(SoundConfig) do
                    setupSound(item, config)
                end
            end)
        end
    end
    
    -- Cleanup
    for item in pairs(processedItems) do
        if not item or not item.Parent then
            processedItems[item] = nil
        end
    end
end)

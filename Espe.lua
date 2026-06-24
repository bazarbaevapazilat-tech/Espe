-- ==========================================================
-- 🚔 NAGI-HUB: CCVS3 POLICE WARNING & ADVANCED AIM
-- ==========================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LP = Players.LocalPlayer
local Mouse = LP:GetMouse()

-- Настройки
getgenv().Settings = {
    ESP = true,
    AimLock = false,
    FOV = 150, -- Уменьшенная дистанция аима
    VisibilityCheck = true
}

-- Проверка видимости (через стены)
local function isVisible(part)
    local ray = Ray.new(Camera.CFrame.Position, (part.Position - Camera.CFrame.Position).Unit * 500)
    local hit, pos = workspace:FindPartOnRayWithIgnoreList(ray, {LP.Character, Camera})
    return hit and hit:IsDescendantOf(part.Parent)
end

-- Проверка на полицию
local function isPolice(player)
    -- Проверка имени, формы или принадлежности к команде полиции
    if player.Team and player.Team.Name == "Police" then return true end
    if player.Character and (player.Character:FindFirstChild("PoliceUniform") or player.Character:FindFirstChild("Badge")) then return true end
    return false
end

-- ESP с никами и дистанцией
local function createESP(p)
    local text = Drawing.new("Text"); text.Size = 14; text.Center = true
    RunService.RenderStepped:Connect(function()
        if not getgenv().Settings.ESP or not p.Character or not p.Character:FindFirstChild("Head") then 
            text.Visible = false return 
        end
        local pos, on = Camera:WorldToViewportPoint(p.Character.Head.Position)
        local dist = (Camera.CFrame.Position - p.Character.Head.Position).Magnitude
        if on then
            text.Position = Vector2.new(pos.X, pos.Y - 20)
            text.Text = p.Name .. " [" .. math.floor(dist) .. "m]" .. (isPolice(p) and " 🚔" or "")
            text.Color = isPolice(p) and Color3.new(1, 0, 0) or Color3.new(1, 1, 1)
            text.Visible = true
        else text.Visible = false end
    end)
end

-- AimLock с VisibilityCheck
RunService.RenderStepped:Connect(function()
    if getgenv().Settings.AimLock then
        local closest, minDist = nil, getgenv().Settings.FOV
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                local pos, on = Camera:WorldToViewportPoint(p.Character.HumanoidRootPart.Position)
                local dist = (Vector2.new(pos.X, pos.Y) - Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)).Magnitude
                if on and dist < minDist then
                    if getgenv().Settings.VisibilityCheck and not isVisible(p.Character.HumanoidRootPart) then continue end
                    closest = p.Character.HumanoidRootPart; minDist = dist
                end
            end
        end
        if closest then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, closest.Position)
        end
    end
end)

-- Уведомление о полиции
RunService.RenderStepped:Connect(function()
    for _, p in pairs(Players:GetPlayers()) do
        if isPolice(p) and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local dist = (p.Character.HumanoidRootPart.Position - LP.Character.HumanoidRootPart.Position).Magnitude
            if dist < 100 then
                -- Здесь можно добавить уведомление на экран или звук
                warn("POLICE WARNING: " .. p.Name .. " is nearby!")
            end
        end
    end
end)

-- Инициализация
for _, p in pairs(Players:GetPlayers()) do if p ~= LP then createESP(p) end end
Players.PlayerAdded:Connect(createESP)

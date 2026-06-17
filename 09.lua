-- [[ PLINTUS VISUALS ULTRA MOBILE ]] --
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- НАСТРОЙКИ СКОРОСТИ И ПРЫЖКА
local WalkSpeedValue = 45       -- Скорость бега (стандарт 16)
local JumpPowerValue = 35       -- Высота прыжка (стандарт 50, уменьшено по вашей просьбе!)
local ActiveColor = Color3.fromRGB(0, 255, 204)  -- Бирюзовый неон
local NonActiveColor = Color3.fromRGB(255, 0, 85) -- Розовый неон

_G.PlintusActive = false

-- Создание мобильной кнопки на экране
local ScreenGui = Instance.new("ScreenGui")
local ToggleButton = Instance.new("TextButton")
local UICorner = Instance.new("UICorner")
local UIStroke = Instance.new("UIStroke")

ScreenGui.Name = "PlintusUltraUI"
ScreenGui.Parent = game:GetService("CoreGui") or LocalPlayer:WaitForChild("PlayerGui")
ScreenGui.ResetOnSpawn = false

ToggleButton.Name = "ToggleButton"
ToggleButton.Parent = ScreenGui
ToggleButton.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
ToggleButton.Position = UDim2.new(0.05, 0, 0.4, 0)
ToggleButton.Size = UDim2.new(0, 100, 0, 45)
ToggleButton.Font = Enum.Font.GothamBold
ToggleButton.Text = "PLINTUS"
ToggleButton.TextColor3 = NonActiveColor
ToggleButton.TextSize = 14.0
ToggleButton.Active = true
ToggleButton.Draggable = true

UICorner.CornerRadius = UDim.new(0, 12)
UICorner.Parent = ToggleButton

UIStroke.Thickness = 2.5
UIStroke.Color = NonActiveColor
UIStroke.Parent = ToggleButton

-- Хранилище для линий и старого неба
local Tracers = {}
local OldLighting = {
    TimeOfDay = Lighting.TimeOfDay,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    FogEnd = Lighting.FogEnd
}

-- 1. СКОРОСТЬ, ПРЫЖОК, КРУТИЛКА И БАНИХОП
RunService.RenderStepped:Connect(function()
    if _G.PlintusActive and LocalPlayer.Character then
        local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local hum = LocalPlayer.Character:FindFirstChild("Humanoid")
        
        if hum then
            hum.WalkSpeed = WalkSpeedValue
            hum.JumpPower = JumpPowerValue
            -- Банихоп
            if hum.MoveDirection.Magnitude > 0 and hum.FloorMaterial ~= Enum.Material.Air then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end
        -- Крутилка
        if hrp then
            hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(45), 0)
        end
    end
end)

-- 2. КРУГЛЯШКИ ПОД НОГАМИ (Jump Circles)
local function setupJumpCircles(char)
    local hum = char:WaitForChild("Humanoid")
    hum.Jumping:Connect(function()
        if not _G.PlintusActive then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then
            local circle = Instance.new("Part")
            circle.Size = Vector3.new(0.2, 0.05, 0.2)
            circle.Shape = Enum.PartType.Cylinder
            circle.Orientation = Vector3.new(0, 0, 90)
            circle.Color = ActiveColor
            circle.Material = Enum.Material.Neon
            circle.Anchored = true
            circle.CanCollide = false
            circle.Position = hrp.Position - Vector3.new(0, 2.8, 0)
            circle.Parent = workspace
            
            local tween = TweenService:Create(circle, TweenInfo.new(0.35), {
                Size = Vector3.new(0.05, 5, 5), -- Уменьшили радиус под прыжок
                Transparency = 1
            })
            tween:Play()
            tween.Completed:Connect(function() circle:Destroy() end)
        end
    end)
end
if LocalPlayer.Character then setupJumpCircles(LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(setupJumpCircles)

-- 3. ЛИНИИ К ИГРОКАМ (Tracers)
local function createTracer(plr)
    if plr == LocalPlayer then return end
    local line = Drawing.new("Line")
    line.Visible = false
    line.Color = ActiveColor
    line.Thickness = 1.5
    line.Transparency = 0.8
    Tracers[plr] = line

    local connection
    connection = RunService.RenderStepped:Connect(function()
        if _G.PlintusActive and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = plr.Character.HumanoidRootPart
            local vector, onScreen = Camera:WorldToViewportPoint(hrp.Position)
            
            if onScreen then
                line.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2) -- Центр экрана
                line.To = Vector2.new(vector.X, vector.Y)
                line.Visible = true
            else
                line.Visible = false
            end
        else
            line.Visible = false
        end
    end)
    
    plr.AncestryChanged:Connect(function()
        if not plr:IsDescendantOf(Players) then
            line:Remove()
            Tracers[plr] = nil
            connection:Disconnect()
        end
    end)
end

-- 4. КАСТОМНОЕ КОСМИЧЕСКОЕ НЕБО
local function setCustomSky(enable)
    if enable then
        Lighting.TimeOfDay = "00:00:00" -- Полночь
        Lighting.OutdoorAmbient = Color3.fromRGB(30, 30, 45) -- Фиолетовый оттенок
        Lighting.FogColor = Color3.fromRGB(10, 10, 20)
        Lighting.FogEnd = 300
    else
        Lighting.TimeOfDay = OldLighting.TimeOfDay
        Lighting.OutdoorAmbient = OldLighting.OutdoorAmbient
        Lighting.FogEnd = OldLighting.FogEnd
    end
end

-- ТРЕЙЛЫ И BOX ESP
local currentTrail = nil
local function applyTrail(char)
    if currentTrail then currentTrail:Destroy() end
    if not _G.PlintusActive then return end
    local hrp = char:WaitForChild("HumanoidRootPart")
    local a0 = Instance.new("Attachment", hrp) a0.Position = Vector3.new(0, 1, 0)
    local a1 = Instance.new("Attachment", hrp) a1.Position = Vector3.new(0, -1, 0)
    local trail = Instance.new("Trail", hrp)
    trail.Attachment0 = a0 trail.Attachment1 = a1
    trail.Color = ColorSequence.new(ActiveColor, NonActiveColor)
    trail.Lifetime = 0.3
    trail.WidthScale = NumberSequence.new(0.8, 0)
    currentTrail = trail
end

local function createESP(plr)
    if plr == LocalPlayer then return end
    local function drawESP()
        if not _G.PlintusActive then return end
        local char = plr.Character
        if char and char:FindFirstChild("HumanoidRootPart") and not char:FindFirstChild("PlintusESP") then
            local box = Instance.new("BoxHandleAdornment")
            box.Name = "PlintusESP"
            box.Size = Vector3.new(4, 6, 4)
            box.Color3 = NonActiveColor
            box.AlwaysOnTop = true
            box.ZIndex = 5
            box.Transparency = 0.7
            box.Adornee = char.HumanoidRootPart
            box.Parent = char
        end
    end
    plr.CharacterAdded:Connect(function() task.wait(0.3); drawESP() end)
    drawESP()
end

-- ВЫКЛЮЧЕНИЕ ВСЕХ ФУНКЦИЙ
local function disableAll()
    setCustomSky(false)
    for _, line in pairs(Tracers) do line.Visible = false end
    for _, plr in pairs(Players:GetPlayers()) do
        if plr.Character and plr.Character:FindFirstChild("PlintusESP") then plr.Character.PlintusESP:Destroy() end
        if plr.Character and plr.Character:FindFirstChild("Humanoid") then
            plr.Character.Humanoid.WalkSpeed = 16
            plr.Character.Humanoid.JumpPower = 50
        end
    end
    if currentTrail then currentTrail:Destroy() end
end

-- КНОПКА ВКЛ/ВЫКЛ
ToggleButton.MouseButton1Click:Connect(function()
    _G.PlintusActive = not _G.PlintusActive
    if _G.PlintusActive then
        ToggleButton.Text = "ON"
        ToggleButton.TextColor3 = ActiveColor
        UIStroke.Color = ActiveColor
        setCustomSky(true)
        if LocalPlayer.Character then applyTrail(LocalPlayer.Character) end
        for _, p in pairs(Players:GetPlayers()) do createESP(p) end
    else
        ToggleButton.Text = "OFF"
        ToggleButton.TextColor3 = NonActiveColor
        UIStroke.Color = NonActiveColor
        disableAll()
    end
end)

-- Инициализация линий для тех кто уже на сервере
for _, p in pairs(Players:GetPlayers()) do createTracer(p) end
Players.PlayerAdded:Connect(function(p) createTracer(p); if _G.PlintusActive then createESP(p) end end)

print("🚀 Скрипт ПЛИНТУС ULTRA MOBILE успешно запущен!")

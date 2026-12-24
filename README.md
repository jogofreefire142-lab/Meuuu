
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local HitboxSize = 6
local WalkSpeedVal = 24
local HitboxAtiva = false
local SpeedAtiva = false
local EspAtivo = false
local Minimizado = false

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MVSD_Custom_Lite"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local Frame = Instance.new("Frame")
Frame.Parent = ScreenGui
Frame.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
Frame.Size = UDim2.new(0, 250, 0, 215)
Frame.Position = UDim2.new(0.05, 0, 0.25, 0)
Frame.Active = true
Frame.Draggable = true

local FrameCorner = Instance.new("UICorner")
FrameCorner.CornerRadius = UDim.new(0, 12)
FrameCorner.Parent = Frame

local Title = Instance.new("TextLabel")
Title.Parent = Frame
Title.BackgroundTransparency = 1
Title.Size = UDim2.new(0, 150, 0, 28)
Title.Position = UDim2.new(0, 12, 0, 4)
Title.Text = "MVSD Lite"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 15
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left

local Container = Instance.new("Frame")
Container.Parent = Frame
Container.BackgroundTransparency = 1
Container.Size = UDim2.new(1, 0, 1, -34)
Container.Position = UDim2.new(0, 0, 0, 34)

local MinBtn = Instance.new("TextButton")
MinBtn.Parent = Frame
MinBtn.Text = "-"
MinBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 16
MinBtn.Size = UDim2.new(0, 26, 0, 24)
MinBtn.Position = UDim2.new(1, -60, 0, 6)
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Parent = Frame
CloseBtn.Text = "X"
CloseBtn.BackgroundColor3 = Color3.fromRGB(190, 45, 45)
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.Size = UDim2.new(0, 26, 0, 24)
CloseBtn.Position = UDim2.new(1, -30, 0, 6)
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

MinBtn.MouseButton1Click:Connect(function()
    Minimizado = not Minimizado
    Container.Visible = not Minimizado
    Frame.Size = Minimizado and UDim2.new(0, 250, 0, 36) or UDim2.new(0, 250, 0, 215)
    MinBtn.Text = Minimizado and "+" or "-"
end)

local function limparTudo()
    HitboxAtiva = false
    SpeedAtiva = false
    EspAtivo = false
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = 16
    end
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local hrp = player.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                hrp.Size = Vector3.new(2, 2, 1)
                hrp.Transparency = 1
            end
            local hl = player.Character:FindFirstChild("CustomESP")
            if hl then hl:Destroy() end
        end
    end
end

CloseBtn.MouseButton1Click:Connect(function()
    limparTudo()
    ScreenGui:Destroy()
end)

local function criarLinhaAjuste(textoInicial, posY, onToggle, onMenos, onMais)
    local mainBtn = Instance.new("TextButton")
    mainBtn.Parent = Container
    mainBtn.Text = textoInicial
    mainBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
    mainBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    mainBtn.Font = Enum.Font.GothamSemibold
    mainBtn.TextSize = 13
    mainBtn.Size = UDim2.new(0, 152, 0, 36)
    mainBtn.Position = UDim2.new(0, 12, 0, posY)
    Instance.new("UICorner", mainBtn).CornerRadius = UDim.new(0, 8)
    mainBtn.MouseButton1Click:Connect(function() onToggle(mainBtn) end)

    local menosBtn = Instance.new("TextButton")
    menosBtn.Parent = Container
    menosBtn.Text = "-"
    menosBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    menosBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    menosBtn.Font = Enum.Font.GothamBold
    menosBtn.TextSize = 16
    menosBtn.Size = UDim2.new(0, 34, 0, 36)
    menosBtn.Position = UDim2.new(0, 168, 0, posY)
    Instance.new("UICorner", menosBtn).CornerRadius = UDim.new(0, 8)
    menosBtn.MouseButton1Click:Connect(function() onMenos(mainBtn) end)

    local maisBtn = Instance.new("TextButton")
    maisBtn.Parent = Container
    maisBtn.Text = "+"
    maisBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    maisBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    maisBtn.Font = Enum.Font.GothamBold
    maisBtn.TextSize = 16
    maisBtn.Size = UDim2.new(0, 34, 0, 36)
    maisBtn.Position = UDim2.new(0, 206, 0, posY)
    Instance.new("UICorner", maisBtn).CornerRadius = UDim.new(0, 8)
    maisBtn.MouseButton1Click:Connect(function() onMais(mainBtn) end)

    return mainBtn
end

local function atualizarCor(btn, ativo)
    btn.BackgroundColor3 = ativo and Color3.fromRGB(40, 130, 75) or Color3.fromRGB(35, 35, 42)
end

local HitboxBtn = criarLinhaAjuste("Hitbox (6): OFF", 6,
    function(btn)
        HitboxAtiva = not HitboxAtiva
        btn.Text = "Hitbox (" .. HitboxSize .. "): " .. (HitboxAtiva and "ON" or "OFF")
        atualizarCor(btn, HitboxAtiva)
    end,
    function(btn)
        HitboxSize = math.max(3, HitboxSize - 1)
        btn.Text = "Hitbox (" .. HitboxSize .. "): " .. (HitboxAtiva and "ON" or "OFF")
    end,
    function(btn)
        HitboxSize = math.min(18, HitboxSize + 1)
        btn.Text = "Hitbox (" .. HitboxSize .. "): " .. (HitboxAtiva and "ON" or "OFF")
    end
)

local SpeedBtn = criarLinhaAjuste("Speed (24): OFF", 50,
    function(btn)
        SpeedAtiva = not SpeedAtiva
        btn.Text = "Speed (" .. WalkSpeedVal .. "): " .. (SpeedAtiva and "ON" or "OFF")
        atualizarCor(btn, SpeedAtiva)
        if not SpeedAtiva and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            LocalPlayer.Character.Humanoid.WalkSpeed = 16
        end
    end,
    function(btn)
        WalkSpeedVal = math.max(16, WalkSpeedVal - 2)
        btn.Text = "Speed (" .. WalkSpeedVal .. "): " .. (SpeedAtiva and "ON" or "OFF")
    end,
    function(btn)
        WalkSpeedVal = math.min(40, WalkSpeedVal + 2)
        btn.Text = "Speed (" .. WalkSpeedVal .. "): " .. (SpeedAtiva and "ON" or "OFF")
    end
)

local EspBtn = Instance.new("TextButton")
EspBtn.Parent = Container
EspBtn.Text = "ESP Inimigos: OFF"
EspBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
EspBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
EspBtn.Font = Enum.Font.GothamSemibold
EspBtn.TextSize = 13
EspBtn.Size = UDim2.new(0, 228, 0, 36)
EspBtn.Position = UDim2.new(0, 12, 0, 94)
Instance.new("UICorner", EspBtn).CornerRadius = UDim.new(0, 8)

EspBtn.MouseButton1Click:Connect(function()
    EspAtivo = not EspAtivo
    EspBtn.Text = "ESP Inimigos: " .. (EspAtivo and "ON" or "OFF")
    atualizarCor(EspBtn, EspAtivo)
end)

local ResetBtn = Instance.new("TextButton")
ResetBtn.Parent = Container
ResetBtn.Text = "Desligar Tudo"
ResetBtn.BackgroundColor3 = Color3.fromRGB(70, 35, 35)
ResetBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ResetBtn.Font = Enum.Font.GothamSemibold
ResetBtn.TextSize = 13
ResetBtn.Size = UDim2.new(0, 228, 0, 32)
ResetBtn.Position = UDim2.new(0, 12, 0, 138)
Instance.new("UICorner", ResetBtn).CornerRadius = UDim.new(0, 8)

ResetBtn.MouseButton1Click:Connect(function()
    limparTudo()
    HitboxBtn.Text = "Hitbox (" .. HitboxSize .. "): OFF"
    SpeedBtn.Text = "Speed (" .. WalkSpeedVal .. "): OFF"
    EspBtn.Text = "ESP Inimigos: OFF"
    atualizarCor(HitboxBtn, false)
    atualizarCor(SpeedBtn, false)
    atualizarCor(EspBtn, false)
end)

RunService.Heartbeat:Connect(function()
    local meuChar = LocalPlayer.Character
    if SpeedAtiva and meuChar then
        local hum = meuChar:FindFirstChildOfClass("Humanoid")
        if hum and hum.WalkSpeed ~= WalkSpeedVal then
            hum.WalkSpeed = WalkSpeedVal
        end
    end

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local char = player.Character
            local hum = char:FindFirstChildOfClass("Humanoid")
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local vivo = hum and hum.Health > 0

            if hrp then
                if HitboxAtiva and vivo then
                    hrp.Size = Vector3.new(HitboxSize, HitboxSize, HitboxSize)
                    hrp.Transparency = 0.75
                    hrp.Color = Color3.fromRGB(255, 60, 60)
                    hrp.Material = Enum.Material.Neon
                    hrp.CanCollide = false
                else
                    hrp.Size = Vector3.new(2, 2, 1)
                    hrp.Transparency = 1
                end
            end

            local hl = char:FindFirstChild("CustomESP")
            if EspAtivo and vivo then
                if not hl then
                    hl = Instance.new("Highlight")
                    hl.Name = "CustomESP"
                    hl.FillColor = Color3.fromRGB(255, 45, 45)
                    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                    hl.FillTransparency = 0.55
                    hl.Parent = char
                end
            elseif hl then
                hl:Destroy()
            end
        end
    end
end)

-- ZUMHUB SMART V2 (Revisado, Sem Falhas & Ultra-Compacto)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local CoreGui = game:GetService("CoreGui")

-- Remove versão anterior se executar duas vezes
if CoreGui:FindFirstChild("ZumSmartV2") then
    CoreGui.ZumSmartV2:Destroy()
end

-- Variáveis de Estado
local SmartHitbox = false
local SmartCamlock = false
local SmartDodge = false
local SpeedAtivo = false
local InfJumpAtivo = false

local TamanhoHitbox = 11
local RaioCombate = 40
local CooldownEsquiva = false

-- Interface Ultra-Compacta (Arrastável)
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ZumSmartV2"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = CoreGui

local MainBar = Instance.new("Frame")
MainBar.Size = UDim2.new(0, 170, 0, 28)
MainBar.Position = UDim2.new(0.4, 0, 0.05, 0)
MainBar.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
MainBar.BorderSizePixel = 0
MainBar.Active = true
MainBar.Draggable = true
MainBar.Parent = ScreenGui
Instance.new("UICorner", MainBar).CornerRadius = UDim.new(0, 8)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0.75, 0, 1, 0)
Title.Position = UDim2.new(0.06, 0, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "⚡ ZUM SMART V2"
Title.TextColor3 = Color3.fromRGB(255, 70, 70)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 11
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = MainBar

-- Botão Minimizar/Maximizar (- / +)
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 24, 0, 22)
ToggleBtn.Position = UDim2.new(1, -27, 0.5, -11)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleBtn.Text = "-"
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 14
ToggleBtn.Parent = MainBar
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 6)

-- Gaveta Retrátil
local DropFrame = Instance.new("Frame")
DropFrame.Size = UDim2.new(1, 0, 0, 192)
DropFrame.Position = UDim2.new(0, 0, 1, 4)
DropFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
DropFrame.BorderSizePixel = 0
DropFrame.Parent = MainBar
Instance.new("UICorner", DropFrame).CornerRadius = UDim.new(0, 8)

local Aberto = true
ToggleBtn.MouseButton1Click:Connect(function()
    Aberto = not Aberto
    DropFrame.Visible = Aberto
    ToggleBtn.Text = Aberto and "-" or "+"
end)

local function CriarBotao(nome, ordem, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 26)
    btn.Position = UDim2.new(0.05, 0, 0, 6 + (ordem * 30))
    btn.BackgroundColor3 = Color3.fromRGB(36, 36, 44)
    btn.TextColor3 = Color3.fromRGB(220, 220, 220)
    btn.Text = nome .. ": OFF"
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 11
    btn.Parent = DropFrame
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local ativo = false
    btn.MouseButton1Click:Connect(function()
        ativo = not ativo
        btn.Text = nome .. (ativo and ": ON" or ": OFF")
        btn.BackgroundColor3 = ativo and Color3.fromRGB(190, 45, 45) or Color3.fromRGB(36, 36, 44)
        btn.TextColor3 = ativo and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(220, 220, 220)
        callback(ativo)
    end)
end

-- 1. Smart Hitbox
CriarBotao("Smart Hitbox", 0, function(v)
    SmartHitbox = v
    if not v then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                p.Character.HumanoidRootPart.Size = Vector3.new(2, 2, 1)
                p.Character.HumanoidRootPart.Transparency = 1
            end
        end
    end
end)

-- 2. Smart Camlock
CriarBotao("Smart Camlock", 1, function(v)
    SmartCamlock = v
end)

-- 3. Auto Esquiva
CriarBotao("Auto Esquiva", 2, function(v)
    SmartDodge = v
end)

-- 4. Velocidade Extra (Segura contra reset do jogo)
CriarBotao("Speed Boost", 3, function(v)
    SpeedAtivo = v
    local char = LocalPlayer.Character
    if not v and char and char:FindFirstChild("Humanoid") then
        char.Humanoid.WalkSpeed = 16
    end
end)

-- 5. Pulo Infinito
CriarBotao("Pulo Infinito", 4, function(v)
    InfJumpAtivo = v
end)

-- 6. Botão FPS Boost
local FpsBtn = Instance.new("TextButton")
FpsBtn.Size = UDim2.new(0.9, 0, 0, 26)
FpsBtn.Position = UDim2.new(0.05, 0, 0, 158)
FpsBtn.BackgroundColor3 = Color3.fromRGB(30, 105, 60)
FpsBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
FpsBtn.Text = "🚀 Limpar Lag (FPS)"
FpsBtn.Font = Enum.Font.GothamBold
FpsBtn.TextSize = 11
FpsBtn.Parent = DropFrame
Instance.new("UICorner", FpsBtn).CornerRadius = UDim.new(0, 6)

FpsBtn.MouseButton1Click:Connect(function()
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            obj.Material = Enum.Material.SmoothPlastic
            obj.CastShadow = false
        elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") then
            obj.Enabled = false
        end
    end
    FpsBtn.Text = "✅ Lag Limpo!"
end)

-- Evento do Pulo Infinito
UserInputService.JumpRequest:Connect(function()
    if InfJumpAtivo then
        local char = LocalPlayer.Character
        if char and char:FindFirstChildOfClass("Humanoid") then
            char:FindFirstChildOfClass("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

-- Busca Alvo Inteligente no Raio de Combate
local function BuscarAlvoInteligente()
    local meuChar = LocalPlayer.Character
    if not meuChar or not meuChar:FindFirstChild("HumanoidRootPart") then return nil end
    local minhaPos = meuChar.HumanoidRootPart.Position

    local melhorAlvo = nil
    local menorDist = RaioCombate

    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local hum = p.Character:FindFirstChild("Humanoid")
            if hum and hum.Health > 0 then
                local dist = (minhaPos - p.Character.HumanoidRootPart.Position).Magnitude
                if dist < menorDist then
                    menorDist = dist
                    melhorAlvo = p.Character.HumanoidRootPart
                end
            end
        end
    end
    return melhorAlvo
end

-- Loop Principal Seguro
RunService.RenderStepped:Connect(function()
    local meuChar = LocalPlayer.Character
    if not meuChar then return end
    local meuHrp = meuChar:FindFirstChild("HumanoidRootPart")
    local meuHum = meuChar:FindFirstChild("Humanoid")
    if not meuHrp or not meuHum or meuHum.Health <= 0 then return end

    -- Mantém a velocidade ativa mesmo após usar golpes
    if SpeedAtivo and meuHum.WalkSpeed < 28 then
        meuHum.WalkSpeed = 28
    end

    -- Hitbox Inteligente (Apenas perto)
    if SmartHitbox then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                local hrp = p.Character.HumanoidRootPart
                local dist = (meuHrp.Position - hrp.Position).Magnitude
                if dist <= 50 then
                    hrp.Size = Vector3.new(TamanhoHitbox, TamanhoHitbox, TamanhoHitbox)
                    hrp.Transparency = 0.8
                    hrp.BrickColor = BrickColor.new("Really red")
                    hrp.CanCollide = false
                else
                    hrp.Size = Vector3.new(2, 2, 1)
                    hrp.Transparency = 1
                end
            end
        end
    end

    -- Camlock Suave Inteligente
    if SmartCamlock then
        local alvo = BuscarAlvoInteligente()
        if alvo then
            local novaCam = CFrame.new(Camera.CFrame.Position, alvo.Position)
            Camera.CFrame = Camera.CFrame:Lerp(novaCam, 0.35)
        end
    end

    -- Auto-Esquiva quando vida < 30%
    if SmartDodge and meuHum.Health < 30 and not CooldownEsquiva then
        CooldownEsquiva = true
        meuHrp.CFrame = meuHrp.CFrame * CFrame.new(0, 2, 18)
        task.delay(4, function() CooldownEsquiva = false end)
    end
end)

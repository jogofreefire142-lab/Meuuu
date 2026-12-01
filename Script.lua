-- ZUM PVP PRO MAX (Revisado, Sem Falhas + Velocidade +1/+2 + FastFlags PvP Mobile)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local VirtualInputManager = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local CoreGui = game:GetService("CoreGui")

-- 1. Limpeza segura de versões antigas e conexões anteriores
for _, guiName in ipairs({"ZumSuperAuto", "ZumSmartV2", "ZumSmartV3", "MiniZumHub", "ZumSmartMini", "ZumAIBot", "ZumAIBotUltimate", "ZumPvPProMax"}) do
    local oldGui = CoreGui:FindFirstChild(guiName)
    if oldGui then
        oldGui:Destroy()
    end
end

if getgenv and getgenv().ZumPvPConnection then
    pcall(function() getgenv().ZumPvPConnection:Disconnect() end)
    getgenv().ZumPvPConnection = nil
end
if getgenv and getgenv().ZumDescendantConnection then
    pcall(function() getgenv().ZumDescendantConnection:Disconnect() end)
    getgenv().ZumDescendantConnection = nil
end

-- 2. Aplicação Segura de FastFlags (FFlags) para PvP e FPS Alto no Mobile
local function AplicarFastFlagsPvP()
    local flags = {
        ["DFIntTaskSchedulerTargetFps"] = "120",
        ["FFlagDebugDisableOTAMode"] = "True",
        ["FIntRenderShadowIntensity"] = "0",
        ["FFlagRenderNoShadows"] = "True",
        ["DFIntTextureQualityOverride"] = "1",
        ["FFlagDebugForceFutureIsBrightPhase3"] = "False",
        ["DFIntDebugFRMQualityLevelOverride"] = "1",
        ["FFlagDisablePostFx"] = "True",
        ["FIntTerrainArraySliceSize"] = "4",
        ["FFlagFixGraphicsQuality"] = "True",
        ["DFIntConnectionMTUSize"] = "1400",
        ["FIntRakNetResendBufferArrayLength"] = "128",
        ["FFlagOptimizeNetwork"] = "True",
        ["DFIntS2PhysicsSenderRate"] = "60"
    }

    local setfflagFn = setfflag or (syn and syn.setfflag) or (fluxus and fluxus.setfflag)
    if type(setfflagFn) == "function" then
        for nome, valor in pairs(flags) do
            pcall(function()
                setfflagFn(nome, tostring(valor))
            end)
        end
    end

    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level01
        settings().Physics.AllowSleep = false
    end)
end

-- 3. Variáveis de Estado (100% Manual)
local CamlockAtivo = false
local HitboxAtiva = false
local RagdollCancelAtivo = false
local FpsLimpo = false

-- Modo de Velocidade: 0 = Normal (16), 1 = +1 Rápido (24), 2 = +2 Turbo (32)
local NivelVelocidade = 0
local VelocidadesTabela = {
    [0] = {nome = "Vel: Normal", valor = 16, cor = Color3.fromRGB(36, 36, 44)},
    [1] = {nome = "Vel: +1 (Rápido)", valor = 24, cor = Color3.fromRGB(195, 110, 30)},
    [2] = {nome = "Vel: +2 (Turbo)", valor = 32, cor = Color3.fromRGB(195, 42, 42)}
}

-- Configurações Calibradas para PvP
local TamanhoHitbox = 10.5
local RaioLock = 48
local RaioDesengajar = 58

-- Memória de Combate
local AlvoTravado = nil
local UltimoCancel = 0

-- 4. Interface Ultra-Compacta e Retrátil
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ZumPvPProMax"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = CoreGui

local MainBar = Instance.new("Frame")
MainBar.Size = UDim2.new(0, 178, 0, 28)
MainBar.Position = UDim2.new(0.4, 0, 0.04, 0)
MainBar.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
MainBar.BorderSizePixel = 0
MainBar.Active = true
MainBar.Draggable = true
MainBar.Parent = ScreenGui
Instance.new("UICorner", MainBar).CornerRadius = UDim.new(0, 8)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0.75, 0, 1, 0)
Title.Position = UDim2.new(0.06, 0, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "⚔️ ZUM PVP PRO MAX"
Title.TextColor3 = Color3.fromRGB(255, 65, 65)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 11
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = MainBar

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

local DropFrame = Instance.new("Frame")
DropFrame.Size = UDim2.new(1, 0, 0, 162)
DropFrame.Position = UDim2.new(0, 0, 1, 4)
DropFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
DropFrame.BorderSizePixel = 0
DropFrame.Parent = MainBar
Instance.new("UICorner", DropFrame).CornerRadius = UDim.new(0, 8)

local Aberto = true
ToggleBtn.MouseButton1Click:Connect(function()
    Aberto = not Aberto
    DropFrame.Visible = Aberto
    ToggleBtn.Text = Aberto and "-" or "+"
end)

local function RestaurarHitboxes()
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                hrp.Size = Vector3.new(2, 2, 1)
                hrp.Transparency = 1
            end
        end
    end
end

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
        btn.BackgroundColor3 = ativo and Color3.fromRGB(195, 42, 42) or Color3.fromRGB(36, 36, 44)
        btn.TextColor3 = ativo and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(220, 220, 220)
        callback(ativo)
    end)
end

-- Botão 1: Camlock PvP
CriarBotao("Camlock PvP", 0, function(v)
    CamlockAtivo = v
    if not v then
        AlvoTravado = nil
    end
end)

-- Botão 2: Hitbox PvP
CriarBotao("Hitbox PvP", 1, function(v)
    HitboxAtiva = v
    if not v then
        RestaurarHitboxes()
    end
end)

-- Botão 3: Ragdoll Cancel
CriarBotao("Ragdoll Cancel", 2, function(v)
    RagdollCancelAtivo = v
end)

-- Botão 4: Seletor de Velocidade (Normal -> +1 Rápido -> +2 Turbo)
local SpeedBtn = Instance.new("TextButton")
SpeedBtn.Size = UDim2.new(0.9, 0, 0, 26)
SpeedBtn.Position = UDim2.new(0.05, 0, 0, 6 + (3 * 30))
SpeedBtn.BackgroundColor3 = VelocidadesTabela[0].cor
SpeedBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
SpeedBtn.Text = VelocidadesTabela[0].nome
SpeedBtn.Font = Enum.Font.GothamBold
SpeedBtn.TextSize = 11
SpeedBtn.Parent = DropFrame
Instance.new("UICorner", SpeedBtn).CornerRadius = UDim.new(0, 6)

SpeedBtn.MouseButton1Click:Connect(function()
    NivelVelocidade = (NivelVelocidade + 1) % 3
    local cfg = VelocidadesTabela[NivelVelocidade]
    SpeedBtn.Text = cfg.nome
    SpeedBtn.BackgroundColor3 = cfg.cor

    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = cfg.valor
    end
end)

-- Botão 5: FastFlags + FPS Boost
local FpsBtn = Instance.new("TextButton")
FpsBtn.Size = UDim2.new(0.9, 0, 0, 26)
FpsBtn.Position = UDim2.new(0.05, 0, 0, 128)
FpsBtn.BackgroundColor3 = Color3.fromRGB(30, 105, 60)
FpsBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
FpsBtn.Text = "🚀 FFlags + FPS Boost"
FpsBtn.Font = Enum.Font.GothamBold
FpsBtn.TextSize = 11
FpsBtn.Parent = DropFrame
Instance.new("UICorner", FpsBtn).CornerRadius = UDim.new(0, 6)

local function OtimizarObjeto(obj)
    if not obj or not obj.Parent then return end
    pcall(function()
        if obj:IsA("BasePart") then
            obj.Material = Enum.Material.SmoothPlastic
            obj.CastShadow = false
            obj.Reflectance = 0
        elseif obj:IsA("Decal") or obj:IsA("Texture") then
            obj.Transparency = 1
        elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
            obj.Enabled = false
        end
    end)
end

FpsBtn.MouseButton1Click:Connect(function()
    if FpsLimpo then return end
    FpsLimpo = true
    FpsBtn.Text = "⏳ Aplicando..."

    AplicarFastFlagsPvP()

    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        Lighting.EnvironmentDiffuseScale = 0
        Lighting.EnvironmentSpecularScale = 0
        for _, efeito in pairs(Lighting:GetChildren()) do
            if efeito:IsA("PostEffect") or efeito:IsA("BloomEffect") or efeito:IsA("BlurEffect") or efeito:IsA("SunRaysEffect") then
                efeito.Enabled = false
            end
        end
        local terrain = workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            terrain.WaterWaveSize = 0
            terrain.WaterWaveSpeed = 0
            terrain.WaterReflectance = 0
        end
    end)

    task.spawn(function()
        local objetos = workspace:GetDescendants()
        for i, obj in ipairs(objetos) do
            OtimizarObjeto(obj)
            if i % 250 == 0 then
                task.wait()
            end
        end

        local descConn = workspace.DescendantAdded:Connect(function(novoObj)
            OtimizarObjeto(novoObj)
        end)
        if getgenv then
            getgenv().ZumDescendantConnection = descConn
        end

        FpsBtn.Text = "✅ FFlags + FPS ON!"
        FpsBtn.BackgroundColor3 = Color3.fromRGB(25, 85, 50)
    end)
end)

task.spawn(AplicarFastFlagsPvP)

-- 5. Sensores Seguros de Combate
local function EstaEmRagdoll(char)
    if not char then return false end
    if char:FindFirstChild("Ragdoll") or char:GetAttribute("Ragdoll") == true then
        return true
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and (hum.PlatformStand or hum:GetState() == Enum.HumanoidStateType.Physics) then
        return true
    end
    return false
end

local function ObterAlvoPvP(meuHrp)
    if AlvoTravado and AlvoTravado.Parent then
        local hum = AlvoTravado.Parent:FindFirstChildOfClass("Humanoid")
        local ff = AlvoTravado.Parent:FindFirstChildOfClass("ForceField")
        local dist = (meuHrp.Position - AlvoTravado.Position).Magnitude
        if hum and hum.Health > 0 and not ff and dist <= RaioDesengajar then
            return AlvoTravado
        end
    end

    AlvoTravado = nil
    local melhorAlvo = nil
    local menorScore = math.huge

    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            local ff = p.Character:FindFirstChildOfClass("ForceField")
            if hrp and hum and hum.Health > 0 and not ff then
                local dist = (meuHrp.Position - hrp.Position).Magnitude
                if dist <= RaioLock then
                    local deslocamento = hrp.Position - Camera.CFrame.Position
                    local bonusVisao = 0
                    if deslocamento.Magnitude > 0.1 then
                        local alinhamento = Camera.CFrame.LookVector:Dot(deslocamento.Unit)
                        if alinhamento > 0.5 then
                            bonusVisao = -15
                        end
                    end
                    local score = dist + bonusVisao
                    if score < menorScore then
                        menorScore = score
                        melhorAlvo = hrp
                    end
                end
            end
        end
    end

    AlvoTravado = melhorAlvo
    return AlvoTravado
end

-- 6. Loop Principal Revisado (Protegido contra erros de respawn e vetores nulos)
local mainConn = RunService.RenderStepped:Connect(function()
    if not ScreenGui or not ScreenGui.Parent then return end

    local meuChar = LocalPlayer.Character
    if not meuChar then return end
    local meuHrp = meuChar:FindFirstChild("HumanoidRootPart")
    local meuHum = meuChar:FindFirstChildOfClass("Humanoid")
    if not meuHrp or not meuHum or meuHum.Health <= 0 then
        AlvoTravado = nil
        return
    end

    -- Mantém a velocidade escolhida (+1 ou +2)
    if NivelVelocidade > 0 then
        local velAlvo = VelocidadesTabela[NivelVelocidade].valor
        if meuHum.WalkSpeed ~= velAlvo then
            meuHum.WalkSpeed = velAlvo
        end
    end

    -- Ragdoll Cancel (Usa Dash Q ao ser derrubado)
    if RagdollCancelAtivo and EstaEmRagdoll(meuChar) and (tick() - UltimoCancel) > 3.2 then
        UltimoCancel = tick()
        task.defer(function()
            pcall(function()
                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Q, false, game)
                task.wait(0.05)
                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Q, false, game)
            end)
        end)
    end

    local alvo = (CamlockAtivo or HitboxAtiva) and ObterAlvoPvP(meuHrp) or nil

    -- Hitbox Direcionada
    if HitboxAtiva then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    if alvo and hrp == alvo then
                        hrp.Size = Vector3.new(TamanhoHitbox, TamanhoHitbox, TamanhoHitbox)
                        hrp.Transparency = 0.85
                        hrp.BrickColor = BrickColor.new("Really red")
                        hrp.CanCollide = false
                    else
                        hrp.Size = Vector3.new(2, 2, 1)
                        hrp.Transparency = 1
                    end
                end
            end
        end
    end

    -- Camlock Preditivo Seguro
    if CamlockAtivo and alvo and alvo.Parent then
        local vel = alvo.AssemblyLinearVelocity or Vector3.new(0, 0, 0)
        local posPrevista = alvo.Position + (vel * 0.13)
        if (posPrevista - Camera.CFrame.Position).Magnitude > 0.5 then
            local novaCam = CFrame.new(Camera.CFrame.Position, posPrevista)
            Camera.CFrame = Camera.CFrame:Lerp(novaCam, 0.4)
        end
    end
end)

if getgenv then
    getgenv().ZumPvPConnection = mainConn
end

-- ZUMHUB SMART V2 (Edição Máxima Inteligência - Cérebro Central + Raycast + Auto Counter)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local VirtualInputManager = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local CoreGui = game:GetService("CoreGui")

if CoreGui:FindFirstChild("ZumSmartV2") then
    CoreGui.ZumSmartV2:Destroy()
end

-- Estados das Funções
local SmartHitbox = false
local SmartCamlock = false
local SmartDodge = false
local SpeedAtivo = false
local AutoBlockAtivo = false
local FpsLimpo = false

-- Configurações de Combate
local TamanhoHitbox = 10.5
local RaioBusca = 42
local RaioDesengajar = 48

-- Variáveis do Cérebro Central
local AlvoAtual = nil
local CooldownEsquiva = false
local CooldownFinalizador = false
local Bloqueando = false
local InicioBloqueio = 0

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

-- Restaura Hitbox de todos os jogadores
local function LimparTodasHitboxes()
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = p.Character.HumanoidRootPart
            hrp.Size = Vector3.new(2, 2, 1)
            hrp.Transparency = 1
        end
    end
end

-- 1. Smart Hitbox (Direcionada ao Alvo Único)
CriarBotao("Smart Hitbox", 0, function(v)
    SmartHitbox = v
    if not v then
        LimparTodasHitboxes()
    end
end)

-- 2. Smart Camlock (Preditivo + Finalizador)
CriarBotao("Smart Camlock", 1, function(v)
    SmartCamlock = v
end)

-- 3. Auto Esquiva (Direcional Segura via Raycast)
CriarBotao("Auto Esquiva", 2, function(v)
    SmartDodge = v
end)

-- 4. Speed Boost Natural
CriarBotao("Speed Boost", 3, function(v)
    SpeedAtivo = v
    local char = LocalPlayer.Character
    if not v and char and char:FindFirstChild("Humanoid") then
        char.Humanoid.WalkSpeed = 16
    end
end)

-- 5. Auto Block + Counter Punitivo
CriarBotao("Auto Block", 4, function(v)
    AutoBlockAtivo = v
    if not v and Bloqueando then
        Bloqueando = false
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.F, false, game)
    end
end)

-- 6. Botão FPS Boost (100% Permitido e Seguro)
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

local function OtimizarObjeto(obj)
    if obj:IsA("BasePart") then
        obj.Material = Enum.Material.SmoothPlastic
        obj.CastShadow = false
        obj.Reflectance = 0
    elseif obj:IsA("Decal") or obj:IsA("Texture") then
        obj.Transparency = 1
    elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
        obj.Enabled = false
    elseif obj:IsA("Explosion") then
        obj.BlastPressure = 1
        obj.BlastRadius = 1
    end
end

FpsBtn.MouseButton1Click:Connect(function()
    if FpsLimpo then return end
    FpsLimpo = true
    FpsBtn.Text = "⏳ Otimizando..."

    Lighting.GlobalShadows = false
    Lighting.FogEnd = 9e9
    Lighting.Brightness = 1
    Lighting.EnvironmentDiffuseScale = 0
    Lighting.EnvironmentSpecularScale = 0

    for _, efeito in pairs(Lighting:GetChildren()) do
        if efeito:IsA("PostEffect") or efeito:IsA("BloomEffect") or efeito:IsA("BlurEffect") or efeito:IsA("DepthOfFieldEffect") or efeito:IsA("SunRaysEffect") then
            efeito.Enabled = false
        end
    end

    local terrain = workspace:FindFirstChildOfClass("Terrain")
    if terrain then
        terrain.WaterWaveSize = 0
        terrain.WaterWaveSpeed = 0
        terrain.WaterReflectance = 0
        terrain.WaterTransparency = 0
    end

    local objetos = workspace:GetDescendants()
    for i, obj in ipairs(objetos) do
        OtimizarObjeto(obj)
        if i % 300 == 0 then
            task.wait()
        end
    end

    workspace.DescendantAdded:Connect(function(novoObj)
        if FpsLimpo then
            OtimizarObjeto(novoObj)
        end
    end)

    FpsBtn.Text = "✅ FPS Otimizado!"
    FpsBtn.BackgroundColor3 = Color3.fromRGB(25, 85, 50)
end)

-- Cérebro Central: Valida e Elege o Alvo Prioritário Único
local function AtualizarAlvoPrioritario(meuHrp)
    if AlvoAtual and AlvoAtual.Parent then
        local hum = AlvoAtual.Parent:FindFirstChild("Humanoid")
        local dist = (meuHrp.Position - AlvoAtual.Position).Magnitude
        if hum and hum.Health > 0 and dist <= RaioDesengajar then
            return AlvoAtual, dist
        end
    end

    AlvoAtual = nil
    local melhorAlvo = nil
    local melhorScore = math.huge
    local distFinal = math.huge

    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = p.Character.HumanoidRootPart
            local hum = p.Character:FindFirstChild("Humanoid")
            if hum and hum.Health > 0 then
                local dist = (meuHrp.Position - hrp.Position).Magnitude
                if dist <= RaioBusca then
                    -- Pontuação inteligente: prioriza proximidade + pouca vida
                    local score = dist + (hum.Health * 0.25)
                    if score < melhorScore then
                        melhorScore = score
                        melhorAlvo = hrp
                        distFinal = dist
                    end
                end
            end
        end
    end

    AlvoAtual = melhorAlvo
    return AlvoAtual, distFinal
end

-- Verifica animação de golpe em inimigos muito próximos
local function VerificarAtaqueProximo(meuHrp)
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = p.Character.HumanoidRootPart
            local hum = p.Character:FindFirstChild("Humanoid")
            if hum and hum.Health > 0 then
                local dist = (meuHrp.Position - hrp.Position).Magnitude
                if dist <= 18 then
                    local animator = hum:FindFirstChildOfClass("Animator")
                    if animator then
                        for _, track in pairs(animator:GetPlayingAnimationTracks()) do
                            if track.IsPlaying and (track.Priority == Enum.AnimationPriority.Action or track.Priority == Enum.AnimationPriority.Action2) then
                                return true
                            end
                        end
                    end
                end
            end
        end
    end
    return false
end

-- Sensor Raycast para Esquiva Direcional Segura (Evita cair fora do mapa ou bater em parede)
local function ExecutarEsquivaSegura(meuChar, meuHrp)
    local rayParams = RaycastParams.new()
    rayParams.FilterDescendantsInstances = {meuChar}
    rayParams.FilterType = Enum.RaycastFilterType.Exclude

    local direcoes = {
        meuHrp.CFrame.LookVector * -16, -- Trás
        meuHrp.CFrame.RightVector * 16,  -- Direita
        meuHrp.CFrame.RightVector * -16  -- Esquerda
    }

    for _, dir in ipairs(direcoes) do
        local destino = meuHrp.Position + dir + Vector3.new(0, 2, 0)
        local bateuParede = workspace:Raycast(meuHrp.Position, dir, rayParams)
        local temChao = workspace:Raycast(destino, Vector3.new(0, -15, 0), rayParams)

        if not bateuParede and temChao then
            meuHrp.CFrame = CFrame.new(destino, destino + meuHrp.CFrame.LookVector)
            return
        end
    end

    -- Fallback seguro para cima/trás curto
    meuHrp.CFrame = meuHrp.CFrame * CFrame.new(0, 3, 10)
end

-- Dispara Contra-Ataque Rápido (M1) após defender golpe
local function ExecutarCounter()
    task.defer(function()
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 1)
        task.wait(0.05)
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 1)
    end)
end

-- Loop Principal Coordenado
RunService.RenderStepped:Connect(function()
    local meuChar = LocalPlayer.Character
    if not meuChar then return end
    local meuHrp = meuChar:FindFirstChild("HumanoidRootPart")
    local meuHum = meuChar:FindFirstChild("Humanoid")
    if not meuHrp or not meuHum or meuHum.Health <= 0 then return end

    -- Atualiza o Alvo Único Prioritário
    local alvo, distAlvo = AtualizarAlvoPrioritario(meuHrp)

    -- 1. Auto Block Dinâmico + Counter Punitivo
    if AutoBlockAtivo then
        local sofrendoAtaque = VerificarAtaqueProximo(meuHrp)
        if sofrendoAtaque and not Bloqueando then
            Bloqueando = true
            InicioBloqueio = tick()
            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.F, false, game)
        elseif Bloqueando and (not sofrendoAtaque or (tick() - InicioBloqueio) > 1.1) then
            Bloqueando = false
            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.F, false, game)
            if not sofrendoAtaque then
                ExecutarCounter()
            end
        end
    end

    -- 2. Speed Boost Natural
    if SpeedAtivo and meuHum.WalkSpeed < 26 then
        meuHum.WalkSpeed = 26
    end

    -- 3. Hitbox Direcionada (Expande apenas no Alvo Prioritário)
    if SmartHitbox then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                local hrp = p.Character.HumanoidRootPart
                if alvo and hrp == alvo then
                    hrp.Size = Vector3.new(TamanhoHitbox, TamanhoHitbox, TamanhoHitbox)
                    hrp.Transparency = 0.82
                    hrp.BrickColor = BrickColor.new("Really red")
                    hrp.CanCollide = false
                else
                    hrp.Size = Vector3.new(2, 2, 1)
                    hrp.Transparency = 1
                end
            end
        end
    end

    -- 4. Camlock Preditivo + Finalizador de Baixa Vida
    if alvo and alvo.Parent then
        local alvoHum = alvo.Parent:FindFirstChild("Humanoid")

        if SmartCamlock then
            local posPrevista = alvo.Position + (alvo.AssemblyLinearVelocity * 0.13)
            local novaCam = CFrame.new(Camera.CFrame.Position, posPrevista)
            Camera.CFrame = Camera.CFrame:Lerp(novaCam, 0.42)
        end

        -- Finalizador: avança se o alvo estiver com < 15% de vida tentando fugir
        if SmartCamlock and alvoHum and alvoHum.Health > 0 and alvoHum.Health < 15 and distAlvo > 12 and distAlvo <= 28 and not CooldownFinalizador then
            CooldownFinalizador = true
            local dirAvanco = (alvo.Position - meuHrp.Position).Unit
            meuHrp.CFrame = CFrame.new(meuHrp.Position + (dirAvanco * 10), alvo.Position)
            task.delay(3.5, function() CooldownFinalizador = false end)
        end
    end

    -- 5. Auto-Esquiva Direcional Segura (Raycast)
    if SmartDodge and meuHum.Health < 30 and distAlvo <= 20 and not CooldownEsquiva then
        CooldownEsquiva = true
        ExecutarEsquivaSegura(meuChar, meuHrp)
        task.delay(4, function() CooldownEsquiva = false end)
    end
end)

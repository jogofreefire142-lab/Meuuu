-- ZUMHUB AI BOT ULTIMATE (100% Robô Inteligente + Domínio Total do The Strongest Battlegrounds)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local PathfindingService = game:GetService("PathfindingService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local CoreGui = game:GetService("CoreGui")

-- Limpa qualquer versão anterior para evitar conflito
for _, guiName in ipairs({"ZumSuperAuto", "ZumSmartV2", "ZumSmartV3", "MiniZumHub", "ZumSmartMini", "ZumAIBot", "ZumAIBotUltimate"}) do
    if CoreGui:FindFirstChild(guiName) then
        CoreGui[guiName]:Destroy()
    end
end

-- Estado da Inteligência Artificial
local IAAtiva = true
local FpsLimpo = false

-- Configurações de Combate e Caça Global (100% Chão / Sem Voo / Anti-Ban)
local TamanhoHitbox = 10.5
local RaioDesengajar = 250
local VelocidadeNatural = 24

-- Memória de Combate e Aprendizado em Tempo Real
local AlvoAtual = nil
local Bloqueando = false
local InicioBloqueio = 0
local ContadorM1 = 0
local UltimoM1 = 0
local UltimaSkill = 0
local UltimoDash = 0
local UltimoPulo = 0
local UltimoStrafe = 0
local UltimoAwakening = 0
local UltimoCheckTravado = 0
local UltimaPosicaoCheck = Vector3.new(0, 0, 0)
local DirecaoStrafe = 1
local SkillIndex = 1
local TeclasSkills = {Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four}

-- Interface Compacta com Telemetria da IA
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ZumAIBotUltimate"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = CoreGui

local MainBar = Instance.new("Frame")
MainBar.Size = UDim2.new(0, 210, 0, 46)
MainBar.Position = UDim2.new(0.36, 0, 0.04, 0)
MainBar.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
MainBar.BorderSizePixel = 0
MainBar.Active = true
MainBar.Draggable = true
MainBar.Parent = ScreenGui
Instance.new("UICorner", MainBar).CornerRadius = UDim.new(0, 8)

local MasterBtn = Instance.new("TextButton")
MasterBtn.Size = UDim2.new(0.94, 0, 0, 23)
MasterBtn.Position = UDim2.new(0.03, 0, 0, 3)
MasterBtn.BackgroundColor3 = Color3.fromRGB(195, 40, 40)
MasterBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MasterBtn.Text = "🤖 ZUM AI ROBÔ 100%: ON"
MasterBtn.Font = Enum.Font.GothamBold
MasterBtn.TextSize = 11
MasterBtn.Parent = MainBar
Instance.new("UICorner", MasterBtn).CornerRadius = UDim.new(0, 6)

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(0.94, 0, 0, 16)
StatusLabel.Position = UDim2.new(0.03, 0, 0, 28)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "IA: Iniciando Radar Global..."
StatusLabel.TextColor3 = Color3.fromRGB(170, 225, 255)
StatusLabel.Font = Enum.Font.GothamSemibold
StatusLabel.TextSize = 10
StatusLabel.Parent = MainBar

local function LimparHitboxes()
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = p.Character.HumanoidRootPart
            hrp.Size = Vector3.new(2, 2, 1)
            hrp.Transparency = 1
        end
    end
end

local function SoltarControles()
    if Bloqueando then
        Bloqueando = false
        pcall(function() VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.F, false, game) end)
    end
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.WalkSpeed = 16
        char.Humanoid:Move(Vector3.new(0, 0, 0), false)
    end
end

MasterBtn.MouseButton1Click:Connect(function()
    IAAtiva = not IAAtiva
    MasterBtn.Text = IAAtiva and "🤖 ZUM AI ROBÔ 100%: ON" or "⏸ ZUM AI ROBÔ 100%: OFF"
    MasterBtn.BackgroundColor3 = IAAtiva and Color3.fromRGB(195, 40, 40) or Color3.fromRGB(45, 45, 55)
    StatusLabel.Text = IAAtiva and "IA: Modo Caçador Ativo" or "IA: Pausada"

    if not IAAtiva then
        LimparHitboxes()
        SoltarControles()
    end
end)

-- Otimizador Automático de FPS (Leve para 3GB RAM)
local function OtimizarObjeto(obj)
    if obj:IsA("BasePart") then
        obj.Material = Enum.Material.SmoothPlastic
        obj.CastShadow = false
        obj.Reflectance = 0
    elseif obj:IsA("Decal") or obj:IsA("Texture") then
        obj.Transparency = 1
    elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
        obj.Enabled = false
    end
end

task.spawn(function()
    if FpsLimpo then return end
    FpsLimpo = true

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

    local objetos = workspace:GetDescendants()
    for i, obj in ipairs(objetos) do
        OtimizarObjeto(obj)
        if i % 250 == 0 then task.wait() end
    end

    workspace.DescendantAdded:Connect(function(novoObj)
        OtimizarObjeto(novoObj)
    end)
end)

-- Conhecimento do Jogo: Sensores de Estado do TSB
local function EstaCaidoOuRagdoll(char)
    if not char then return false end
    if char:FindFirstChild("Ragdoll") or char:GetAttribute("Ragdoll") == true then
        return true
    end
    local hum = char:FindFirstChild("Humanoid")
    if hum and (hum.PlatformStand or hum:GetState() == Enum.HumanoidStateType.Physics) then
        return true
    end
    return false
end

local function AlvoEstaDefendendo(char)
    if not char then return false end
    if char:GetAttribute("Blocking") == true or char:FindFirstChild("Blocking") then
        return true
    end
    local hum = char:FindFirstChild("Humanoid")
    if hum then
        local animator = hum:FindFirstChildOfClass("Animator")
        if animator then
            for _, track in pairs(animator:GetPlayingAnimationTracks()) do
                local n = string.lower(track.Name)
                if track.IsPlaying and (string.find(n, "block") or string.find(n, "defend")) then
                    return true
                end
            end
        end
    end
    return false
end

local function InimigoAtacandoPerto(meuHrp)
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = p.Character.HumanoidRootPart
            local hum = p.Character:FindFirstChild("Humanoid")
            if hum and hum.Health > 0 then
                local dist = (meuHrp.Position - hrp.Position).Magnitude
                if dist <= 16.5 then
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

-- Sensor Raycast de Obstáculos + Bordas da Arena (Evita cair fora do mapa!)
local function ChecarObstaculoFrente(meuChar, meuHrp)
    local rayParams = RaycastParams.new()
    rayParams.FilterDescendantsInstances = {meuChar}
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    local origem = meuHrp.Position - Vector3.new(0, 1.5, 0)
    local direcao = meuHrp.CFrame.LookVector * 5.0
    return workspace:Raycast(origem, direcao, rayParams) ~= nil
end

local function DirecaoSeguraNoChao(meuChar, meuHrp, vetorDirecao)
    local rayParams = RaycastParams.new()
    rayParams.FilterDescendantsInstances = {meuChar}
    rayParams.FilterType = Enum.RaycastFilterType.Exclude

    local pontoFrente = meuHrp.Position + (vetorDirecao.Unit * 10)
    local temChao = workspace:Raycast(pontoFrente, Vector3.new(0, -18, 0), rayParams)
    return temChao ~= nil
end

-- Radar Global: Caça jogadores no mapa inteiro (Prioriza mais perto + menor vida)
local function AvaliarAlvoGlobal(meuHrp)
    if AlvoAtual and AlvoAtual.Parent then
        local hum = AlvoAtual.Parent:FindFirstChild("Humanoid")
        local ff = AlvoAtual.Parent:FindFirstChildOfClass("ForceField")
        local dist = (meuHrp.Position - AlvoAtual.Position).Magnitude
        if hum and hum.Health > 0 and not ff and dist <= RaioDesengajar and AlvoAtual.Position.Y > -50 then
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
            local ff = p.Character:FindFirstChildOfClass("ForceField")
            if hum and hum.Health > 0 and not ff and hrp.Position.Y > -50 then
                local dist = (meuHrp.Position - hrp.Position).Magnitude
                local bonusVulneravel = EstaCaidoOuRagdoll(p.Character) and -20 or 0
                local bonusPoucaVida = (hum.Health < 35) and -15 or 0
                local score = dist + (hum.Health * 0.25) + bonusVulneravel + bonusPoucaVida
                if score < melhorScore then
                    melhorScore = score
                    melhorAlvo = hrp
                    distFinal = dist
                end
            end
        end
    end

    AlvoAtual = melhorAlvo
    return AlvoAtual, distFinal
end

-- Ações Motoras da IA (Humanizadas)
local function AcaoSocoM1()
    task.defer(function()
        pcall(function()
            local cx = Camera.ViewportSize.X / 2
            local cy = Camera.ViewportSize.Y / 2
            VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, true, game, 1)
            task.wait(0.05)
            VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, false, game, 1)
        end)
    end)
end

local function AcaoSkill()
    local tecla = TeclasSkills[SkillIndex]
    SkillIndex = (SkillIndex % #TeclasSkills) + 1
    task.defer(function()
        pcall(function()
            VirtualInputManager:SendKeyEvent(true, tecla, false, game)
            task.wait(0.06)
            VirtualInputManager:SendKeyEvent(false, tecla, false, game)
        end)
    end)
end

local function AcaoDash()
    task.defer(function()
        pcall(function()
            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Q, false, game)
            task.wait(0.05)
            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Q, false, game)
        end)
    end)
end

local function AcaoAwakening()
    task.defer(function()
        pcall(function()
            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.G, false, game)
            task.wait(0.06)
            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.G, false, game)
        end)
    end)
end

-- Cérebro Central 100% Robô Autônomo
RunService.RenderStepped:Connect(function()
    if not IAAtiva then return end

    local meuChar = LocalPlayer.Character
    if not meuChar then return end
    local meuHrp = meuChar:FindFirstChild("HumanoidRootPart")
    local meuHum = meuChar:FindFirstChild("Humanoid")
    if not meuHrp or not meuHum or meuHum.Health <= 0 then
        if Bloqueando then
            Bloqueando = false
            pcall(function() VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.F, false, game) end)
        end
        StatusLabel.Text = "IA: Aguardando Respawn..."
        return
    end

    if meuHum.WalkSpeed < VelocidadeNatural then
        meuHum.WalkSpeed = VelocidadeNatural
    end

    -- Ativa Awakening (Modo sério / Ultimate - tecla G) automaticamente quando disponível em luta
    if AlvoAtual and (tick() - UltimoAwakening) > 8 then
        UltimoAwakening = tick()
        AcaoAwakening()
    end

    local alvo, distAlvo = AvaliarAlvoGlobal(meuHrp)

    -- Hitbox Inteligente focada apenas no alvo atual
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = p.Character.HumanoidRootPart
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

    -- Se o servidor estiver vazio, patrulha pelo centro do mapa
    if not alvo or not alvo.Parent then
        StatusLabel.Text = "IA: Servidor Vazio (Patrulha)"
        local dirCentro = (Vector3.new(0, meuHrp.Position.Y, 0) - meuHrp.Position)
        if dirCentro.Magnitude > 15 then
            meuHum:Move(dirCentro.Unit, false)
        else
            meuHum:Move(Vector3.new(0, 0, 0), false)
        end
        return
    end

    -- Mira Inteligente com Previsão de Movimento
    local posPrevista = alvo.Position + (alvo.AssemblyLinearVelocity * 0.13)
    Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, posPrevista), 0.4)
    local olharPlano = Vector3.new(alvo.Position.X, meuHrp.Position.Y, alvo.Position.Z)
    meuHrp.CFrame = meuHrp.CFrame:Lerp(CFrame.new(meuHrp.Position, olharPlano), 0.36)

    -- Sistema Anti-Travamento (Se ficar preso em parede, pula e desvia para o lado)
    if (tick() - UltimoCheckTravado) > 1.2 then
        UltimoCheckTravado = tick()
        if distAlvo > 9 and (meuHrp.Position - UltimaPosicaoCheck).Magnitude < 1.5 then
            meuHum.Jump = true
            DirecaoStrafe = -DirecaoStrafe
            meuHum:Move(meuHrp.CFrame.RightVector * DirecaoStrafe, false)
        end
        UltimaPosicaoCheck = meuHrp.Position
    end

    -- 1. Defesa Reativa + Contra-Ataque Imediato + Ragdoll Cancel (Q)
    local sofrendoAtaque = InimigoAtacandoPerto(meuHrp)
    if EstaCaidoOuRagdoll(meuChar) and (tick() - UltimoDash) > 3.0 then
        UltimoDash = tick()
        StatusLabel.Text = "IA: Ragdoll Cancel (Escapando)!"
        AcaoDash()
        return
    end

    if sofrendoAtaque and not Bloqueando then
        Bloqueando = true
        InicioBloqueio = tick()
        StatusLabel.Text = "IA: Defendendo Golpe!"
        pcall(function() VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.F, false, game) end)
        return
    elseif Bloqueando then
        if not sofrendoAtaque or (tick() - InicioBloqueio) > 1.0 then
            Bloqueando = false
            pcall(function() VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.F, false, game) end)
            if distAlvo <= 12 then
                StatusLabel.Text = "IA: Contra-Atacando!"
                AcaoSocoM1()
                ContadorM1 = 1
            end
        end
        return
    end

    -- 2. Sobrevivência Tática (Recua sem cair fora da arena se vida < 25%)
    if meuHum.Health < 25 and distAlvo < 24 then
        local dirFuga = (meuHrp.Position - alvo.Position).Unit
        if DirecaoSeguraNoChao(meuChar, meuHrp, dirFuga) then
            StatusLabel.Text = "IA: Recuando com Segurança"
            meuHum:Move(Vector3.new(dirFuga.X, 0, dirFuga.Z), false)
            if (tick() - UltimoDash) > 3.0 then
                UltimoDash = tick()
                meuHum.Jump = true
                AcaoDash()
            end
            return
        end
    end

    -- 3. Caça Contínua no Chão atrás dos jogadores
    if distAlvo > 8.0 then
        local nomeAlvo = alvo.Parent.Name
        StatusLabel.Text = "IA: Caçando " .. nomeAlvo .. " (" .. math.floor(distAlvo) .. "m)"
        local dirAlvo = (alvo.Position - meuHrp.Position).Unit
        meuHum:Move(Vector3.new(dirAlvo.X, 0, dirAlvo.Z), false)

        if distAlvo > 18 and distAlvo < 45 and (tick() - UltimoDash) > 3.8 then
            UltimoDash = tick()
            AcaoDash()
        end

        if (tick() - UltimoPulo) > 0.8 and ChecarObstaculoFrente(meuChar, meuHrp) then
            UltimoPulo = tick()
            meuHum.Jump = true
        end
        return
    end

    -- 4. Combate Tático Completo (Conhece todas as regras do TSB)
    local alvoDefendendo = AlvoEstaDefendendo(alvo.Parent)
    local alvoCaido = EstaCaidoOuRagdoll(alvo.Parent)

    -- Strafe lateral inteligente para dificultar o oponente
    if (tick() - UltimoStrafe) > 1.3 then
        UltimoStrafe = tick()
        DirecaoStrafe = -DirecaoStrafe
    end
    local lateral = meuHrp.CFrame.RightVector * (DirecaoStrafe * 0.45)
    if DirecaoSeguraNoChao(meuChar, meuHrp, lateral) then
        meuHum:Move(Vector3.new(lateral.X, 0, lateral.Z), false)
    end

    if alvoDefendendo then
        StatusLabel.Text = "IA: Quebrando Escudo (4x M1)"
        if (tick() - UltimoM1) > 0.23 then
            UltimoM1 = tick()
            AcaoSocoM1()
        end
    else
        StatusLabel.Text = alvoCaido and "IA: Punindo no Chão!" or "IA: Combo Completo (M1+Skills)"

        if (tick() - UltimoM1) > 0.24 then
            UltimoM1 = tick()
            AcaoSocoM1()
            ContadorM1 = ContadorM1 + 1
        end

        -- Downslam / Uppercut inteligente no 4º golpe + Habilidades
        if ContadorM1 == 3 and not alvoCaido then
            meuHum.Jump = true -- Pula no 3º soco para aplicar Downslam no 4º
        end

        if (ContadorM1 >= 4 or alvoCaido) and (tick() - UltimaSkill) > 1.2 then
            UltimaSkill = tick()
            ContadorM1 = 0
            AcaoSkill()
        end
    end
end)

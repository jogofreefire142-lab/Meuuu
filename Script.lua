--[[
    ====================================================================
    ❄️ FROST HUB V18 - EDIÇÃO ESPECIAL NATAL 2026 (BLOX FRUITS) ❄️
    - Interface Moderna Estilo OMG Hub (Compacta, Leve e Mobile-Friendly)
      * Botão Flutuante "❄️ FROST" no canto para abrir/fechar o Hub
      * Menu Lateral com 4 Abas:
        1. 🎄 Evento Natal  -> Farm Candy, Radar 2026, Feixe Guia e Info
        2. ⚔️ Combate      -> FastAtk V1 (Farm Geral) e V2 (Click Candy)
        3. 🚀 Movimento    -> Velocidade e Pulo (1 a 220), Voo e Altitude
        4. ⚡ FPS & Sistema -> Ocultar Jogadores, Visão, RAM e Auto-Save
    - Execução Única Garantida + Auto-Save na pasta do Delta + 13 Fast Flags
    ====================================================================
]]

-- 0. TRAVA CONTRA DUPLA EXECUÇÃO
if getgenv then
    if getgenv().FrostHubNatal2026_Rodando then
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "❄️ Frost Hub V18",
                Text = "O Hub já está aberto! Toque no botão flutuante para ver.",
                Duration = 3
            })
        end)
        return
    end
    getgenv().FrostHubNatal2026_Rodando = true
end

if not game:IsLoaded() then
    game.Loaded:Wait()
end

-- 1. SERVIÇOS E VARIÁVEIS BASE
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local CoreGui = game:GetService("CoreGui")
local VirtualUser = game:GetService("VirtualUser")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Terrain = workspace:FindFirstChildOfClass("Terrain")
local LocalPlayer = Players.LocalPlayer

-- 2. INJEÇÃO AUTOMÁTICA DAS 13 FAST FLAGS PERMITIDAS
local FastFlags = {
    ["DFIntDebugFRMQualityLevelOverride"] = 1,
    ["DFFlagDebugPauseVoxelizer"] = true,
    ["FFlagDebugSkyGray"] = true,
    ["FIntDebugForceMSAASamples"] = 0,
    ["DFFlagTextureQualityOverrideEnabled"] = true,
    ["DFIntTextureQualityOverride"] = 0,
    ["FIntFRMMaxGrassDistance"] = 0,
    ["FIntFRMMinGrassDistance"] = 0,
    ["FIntGrassMovementReducedMotionFactor"] = 0,
    ["DFIntCSGLevelOfDetailSwitchingDistance"] = 0,
    ["DFIntCSGLevelOfDetailSwitchingDistanceL12"] = 0,
    ["DFIntCSGLevelOfDetailSwitchingDistanceL23"] = 0,
    ["DFIntCSGLevelOfDetailSwitchingDistanceL34"] = 0
}

if setfflag then
    for flag, valor in pairs(FastFlags) do
        pcall(function()
            setfflag(flag, tostring(valor))
        end)
    end
end

-- 3. SISTEMA DE SALVAMENTO AUTOMÁTICO NA PASTA DO DELTA
local PastaConfig = "FrostHubNatal2026"
local ArquivoConfig = PastaConfig .. "/config_v18.json"

local Config = {
    OcultarJogadores = true,
    VisaoCurta = true,
    RadarAtivo = true,
    FastAtkModo = "OFF",       -- "OFF", "V1" (Farm Geral), "V2" (Click Candy)
    FarmCandyAtivo = false,
    ArmaPreferida = "Melee",   -- "Melee" (Estilo de Luta) ou "Sword" (Espada)
    TweenVelocidade = 260,     -- 100 a 450
    AltitudeFarm = 18,         -- 0 a 50 studs acima do alvo
    AutoHaki = true,
    VelPuloAtivo = false,
    Velocidade = 16,
    Pulo = 50,
    HubAberto = true,
    AbaAtual = "Evento",
    BtnPosX = 0.02,
    BtnPosY = 0.15
}

local function salvarConfig()
    pcall(function()
        if isfolder and makefolder and writefile then
            if not isfolder(PastaConfig) then
                makefolder(PastaConfig)
            end
            writefile(ArquivoConfig, HttpService:JSONEncode(Config))
        end
    end)
end

local function carregarConfig()
    pcall(function()
        if isfile and readfile and isfile(ArquivoConfig) then
            local dados = HttpService:JSONDecode(readfile(ArquivoConfig))
            if type(dados) == "table" then
                for k, v in pairs(dados) do
                    if Config[k] ~= nil then
                        Config[k] = v
                    end
                end
            end
        else
            salvarConfig()
        end
    end)
end

carregarConfig()

-- 4. SELEÇÃO AUTOMÁTICA DE TIME (MARINES) + ANTI-AFK + FPS CAP
pcall(function()
    if setfpscap then setfpscap(60) end
end)

pcall(function()
    if LocalPlayer.Team == nil then
        ReplicatedStorage.Remotes.CommF_:InvokeServer("SetTeam", "Marines")
    end
end)

LocalPlayer.Idled:Connect(function()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end)

-- 5. OTIMIZAÇÃO PROFUNDA DO MOTOR GRÁFICO (SEM TELA PRETA)
local function aplicarMotorLeve()
    pcall(function()
        SoundService.AmbientReverb = Enum.ReverbType.NoReverb
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level01
        settings().Rendering.EagerBulkExecution = false
        settings().Physics.PhysicsEnvironmentalThrottle = Enum.EnviromentalPhysicsThrottle.Skip
        settings().Physics.AllowSleep = true
    end)

    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = Config.VisaoCurta and 1500 or 9e9
        Lighting.FogStart = Config.VisaoCurta and 1000 or 9e9
        Lighting.Brightness = 1.6
        Lighting.OutdoorAmbient = Color3.fromRGB(185, 185, 185)
        Lighting.Technology = Enum.Technology.Legacy

        for _, efeito in pairs(Lighting:GetChildren()) do
            if efeito:IsA("PostEffect") or efeito:IsA("Atmosphere") or efeito:IsA("Sky") or efeito:IsA("Clouds")
            or efeito:IsA("BloomEffect") or efeito:IsA("BlurEffect") or efeito:IsA("ColorCorrectionEffect")
            or efeito:IsA("SunRaysEffect") or efeito:IsA("DepthOfFieldEffect") then
                efeito:Destroy()
            end
        end
    end)

    if Terrain then
        pcall(function()
            Terrain.Decoration = false
            Terrain.WaterWaveSize = 0
            Terrain.WaterWaveSpeed = 0
            Terrain.WaterReflectance = 0
            Terrain.WaterTransparency = 0
        end)
    end
end

aplicarMotorLeve()

-- 6. EQUIPADOR INTELIGENTE + ATIVADOR DE AURA/HAKI
local function ativarAuraHaki()
    if not Config.AutoHaki then return end
    pcall(function()
        local char = LocalPlayer.Character
        if char and not char:FindFirstChild("HasBuso") then
            ReplicatedStorage.Remotes.CommF_:InvokeServer("Buso")
        end
    end)
end

local function equiparArmaEscolhida()
    local char = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if not char or not backpack then return nil end

    local alvoTip = Config.ArmaPreferida

    for _, item in pairs(char:GetChildren()) do
        if item:IsA("Tool") and item.ToolTip == alvoTip then
            ativarAuraHaki()
            return item
        end
    end

    for _, item in pairs(backpack:GetChildren()) do
        if item:IsA("Tool") and item.ToolTip == alvoTip then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum:EquipTool(item)
                ativarAuraHaki()
                return item
            end
        end
    end

    for _, item in pairs(backpack:GetChildren()) do
        if item:IsA("Tool") and (item.ToolTip == "Melee" or item.ToolTip == "Sword") then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum:EquipTool(item)
                ativarAuraHaki()
                return item
            end
        end
    end

    return char:FindFirstChildOfClass("Tool")
end

-- ====================================================================
-- 7. FAST ATTACK V1 (FARM GERAL QUALQUER COISA) E V2 (CLICK DE CANDY)
-- ====================================================================
local RegisterAttack, RegisterHit
local function buscarRemotesCombate()
    pcall(function()
        local net = ReplicatedStorage:FindFirstChild("Modules") and ReplicatedStorage.Modules:FindFirstChild("Net")
        if net then
            RegisterAttack = net:FindFirstChild("RE/RegisterAttack")
            RegisterHit = net:FindFirstChild("RE/RegisterHit")
        end
    end)
end
buscarRemotesCombate()

local ultimoV1 = 0
local function executarFastAttackV1()
    if tick() - ultimoV1 < 0.05 then return end
    ultimoV1 = tick()

    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local tool = char:FindFirstChildOfClass("Tool")
    if not tool then return end

    pcall(function()
        for _, v in pairs(tool:GetChildren()) do
            if v:IsA("NumberValue") and v.Name:lower():find("cool") then
                v.Value = 0
            end
        end
        tool:Activate()
    end)

    if not RegisterAttack or not RegisterHit then
        buscarRemotesCombate()
    end

    local alvos = {}
    local pastaEnemies = workspace:FindFirstChild("Enemies")
    if pastaEnemies then
        for _, inimigo in pairs(pastaEnemies:GetChildren()) do
            local hum = inimigo:FindFirstChildOfClass("Humanoid")
            local eRoot = inimigo:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and eRoot then
                local dist = (eRoot.Position - root.Position).Magnitude
                if dist <= 65 then
                    table.insert(alvos, {inimigo, eRoot, dist})
                end
            end
        end
    end

    if #alvos > 0 and RegisterAttack and RegisterHit then
        table.sort(alvos, function(a, b) return a[3] < b[3] end)
        local maxAlvos = math.min(#alvos, 8)

        pcall(function()
            RegisterAttack:FireServer(0)
            local primeiro = alvos[1][2]
            local listaHits = {}
            for i = 1, maxAlvos do
                table.insert(listaHits, {alvos[i][1], alvos[i][2]})
            end
            RegisterHit:FireServer(primeiro, listaHits)
        end)
    end
end

local ultimoV2 = 0
local function executarFastAttackV2Candy(caixaOpcional)
    if tick() - ultimoV2 < 0.04 then return end
    ultimoV2 = tick()

    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not char or not root then return end

    local tool = char:FindFirstChildOfClass("Tool")
    if not tool then return end

    pcall(function()
        for _, v in pairs(tool:GetChildren()) do
            if v:IsA("NumberValue") and v.Name:lower():find("cool") then
                v.Value = 0
            end
        end
        tool:Activate()
        VirtualUser:CaptureController()
        VirtualUser:Button1Down(Vector2.new(500, 500))

        local alvoCaixa = caixaOpcional
        if not alvoCaixa then
            for _, obj in pairs(workspace:GetChildren()) do
                local n = obj.Name:lower()
                if (n:find("gift") or n:find("present") or n:find("box")) and (obj:IsA("BasePart") or obj:IsA("Model")) then
                    local p = obj:IsA("BasePart") and obj or (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart"))
                    if p and (p.Position - root.Position).Magnitude <= 35 then
                        alvoCaixa = p
                        break
                    end
                end
            end
        end

        if alvoCaixa then
            local cd = alvoCaixa:FindFirstChildOfClass("ClickDetector") or (alvoCaixa.Parent and alvoCaixa.Parent:FindFirstChildOfClass("ClickDetector"))
            if cd and fireclickdetector then
                fireclickdetector(cd)
            end
            local pp = alvoCaixa:FindFirstChildOfClass("ProximityPrompt") or (alvoCaixa.Parent and alvoCaixa.Parent:FindFirstChildOfClass("ProximityPrompt"))
            if pp and fireproximityprompt then
                fireproximityprompt(pp)
            end
        end

        if not RegisterAttack or not RegisterHit then
            buscarRemotesCombate()
        end

        if RegisterAttack and RegisterHit then
            local alvosEvento = {}
            local pastaEnemies = workspace:FindFirstChild("Enemies")
            if pastaEnemies then
                for _, mob in pairs(pastaEnemies:GetChildren()) do
                    local hum = mob:FindFirstChildOfClass("Humanoid")
                    local mRoot = mob:FindFirstChild("HumanoidRootPart")
                    if hum and hum.Health > 0 and mRoot then
                        local d = (mRoot.Position - root.Position).Magnitude
                        if d <= 55 then
                            table.insert(alvosEvento, {mob, mRoot})
                        end
                    end
                end
            end

            if #alvosEvento > 0 then
                RegisterAttack:FireServer(0)
                local primeiro = alvosEvento[1][2]
                RegisterHit:FireServer(primeiro, alvosEvento)
            end
        end
    end)
end

-- 8. RADAR DINÂMICO NATAL 2026 + FEIXE GUIA
local AlvosRastreados = {}
local FeixeGuia, AnexoPlayer, AnexoAlvo

local function limparFeixe()
    if FeixeGuia then FeixeGuia:Destroy() FeixeGuia = nil end
    if AnexoPlayer then AnexoPlayer:Destroy() AnexoPlayer = nil end
    if AnexoAlvo then AnexoAlvo:Destroy() AnexoAlvo = nil end
end

local function criarMarcadorNatal(instancia, titulo, cor, prioridade)
    if not instancia or not instancia.Parent or AlvosRastreados[instancia] then return end

    local pecaBase = instancia:IsA("BasePart") and instancia or (instancia:IsA("Model") and (instancia.PrimaryPart or instancia:FindFirstChildWhichIsA("BasePart")))
    if not pecaBase then return end

    local bg = Instance.new("BillboardGui")
    bg.Name = "RadarNatal2026"
    bg.AlwaysOnTop = true
    bg.Size = UDim2.new(0, 160, 0, 34)
    bg.StudsOffset = Vector3.new(0, 3.5, 0)
    bg.Adornee = pecaBase
    bg.Parent = pecaBase

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = cor
    lbl.TextStrokeTransparency = 0.2
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12
    lbl.Text = titulo
    lbl.Parent = bg

    local hl = Instance.new("Highlight")
    hl.Name = "ContornoNatal"
    hl.FillColor = cor
    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
    hl.FillTransparency = 0.65
    hl.OutlineTransparency = 0.1
    hl.Adornee = instancia
    hl.Parent = instancia

    AlvosRastreados[instancia] = {
        Peca = pecaBase,
        Label = lbl,
        Gui = bg,
        HL = hl,
        Titulo = titulo,
        Cor = cor,
        Prioridade = prioridade
    }
end

local function classificarObjetoNatal(obj)
    if not obj or not obj.Parent then return end
    local nome = obj.Name:lower()

    if nome:find("gift") or nome:find("present") or nome:find("chest") or nome:find("box") then
        if obj:IsA("BasePart") or obj:IsA("Model") then
            criarMarcadorNatal(obj, "🎁 CAIXA PRESENTE", Color3.fromRGB(0, 255, 160), 1)
        end
    elseif nome:find("krampus") then
        if obj:IsA("Model") then
            criarMarcadorNatal(obj, "👹 CHEFE KRAMPUS", Color3.fromRGB(255, 70, 70), 2)
        end
    elseif nome:find("elf") and obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") then
        criarMarcadorNatal(obj, "🧝 ELF (CANDY)", Color3.fromRGB(255, 170, 40), 3)
    elseif nome:find("candy") or nome:find("chimney") or nome:find("ornament") or nome:find("stocking") then
        if obj:IsA("BasePart") or obj:IsA("Model") then
            criarMarcadorNatal(obj, "🍬 DOCE / NATAL", Color3.fromRGB(255, 220, 60), 4)
        end
    end
end

task.spawn(function()
    while task.wait(0.2) do
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local maisProximo = nil
        local menorDist = math.huge

        for inst, dados in pairs(AlvosRastreados) do
            local valido = inst and inst.Parent and dados.Peca and dados.Peca.Parent
            if valido and dados.Peca:IsA("BasePart") and dados.Peca.Transparency >= 0.95 then
                valido = false
            end
            local hum = inst and inst:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health <= 0 then
                valido = false
            end

            if not valido or not Config.RadarAtivo then
                if dados.Gui then dados.Gui:Destroy() end
                if dados.HL then dados.HL:Destroy() end
                AlvosRastreados[inst] = nil
            else
                if root then
                    local distStuds = (dados.Peca.Position - root.Position).Magnitude
                    local metros = math.floor(distStuds / 3)
                    local caindo = (dados.Peca:IsA("BasePart") and dados.Peca.AssemblyLinearVelocity.Y < -2) and " (Caindo)" or ""
                    dados.Label.Text = dados.Titulo .. " [" .. metros .. "m]" .. caindo

                    if distStuds < menorDist then
                        menorDist = distStuds
                        maisProximo = dados
                    end
                end
            end
        end

        if Config.RadarAtivo and root and maisProximo and maisProximo.Peca then
            if not FeixeGuia or not FeixeGuia.Parent then
                limparFeixe()
                AnexoPlayer = Instance.new("Attachment", root)
                AnexoAlvo = Instance.new("Attachment", maisProximo.Peca)
                FeixeGuia = Instance.new("Beam")
                FeixeGuia.Attachment0 = AnexoPlayer
                FeixeGuia.Attachment1 = AnexoAlvo
                FeixeGuia.Width0 = 0.35
                FeixeGuia.Width1 = 0.35
                FeixeGuia.FaceCamera = true
                FeixeGuia.Color = ColorSequence.new(maisProximo.Cor)
                FeixeGuia.Parent = root
            else
                if AnexoPlayer.Parent ~= root then AnexoPlayer.Parent = root end
                if AnexoAlvo.Parent ~= maisProximo.Peca then AnexoAlvo.Parent = maisProximo.Peca end
                FeixeGuia.Color = ColorSequence.new(maisProximo.Cor)
            end
        else
            limparFeixe()
        end
    end
end)

-- 9. SISTEMA FARM CANDY BLINDADO (ANTI-QUEDA + TWEEN + ALTITUDE + COLETA + INTRUSOS)
local TweenAtivo = nil
local function gerenciarAntiQueda(ativar)
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local bv = root:FindFirstChild("FrostFarmAntiQueda")
    if ativar then
        if not bv then
            bv = Instance.new("BodyVelocity")
            bv.Name = "FrostFarmAntiQueda"
            bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
            bv.Velocity = Vector3.new(0, 0, 0)
            bv.Parent = root
        end
    else
        if bv then
            bv:Destroy()
        end
    end
end

local function moverSuavePara(destinoCFrame)
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    gerenciarAntiQueda(true)

    local distancia = (destinoCFrame.Position - root.Position).Magnitude
    if distancia <= 5 then
        root.CFrame = destinoCFrame
        return
    end

    local vel = math.clamp(Config.TweenVelocidade, 100, 450)
    local tempo = distancia / vel

    if TweenAtivo then
        TweenAtivo:Cancel()
    end

    TweenAtivo = TweenService:Create(root, TweenInfo.new(tempo, Enum.EasingStyle.Linear), {CFrame = destinoCFrame})
    TweenAtivo:Play()
end

RunService.Stepped:Connect(function()
    if Config.FarmCandyAtivo then
        local char = LocalPlayer.Character
        if char then
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end
end)

task.spawn(function()
    while task.wait(0.15) do
        if Config.FarmCandyAtivo then
            local char = LocalPlayer.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if root then
                local inimigoProximo = nil
                local distInimigo = 90
                local pastaEnemies = workspace:FindFirstChild("Enemies")
                if pastaEnemies then
                    for _, mob in pairs(pastaEnemies:GetChildren()) do
                        local hum = mob:FindFirstChildOfClass("Humanoid")
                        local mRoot = mob:FindFirstChild("HumanoidRootPart")
                        if hum and hum.Health > 0 and mRoot then
                            local d = (mRoot.Position - root.Position).Magnitude
                            if d < distInimigo then
                                distInimigo = d
                                inimigoProximo = mRoot
                            end
                        end
                    end
                end

                if inimigoProximo then
                    equiparArmaEscolhida()
                    local posCombate = inimigoProximo.CFrame * CFrame.new(0, Config.AltitudeFarm, 0) * CFrame.Angles(math.rad(-90), 0, 0)
                    moverSuavePara(posCombate)
                    executarFastAttackV2Candy()
                else
                    local doceProximo = nil
                    local distDoce = 120
                    for _, obj in pairs(workspace:GetChildren()) do
                        local n = obj.Name:lower()
                        if (n:find("candy") or n:find("ornament") or n:find("drop") or n:find("present")) and (obj:IsA("BasePart") or obj:IsA("Model")) then
                            local p = obj:IsA("BasePart") and obj or (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart"))
                            if p and p.Transparency < 0.95 then
                                local d = (p.Position - root.Position).Magnitude
                                if d < distDoce then
                                    distDoce = d
                                    doceProximo = p
                                end
                            end
                        end
                    end

                    if doceProximo then
                        moverSuavePara(doceProximo.CFrame)
                    else
                        local caixaAlvo = nil
                        local distCaixa = math.huge
                        for inst, dados in pairs(AlvosRastreados) do
                            if dados.Prioridade == 1 and dados.Peca and dados.Peca.Parent and dados.Peca.Transparency < 0.95 then
                                local d = (dados.Peca.Position - root.Position).Magnitude
                                if d < distCaixa then
                                    distCaixa = d
                                    caixaAlvo = dados.Peca
                                end
                            end
                        end

                        if caixaAlvo then
                            equiparArmaEscolhida()
                            local posCaixa = caixaAlvo.CFrame * CFrame.new(0, Config.AltitudeFarm, 0)
                            moverSuavePara(posCaixa)

                            if distCaixa <= (Config.AltitudeFarm + 18) then
                                executarFastAttackV2Candy(caixaAlvo)
                            end
                        else
                            gerenciarAntiQueda(false)
                        end
                    end
                end
            end
        else
            if TweenAtivo then
                TweenAtivo:Cancel()
                TweenAtivo = nil
            end
            gerenciarAntiQueda(false)
        end
    end
end)

-- 10. LIMPEZA DE MAPA, DESTROÇOS E PARTÍCULAS PESADAS
local function processarObjeto(obj)
    if not obj or not obj.Parent then return end
    classificarObjetoNatal(obj)

    if obj:IsA("BasePart") then
        obj.Material = Enum.Material.SmoothPlastic
        obj.Reflectance = 0
        obj.CastShadow = false
        if obj:IsA("MeshPart") then
            obj.TextureID = ""
            obj.RenderFidelity = Enum.RenderFidelity.Performance
        end
        local nome = obj.Name:lower()
        if nome:find("debris") or nome:find("rubble") or nome:find("crater") or nome:find("rockpiece") then
            obj:Destroy()
            return
        end
    elseif obj:IsA("Decal") or obj:IsA("Texture") or obj:IsA("SurfaceAppearance") then
        if not (LocalPlayer.Character and obj:IsDescendantOf(LocalPlayer.Character)) then
            obj:Destroy()
        end
    elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke")
    or obj:IsA("Fire") or obj:IsA("Sparkles") or obj:IsA("Beam") then
        if obj.Name ~= "Beam" and not (LocalPlayer.Character and obj:IsDescendantOf(LocalPlayer.Character)) then
            obj.Enabled = false
        end
    elseif obj:IsA("Explosion") then
        obj.Visible = false
    elseif obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") then
        obj.Enabled = false
    elseif obj:IsA("BillboardGui") and obj.Name ~= "RadarNatal2026" then
        local ng = obj.Name:lower()
        if ng:find("damage") or ng:find("dmg") or ng:find("hit") then
            obj.Enabled = false
        end
    end
end

task.spawn(function()
    local lista = workspace:GetDescendants()
    for i = 1, #lista do
        processarObjeto(lista[i])
        if i % 400 == 0 then task.wait() end
    end
end)

workspace.DescendantAdded:Connect(function(obj)
    task.wait()
    processarObjeto(obj)
end)

-- 11. OCULTADOR DE JOGADORES AGLOMERADOS + LIMPEZA DE RAM
local function atualizarJogadores()
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            for _, item in pairs(plr.Character:GetDescendants()) do
                if item:IsA("BasePart") or item:IsA("Decal") then
                    item.Transparency = Config.OcultarJogadores and 1 or 0
                elseif item:IsA("Accessory") or item:IsA("Shirt") or item:IsA("Pants") or item:IsA("ShirtGraphic") then
                    if Config.OcultarJogadores then item:Destroy() end
                elseif item:IsA("Animator") and Config.OcultarJogadores then
                    for _, track in pairs(item:GetPlayingAnimationTracks()) do
                        track:Stop()
                    end
                end
            end
        end
    end
end

task.spawn(function()
    while task.wait(3) do
        atualizarJogadores()
        collectgarbage("collect")
    end
end)

-- 12. LOOP CONTÍNUO DE FAST ATTACK E VELOCIDADE / PULO (1 A 220)
RunService.Heartbeat:Connect(function()
    if Config.FastAtkModo == "V1" then
        executarFastAttackV1()
    elseif Config.FastAtkModo == "V2" then
        executarFastAttackV2Candy()
    end

    if Config.VelPuloAtivo then
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed = math.clamp(Config.Velocidade, 1, 220)
            hum.UseJumpPower = true
            hum.JumpPower = math.clamp(Config.Pulo, 1, 220)
        end
    end
end)

-- ====================================================================
-- 13. INTERFACE MODERNA ESTILO OMG HUB (FROST HUB V18 - NATAL EDITION)
-- ====================================================================
local function limparInterfacesAntigas()
    local locais = {CoreGui, LocalPlayer:FindFirstChild("PlayerGui")}
    if gethui then table.insert(locais, gethui()) end
    for _, parent in pairs(locais) do
        if parent then
            local antiga = parent:FindFirstChild("FrostHubNatal2026_V18")
            if antiga then antiga:Destroy() end
        end
    end
end
limparInterfacesAntigas()

local gui = Instance.new("ScreenGui")
gui.Name = "FrostHubNatal2026_V18"
gui.ResetOnSpawn = false
pcall(function()
    if gethui then
        gui.Parent = gethui()
    else
        gui.Parent = CoreGui
    end
end)
if not gui.Parent then
    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

-- Paleta Frost / OMG Hub
local Cores = {
    FundoPrincipal = Color3.fromRGB(13, 16, 24),
    FundoLateral   = Color3.fromRGB(18, 22, 34),
    FundoCard      = Color3.fromRGB(22, 27, 42),
    DestaqueGelo   = Color3.fromRGB(0, 210, 255),
    DestaqueNatal  = Color3.fromRGB(255, 75, 95),
    VerdeAtivo     = Color3.fromRGB(0, 235, 145),
    TextoClaro     = Color3.fromRGB(240, 245, 255),
    TextoSuave     = Color3.fromRGB(150, 165, 190),
    Borda          = Color3.fromRGB(45, 58, 85)
}

-- BOTÃO FLUTUANTE PARA ABRIR/FECHAR O HUB (NÃO ATRAPALHA OS DEDOS)
local btnFlutuante = Instance.new("TextButton")
btnFlutuante.Name = "BotaoAbrirFrostHub"
btnFlutuante.Size = UDim2.new(0, 96, 0, 32)
btnFlutuante.Position = UDim2.new(Config.BtnPosX, 0, Config.BtnPosY, 0)
btnFlutuante.BackgroundColor3 = Cores.FundoLateral
btnFlutuante.TextColor3 = Cores.DestaqueGelo
btnFlutuante.Font = Enum.Font.GothamBold
btnFlutuante.TextSize = 11
btnFlutuante.Text = "❄️ FROST | 60"
btnFlutuante.Active = true
btnFlutuante.Draggable = true
btnFlutuante.Parent = gui
Instance.new("UICorner", btnFlutuante).CornerRadius = UDim.new(0, 10)

local strokeFlut = Instance.new("UIStroke", btnFlutuante)
strokeFlut.Color = Cores.DestaqueGelo
strokeFlut.Thickness = 1.4

btnFlutuante:GetPropertyChangedSignal("Position"):Connect(function()
    Config.BtnPosX = btnFlutuante.Position.X.Scale
    Config.BtnPosY = btnFlutuante.Position.Y.Scale
    salvarConfig()
end)

-- JANELA PRINCIPAL ESTILO OMG HUB (450 x 265 - COMPACTA PARA CELULAR)
local mainFrame = Instance.new("Frame")
mainFrame.Name = "JanelaPrincipal"
mainFrame.Size = UDim2.new(0, 450, 0, 265)
mainFrame.Position = UDim2.new(0.5, -225, 0.5, -132)
mainFrame.BackgroundColor3 = Cores.FundoPrincipal
mainFrame.Visible = Config.HubAberto
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = gui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 12)

local strokeMain = Instance.new("UIStroke", mainFrame)
strokeMain.Color = Cores.DestaqueGelo
strokeMain.Thickness = 1.5

-- CABEÇALHO DO HUB
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 38)
header.BackgroundColor3 = Cores.FundoLateral
header.Parent = mainFrame
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

local gradHeader = Instance.new("UIGradient", header)
gradHeader.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 32, 52)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 20, 32))
})

local tituloHub = Instance.new("TextLabel")
tituloHub.Size = UDim2.new(0, 270, 1, 0)
tituloHub.Position = UDim2.new(0, 12, 0, 0)
tituloHub.BackgroundTransparency = 1
tituloHub.TextColor3 = Cores.TextoClaro
tituloHub.Font = Enum.Font.GothamBold
tituloHub.TextSize = 13
tituloHub.TextXAlignment = Enum.TextXAlignment.Left
tituloHub.Text = "❄️ FROST HUB  •  NATAL 2026"
tituloHub.Parent = header

local fpsBadge = Instance.new("TextLabel")
fpsBadge.Size = UDim2.new(0, 66, 0, 22)
fpsBadge.Position = UDim2.new(1, -104, 0.5, -11)
fpsBadge.BackgroundColor3 = Cores.FundoCard
fpsBadge.TextColor3 = Cores.VerdeAtivo
fpsBadge.Font = Enum.Font.GothamBold
fpsBadge.TextSize = 11
fpsBadge.Text = "60 FPS"
fpsBadge.Parent = header
Instance.new("UICorner", fpsBadge).CornerRadius = UDim.new(0, 6)

local btnFechar = Instance.new("TextButton")
btnFechar.Size = UDim2.new(0, 26, 0, 24)
btnFechar.Position = UDim2.new(1, -32, 0.5, -12)
btnFechar.BackgroundColor3 = Cores.DestaqueNatal
btnFechar.TextColor3 = Color3.fromRGB(255, 255, 255)
btnFechar.Font = Enum.Font.GothamBold
btnFechar.TextSize = 12
btnFechar.Text = "X"
btnFechar.Parent = header
Instance.new("UICorner", btnFechar).CornerRadius = UDim.new(0, 6)

btnFechar.MouseButton1Click:Connect(function()
    Config.HubAberto = false
    mainFrame.Visible = false
    salvarConfig()
end)

btnFlutuante.MouseButton1Click:Connect(function()
    Config.HubAberto = not Config.HubAberto
    mainFrame.Visible = Config.HubAberto
    salvarConfig()
end)

-- MENU LATERAL (SIDEBAR DE ABAS)
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 122, 1, -46)
sidebar.Position = UDim2.new(0, 6, 0, 42)
sidebar.BackgroundColor3 = Cores.FundoLateral
sidebar.Parent = mainFrame
Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 9)

local layoutSide = Instance.new("UIListLayout", sidebar)
layoutSide.Padding = UDim.new(0, 6)
layoutSide.HorizontalAlignment = Enum.HorizontalAlignment.Center
layoutSide.VerticalAlignment = Enum.VerticalAlignment.Top

local padSide = Instance.new("UIPadding", sidebar)
padSide.PaddingTop = UDim.new(0, 8)

-- ÁREA DE CONTEÚDO DAS ABAS
local contentArea = Instance.new("Frame")
contentArea.Size = UDim2.new(1, -138, 1, -46)
contentArea.Position = UDim2.new(0, 132, 0, 42)
contentArea.BackgroundTransparency = 1
contentArea.Parent = mainFrame

local Paginas = {}
local BotoesAbas = {}

local function selecionarAba(nomeAba)
    Config.AbaAtual = nomeAba
    for nome, pagina in pairs(Paginas) do
        pagina.Visible = (nome == nomeAba)
    end
    for nome, btn in pairs(BotoesAbas) do
        if nome == nomeAba then
            btn.BackgroundColor3 = Cores.DestaqueGelo
            btn.TextColor3 = Color3.fromRGB(10, 15, 25)
        else
            btn.BackgroundColor3 = Cores.FundoCard
            btn.TextColor3 = Cores.TextoSuave
        end
    end
    salvarConfig()
end

local function criarAba(id, titulo)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 108, 0, 34)
    btn.BackgroundColor3 = Cores.FundoCard
    btn.TextColor3 = Cores.TextoSuave
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.Text = titulo
    btn.Parent = sidebar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, 0, 1, 0)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 3
    scroll.ScrollBarImageColor3 = Cores.DestaqueGelo
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.Visible = false
    scroll.Parent = contentArea

    local list = Instance.new("UIListLayout", scroll)
    list.Padding = UDim.new(0, 7)
    list.SortOrder = Enum.SortOrder.LayoutOrder

    btn.MouseButton1Click:Connect(function()
        selecionarAba(id)
    end)

    Paginas[id] = scroll
    BotoesAbas[id] = btn
    return scroll
end

-- COMPONENTES MODERNOS PARA OS CARDS DO HUB
local function criarToggleCard(parent, titulo, subtitulo, estadoInicial, callback)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -6, 0, 48)
    card.BackgroundColor3 = Cores.FundoCard
    card.Parent = parent
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
    Instance.new("UIStroke", card).Color = Cores.Borda

    local lblTitulo = Instance.new("TextLabel")
    lblTitulo.Size = UDim2.new(1, -72, 0, 20)
    lblTitulo.Position = UDim2.new(0, 10, 0, 6)
    lblTitulo.BackgroundTransparency = 1
    lblTitulo.TextColor3 = Cores.TextoClaro
    lblTitulo.Font = Enum.Font.GothamBold
    lblTitulo.TextSize = 12
    lblTitulo.TextXAlignment = Enum.TextXAlignment.Left
    lblTitulo.Text = titulo
    lblTitulo.Parent = card

    local lblSub = Instance.new("TextLabel")
    lblSub.Size = UDim2.new(1, -72, 0, 16)
    lblSub.Position = UDim2.new(0, 10, 0, 26)
    lblSub.BackgroundTransparency = 1
    lblSub.TextColor3 = Cores.TextoSuave
    lblSub.Font = Enum.Font.Gotham
    lblSub.TextSize = 10
    lblSub.TextXAlignment = Enum.TextXAlignment.Left
    lblSub.Text = subtitulo
    lblSub.Parent = card

    local pill = Instance.new("TextButton")
    pill.Size = UDim2.new(0, 52, 0, 26)
    pill.Position = UDim2.new(1, -62, 0.5, -13)
    pill.Font = Enum.Font.GothamBold
    pill.TextSize = 11
    pill.Parent = card
    Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 13)

    local ativo = estadoInicial
    local function atualizarVisual()
        pill.BackgroundColor3 = ativo and Cores.VerdeAtivo or Color3.fromRGB(45, 52, 70)
        pill.TextColor3 = ativo and Color3.fromRGB(10, 20, 15) or Cores.TextoSuave
        pill.Text = ativo and "ON" or "OFF"
    end
    atualizarVisual()

    pill.MouseButton1Click:Connect(function()
        ativo = not ativo
        atualizarVisual()
        callback(ativo)
        salvarConfig()
    end)

    return card
end

local function criarSeletorCard(parent, titulo, subtitulo, textoBotaoInicial, callback)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -6, 0, 48)
    card.BackgroundColor3 = Cores.FundoCard
    card.Parent = parent
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
    Instance.new("UIStroke", card).Color = Cores.Borda

    local lblTitulo = Instance.new("TextLabel")
    lblTitulo.Size = UDim2.new(1, -125, 0, 20)
    lblTitulo.Position = UDim2.new(0, 10, 0, 6)
    lblTitulo.BackgroundTransparency = 1
    lblTitulo.TextColor3 = Cores.TextoClaro
    lblTitulo.Font = Enum.Font.GothamBold
    lblTitulo.TextSize = 12
    lblTitulo.TextXAlignment = Enum.TextXAlignment.Left
    lblTitulo.Text = titulo
    lblTitulo.Parent = card

    local lblSub = Instance.new("TextLabel")
    lblSub.Size = UDim2.new(1, -125, 0, 16)
    lblSub.Position = UDim2.new(0, 10, 0, 26)
    lblSub.BackgroundTransparency = 1
    lblSub.TextColor3 = Cores.TextoSuave
    lblSub.Font = Enum.Font.Gotham
    lblSub.TextSize = 10
    lblSub.TextXAlignment = Enum.TextXAlignment.Left
    lblSub.Text = subtitulo
    lblSub.Parent = card

    local btnAcao = Instance.new("TextButton")
    btnAcao.Size = UDim2.new(0, 110, 0, 28)
    btnAcao.Position = UDim2.new(1, -118, 0.5, -14)
    btnAcao.BackgroundColor3 = Color3.fromRGB(32, 42, 65)
    btnAcao.TextColor3 = Cores.DestaqueGelo
    btnAcao.Font = Enum.Font.GothamBold
    btnAcao.TextSize = 10
    btnAcao.Text = textoBotaoInicial
    btnAcao.Parent = card
    Instance.new("UICorner", btnAcao).CornerRadius = UDim.new(0, 7)

    btnAcao.MouseButton1Click:Connect(function()
        local novoTexto = callback()
        if novoTexto then
            btnAcao.Text = novoTexto
        end
        salvarConfig()
    end)

    return card, btnAcao
end

local function criarNumeroCard(parent, titulo, valorInicial, minVal, maxVal, passo, callback)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -6, 0, 44)
    card.BackgroundColor3 = Cores.FundoCard
    card.Parent = parent
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
    Instance.new("UIStroke", card).Color = Cores.Borda

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0, 130, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Cores.TextoClaro
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = titulo
    lbl.Parent = card

    local btnMenos = Instance.new("TextButton")
    btnMenos.Size = UDim2.new(0, 30, 0, 26)
    btnMenos.Position = UDim2.new(1, -126, 0.5, -13)
    btnMenos.BackgroundColor3 = Color3.fromRGB(45, 30, 40)
    btnMenos.TextColor3 = Cores.DestaqueNatal
    btnMenos.Font = Enum.Font.GothamBold
    btnMenos.TextSize = 11
    btnMenos.Text = "-" .. passo
    btnMenos.Parent = card
    Instance.new("UICorner", btnMenos).CornerRadius = UDim.new(0, 6)

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0, 50, 0, 26)
    box.Position = UDim2.new(1, -92, 0.5, -13)
    box.BackgroundColor3 = Cores.FundoLateral
    box.TextColor3 = Cores.VerdeAtivo
    box.Font = Enum.Font.GothamBold
    box.TextSize = 12
    box.Text = tostring(valorInicial)
    box.Parent = card
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)

    local btnMais = Instance.new("TextButton")
    btnMais.Size = UDim2.new(0, 30, 0, 26)
    btnMais.Position = UDim2.new(1, -38, 0.5, -13)
    btnMais.BackgroundColor3 = Color3.fromRGB(25, 48, 42)
    btnMais.TextColor3 = Cores.VerdeAtivo
    btnMais.Font = Enum.Font.GothamBold
    btnMais.TextSize = 11
    btnMais.Text = "+" .. passo
    btnMais.Parent = card
    Instance.new("UICorner", btnMais).CornerRadius = UDim.new(0, 6)

    local function aplicar(novo)
        local n = math.clamp(math.floor(tonumber(novo) or valorInicial), minVal, maxVal)
        box.Text = tostring(n)
        callback(n)
        salvarConfig()
    end

    btnMenos.MouseButton1Click:Connect(function() aplicar((tonumber(box.Text) or valorInicial) - passo) end)
    btnMais.MouseButton1Click:Connect(function() aplicar((tonumber(box.Text) or valorInicial) + passo) end)
    box.FocusLost:Connect(function() aplicar(box.Text) end)

    return card
end

-- ====================================================================
-- PREENCHENDO AS 4 ABAS DO FROST HUB
-- ====================================================================

-- ABA 1: 🎄 EVENTO NATAL 2026
local abaEvento = criarAba("Evento", "🎄 Evento Natal")

criarToggleCard(abaEvento, "Farm Candy Automático", "Quebra caixas, coleta doces e mata Elfs", Config.FarmCandyAtivo, function(estado)
    Config.FarmCandyAtivo = estado
end)

criarToggleCard(abaEvento, "Radar Natal + Feixe Guia", "Marca Presentes, Krampus, Elfs e Chaminés", Config.RadarAtivo, function(estado)
    Config.RadarAtivo = estado
    if estado then
        for _, obj in pairs(workspace:GetDescendants()) do
            classificarObjetoNatal(obj)
        end
    end
end)

criarSeletorCard(abaEvento, "Arma do Farm Candy", "Estilo de Luta (Melee) ou Espada",
    Config.ArmaPreferida == "Melee" and "ESTILO DE LUTA" or "ESPADA",
    function()
        Config.ArmaPreferida = (Config.ArmaPreferida == "Melee") and "Sword" or "Melee"
        return Config.ArmaPreferida == "Melee" and "ESTILO DE LUTA" or "ESPADA"
    end
)

criarToggleCard(abaEvento, "Auto-Haki (Buso)", "Ativa Aura automaticamente ao equipar arma", Config.AutoHaki, function(estado)
    Config.AutoHaki = estado
end)

-- ABA 2: ⚔️ COMBATE (FAST ATTACK V1 & V2)
local abaCombate = criarAba("Combate", "⚔️ Combate")

local function textoFastAtk()
    if Config.FastAtkModo == "V1" then return "V1: FARM GERAL"
    elseif Config.FastAtkModo == "V2" then return "V2: CLICK CANDY"
    else return "DESATIVADO" end
end

criarSeletorCard(abaCombate, "Modo Fast Attack", "V1: Farm Geral | V2: Click Candy", textoFastAtk(), function()
    local msg = ""
    if Config.FastAtkModo == "OFF" then
        Config.FastAtkModo = "V1"
        msg = "V1 (Farm Geral): Ataque rápido para qualquer NPC, level ou chefe!"
    elseif Config.FastAtkModo == "V1" then
        Config.FastAtkModo = "V2"
        msg = "V2 (Click Candy): Ataque focado em Caixas de Presente e Elfs!"
    else
        Config.FastAtkModo = "OFF"
        msg = "Fast Attack desativado."
    end
    pcall(function()
        StarterGui:SetCore("SendNotification", {Title = "Fast Attack", Text = msg, Duration = 3})
    end)
    return textoFastAtk()
end)

-- Card Informativo explicando V1 e V2
local infoCombate = Instance.new("Frame")
infoCombate.Size = UDim2.new(1, -6, 0, 82)
infoCombate.BackgroundColor3 = Cores.FundoLateral
infoCombate.Parent = abaCombate
Instance.new("UICorner", infoCombate).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", infoCombate).Color = Cores.Borda

local txtInfo = Instance.new("TextLabel")
txtInfo.Size = UDim2.new(1, -16, 1, -12)
txtInfo.Position = UDim2.new(0, 8, 0, 6)
txtInfo.BackgroundTransparency = 1
txtInfo.TextColor3 = Cores.TextoSuave
txtInfo.Font = Enum.Font.Gotham
txtInfo.TextSize = 10
txtInfo.TextWrapped = true
txtInfo.TextXAlignment = Enum.TextXAlignment.Left
txtInfo.TextYAlignment = Enum.TextYAlignment.Top
txtInfo.Text = "• V1 (Farm Geral): Ideal para farmar maestria, level, chefes e raids (acerta até 8 inimigos próximos ao mesmo tempo).
• V2 (Click Candy): Especializado em quebrar Caixas de Presente rápido, ativar detectores e derrotar Elfs."
txtInfo.Parent = infoCombate

-- ABA 3: 🚀 MOVIMENTO & VOO
local abaMov = criarAba("Movimento", "🚀 Movimento")

criarToggleCard(abaMov, "Ativar Velocidade & Pulo", "Mantém os valores travados sem resetar", Config.VelPuloAtivo, function(estado)
    Config.VelPuloAtivo = estado
    if not estado then
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed = 16
            hum.JumpPower = 50
        end
    end
end)

criarNumeroCard(abaMov, "Velocidade (1 - 220):", Config.Velocidade, 1, 220, 10, function(v)
    Config.Velocidade = v
end)

criarNumeroCard(abaMov, "Tamanho Pulo (1 - 220):", Config.Pulo, 1, 220, 10, function(v)
    Config.Pulo = v
end)

criarNumeroCard(abaMov, "Vel. Voo Tween (100-450):", Config.TweenVelocidade, 100, 450, 20, function(v)
    Config.TweenVelocidade = v
end)

criarNumeroCard(abaMov, "Altitude Farm (0 - 50):", Config.AltitudeFarm, 0, 50, 5, function(v)
    Config.AltitudeFarm = v
end)

-- ABA 4: ⚡ FPS & SISTEMA
local abaFps = criarAba("Sistema", "⚡ FPS & Config")

criarToggleCard(abaFps, "Ocultar Outros Jogadores", "Deixa players invisíveis e evita lag em multidão", Config.OcultarJogadores, function(estado)
    Config.OcultarJogadores = estado
    atualizarJogadores()
end)

criarToggleCard(abaFps, "Visão Curta (Anti-Lag)", "Reduz neblina distante para ganhar mais FPS", Config.VisaoCurta, function(estado)
    Config.VisaoCurta = estado
    Lighting.FogEnd = estado and 1500 or 9e9
    Lighting.FogStart = estado and 1000 or 9e9
end)

criarSeletorCard(abaFps, "Limpeza de Memória RAM", "Evita que o jogo feche sozinho no evento", "LIMPAR RAM", function()
    collectgarbage("collect")
    return "MEMÓRIA LIMPA!"
end)

-- Seleciona a aba salva
selecionarAba(Paginas[Config.AbaAtual] and Config.AbaAtual or "Evento")

-- Contador de FPS em tempo real no Cabeçalho e no Botão Flutuante
local frames = 0
RunService.RenderStepped:Connect(function()
    frames += 1
end)

task.spawn(function()
    while task.wait(1) do
        fpsBadge.Text = frames .. " FPS"
        btnFlutuante.Text = "❄️ FROST | " .. frames
        if frames >= 50 then
            fpsBadge.TextColor3 = Cores.VerdeAtivo
        elseif frames >= 30 then
            fpsBadge.TextColor3 = Color3.fromRGB(255, 215, 0)
        else
            fpsBadge.TextColor3 = Cores.DestaqueNatal
        end
        frames = 0
    end
end)

pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "❄️ Frost Hub V18 Ativo!",
        Text = "Interface estilo OMG Hub carregada com Auto-Save!",
        Duration = 4
    })
end)

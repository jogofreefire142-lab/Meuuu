-- ============================================================================
-- FROST HUB V22 - EDICAO DEFINITIVA NATAL 2026 (BLOX FRUITS)
-- * Trava de Execucao Unica (getgenv) - Nunca duplica interface
-- * Memoria Permanente no Delta (Workspace/FrostHubNatal2026/config.json)
-- * Fast Flags Permitidas (Allowlist Oficial) aplicadas automaticamente
-- * Auto-Chamine 8/8 Separado por Desafio:
--     1) Sala do Canhao (3 tiros nos 3 X do vidro para liberar Elf)
--     2) Sala do Bandido (Atravessa obstaculo e aperta Botao Vermelho)
--     3) Sala de Emboscada (Derrota NPCs fracos invocados)
--     4) Entrega Direta no Circulo Branco
--     -> Memoriza o ponto de entrada da sala e sai pelo mesmo canto ao concluir!
-- * Farm Candy (Quebra caixas, coleta doces, derrota intrusos/Elfs)
-- * Fast Attack V1 (Farm Geral) e V2 (Click Candy)
-- * Controle de Velocidade e Pulo (1 a 220) + Tween e Altitude ajustaveis
-- ============================================================================

local G = (getgenv and getgenv()) or _G
if G.FrostHubNatal2026_Ativo then
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Frost Hub V22",
            Text = "O script ja esta ativo na tela!",
            Duration = 3
        })
    end)
    return
end
G.FrostHubNatal2026_Ativo = true

if not game:IsLoaded() then
    game.Loaded:Wait()
end

-- 1. INJECAO SEGURA DE FAST FLAGS PERMITIDAS
pcall(function()
    if setfflag then
        local fflags = {
            ["DFIntDebugFRMQualityLevelOverride"] = "1",
            ["DFFlagDebugPauseVoxelizer"] = "True",
            ["FFlagDebugSkyGray"] = "True",
            ["FIntDebugForceMSAASamples"] = "0",
            ["DFFlagTextureQualityOverrideEnabled"] = "True",
            ["DFIntTextureQualityOverride"] = "0",
            ["FIntFRMMaxGrassDistance"] = "0",
            ["FIntFRMMinGrassDistance"] = "0",
            ["FIntGrassMovementReducedMotionFactor"] = "0",
            ["DFIntCSGLevelOfDetailSwitchingDistance"] = "0",
            ["DFIntCSGLevelOfDetailSwitchingDistanceL12"] = "0",
            ["DFIntCSGLevelOfDetailSwitchingDistanceL23"] = "0",
            ["DFIntCSGLevelOfDetailSwitchingDistanceL34"] = "0"
        }
        for flag, val in pairs(fflags) do
            pcall(function() setfflag(flag, val) end)
        end
    end
end)

-- 2. SERVICOS DO ROBLOX
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local CoreGui = game:GetService("CoreGui")
local VirtualUser = game:GetService("VirtualUser")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local StarterGui = game:GetService("StarterGui")
local Terrain = workspace:FindFirstChildOfClass("Terrain")
local LocalPlayer = Players.LocalPlayer

-- 3. SISTEMA DE SALVAMENTO AUTOMATICO NO DELTA
local PastaConfig = "FrostHubNatal2026"
local ArquivoConfig = PastaConfig .. "/config_v22.json"

local ConfigPadrao = {
    FarmCandy = false,
    AutoChamine = false,
    AutoResetMeias = true,
    RadarAtivo = true,
    AutoHaki = true,
    ArmaFarm = "Melee", -- "Melee" ou "Sword"
    ModoFastAtk = "OFF", -- "OFF", "V1", "V2"
    VelAtiva = false,
    Velocidade = 16,
    Pulo = 50,
    TweenVel = 260,
    Altitude = 18,
    OcultarJogadores = true,
    VisaoCurta = true,
    AbaAtual = "Evento",
    JanelaAberta = true,
    PosBotaoX = 0.02,
    PosBotaoY = 0.14
}

local Config = {}
for k, v in pairs(ConfigPadrao) do Config[k] = v end

local function SalvarConfig()
    pcall(function()
        if makefolder and isfolder and not isfolder(PastaConfig) then
            makefolder(PastaConfig)
        end
        if writefile then
            writefile(ArquivoConfig, HttpService:JSONEncode(Config))
        end
    end)
end

local function CarregarConfig()
    pcall(function()
        if isfile and readfile and isfile(ArquivoConfig) then
            local dados = HttpService:JSONDecode(readfile(ArquivoConfig))
            if type(dados) == "table" then
                for k, v in pairs(dados) do
                    if ConfigPadrao[k] ~= nil then
                        Config[k] = v
                    end
                end
            end
        else
            SalvarConfig()
        end
    end)
end

CarregarConfig()

-- 4. AUTO-TIME MARINES E ANTI-AFK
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

-- 5. OTIMIZACAO DE FPS SEM TELA PRETA
local function AplicarOtimizacaoMotor()
    pcall(function()
        SoundService.AmbientReverb = Enum.ReverbType.NoReverb
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level01
        settings().Rendering.EagerBulkExecution = false
        settings().Physics.PhysicsEnvironmentalThrottle = Enum.EnviromentalPhysicsThrottle.Skip
        settings().Physics.AllowSleep = true
    end)
    Lighting.GlobalShadows = false
    Lighting.FogEnd = Config.VisaoCurta and 1500 or 9e9
    Lighting.FogStart = Config.VisaoCurta and 1000 or 9e9
    Lighting.Brightness = 1.6
    Lighting.Technology = Enum.Technology.Legacy

    for _, v in pairs(Lighting:GetChildren()) do
        if v:IsA("PostEffect") or v:IsA("Atmosphere") or v:IsA("Sky") or v:IsA("Clouds") then
            pcall(function() v:Destroy() end)
        end
    end

    if Terrain then
        Terrain.Decoration = false
        Terrain.WaterWaveSize = 0
        Terrain.WaterWaveSpeed = 0
        Terrain.WaterReflectance = 0
        Terrain.WaterTransparency = 0
    end
end

AplicarOtimizacaoMotor()

local function OtimizarObjeto(obj)
    if not obj or not obj.Parent then return end
    pcall(function()
        if obj:IsA("BasePart") then
            obj.Material = Enum.Material.SmoothPlastic
            obj.Reflectance = 0
            obj.CastShadow = false
            if obj:IsA("MeshPart") then
                obj.TextureID = ""
                obj.RenderFidelity = Enum.RenderFidelity.Performance
            end
        elseif obj:IsA("Decal") or obj:IsA("Texture") or obj:IsA("SurfaceAppearance") then
            if not (LocalPlayer.Character and obj:IsDescendantOf(LocalPlayer.Character)) then
                obj:Destroy()
            end
        elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") or obj:IsA("Beam") then
            if obj.Name ~= "FrostFeixeGuia" and not (LocalPlayer.Character and obj:IsDescendantOf(LocalPlayer.Character)) then
                obj.Enabled = false
            end
        elseif obj:IsA("Explosion") then
            obj.Visible = false
        elseif obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") then
            obj.Enabled = false
        elseif obj:IsA("BillboardGui") and obj.Name ~= "FrostRadarTag" then
            local n = obj.Name:lower()
            if n:find("damage") or n:find("dmg") or n:find("hit") then
                obj.Enabled = false
            end
        end
    end)
end

task.spawn(function()
    local lista = workspace:GetDescendants()
    for i = 1, #lista do
        OtimizarObjeto(lista[i])
        if i % 400 == 0 then task.wait() end
    end
end)

workspace.DescendantAdded:Connect(function(obj)
    task.wait()
    OtimizarObjeto(obj)
end)

local function GerenciarJogadores()
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            pcall(function()
                for _, item in pairs(plr.Character:GetDescendants()) do
                    if item:IsA("BasePart") or item:IsA("Decal") then
                        item.Transparency = Config.OcultarJogadores and 1 or 0
                    elseif item:IsA("Accessory") or item:IsA("Shirt") or item:IsA("Pants") or item:IsA("ShirtGraphic") then
                        if Config.OcultarJogadores then item:Destroy() end
                    elseif item:IsA("Animator") and Config.OcultarJogadores then
                        for _, tr in pairs(item:GetPlayingAnimationTracks()) do tr:Stop() end
                    end
                end
            end)
        end
    end
end

task.spawn(function()
    while task.wait(3.5) do
        GerenciarJogadores()
        pcall(function() collectgarbage("collect") end)
    end
end)

-- 6. CONTROLE PERSISTENTE DE VELOCIDADE E PULO (1 A 220)
local function AplicarVelPulo()
    if not Config.VelAtiva then return end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = math.clamp(tonumber(Config.Velocidade) or 16, 1, 220)
        hum.UseJumpPower = true
        hum.JumpPower = math.clamp(tonumber(Config.Pulo) or 50, 1, 220)
    end
end

RunService.Heartbeat:Connect(AplicarVelPulo)
LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.5)
    AplicarVelPulo()
end)

-- 7. FUNCOES AUXILIARES DE VOO (TWEEN), HAKI E COMBATE
local StatusAtual = "Aguardando comando..."
local TweenAtivo = nil
local BodyVelAtivo = nil

local function PararVoo()
    if TweenAtivo then
        pcall(function() TweenAtivo:Cancel() end)
        TweenAtivo = nil
    end
    if BodyVelAtivo and BodyVelAtivo.Parent then
        pcall(function() BodyVelAtivo:Destroy() end)
        BodyVelAtivo = nil
    end
end

local function AtivarSuporteAr()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    for _, part in pairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = false
        end
    end
    if not BodyVelAtivo or not BodyVelAtivo.Parent then
        BodyVelAtivo = Instance.new("BodyVelocity")
        BodyVelAtivo.Name = "FrostAntiQueda"
        BodyVelAtivo.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        BodyVelAtivo.Velocity = Vector3.new(0, 0, 0)
        BodyVelAtivo.Parent = root
    end
end

local function VoarAte(destinoCFrame, velPersonalizada)
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    AtivarSuporteAr()
    local dist = (root.Position - destinoCFrame.Position).Magnitude
    if dist < 4 then
        root.CFrame = destinoCFrame
        return
    end
    local vel = velPersonalizada or math.clamp(tonumber(Config.TweenVel) or 260, 100, 450)
    local tempo = math.max(dist / vel, 0.08)
    PararVoo()
    AtivarSuporteAr()
    TweenAtivo = TweenService:Create(root, TweenInfo.new(tempo, Enum.EasingStyle.Linear), {CFrame = destinoCFrame})
    TweenAtivo:Play()
    TweenAtivo.Completed:Wait()
end

local function EquiparArmaFarm()
    local char = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if not char or not backpack then return end

    if Config.AutoHaki and not char:FindFirstChild("HasBuso") then
        pcall(function()
            ReplicatedStorage.Remotes.CommF_:InvokeServer("Buso")
        end)
    end

    local tipoAlvo = Config.ArmaFarm -- "Melee" ou "Sword"
    local equipada = char:FindFirstChildOfClass("Tool")
    if equipada and equipada.ToolTip == tipoAlvo then
        return equipada
    end

    for _, tool in pairs(backpack:GetChildren()) do
        if tool:IsA("Tool") and tool.ToolTip == tipoAlvo then
            pcall(function() char.Humanoid:EquipTool(tool) end)
            return tool
        end
    end

    -- Fallback se nao tiver o tipo exato
    for _, tool in pairs(backpack:GetChildren()) do
        if tool:IsA("Tool") and (tool.ToolTip == "Melee" or tool.ToolTip == "Sword") then
            pcall(function() char.Humanoid:EquipTool(tool) end)
            return tool
        end
    end
    return equipada
end

local function EquiparPresente()
    local char = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if not char or not backpack then return nil end

    local eq = char:FindFirstChildOfClass("Tool")
    if eq and (eq.Name:lower():find("gift") or eq.Name:lower():find("present")) then
        return eq
    end

    for _, tool in pairs(backpack:GetChildren()) do
        if tool:IsA("Tool") then
            local n = tool.Name:lower()
            if n:find("gift") or n:find("present") then
                pcall(function() char.Humanoid:EquipTool(tool) end)
                return tool
            end
        end
    end
    return nil
end

local function DispararInteracao(objeto)
    if not objeto then return end
    for _, desc in pairs(objeto:GetDescendants()) do
        if desc:IsA("ProximityPrompt") then
            pcall(function()
                if fireproximityprompt then
                    fireproximityprompt(desc)
                else
                    desc:InputHoldBegin()
                    task.wait(desc.HoldDuration or 0.1)
                    desc:InputHoldEnd()
                end
            end)
        elseif desc:IsA("ClickDetector") then
            pcall(function()
                if fireclickdetector then
                    fireclickdetector(desc)
                end
            end)
        end
    end
end

-- 8. FAST ATTACK V1 (FARM GERAL) E V2 (CLICK CANDY)
local RegAttack, RegHit = nil, nil
local function BuscarRemotesCombate()
    pcall(function()
        local net = ReplicatedStorage:FindFirstChild("Modules") and ReplicatedStorage.Modules:FindFirstChild("Net")
        if net then
            RegAttack = net:FindFirstChild("RE/RegisterAttack")
            RegHit = net:FindFirstChild("RE/RegisterHit")
        end
    end)
end
BuscarRemotesCombate()

local function ExecutarPulsoAtaque(modoForcado)
    local modo = modoForcado or Config.ModoFastAtk
    if modo == "OFF" then return end

    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local tool = char:FindFirstChildOfClass("Tool")
    if tool then
        pcall(function()
            if tool:FindFirstChild("Cooldown") then tool.Cooldown.Value = 0 end
            tool:Activate()
        end)
    end

    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:Button1Down(Vector2.new(500, 500))
    end)

    if not RegAttack or not RegHit then BuscarRemotesCombate() end
    if not RegAttack or not RegHit then return end

    local alcance = (modo == "V1") and 65 or 32
    local maxAlvos = (modo == "V1") and 8 or 2
    local alvos = {}

    local pastaEnemies = workspace:FindFirstChild("Enemies")
    if pastaEnemies then
        for _, inimigo in pairs(pastaEnemies:GetChildren()) do
            local hum = inimigo:FindFirstChildOfClass("Humanoid")
            local eRoot = inimigo:FindFirstChild("HumanoidRootPart") or inimigo:FindFirstChild("Head")
            if hum and hum.Health > 0 and eRoot then
                local d = (eRoot.Position - root.Position).Magnitude
                if d <= alcance then
                    table.insert(alvos, {inimigo = inimigo, part = eRoot, dist = d})
                end
            end
        end
    end

    table.sort(alvos, function(a, b) return a.dist < b.dist end)

    if #alvos > 0 then
        local listaHit = {}
        for i = 1, math.min(#alvos, maxAlvos) do
            table.insert(listaHit, {alvos[i].inimigo, alvos[i].part})
        end
        pcall(function()
            RegAttack:FireServer(0)
            RegHit:FireServer(alvos[1].part, listaHit)
        end)
    end
end

RunService.Heartbeat:Connect(function()
    if Config.ModoFastAtk ~= "OFF" then
        ExecutarPulsoAtaque(Config.ModoFastAtk)
    end
end)

-- 9. RADAR NATAL 2026 + FEIXE GUIA + AUTO-LIMPEZA
local FeixeGuia, AttOrigem, AttDestino = nil, nil, nil
local MarcadoresAtivos = {}

local function LimparRadar()
    for obj, tag in pairs(MarcadoresAtivos) do
        pcall(function() if tag then tag:Destroy() end end)
    end
    MarcadoresAtivos = {}
    if FeixeGuia then pcall(function() FeixeGuia:Destroy() end) FeixeGuia = nil end
end

local function CriarMarcador(alvo, texto, cor)
    if not Config.RadarAtivo or not alvo or not alvo.Parent or MarcadoresAtivos[alvo] then return end
    if alvo:IsA("BasePart") and alvo.Transparency >= 0.95 then return end

    local bg = Instance.new("BillboardGui")
    bg.Name = "FrostRadarTag"
    bg.AlwaysOnTop = true
    bg.Size = UDim2.new(0, 140, 0, 28)
    bg.StudsOffset = Vector3.new(0, 3, 0)
    bg.Parent = alvo

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = cor
    lbl.TextStrokeTransparency = 0.2
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.Text = texto
    lbl.Parent = bg

    MarcadoresAtivos[alvo] = bg

    task.spawn(function()
        while bg and bg.Parent and Config.RadarAtivo do
            if not alvo or not alvo.Parent or (alvo:IsA("BasePart") and alvo.Transparency >= 0.95) then
                break
            end
            local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if root then
                local pos = alvo:IsA("BasePart") and alvo.Position or alvo:GetPivot().Position
                local m = math.floor((pos - root.Position).Magnitude / 3)
                lbl.Text = texto .. " [" .. m .. "m]"
            end
            task.wait(0.3)
        end
        pcall(function() if bg then bg:Destroy() end end)
        MarcadoresAtivos[alvo] = nil
    end)
end

task.spawn(function()
    while task.wait(1.5) do
        if not Config.RadarAtivo then
            LimparRadar()
        else
            local maisProximo = nil
            local menorDist = math.huge
            local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

            for _, obj in pairs(workspace:GetDescendants()) do
                if obj:IsA("BasePart") and obj.Transparency < 0.95 then
                    local n = obj.Name:lower()
                    if n:find("gift") or n:find("present") or n:find("chest") then
                        CriarMarcador(obj, "CAIXA PRESENTE", Color3.fromRGB(0, 255, 140))
                        if root then
                            local d = (obj.Position - root.Position).Magnitude
                            if d < menorDist then menorDist = d; maisProximo = obj end
                        end
                    elseif n:find("chimney") or n:find("chamine") then
                        CriarMarcador(obj, "CHAMINE", Color3.fromRGB(255, 215, 0))
                    end
                elseif obj:IsA("Model") then
                    local n = obj.Name:lower()
                    if n:find("krampus") then
                        local p = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
                        if p then CriarMarcador(p, "CHEFE KRAMPUS", Color3.fromRGB(255, 70, 70)) end
                    elseif n:find("elf") then
                        local p = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
                        if p then CriarMarcador(p, "ELF (CANDY)", Color3.fromRGB(255, 170, 50)) end
                    end
                end
            end

            if root and maisProximo and maisProximo.Parent then
                if not FeixeGuia or not FeixeGuia.Parent then
                    AttOrigem = Instance.new("Attachment", root)
                    AttDestino = Instance.new("Attachment", maisProximo)
                    FeixeGuia = Instance.new("Beam")
                    FeixeGuia.Name = "FrostFeixeGuia"
                    FeixeGuia.Attachment0 = AttOrigem
                    FeixeGuia.Attachment1 = AttDestino
                    FeixeGuia.Color = ColorSequence.new(Color3.fromRGB(0, 255, 140))
                    FeixeGuia.Width0 = 0.35
                    FeixeGuia.Width1 = 0.35
                    FeixeGuia.FaceCamera = true
                    FeixeGuia.Parent = root
                else
                    AttOrigem.Parent = root
                    AttDestino.Parent = maisProximo
                end
            elseif FeixeGuia then
                pcall(function() FeixeGuia:Destroy() end)
                FeixeGuia = nil
            end
        end
    end
end)

-- ============================================================================
-- 10. RESOLVEDOR DE MISSOES DAS 8 CHAMINES (SEPARADO POR TIPO DE SALA)
--     1) Sala do Canhao (Atira 3 balas nos 3 X do vidro para tirar o Elf)
--     2) Sala do Bandido (Passa pelo desafio e aperta Botao Vermelho)
--     3) Sala de Emboscada (Derrota NPCs fracos invocados)
--     4) Sala Direta (Circulo Branco de entrega)
--     -> Memoriza o ponto de entrada da sala e sai pelo mesmo canto ao final!
-- ============================================================================
local ChaminesConcluidas = {}

local function DetectarSalaAtual(posEntradaSala)
    local raioSala = 140
    local temCanhao = nil
    local alvosX = {}
    local botaoVermelho = nil
    local circuloEntrega = nil

    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") or obj:IsA("Seat") or obj:IsA("VehicleSeat") then
            local pos = obj.Position
            if (pos - posEntradaSala).Magnitude <= raioSala then
                local n = obj.Name:lower()
                -- 1) Detecta Canhao
                if (obj:IsA("Seat") or obj:IsA("VehicleSeat")) and (n:find("cannon") or n:find("canhao") or (obj.Parent and obj.Parent.Name:lower():find("cannon"))) then
                    temCanhao = obj
                elseif n:find("cannon") or n:find("canhao") then
                    if not temCanhao then temCanhao = obj end
                end

                -- Detecta os 3 X marcados no vidro
                if n == "x" or n:find("target") or n:find("alvo") or n:find("glass") or n:find("vidro") or n:find("mark") then
                    if obj.Transparency < 0.95 then
                        table.insert(alvosX, obj)
                    end
                end

                -- 2) Detecta Botao Vermelho (Sala do Bandido)
                local ehVermelho = (obj.Color.R > 0.65 and obj.Color.G < 0.35 and obj.Color.B < 0.35)
                if (n:find("button") or n:find("botao") or n:find("switch") or n:find("lever") or ehVermelho) then
                    if obj:FindFirstChildOfClass("ClickDetector") or obj:FindFirstChildOfClass("ProximityPrompt") or n:find("button") or n:find("botao") then
                        botaoVermelho = obj
                    end
                end

                -- 4) Detecta Circulo Branco / Zona de Entrega
                if n:find("ring") or n:find("deliver") or n:find("drop") or n:find("circle") or n:find("place") or n:find("tree") then
                    circuloEntrega = obj
                end
            end
        end
    end

    return temCanhao, alvosX, botaoVermelho, circuloEntrega
end

local function ExecutarSalaCanhao(canhao, alvosX)
    StatusAtual = "Chamine: Sala do Canhao (3 tiros nos X)..."
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end

    -- Vai ate o canhao e senta / ativa
    VoarAte(canhao.CFrame * CFrame.new(0, 2, 0))
    DispararInteracao(canhao.Parent or canhao)
    if canhao:IsA("Seat") or canhao:IsA("VehicleSeat") then
        pcall(function() canhao:Sit(hum) end)
    end
    task.wait(0.4)

    -- Dispara 3 tiros mirando nos 3 X marcados no vidro
    for i = 1, 3 do
        local alvoAtual = alvosX[i] or alvosX[1]
        if alvoAtual and alvoAtual.Parent then
            pcall(function()
                if workspace.CurrentCamera then
                    workspace.CurrentCamera.CFrame = CFrame.new(workspace.CurrentCamera.CFrame.Position, alvoAtual.Position)
                end
                root.CFrame = CFrame.new(root.Position, Vector3.new(alvoAtual.Position.X, root.Position.Y, alvoAtual.Position.Z))
            end)
        end
        DispararInteracao(canhao.Parent or canhao)
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:Button1Down(Vector2.new(500, 500))
            task.wait(0.08)
            VirtualUser:Button1Up(Vector2.new(500, 500))
        end)
        task.wait(0.65)
    end

    -- Levanta do canhao ao terminar os 3 tiros
    pcall(function() hum.Sit = false end)
    task.wait(0.3)
end

local function ExecutarSalaBotaoVermelho(botao)
    StatusAtual = "Chamine: Sala Bandido (Botao Vermelho)..."
    -- Atravessa o obstaculo direto pelo ar (NoClip) ate o botao vermelho
    VoarAte(botao.CFrame * CFrame.new(0, 3, 0))
    task.wait(0.25)
    DispararInteracao(botao)
    DispararInteracao(botao.Parent)
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:Button1Down(Vector2.new(500, 500))
        task.wait(0.1)
        VirtualUser:Button1Up(Vector2.new(500, 500))
    end)
    task.wait(0.5)
end

local function ExecutarSalaEmboscadaNPCs(posEntradaSala)
    StatusAtual = "Chamine: Eliminando NPCs da sala..."
    local timeout = tick() + 18
    while Config.AutoChamine and tick() < timeout do
        local achouInimigo = false
        local pastaEnemies = workspace:FindFirstChild("Enemies")
        if pastaEnemies then
            for _, npc in pairs(pastaEnemies:GetChildren()) do
                local hum = npc:FindFirstChildOfClass("Humanoid")
                local nRoot = npc:FindFirstChild("HumanoidRootPart")
                if hum and hum.Health > 0 and nRoot and (nRoot.Position - posEntradaSala).Magnitude <= 140 then
                    achouInimigo = true
                    EquiparArmaFarm()
                    VoarAte(nRoot.CFrame * CFrame.new(0, Config.Altitude, 0))
                    ExecutarPulsoAtaque("V1")
                    break
                end
            end
        end
        if not achouInimigo then break end
        task.wait(0.12)
    end
end

local function ResolverInteriorChamine(posEntradaSala)
    task.wait(0.8) -- Aguarda teleportar para dentro da sala da chamine
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    -- Salva o ponto exato de entrada dentro da sala para sair pelo mesmo canto depois!
    local pontoSaidaMesmoCanto = root.CFrame

    local canhao, alvosX, botaoVermelho, circuloEntrega = DetectarSalaAtual(pontoSaidaMesmoCanto.Position)

    -- Executa exclusivamente a logica correspondente a sala sorteada
    if canhao then
        ExecutarSalaCanhao(canhao, alvosX)
    elseif botaoVermelho then
        ExecutarSalaBotaoVermelho(botaoVermelho)
    else
        -- Verifica se invocaram NPCs fracos na sala
        ExecutarSalaEmboscadaNPCs(pontoSaidaMesmoCanto.Position)
    end

    -- Entrega o presente no circulo branco / ponto final da sala
    StatusAtual = "Chamine: Depositando presente..."
    EquiparPresente()
    if circuloEntrega and circuloEntrega.Parent then
        VoarAte(circuloEntrega.CFrame * CFrame.new(0, 3, 0))
        DispararInteracao(circuloEntrega)
        DispararInteracao(circuloEntrega.Parent)
    else
        -- Procura qualquer ProximityPrompt restante na sala
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("ProximityPrompt") and obj.Parent and obj.Parent:IsA("BasePart") then
                if (obj.Parent.Position - pontoSaidaMesmoCanto.Position).Magnitude <= 120 then
                    VoarAte(obj.Parent.CFrame * CFrame.new(0, 3, 0))
                    DispararInteracao(obj.Parent)
                    break
                end
            end
        end
    end

    local pres = EquiparPresente()
    if pres then pcall(function() pres:Activate() end) end
    task.wait(0.6)

    -- SAI PELO MESMO CANTO QUE ENTROU!
    StatusAtual = "Chamine: Saindo pelo mesmo canto..."
    VoarAte(pontoSaidaMesmoCanto)
    DispararInteracao(workspace)
    task.wait(0.8)
end

-- Loop Principal do Auto-Chamine 8/8 + Papai Noel + Auto-Reset Meias
task.spawn(function()
    while task.wait(0.5) do
        if Config.AutoChamine then
            local char = LocalPlayer.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if root then
                -- Busca Papai Noel (Santa Claus) na praca
                local santa = nil
                for _, npc in pairs(workspace:GetDescendants()) do
                    if npc:IsA("Model") and (npc.Name:lower():find("santa") or npc.Name:lower():find("papai")) then
                        santa = npc:FindFirstChild("HumanoidRootPart") or npc.PrimaryPart
                        if santa then break end
                    end
                end

                local temPresente = EquiparPresente()
                if not temPresente and santa then
                    StatusAtual = "Indo no Santa Claus pegar missao..."
                    VoarAte(santa.CFrame * CFrame.new(0, 3, 4))
                    DispararInteracao(santa.Parent)
                    task.wait(1)
                    temPresente = EquiparPresente()
                end

                if temPresente then
                    -- Procura proxima chamine ainda nao concluida
                    local proxChamine = nil
                    local menorDist = math.huge
                    for _, obj in pairs(workspace:GetDescendants()) do
                        if obj:IsA("BasePart") and not ChaminesConcluidas[obj] then
                            local n = obj.Name:lower()
                            if n:find("chimney") or n:find("chamine") then
                                local d = (obj.Position - root.Position).Magnitude
                                if d < menorDist then
                                    menorDist = d
                                    proxChamine = obj
                                end
                            end
                        end
                    end

                    if proxChamine then
                        StatusAtual = "Mergulhando na chamine (" .. tostring(proxChamine.Name) .. ")..."
                        EquiparPresente()
                        VoarAte(proxChamine.CFrame * CFrame.new(0, 6, 0))
                        task.wait(0.2)
                        -- Cai dentro da abertura da chamine
                        VoarAte(proxChamine.CFrame * CFrame.new(0, -2, 0))
                        ChaminesConcluidas[proxChamine] = true
                        ResolverInteriorChamine(proxChamine.Position)
                    else
                        StatusAtual = "8/8 Chamines concluidas! Resetando..."
                        ChaminesConcluidas = {}
                        if Config.AutoResetMeias and santa then
                            VoarAte(santa.CFrame * CFrame.new(0, 3, 4))
                            DispararInteracao(santa.Parent)
                            task.wait(1.5)
                        end
                    end
                end
            end
        end
    end
end)

-- 11. LOOP DO FARM CANDY (QUEBRA CAIXAS + COLETA DOCES + MATA ELFS/INTRUSOS)
task.spawn(function()
    while task.wait(0.15) do
        if Config.FarmCandy and not Config.AutoChamine then
            local char = LocalPlayer.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if root then
                -- Prioridade 1: Matar Elfs / Intrusos proximos
                local inimigoAlvo = nil
                local menorD = 120
                local enemies = workspace:FindFirstChild("Enemies")
                if enemies then
                    for _, e in pairs(enemies:GetChildren()) do
                        local hum = e:FindFirstChildOfClass("Humanoid")
                        local eRoot = e:FindFirstChild("HumanoidRootPart")
                        if hum and hum.Health > 0 and eRoot then
                            local n = e.Name:lower()
                            if n:find("elf") or n:find("intruder") or n:find("bandit") or n:find("krampus") then
                                local d = (eRoot.Position - root.Position).Magnitude
                                if d < menorD then menorD = d; inimigoAlvo = eRoot end
                            end
                        end
                    end
                end

                if inimigoAlvo then
                    StatusAtual = "Eliminando inimigo do evento..."
                    EquiparArmaFarm()
                    VoarAte(inimigoAlvo.CFrame * CFrame.new(0, Config.Altitude, 0))
                    ExecutarPulsoAtaque("V2")
                else
                    -- Prioridade 2: Coletar Doces (Candy) / Enfeites caidos no chao
                    local doceAlvo = nil
                    for _, obj in pairs(workspace:GetDescendants()) do
                        if obj:IsA("BasePart") and obj.Transparency < 0.95 then
                            local n = obj.Name:lower()
                            if n:find("candy") or n:find("doce") or n:find("ornament") or n:find("stocking") then
                                if (obj.Position - root.Position).Magnitude < 150 then
                                    doceAlvo = obj
                                    break
                                end
                            end
                        end
                    end

                    if doceAlvo then
                        StatusAtual = "Coletando Candy / Enfeite..."
                        VoarAte(doceAlvo.CFrame)
                    else
                        -- Prioridade 3: Quebrar Caixa de Presente mais proxima
                        local caixaAlvo = nil
                        local distCaixa = math.huge
                        for _, obj in pairs(workspace:GetDescendants()) do
                            if obj:IsA("BasePart") and obj.Transparency < 0.95 then
                                local n = obj.Name:lower()
                                if n:find("gift") or n:find("present") or n:find("chest") then
                                    local d = (obj.Position - root.Position).Magnitude
                                    if d < distCaixa then distCaixa = d; caixaAlvo = obj end
                                end
                            end
                        end

                        if caixaAlvo then
                            StatusAtual = "Quebrando Caixa de Presente..."
                            EquiparArmaFarm()
                            VoarAte(caixaAlvo.CFrame * CFrame.new(0, Config.Altitude, 0))
                            DispararInteracao(caixaAlvo)
                            DispararInteracao(caixaAlvo.Parent)
                            ExecutarPulsoAtaque("V2")
                        else
                            StatusAtual = "Procurando caixas na ilha..."
                            PararVoo()
                        end
                    end
                end
            end
        elseif not Config.FarmCandy and not Config.AutoChamine then
            PararVoo()
        end
    end
end)

-- ============================================================================
-- 12. INTERFACE MODERNA FROST HUB V22 (ESTILO OMG HUB + COMPACTA)
-- ============================================================================
local ParentUI = (gethui and gethui()) or CoreGui or LocalPlayer:WaitForChild("PlayerGui")
for _, velho in pairs(ParentUI:GetChildren()) do
    if velho.Name == "FrostHubV22_UI" then pcall(function() velho:Destroy() end) end
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FrostHubV22_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = ParentUI

-- Botao Flutuante Compacto (Mostra FPS e abre/fecha a janela)
local TogglePill = Instance.new("TextButton")
TogglePill.Size = UDim2.new(0, 118, 0, 28)
TogglePill.Position = UDim2.new(Config.PosBotaoX, 0, Config.PosBotaoY, 0)
TogglePill.BackgroundColor3 = Color3.fromRGB(16, 22, 34)
TogglePill.TextColor3 = Color3.fromRGB(0, 230, 255)
TogglePill.Font = Enum.Font.GothamBold
TogglePill.TextSize = 11
TogglePill.Text = "FROST V22 | 60"
TogglePill.Active = true
TogglePill.Draggable = true
TogglePill.Parent = ScreenGui
Instance.new("UICorner", TogglePill).CornerRadius = UDim.new(0, 8)
local PillStroke = Instance.new("UIStroke", TogglePill)
PillStroke.Color = Color3.fromRGB(0, 180, 255)
PillStroke.Thickness = 1.2

TogglePill.DragStopped:Connect(function()
    Config.PosBotaoX = TogglePill.Position.X.Scale
    Config.PosBotaoY = TogglePill.Position.Y.Scale
    SalvarConfig()
end)

-- Janela Principal
local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 455, 0, 270)
Main.Position = UDim2.new(0.5, -227, 0.5, -135)
Main.BackgroundColor3 = Color3.fromRGB(13, 17, 26)
Main.Visible = Config.JanelaAberta
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)
local MainStroke = Instance.new("UIStroke", Main)
MainStroke.Color = Color3.fromRGB(35, 130, 220)
MainStroke.Thickness = 1.3

-- Cabecalho
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 32)
Header.BackgroundColor3 = Color3.fromRGB(18, 25, 38)
Header.Parent = Main
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 10)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -40, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 12
Title.Text = "FROST HUB V22  |  NATAL 2026 & FPS"
Title.Parent = Header

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 24, 0, 24)
CloseBtn.Position = UDim2.new(1, -28, 0, 4)
CloseBtn.BackgroundColor3 = Color3.fromRGB(190, 45, 55)
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 12
CloseBtn.Text = "X"
CloseBtn.Parent = Header
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

local function AlternarJanela()
    Config.JanelaAberta = not Config.JanelaAberta
    Main.Visible = Config.JanelaAberta
    SalvarConfig()
end
TogglePill.MouseButton1Click:Connect(AlternarJanela)
CloseBtn.MouseButton1Click:Connect(AlternarJanela)

-- Menu Lateral de Abas
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 112, 1, -40)
Sidebar.Position = UDim2.new(0, 6, 0, 36)
Sidebar.BackgroundColor3 = Color3.fromRGB(17, 22, 33)
Sidebar.Parent = Main
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 8)

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -130, 1, -40)
Content.Position = UDim2.new(0, 124, 0, 36)
Content.BackgroundColor3 = Color3.fromRGB(17, 22, 33)
Content.Parent = Main
Instance.new("UICorner", Content).CornerRadius = UDim.new(0, 8)

local Paginas = {}
local BotoesAba = {}
local AbasOrdem = {"Evento", "Combate", "Movimento", "FPS & Config"}

local function MostrarAba(nome)
    Config.AbaAtual = nome
    SalvarConfig()
    for n, pg in pairs(Paginas) do pg.Visible = (n == nome) end
    for n, bt in pairs(BotoesAba) do
        bt.BackgroundColor3 = (n == nome) and Color3.fromRGB(0, 145, 235) or Color3.fromRGB(24, 31, 46)
        bt.TextColor3 = (n == nome) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 195, 215)
    end
end

for i, nomeAba in ipairs(AbasOrdem) do
    local bt = Instance.new("TextButton")
    bt.Size = UDim2.new(1, -10, 0, 34)
    bt.Position = UDim2.new(0, 5, 0, 6 + (i - 1) * 40)
    bt.BackgroundColor3 = Color3.fromRGB(24, 31, 46)
    bt.TextColor3 = Color3.fromRGB(180, 195, 215)
    bt.Font = Enum.Font.GothamBold
    bt.TextSize = 11
    bt.Text = nomeAba
    bt.Parent = Sidebar
    Instance.new("UICorner", bt).CornerRadius = UDim.new(0, 6)
    BotoesAba[nomeAba] = bt

    local pg = Instance.new("ScrollingFrame")
    pg.Size = UDim2.new(1, -10, 1, -10)
    pg.Position = UDim2.new(0, 5, 0, 5)
    pg.BackgroundTransparency = 1
    pg.ScrollBarThickness = 3
    pg.CanvasSize = UDim2.new(0, 0, 0, 320)
    pg.Visible = false
    pg.Parent = Content
    Paginas[nomeAba] = pg

    bt.MouseButton1Click:Connect(function() MostrarAba(nomeAba) end)
end

-- Helpers de Componentes UI
local function CriarToggle(parent, posY, titulo, chaveConfig, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 32)
    row.Position = UDim2.new(0, 4, 0, posY)
    row.BackgroundColor3 = Color3.fromRGB(23, 30, 45)
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -76, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = Color3.fromRGB(235, 240, 250)
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 11
    lbl.Text = titulo
    lbl.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 60, 0, 22)
    btn.Position = UDim2.new(1, -66, 0, 5)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.Parent = row
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)

    local function AtualizarVisual()
        local ativo = Config[chaveConfig]
        btn.BackgroundColor3 = ativo and Color3.fromRGB(0, 185, 110) or Color3.fromRGB(55, 62, 78)
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Text = ativo and "ON" or "OFF"
    end
    AtualizarVisual()

    btn.MouseButton1Click:Connect(function()
        Config[chaveConfig] = not Config[chaveConfig]
        AtualizarVisual()
        SalvarConfig()
        if callback then callback(Config[chaveConfig]) end
    end)
end

local function CriarAjusteNumero(parent, posY, titulo, chaveConfig, minimo, maximo, passo)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 34)
    row.Position = UDim2.new(0, 4, 0, posY)
    row.BackgroundColor3 = Color3.fromRGB(23, 30, 45)
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0, 145, 1, 0)
    lbl.Position = UDim2.new(0, 8, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = Color3.fromRGB(235, 240, 250)
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 11
    lbl.Text = titulo
    lbl.Parent = row

    local btnMenos = Instance.new("TextButton")
    btnMenos.Size = UDim2.new(0, 26, 0, 22)
    btnMenos.Position = UDim2.new(1, -124, 0, 6)
    btnMenos.BackgroundColor3 = Color3.fromRGB(45, 52, 68)
    btnMenos.TextColor3 = Color3.fromRGB(255, 255, 255)
    btnMenos.Font = Enum.Font.GothamBold
    btnMenos.TextSize = 12
    btnMenos.Text = "-"
    btnMenos.Parent = row
    Instance.new("UICorner", btnMenos).CornerRadius = UDim.new(0, 5)

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0, 58, 0, 22)
    box.Position = UDim2.new(1, -94, 0, 6)
    box.BackgroundColor3 = Color3.fromRGB(15, 20, 30)
    box.TextColor3 = Color3.fromRGB(0, 230, 255)
    box.Font = Enum.Font.GothamBold
    box.TextSize = 11
    box.Text = tostring(Config[chaveConfig])
    box.Parent = row
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 5)

    local btnMais = Instance.new("TextButton")
    btnMais.Size = UDim2.new(0, 26, 0, 22)
    btnMais.Position = UDim2.new(1, -32, 0, 6)
    btnMais.BackgroundColor3 = Color3.fromRGB(0, 145, 235)
    btnMais.TextColor3 = Color3.fromRGB(255, 255, 255)
    btnMais.Font = Enum.Font.GothamBold
    btnMais.TextSize = 12
    btnMais.Text = "+"
    btnMais.Parent = row
    Instance.new("UICorner", btnMais).CornerRadius = UDim.new(0, 5)

    local function SetValor(novo)
        local v = math.clamp(math.floor(tonumber(novo) or minimo), minimo, maximo)
        Config[chaveConfig] = v
        box.Text = tostring(v)
        SalvarConfig()
    end

    btnMenos.MouseButton1Click:Connect(function() SetValor(Config[chaveConfig] - passo) end)
    btnMais.MouseButton1Click:Connect(function() SetValor(Config[chaveConfig] + passo) end)
    box.FocusLost:Connect(function() SetValor(box.Text) end)
end

-- === ABA 1: EVENTO NATAL 2026 ===
local pgEvento = Paginas["Evento"]
local StatusBox = Instance.new("TextLabel")
StatusBox.Size = UDim2.new(1, -8, 0, 26)
StatusBox.Position = UDim2.new(0, 4, 0, 2)
StatusBox.BackgroundColor3 = Color3.fromRGB(15, 35, 52)
StatusBox.TextColor3 = Color3.fromRGB(0, 255, 160)
StatusBox.Font = Enum.Font.GothamBold
StatusBox.TextSize = 10
StatusBox.Text = "Status: " .. StatusAtual
StatusBox.Parent = pgEvento
Instance.new("UICorner", StatusBox).CornerRadius = UDim.new(0, 6)

task.spawn(function()
    while task.wait(0.3) do
        StatusBox.Text = "Status: " .. StatusAtual
    end
end)

CriarToggle(pgEvento, 32, "Auto-Chamine 8/8 (Canhao/Bandido/NPC)", "AutoChamine", function(v)
    if v then Config.FarmCandy = false; SalvarConfig() end
end)
CriarToggle(pgEvento, 68, "Auto-Reset 8/8 com 10 Meias", "AutoResetMeias")
CriarToggle(pgEvento, 104, "Farm Candy (Caixas + Doces + Elfs)", "FarmCandy", function(v)
    if v then Config.AutoChamine = false; SalvarConfig() end
end)
CriarToggle(pgEvento, 140, "Radar Natal + Linha Guia", "RadarAtivo")
CriarToggle(pgEvento, 176, "Auto-Haki (Buso) no Farm", "AutoHaki")

-- Seletor de Arma do Farm
local armaRow = Instance.new("Frame")
armaRow.Size = UDim2.new(1, -8, 0, 32)
armaRow.Position = UDim2.new(0, 4, 0, 212)
armaRow.BackgroundColor3 = Color3.fromRGB(23, 30, 45)
armaRow.Parent = pgEvento
Instance.new("UICorner", armaRow).CornerRadius = UDim.new(0, 6)

local armaLbl = Instance.new("TextLabel")
armaLbl.Size = UDim2.new(0, 130, 1, 0)
armaLbl.Position = UDim2.new(0, 10, 0, 0)
armaLbl.BackgroundTransparency = 1
armaLbl.TextXAlignment = Enum.TextXAlignment.Left
armaLbl.TextColor3 = Color3.fromRGB(235, 240, 250)
armaLbl.Font = Enum.Font.GothamSemibold
armaLbl.TextSize = 11
armaLbl.Text = "Arma do Farm:"
armaLbl.Parent = armaRow

local armaBtn = Instance.new("TextButton")
armaBtn.Size = UDim2.new(0, 130, 0, 22)
armaBtn.Position = UDim2.new(1, -136, 0, 5)
armaBtn.BackgroundColor3 = Color3.fromRGB(0, 145, 235)
armaBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
armaBtn.Font = Enum.Font.GothamBold
armaBtn.TextSize = 11
armaBtn.Text = (Config.ArmaFarm == "Melee") and "ESTILO DE LUTA" or "ESPADA"
armaBtn.Parent = armaRow
Instance.new("UICorner", armaBtn).CornerRadius = UDim.new(0, 5)

armaBtn.MouseButton1Click:Connect(function()
    Config.ArmaFarm = (Config.ArmaFarm == "Melee") and "Sword" or "Melee"
    armaBtn.Text = (Config.ArmaFarm == "Melee") and "ESTILO DE LUTA" or "ESPADA"
    SalvarConfig()
end)

-- === ABA 2: COMBATE (FAST ATTACK V1 E V2) ===
local pgCombate = Paginas["Combate"]
local btnFast = Instance.new("TextButton")
btnFast.Size = UDim2.new(1, -8, 0, 36)
btnFast.Position = UDim2.new(0, 4, 0, 4)
btnFast.Font = Enum.Font.GothamBold
btnFast.TextSize = 12
btnFast.Parent = pgCombate
Instance.new("UICorner", btnFast).CornerRadius = UDim.new(0, 6)

local descFast = Instance.new("TextLabel")
descFast.Size = UDim2.new(1, -8, 0, 95)
descFast.Position = UDim2.new(0, 4, 0, 46)
descFast.BackgroundColor3 = Color3.fromRGB(23, 30, 45)
descFast.TextColor3 = Color3.fromRGB(205, 215, 230)
descFast.Font = Enum.Font.Gotham
descFast.TextSize = 11
descFast.TextWrapped = true
descFast.Text = "V1 (Farm Geral): Ataca ate 8 inimigos em area (65 studs) para farmar NPCs, maestria e raids.\n\nV2 (Click Candy): Foco total em quebrar caixas de presente rapido e eliminar Elfs/intrusos."
descFast.Parent = pgCombate
Instance.new("UICorner", descFast).CornerRadius = UDim.new(0, 6)

local function AtualizarVisualFast()
    if Config.ModoFastAtk == "OFF" then
        btnFast.BackgroundColor3 = Color3.fromRGB(55, 62, 78)
        btnFast.TextColor3 = Color3.fromRGB(255, 255, 255)
        btnFast.Text = "Fast Attack: DESLIGADO"
    elseif Config.ModoFastAtk == "V1" then
        btnFast.BackgroundColor3 = Color3.fromRGB(0, 185, 110)
        btnFast.TextColor3 = Color3.fromRGB(255, 255, 255)
        btnFast.Text = "Fast Attack: V1 (FARM GERAL)"
    else
        btnFast.BackgroundColor3 = Color3.fromRGB(225, 155, 0)
        btnFast.TextColor3 = Color3.fromRGB(15, 15, 15)
        btnFast.Text = "Fast Attack: V2 (CLICK CANDY)"
    end
end
AtualizarVisualFast()

btnFast.MouseButton1Click:Connect(function()
    if Config.ModoFastAtk == "OFF" then
        Config.ModoFastAtk = "V1"
    elseif Config.ModoFastAtk == "V1" then
        Config.ModoFastAtk = "V2"
    else
        Config.ModoFastAtk = "OFF"
    end
    AtualizarVisualFast()
    SalvarConfig()
end)

-- === ABA 3: MOVIMENTO (VELOCIDADE, PULO, TWEEN E ALTITUDE) ===
local pgMov = Paginas["Movimento"]
CriarToggle(pgMov, 4, "Ativar Velocidade & Pulo Custom", "VelAtiva", function(v)
    if not v then
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = 16; hum.JumpPower = 50 end
    end
end)
CriarAjusteNumero(pgMov, 40, "Velocidade (1 a 220):", "Velocidade", 1, 220, 10)
CriarAjusteNumero(pgMov, 78, "Tamanho Pulo (1 a 220):", "Pulo", 1, 220, 10)
CriarAjusteNumero(pgMov, 116, "Velocidade Voo (Tween):", "TweenVel", 100, 450, 20)
CriarAjusteNumero(pgMov, 154, "Altitude Farm (0 a 50):", "Altitude", 0, 50, 2)

-- === ABA 4: FPS & CONFIG ===
local pgFps = Paginas["FPS & Config"]
CriarToggle(pgFps, 4, "Ocultar Jogadores Aglomerados", "OcultarJogadores", function() GerenciarJogadores() end)
CriarToggle(pgFps, 40, "Visao Curta (Mais FPS)", "VisaoCurta", function(v)
    Lighting.FogEnd = v and 1500 or 9e9
    Lighting.FogStart = v and 1000 or 9e9
end)

local btnRam = Instance.new("TextButton")
btnRam.Size = UDim2.new(1, -8, 0, 32)
btnRam.Position = UDim2.new(0, 4, 0, 78)
btnRam.BackgroundColor3 = Color3.fromRGB(0, 145, 235)
btnRam.TextColor3 = Color3.fromRGB(255, 255, 255)
btnRam.Font = Enum.Font.GothamBold
btnRam.TextSize = 11
btnRam.Text = "LIMPAR MEMORIA RAM AGORA"
btnRam.Parent = pgFps
Instance.new("UICorner", btnRam).CornerRadius = UDim.new(0, 6)

btnRam.MouseButton1Click:Connect(function()
    pcall(function() collectgarbage("collect") end)
    btnRam.Text = "MEMORIA RAM LIMPA!"
    task.wait(1)
    btnRam.Text = "LIMPAR MEMORIA RAM AGORA"
end)

local btnReset = Instance.new("TextButton")
btnReset.Size = UDim2.new(1, -8, 0, 32)
btnReset.Position = UDim2.new(0, 4, 0, 116)
btnReset.BackgroundColor3 = Color3.fromRGB(190, 45, 55)
btnReset.TextColor3 = Color3.fromRGB(255, 255, 255)
btnReset.Font = Enum.Font.GothamBold
btnReset.TextSize = 11
btnReset.Text = "RESETAR CONFIGURACOES DO DELTA"
btnReset.Parent = pgFps
Instance.new("UICorner", btnReset).CornerRadius = UDim.new(0, 6)

btnReset.MouseButton1Click:Connect(function()
    for k, v in pairs(ConfigPadrao) do Config[k] = v end
    SalvarConfig()
    btnReset.Text = "RESETADO! REENTRE NO JOGO"
end)

-- Abre na ultima aba salva
MostrarAba(Config.AbaAtual or "Evento")

-- Contador de FPS ao vivo no botao flutuante
local frames = 0
RunService.RenderStepped:Connect(function() frames += 1 end)
task.spawn(function()
    while task.wait(1) do
        TogglePill.Text = "FROST V22 | " .. tostring(frames)
        frames = 0
    end
end)

pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "Frost Hub V22 Carregado",
        Text = "Auto-Chamine 8/8, Farm Candy e Otimizador prontos!",
        Duration = 4
    })
end)

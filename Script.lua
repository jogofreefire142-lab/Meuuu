-- Auto Natal 2026 Ultimate (farm + fast attack nos membros + fly OMG + auto boss + farm de chaminé)
repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local VirtualInputManager = game:GetService("VirtualInputManager")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local lp = Players.LocalPlayer or Players.PlayerAdded:Wait()
local mouse = lp:GetMouse()

-- =========================================================
-- COMPATIBILIDADE
-- =========================================================
local EH_MOBILE = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local function PastaGui()
    if gethui then
        local ok, h = pcall(gethui)
        if ok and h then return h end
    end
    if get_hidden_gui then
        local ok, h = pcall(get_hidden_gui)
        if ok and h then return h end
    end
    return lp:WaitForChild("PlayerGui")
end

local function CopiarTexto(txt)
    if setclipboard then return pcall(setclipboard, txt) end
    if toclipboard then return pcall(toclipboard, txt) end
    if writeclipboard then return pcall(writeclipboard, txt) end
    return false
end

local function FirePrompt(p)
    if type(fireproximityprompt) == "function" then
        if pcall(fireproximityprompt, p) then return true end
    end
    return pcall(function()
        p:InputHoldBegin()
        task.wait((p.HoldDuration and p.HoldDuration > 0) and p.HoldDuration or 0.05)
        p:InputHoldEnd()
    end)
end

local function FireClick(d)
    if type(fireclickdetector) == "function" then
        if pcall(fireclickdetector, d) then return true end
    end
    if type(fireclickdetectorwithargs) == "function" then
        if pcall(fireclickdetectorwithargs, d) then return true end
    end
    return pcall(function()
        if d.MaxActivationDistance then
            d.MaxActivationDistance = 400
        end
    end)
end

local function FireTouch(part, hrp)
    if type(firetouchinterest) == "function" then
        return pcall(function()
            firetouchinterest(hrp, part, 0)
            firetouchinterest(hrp, part, 1)
        end)
    end
    return false
end

local function DefinirRadius(valor)
    if type(sethiddenproperty) == "function" then
        if pcall(sethiddenproperty, lp, "SimulationRadius", valor) then return true end
    end
    if type(setsimulationradius) == "function" then
        return pcall(setsimulationradius, valor)
    end
    return false
end

local PASTA_GUI = PastaGui()

-- =========================================================
-- INSTÂNCIA ÚNICA + GERAÇÃO
-- =========================================================
getgenv().AutoNatalGeracao = (getgenv().AutoNatalGeracao or 0) + 1
local MINHA_GERACAO = getgenv().AutoNatalGeracao

local function Vivo()
    return getgenv().AutoNatalGeracao == MINHA_GERACAO
end

if getgenv().AutoNatalInstancia then
    local velho = PASTA_GUI:FindFirstChild("AutoNatalUltimateSave")
    if velho then
        pcall(function() velho:Destroy() end)
    end
end
getgenv().AutoNatalInstancia = true

-- =========================================================
-- CONFIG
-- =========================================================
local PASTA_DELTA = "AutoNatal2026_Config"
local ARQUIVO_CONFIG = PASTA_DELTA .. "/config.json"

local VELOCIDADES_TWEEN = {190, 200, 205, 210, 215}
local VELOCIDADE_PADRAO = 190

local MODOS_CLICK = {
    LENTO  = {delay = 0.30, hits = 1, nome = "LENTO"},
    NORMAL = {delay = 0.12, hits = 1, nome = "NORMAL"},
    RAPIDO = {delay = 0.05, hits = 2, nome = "RÁPIDO"},
    MAXIMO = {delay = 0.00, hits = 4, nome = "MÁXIMO"}
}
local ORDEM_CLICK = {"LENTO", "NORMAL", "RAPIDO", "MAXIMO"}

local CAMPOS_SALVAR = {"ArmaNatal", "SkillModo", "OtimizarJogo", "ModoLeve", "FaceClick", "ModoClick", "FaceClickRaio", "VelocidadeTween", "AutoBoss", "Chamine"}

local ConfigPadrao = {
    AutoNatalAtivo = false,
    ArmaNatal = "Melee",
    SkillModo = "NORMAL",
    OtimizarJogo = true,
    ModoLeve = false,
    FaceClick = false,
    ModoClick = "NORMAL",
    FaceClickRaio = 400,
    VelocidadeTween = VELOCIDADE_PADRAO,
    AutoBoss = true,
    Chamine = false,
    PresentesNoServerAtual = 0,
    TotalPresentesGeral = 0,
    TotalNPCsGeral = 0,
    ChaminesFeitas = 0
}

local Config = {}
for k, v in pairs(ConfigPadrao) do
    Config[k] = v
end

local function SalvarConfiguracaoDelta()
    pcall(function()
        if makefolder and isfolder and not isfolder(PASTA_DELTA) then
            makefolder(PASTA_DELTA)
        end
        local dados = {}
        for _, k in ipairs(CAMPOS_SALVAR) do
            dados[k] = Config[k]
        end
        if writefile then
            writefile(ARQUIVO_CONFIG, HttpService:JSONEncode(dados))
        end
    end)
end

local function CarregarConfiguracaoDelta()
    pcall(function()
        if makefolder and isfolder and not isfolder(PASTA_DELTA) then
            makefolder(PASTA_DELTA)
        end
        if isfile and readfile and isfile(ARQUIVO_CONFIG) then
            local dados = HttpService:JSONDecode(readfile(ARQUIVO_CONFIG))
            if type(dados) == "table" then
                for _, k in ipairs(CAMPOS_SALVAR) do
                    if dados[k] ~= nil then
                        Config[k] = dados[k]
                    end
                end
            end
        else
            SalvarConfiguracaoDelta()
        end
    end)
end

CarregarConfiguracaoDelta()
Config.AutoNatalAtivo = false

local velocidadeValida = false
for _, v in ipairs(VELOCIDADES_TWEEN) do
    if Config.VelocidadeTween == v then velocidadeValida = true end
end
if not velocidadeValida then Config.VelocidadeTween = VELOCIDADE_PADRAO end

if not MODOS_CLICK[Config.ModoClick or ""] then Config.ModoClick = "NORMAL" end
if not Config.FaceClickRaio or Config.FaceClickRaio < 1 then Config.FaceClickRaio = 400 end

getgenv().AutoNatalAtivo = false
getgenv().ArmaNatal = Config.ArmaNatal
getgenv().ModoViagem = false

local ALTURA_EM_CIMA_PRESENTE = 5.5
local ALTURA_EM_CIMA_NPC = 15
local ALTURA_EM_CIMA_BOSS = 8
local RAIO_SPAWN_CAIXA = 35
local TEMPO_MAX_PRESENTE = 2.2
local LIMITE_ESP_OTIMIZADO = 45
local HITS_POR_FRAME = 2
local DIST_CHEGADA_NATAL = 8
local SIM_RADIUS = 800
local DIST_MAX_CLIQUE = 400
local MAX_ALVOS_CLIQUE = 30
local VALIDADE_CACHE_ALVOS = 0.25
local INCLINACAO_MAX = math.rad(72)
local VOO_ACELERACAO = 3.2
local VOO_CURVA = 6.0
local INTERVALO_SCAN_BOSS = 0.5
local PAUSA_ENTRE_DOCES = 1.5
local TEMPO_MAX_COLETA = 40
local TEMPO_MAX_LUTA = 200
local TEMPO_MAX_DESLOCAMENTO = 30
local ESPERA_QUEDA_DOCE = 1.2
local COOLDOWN_MESMO_BOSS = 10

local TEMPO_MAX_CHAMINE_IR = 25
local TEMPO_MAX_MISSAO = 35
local ESPERA_MISSAO_VAZIA = 10
local TEMPO_MAX_SAIDA = 6
local INTERVALO_PROMPT = 0.9

local MEMBROS_HIT = {
    "RightLowerArm", "RightUpperArm", "LeftLowerArm", "LeftUpperArm",
    "RightHand", "LeftHand", "RightLowerLeg", "LeftLowerLeg",
    "RightFoot", "LeftFoot", "UpperTorso", "LowerTorso", "Torso"
}

local PALAVRAS_BOSS_FORTE = {"krampus", "boss", "grinch", "omega", "yeti", "raid"}
local PALAVRAS_BOSS_FRACA = {"santa", "frost", "snow", "natal", "xmas", "event", "king", "rei", "chefe"}
local PALAVRAS_DOCE = {"candy", "doce", "sweet", "drop", "loot", "token", "coin", "presente"}
local PALAVRAS_CHAMINE = {"chamin", "chimney"}
local PALAVRAS_MISSAO = {"present", "gift", "deliver", "entregar", "doce", "candy", "elf", "stocking", "ornament", "snow", "derrote", "kill", "quest"}
local PALAVRAS_SAIDA = {"exit", "sair", "leave", "voltar", "out", "climb"}

local minimizado = false
local ultimoErroCompleto = ""
local reconectandoAgora = false
local horaInicioRejoin = 0

local presentesAbertosCache = setmetatable({}, {__mode = "k"})
local npcsDaMinhaCaixa = {}
local esperandoCaixaQuebrar = false
local posCaixaQuebrada = nil
local horaCaixaQuebrada = 0
local espMap = {}

local alvoMouseCFrame = nil
local alvoMousePart = nil
local boxAlvoAtual = nil
local partAlvoAtual = nil

local cacheAlvos = {}
local cacheHoraAlvos = 0

local vooBV = nil
local vooBG = nil
local vooManual = false
local vooDestino = nil
local vooOlharAlvo = nil
local vooVel = 0
local vooRoll = 0
local vooDirecaoAnt = Vector3.new(0, 0, -1)
local teclasVoo = {f = 0, b = 0, l = 0, r = 0, u = 0, d = 0}

local estado = "FARM"
local bossAlvo = nil
local alvoForcado = nil
local posMorteBoss = nil
local horaInicioBoss = 0
local horaPortal = 0
local horaMorteBoss = 0
local nomeUltimoBossMorto = ""
local horaUltimoBossMorto = 0
local doceAtual = nil
local horaUltimoDoce = 0
local tentativasDoce = 0
local docesIgnorados = setmetatable({}, {__mode = "k"})

local horaChamine = 0
local chaminePrompt = nil
local posAntesChamine = nil
local promptsUsados = setmetatable({}, {__mode = "k"})
local horaUltimoPrompt = 0
local horaSaida = 0

local horaUltimoHaki = 0
local contadorFrames = 0

local RegAttack = nil
local RegHit = nil
local CommRemote = nil

local function ObterRemotes()
    if RegAttack and RegAttack.Parent and RegHit and RegHit.Parent then
        return RegAttack, RegHit
    end
    local modules = ReplicatedStorage:FindFirstChild("Modules")
    local net = modules and modules:FindFirstChild("Net")
    if not net then return nil, nil end
    RegAttack = net:FindFirstChild("RE/RegisterAttack")
    RegHit = net:FindFirstChild("RE/RegisterHit")
    return RegAttack, RegHit
end

local function CommF()
    if CommRemote and CommRemote.Parent then return CommRemote end
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    CommRemote = remotes and remotes:FindFirstChild("CommF_")
    return CommRemote
end

-- =========================================================
-- ANTI-AFK + REJOIN
-- =========================================================
pcall(function()
    lp.Idled:Connect(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end)

task.spawn(function()
    while task.wait(60) do
        if not Vivo() then return end
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end)

local function ExecutarRejoinAutomatico()
    if reconectandoAgora then return end
    reconectandoAgora = true
    horaInicioRejoin = os.clock()
    SalvarConfiguracaoDelta()

    task.spawn(function()
        while Vivo() do
            pcall(function()
                if #Players:GetPlayers() <= 1 then
                    TeleportService:Teleport(game.PlaceId, lp)
                else
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, lp)
                end
            end)
            task.wait(3)
            pcall(function()
                TeleportService:Teleport(game.PlaceId, lp)
            end)
            task.wait(4)
        end
    end)
end

pcall(function()
    GuiService.ErrorMessageChanged:Connect(function(msg)
        if not Vivo() then return end
        if msg and msg ~= "" then
            ExecutarRejoinAutomatico()
        end
    end)
end)

pcall(function()
    local promptOverlay = CoreGui:FindFirstChild("RobloxPromptGui") and CoreGui.RobloxPromptGui:FindFirstChild("promptOverlay")
    if promptOverlay then
        promptOverlay.ChildAdded:Connect(function(child)
            if not Vivo() then return end
            if child.Name == "ErrorPrompt" then
                ExecutarRejoinAutomatico()
            end
        end)
    end
end)

task.spawn(function()
    local ultimoPingServidor = tick()
    RunService.Stepped:Connect(function()
        ultimoPingServidor = tick()
    end)

    while task.wait(2) do
        if not Vivo() then return end
        if reconectandoAgora and (os.clock() - horaInicioRejoin) > 25 then
            reconectandoAgora = false
        end

        local promptOverlay = CoreGui:FindFirstChild("RobloxPromptGui") and CoreGui.RobloxPromptGui:FindFirstChild("promptOverlay")
        if promptOverlay and promptOverlay:FindFirstChild("ErrorPrompt") then
            ExecutarRejoinAutomatico()
        end
        if (tick() - ultimoPingServidor) > 18 then
            ExecutarRejoinAutomatico()
        end
    end
end)

-- =========================================================
-- ANTI-BAN
-- =========================================================
task.spawn(function()
    while task.wait(5) do
        if not Vivo() then return end
        if getgenv().AutoNatalAtivo or getgenv().ModoViagem or Config.FaceClick or vooManual then
            DefinirRadius(SIM_RADIUS)
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(math.random(240, 420))
        if not Vivo() then return end
        if getgenv().AutoNatalAtivo or getgenv().ModoViagem then
            pcall(function()
                local commF = CommF()
                if commF then
                    commF:InvokeServer("Buso")
                end
            end)
            task.wait(math.random(1200, 2600) / 1000)
        end
    end
end)

task.spawn(function()
    while task.wait(9) do
        if not Vivo() then return end
        if getgenv().AutoNatalAtivo or getgenv().ModoViagem then
            local char = lp.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hrp and hrp.Parent and hum and hum.Health > 0 then
                if hrp.AssemblyLinearVelocity.Magnitude > 900 then
                    hrp.AssemblyLinearVelocity = Vector3.zero
                end
                if hum.WalkSpeed ~= 16 then
                    pcall(function() hum.WalkSpeed = 16 end)
                end
            end
        end
    end
end)

-- =========================================================
-- HOOK DE MIRA
-- =========================================================
pcall(function()
    if hookmetamethod and getnamecallmethod and checkcaller then
        local oldIndex
        oldIndex = hookmetamethod(game, "__index", function(self, key)
            if not checkcaller() and self == mouse and alvoMouseCFrame then
                if key == "Hit" then
                    return alvoMouseCFrame
                elseif key == "Target" then
                    if alvoMousePart and alvoMousePart.Parent then
                        return alvoMousePart
                    end
                    return nil
                end
            end
            return oldIndex(self, key)
        end)

        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
            local method = getnamecallmethod()
            local totalArgs = select("#", ...)
            if totalArgs > 0 and not checkcaller() and alvoMouseCFrame then
                local primeiro = ...
                local tipo = typeof(primeiro)
                if (method == "InvokeServer" or method == "FireServer") and (tipo == "Vector3" or tipo == "CFrame") then
                    local args = table.pack(...)
                    if tipo == "Vector3" then
                        args[1] = alvoMouseCFrame.Position
                    else
                        args[1] = alvoMouseCFrame
                    end
                    return oldNamecall(self, table.unpack(args, 1, totalArgs))
                end
            end
            return oldNamecall(self, ...)
        end)
    end
end)

-- =========================================================
-- OTIMIZAÇÃO
-- =========================================================
local otimizacaoAtiva = false
local guardado = setmetatable({}, {__mode = "k"})
local conexaoOtimizacao = nil
local luzGuardada = nil

local function Guardar(inst, prop, valor)
    local t = guardado[inst]
    if not t then
        t = {}
        guardado[inst] = t
    end
    if t[prop] == nil then
        t[prop] = {valor = valor}
    end
end

local function OtimizarObjeto(v)
    if not otimizacaoAtiva then return end
    pcall(function()
        if v:IsA("BasePart") then
            Guardar(v, "Material", v.Material)
            Guardar(v, "Reflectance", v.Reflectance)
            Guardar(v, "CastShadow", v.CastShadow)
            v.Material = Enum.Material.SmoothPlastic
            v.Reflectance = 0
            v.CastShadow = false
        elseif v:IsA("Decal") or v:IsA("Texture") then
            Guardar(v, "Transparency", v.Transparency)
            v.Transparency = 1
        elseif v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") or v:IsA("Beam") then
            Guardar(v, "Enabled", v.Enabled)
            v.Enabled = false
        elseif v:IsA("Explosion") then
            Guardar(v, "BlastPressure", v.BlastPressure)
            Guardar(v, "BlastRadius", v.BlastRadius)
            v.BlastPressure = 1
            v.BlastRadius = 1
        elseif v:IsA("Light") then
            Guardar(v, "Enabled", v.Enabled)
            v.Enabled = false
        elseif v:IsA("Highlight") then
            Guardar(v, "Enabled", v.Enabled)
            v.Enabled = false
        elseif v:IsA("Sky") then
            Guardar(v, "StarCount", v.StarCount)
            Guardar(v, "CelestialBodiesShown", v.CelestialBodiesShown)
            v.StarCount = 0
            v.CelestialBodiesShown = false
        elseif v:IsA("Clouds") then
            Guardar(v, "Cover", v.Cover)
            Guardar(v, "Density", v.Density)
            v.Cover = 0
            v.Density = 0
        elseif v:IsA("Atmosphere") then
            Guardar(v, "Density", v.Density)
            Guardar(v, "Haze", v.Haze)
            v.Density = 0.1
            v.Haze = 0
        end
    end)
end

local function RestaurarTudo()
    for inst, props in pairs(guardado) do
        if inst then
            for prop, dados in pairs(props) do
                pcall(function()
                    inst[prop] = dados.valor
                end)
            end
        end
    end
    table.clear(guardado)
end

local function AplicarOtimizacao()
    if otimizacaoAtiva then return end
    otimizacaoAtiva = true

    pcall(function()
        luzGuardada = {
            Qualidade = settings().Rendering.QualityLevel,
            Sombras = Lighting.GlobalShadows,
            FogEnd = Lighting.FogEnd,
            Brilho = Lighting.Brightness,
            Efeitos = {},
            Terreno = {}
        }

        for _, eff in ipairs(Lighting:GetChildren()) do
            if eff:IsA("PostEffect") then
                luzGuardada.Efeitos[eff] = eff.Enabled
                eff.Enabled = false
            end
        end

        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        Lighting.Brightness = 1

        local terreno = Workspace:FindFirstChildOfClass("Terrain")
        if terreno then
            luzGuardada.Terreno = {
                WaterWaveSize = terreno.WaterWaveSize,
                WaterWaveSpeed = terreno.WaterWaveSpeed,
                WaterReflectance = terreno.WaterReflectance,
                Decoration = terreno.Decoration
            }
            terreno.WaterWaveSize = 0
            terreno.WaterWaveSpeed = 0
            terreno.WaterReflectance = 0
            terreno.Decoration = false
        end
    end)

    for _, obj in ipairs(Workspace:GetDescendants()) do
        OtimizarObjeto(obj)
    end

    if conexaoOtimizacao then
        conexaoOtimizacao:Disconnect()
        conexaoOtimizacao = nil
    end
    conexaoOtimizacao = Workspace.DescendantAdded:Connect(function(desc)
        OtimizarObjeto(desc)
    end)
end

local function RemoverOtimizacao()
    if not otimizacaoAtiva then return end
    otimizacaoAtiva = false

    if conexaoOtimizacao then
        conexaoOtimizacao:Disconnect()
        conexaoOtimizacao = nil
    end

    RestaurarTudo()

    pcall(function()
        if luzGuardada then
            settings().Rendering.QualityLevel = luzGuardada.Qualidade
            Lighting.GlobalShadows = luzGuardada.Sombras
            Lighting.FogEnd = luzGuardada.FogEnd
            Lighting.Brightness = luzGuardada.Brilho
            for eff, estadoEfeito in pairs(luzGuardada.Efeitos) do
                if eff and eff.Parent then
                    eff.Enabled = estadoEfeito
                end
            end
            local terreno = Workspace:FindFirstChildOfClass("Terrain")
            if terreno then
                for prop, valor in pairs(luzGuardada.Terreno) do
                    terreno[prop] = valor
                end
            end
        end
    end)

    luzGuardada = nil
end

local function IntervaloESP()
    return Config.ModoLeve and 1.2 or (Config.OtimizarJogo and 0.8 or 0.35)
end

-- =========================================================
-- INTERFACE
-- =========================================================
local gui = Instance.new("ScreenGui")
gui.Name = "AutoNatalUltimateSave"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = PASTA_GUI

local LARGURA = EH_MOBILE and 268 or 240
local ALTURA_BASE = 400

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, LARGURA, 0, ALTURA_BASE)
frame.Position = UDim2.new(0.03, 0, 0.05, 0)
frame.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.ClipsDescendants = true
frame.Parent = gui

local cFrame = Instance.new("UICorner")
cFrame.CornerRadius = UDim.new(0, 9)
cFrame.Parent = frame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(55, 65, 85)
stroke.Thickness = 1.5
stroke.Parent = frame

local titulo = Instance.new("TextLabel")
titulo.Size = UDim2.new(0.80, 0, 0, 24)
titulo.Position = UDim2.new(0.05, 0, 0, 0)
titulo.BackgroundTransparency = 1
titulo.Text = "NATAL 2026 — AUTO FARM"
titulo.TextColor3 = Color3.fromRGB(120, 255, 160)
titulo.Font = Enum.Font.GothamBold
titulo.TextSize = 9
titulo.TextXAlignment = Enum.TextXAlignment.Left
titulo.Parent = frame

local btnMin = Instance.new("TextButton")
btnMin.Size = UDim2.new(0, 22, 0, 20)
btnMin.Position = UDim2.new(1, -26, 0, 2)
btnMin.BackgroundColor3 = Color3.fromRGB(35, 40, 52)
btnMin.TextColor3 = Color3.fromRGB(255, 255, 255)
btnMin.Font = Enum.Font.GothamBold
btnMin.TextSize = 13
btnMin.Text = "-"
btnMin.Parent = frame

local cMin = Instance.new("UICorner")
cMin.CornerRadius = UDim.new(0, 5)
cMin.Parent = btnMin

local arrastando = false
local offsetArraste = nil

local function IniciarArraste(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        arrastando = true
        offsetArraste = input.Position - frame.AbsolutePosition
    end
end

local function MoverArraste(input)
    if arrastando and offsetArraste then
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            frame.Position = UDim2.new(0, input.Position.X - offsetArraste.X, 0, input.Position.Y - offsetArraste.Y)
        end
    end
end

local function PararArraste(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        arrastando = false
        offsetArraste = nil
    end
end

titulo.InputBegan:Connect(IniciarArraste)
titulo.InputEnded:Connect(PararArraste)
UserInputService.InputChanged:Connect(MoverArraste)
UserInputService.InputEnded:Connect(PararArraste)

btnMin.MouseButton1Click:Connect(function()
    minimizado = not minimizado
    frame.Size = minimizado and UDim2.new(0, LARGURA, 0, 25) or UDim2.new(0, LARGURA, 0, ALTURA_BASE)
    btnMin.Text = minimizado and "+" or "-"
end)

local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0.90, 0, 0, 30)
btn.Position = UDim2.new(0.05, 0, 0, 25)
btn.BackgroundColor3 = Color3.fromRGB(185, 45, 55)
btn.TextColor3 = Color3.fromRGB(255, 255, 255)
btn.Font = Enum.Font.GothamBold
btn.TextSize = 12
btn.Text = "LIGAR FARM"
btn.Parent = frame

local cBtn = Instance.new("UICorner")
cBtn.CornerRadius = UDim.new(0, 7)
cBtn.Parent = btn

local btnMelee = Instance.new("TextButton")
btnMelee.Size = UDim2.new(0.43, 0, 0, 25)
btnMelee.Position = UDim2.new(0.05, 0, 0, 61)
btnMelee.BackgroundColor3 = (Config.ArmaNatal == "Melee") and Color3.fromRGB(45, 130, 230) or Color3.fromRGB(35, 38, 48)
btnMelee.TextColor3 = (Config.ArmaNatal == "Melee") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 185, 200)
btnMelee.Font = Enum.Font.GothamBold
btnMelee.TextSize = 10
btnMelee.Text = "Estilo Luta"
btnMelee.Parent = frame

local cMelee = Instance.new("UICorner")
cMelee.CornerRadius = UDim.new(0, 6)
cMelee.Parent = btnMelee

local btnSword = Instance.new("TextButton")
btnSword.Size = UDim2.new(0.43, 0, 0, 25)
btnSword.Position = UDim2.new(0.52, 0, 0, 61)
btnSword.BackgroundColor3 = (Config.ArmaNatal == "Sword") and Color3.fromRGB(45, 130, 230) or Color3.fromRGB(35, 38, 48)
btnSword.TextColor3 = (Config.ArmaNatal == "Sword") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 185, 200)
btnSword.Font = Enum.Font.GothamBold
btnSword.TextSize = 10
btnSword.Text = "Espada"
btnSword.Parent = frame

local cSword = Instance.new("UICorner")
cSword.CornerRadius = UDim.new(0, 6)
cSword.Parent = btnSword

local btnSkills = Instance.new("TextButton")
btnSkills.Size = UDim2.new(0.90, 0, 0, 22)
btnSkills.Position = UDim2.new(0.05, 0, 0, 91)
btnSkills.TextColor3 = Color3.fromRGB(255, 255, 255)
btnSkills.Font = Enum.Font.GothamBold
btnSkills.TextSize = 9
btnSkills.Text = "SKILLS: " .. (Config.SkillModo or "NORMAL")
btnSkills.Parent = frame

local cSk = Instance.new("UICorner")
cSk.CornerRadius = UDim.new(0, 6)
cSk.Parent = btnSkills

local MODOS_SKILL = {
    OFF    = {delay = 0,    cooldown = 0},
    LENTO  = {delay = 1.10, cooldown = 7},
    NORMAL = {delay = 0.45, cooldown = 3},
    RAPIDO = {delay = 0.20, cooldown = 1.4}
}
local ORDEM_SKILL = {"LENTO", "NORMAL", "RAPIDO", "OFF"}

local function CorDoModoSkill(modo)
    if modo == "OFF" then return Color3.fromRGB(45, 48, 58) end
    if modo == "LENTO" then return Color3.fromRGB(60, 110, 70) end
    if modo == "RAPIDO" then return Color3.fromRGB(200, 90, 40) end
    return Color3.fromRGB(40, 135, 95)
end

btnSkills.BackgroundColor3 = CorDoModoSkill(Config.SkillModo or "NORMAL")

local btnOtimizar = Instance.new("TextButton")
btnOtimizar.Size = UDim2.new(0.90, 0, 0, 22)
btnOtimizar.Position = UDim2.new(0.05, 0, 0, 118)
btnOtimizar.BackgroundColor3 = Config.OtimizarJogo and Color3.fromRGB(55, 115, 195) or Color3.fromRGB(45, 48, 58)
btnOtimizar.TextColor3 = Color3.fromRGB(255, 255, 255)
btnOtimizar.Font = Enum.Font.GothamBold
btnOtimizar.TextSize = 9
btnOtimizar.Text = Config.OtimizarJogo and "Otimizar: ON (Farm Leve)" or "Otimizar: OFF"
btnOtimizar.Parent = frame

local cOtim = Instance.new("UICorner")
cOtim.CornerRadius = UDim.new(0, 6)
cOtim.Parent = btnOtimizar

local btnFaceClick = Instance.new("TextButton")
btnFaceClick.Size = UDim2.new(0.90, 0, 0, 22)
btnFaceClick.Position = UDim2.new(0.05, 0, 0, 145)
btnFaceClick.BackgroundColor3 = Config.FaceClick and Color3.fromRGB(225, 130, 35) or Color3.fromRGB(45, 48, 58)
btnFaceClick.TextColor3 = Color3.fromRGB(255, 255, 255)
btnFaceClick.Font = Enum.Font.GothamBold
btnFaceClick.TextSize = 9
btnFaceClick.Text = Config.FaceClick and "FAST ATTACK: ON" or "FAST ATTACK: OFF"
btnFaceClick.Parent = frame

local cFC = Instance.new("UICorner")
cFC.CornerRadius = UDim.new(0, 6)
cFC.Parent = btnFaceClick

local function CorDoModoClick(modo)
    if modo == "LENTO" then return Color3.fromRGB(60, 100, 70) end
    if modo == "RAPIDO" then return Color3.fromRGB(200, 100, 40) end
    if modo == "MAXIMO" then return Color3.fromRGB(215, 45, 45) end
    return Color3.fromRGB(70, 85, 120)
end

local ROTULOS_MODO = {LENTO = "LENTO", NORMAL = "NORMAL", RAPIDO = "RÁPIDO", MAXIMO = "MÁXIMO"}
local botoesModo = {}
local POSICOES_MODO = {0.05, 0.285, 0.52, 0.755}

local function AtualizarBotoesModo()
    for chave, b in pairs(botoesModo) do
        if chave == Config.ModoClick then
            b.BackgroundColor3 = CorDoModoClick(chave)
            b.TextColor3 = Color3.fromRGB(255, 255, 255)
        else
            b.BackgroundColor3 = Color3.fromRGB(38, 41, 50)
            b.TextColor3 = Color3.fromRGB(155, 160, 175)
        end
    end
end

for i, chave in ipairs(ORDEM_CLICK) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.195, 0, 0, 18)
    b.Position = UDim2.new(POSICOES_MODO[i], 0, 0, 172)
    b.BackgroundColor3 = Color3.fromRGB(38, 41, 50)
    b.TextColor3 = Color3.fromRGB(155, 160, 175)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 8
    b.Text = ROTULOS_MODO[chave]
    b.Parent = frame

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = b

    botoesModo[chave] = b

    b.MouseButton1Click:Connect(function()
        Config.ModoClick = chave
        AtualizarBotoesModo()
        SalvarConfiguracaoDelta()
    end)
end

AtualizarBotoesModo()

local btnAlcance = Instance.new("TextButton")
btnAlcance.Size = UDim2.new(0.90, 0, 0, 18)
btnAlcance.Position = UDim2.new(0.05, 0, 0, 194)
btnAlcance.BackgroundColor3 = Color3.fromRGB(60, 55, 40)
btnAlcance.TextColor3 = Color3.fromRGB(255, 220, 160)
btnAlcance.Font = Enum.Font.GothamBold
btnAlcance.TextSize = 9
btnAlcance.Text = "ALCANCE: " .. Config.FaceClickRaio .. "m"
btnAlcance.Parent = frame

local cAl = Instance.new("UICorner")
cAl.CornerRadius = UDim.new(0, 6)
cAl.Parent = btnAlcance

local btnLeve = Instance.new("TextButton")
btnLeve.Size = UDim2.new(0.90, 0, 0, 18)
btnLeve.Position = UDim2.new(0.05, 0, 0, 216)
btnLeve.BackgroundColor3 = Config.ModoLeve and Color3.fromRGB(120, 80, 190) or Color3.fromRGB(45, 48, 58)
btnLeve.TextColor3 = Color3.fromRGB(255, 255, 255)
btnLeve.Font = Enum.Font.GothamBold
btnLeve.TextSize = 9
btnLeve.Text = Config.ModoLeve and "MODO LEVE: ON" or "MODO LEVE: OFF"
btnLeve.Parent = frame

local cLv = Instance.new("UICorner")
cLv.CornerRadius = UDim.new(0, 6)
cLv.Parent = btnLeve

local btnVelocidade = Instance.new("TextButton")
btnVelocidade.Size = UDim2.new(0.90, 0, 0, 18)
btnVelocidade.Position = UDim2.new(0.05, 0, 0, 238)
btnVelocidade.BackgroundColor3 = Color3.fromRGB(50, 70, 110)
btnVelocidade.TextColor3 = Color3.fromRGB(210, 230, 255)
btnVelocidade.Font = Enum.Font.GothamBold
btnVelocidade.TextSize = 9
btnVelocidade.Text = "VELOCIDADE DO VOO: " .. Config.VelocidadeTween
btnVelocidade.Parent = frame

local cVel = Instance.new("UICorner")
cVel.CornerRadius = UDim.new(0, 6)
cVel.Parent = btnVelocidade

local btnIrNatal = Instance.new("TextButton")
btnIrNatal.Size = UDim2.new(0.90, 0, 0, 18)
btnIrNatal.Position = UDim2.new(0.05, 0, 0, 260)
btnIrNatal.BackgroundColor3 = Color3.fromRGB(35, 130, 165)
btnIrNatal.TextColor3 = Color3.fromRGB(255, 255, 255)
btnIrNatal.Font = Enum.Font.GothamBold
btnIrNatal.TextSize = 9
btnIrNatal.Text = "IR ATÉ NATAL"
btnIrNatal.Parent = frame

local cIr = Instance.new("UICorner")
cIr.CornerRadius = UDim.new(0, 6)
cIr.Parent = btnIrNatal

local btnVoar = Instance.new("TextButton")
btnVoar.Size = UDim2.new(0.90, 0, 0, 18)
btnVoar.Position = UDim2.new(0.05, 0, 0, 282)
btnVoar.BackgroundColor3 = Color3.fromRGB(45, 48, 58)
btnVoar.TextColor3 = Color3.fromRGB(255, 255, 255)
btnVoar.Font = Enum.Font.GothamBold
btnVoar.TextSize = 9
btnVoar.Text = "VOAR LIVRE: OFF (WASD + Espaço)"
btnVoar.Parent = frame

local cVoa = Instance.new("UICorner")
cVoa.CornerRadius = UDim.new(0, 6)
cVoa.Parent = btnVoar

local btnBoss = Instance.new("TextButton")
btnBoss.Size = UDim2.new(0.90, 0, 0, 18)
btnBoss.Position = UDim2.new(0.05, 0, 0, 304)
btnBoss.BackgroundColor3 = Config.AutoBoss and Color3.fromRGB(175, 55, 130) or Color3.fromRGB(45, 48, 58)
btnBoss.TextColor3 = Color3.fromRGB(255, 255, 255)
btnBoss.Font = Enum.Font.GothamBold
btnBoss.TextSize = 9
btnBoss.Text = Config.AutoBoss and "AUTO BOSS DO EVENTO: ON" or "AUTO BOSS DO EVENTO: OFF"
btnBoss.Parent = frame

local cBoss = Instance.new("UICorner")
cBoss.CornerRadius = UDim.new(0, 6)
cBoss.Parent = btnBoss

local btnChamine = Instance.new("TextButton")
btnChamine.Size = UDim2.new(0.90, 0, 0, 18)
btnChamine.Position = UDim2.new(0.05, 0, 0, 326)
btnChamine.BackgroundColor3 = Config.Chamine and Color3.fromRGB(200, 150, 45) or Color3.fromRGB(45, 48, 58)
btnChamine.TextColor3 = Color3.fromRGB(255, 255, 255)
btnChamine.Font = Enum.Font.GothamBold
btnChamine.TextSize = 9
btnChamine.Text = Config.Chamine and "FARM DE CHAMINÉ: ON" or "FARM DE CHAMINÉ: OFF"
btnChamine.Parent = frame

local cCh = Instance.new("UICorner")
cCh.CornerRadius = UDim.new(0, 6)
cCh.Parent = btnChamine

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(0.92, 0, 0, 16)
statusLbl.Position = UDim2.new(0.04, 0, 0, 348)
statusLbl.BackgroundTransparency = 1
statusLbl.TextColor3 = Color3.fromRGB(130, 235, 255)
statusLbl.Font = Enum.Font.GothamSemibold
statusLbl.TextSize = 9
statusLbl.Text = "Status: Parado (config salva)"
statusLbl.Parent = frame

local diagLbl = Instance.new("TextLabel")
diagLbl.Size = UDim2.new(0.92, 0, 0, 14)
diagLbl.Position = UDim2.new(0.04, 0, 0, 366)
diagLbl.BackgroundTransparency = 1
diagLbl.TextColor3 = Color3.fromRGB(255, 190, 110)
diagLbl.Font = Enum.Font.Gotham
diagLbl.TextSize = 8
diagLbl.Text = "Arma: -- | Alvos: --"
diagLbl.Parent = frame

local contLbl = Instance.new("TextLabel")
contLbl.Size = UDim2.new(0.92, 0, 0, 14)
contLbl.Position = UDim2.new(0.04, 0, 0, 382)
contLbl.BackgroundTransparency = 1
contLbl.TextColor3 = Color3.fromRGB(190, 195, 210)
contLbl.Font = Enum.Font.Gotham
contLbl.TextSize = 8
contLbl.Text = ""
contLbl.Parent = frame

local function atualizarContadorUI()
    contLbl.Text = "Pres: " .. Config.PresentesNoServerAtual .. " | Total: " .. Config.TotalPresentesGeral .. " | Chaminés: " .. Config.ChaminesFeitas
end
atualizarContadorUI()

btnSkills.MouseButton1Click:Connect(function()
    local atual = Config.SkillModo or "NORMAL"
    local proximo = "NORMAL"
    for i, v in ipairs(ORDEM_SKILL) do
        if atual == v then
            proximo = ORDEM_SKILL[(i % #ORDEM_SKILL) + 1]
            break
        end
    end
    Config.SkillModo = proximo
    btnSkills.Text = "SKILLS: " .. proximo
    btnSkills.BackgroundColor3 = CorDoModoSkill(proximo)
    SalvarConfiguracaoDelta()
end)

btnOtimizar.MouseButton1Click:Connect(function()
    Config.OtimizarJogo = not Config.OtimizarJogo

    if Config.OtimizarJogo then
        AplicarOtimizacao()
        btnOtimizar.Text = "Otimizar: ON (Farm Leve)"
        btnOtimizar.BackgroundColor3 = Color3.fromRGB(55, 115, 195)
    else
        RemoverOtimizacao()
        btnOtimizar.Text = "Otimizar: OFF"
        btnOtimizar.BackgroundColor3 = Color3.fromRGB(45, 48, 58)
    end

    SalvarConfiguracaoDelta()
end)

btnAlcance.MouseButton1Click:Connect(function()
    local passos = {80, 150, 250, 400}
    local atual = Config.FaceClickRaio
    local proximo = passos[1]
    for i, v in ipairs(passos) do
        if atual == v then
            proximo = passos[(i % #passos) + 1]
            break
        end
        if atual < v then
            proximo = v
            break
        end
    end
    Config.FaceClickRaio = proximo
    btnAlcance.Text = "ALCANCE: " .. proximo .. "m"
    cacheHoraAlvos = 0
    SalvarConfiguracaoDelta()
end)

btnVelocidade.MouseButton1Click:Connect(function()
    local atual = Config.VelocidadeTween
    local idx = nil
    for i, v in ipairs(VELOCIDADES_TWEEN) do
        if atual == v then idx = i break end
    end
    local proximo = VELOCIDADES_TWEEN[idx and ((idx % #VELOCIDADES_TWEEN) + 1) or 1]
    Config.VelocidadeTween = proximo
    btnVelocidade.Text = "VELOCIDADE DO VOO: " .. proximo
    SalvarConfiguracaoDelta()
end)

if Config.OtimizarJogo then
    AplicarOtimizacao()
end

-- =========================================================
-- ALERTA
-- =========================================================
local alertaFrame = Instance.new("Frame")
alertaFrame.Size = UDim2.new(0, 300, 0, 220)
alertaFrame.Position = UDim2.new(0.5, -150, 0.02, 0)
alertaFrame.BackgroundColor3 = Color3.fromRGB(45, 12, 16)
alertaFrame.Visible = false
alertaFrame.Active = true
alertaFrame.Draggable = true
alertaFrame.ZIndex = 20
alertaFrame.Parent = gui

local cAlerta = Instance.new("UICorner")
cAlerta.CornerRadius = UDim.new(0, 10)
cAlerta.Parent = alertaFrame

local strokeAlerta = Instance.new("UIStroke")
strokeAlerta.Color = Color3.fromRGB(255, 75, 75)
strokeAlerta.Thickness = 2
strokeAlerta.Parent = alertaFrame

local tituloAlerta = Instance.new("TextLabel")
tituloAlerta.Size = UDim2.new(1, 0, 0, 26)
tituloAlerta.BackgroundTransparency = 1
tituloAlerta.Text = "ALERTA"
tituloAlerta.TextColor3 = Color3.fromRGB(255, 110, 110)
tituloAlerta.Font = Enum.Font.GothamBold
tituloAlerta.TextSize = 12
tituloAlerta.ZIndex = 21
tituloAlerta.Parent = alertaFrame

local boxErro = Instance.new("TextBox")
boxErro.Size = UDim2.new(0.92, 0, 0, 146)
boxErro.Position = UDim2.new(0.04, 0, 0, 28)
boxErro.BackgroundColor3 = Color3.fromRGB(20, 10, 12)
boxErro.TextColor3 = Color3.fromRGB(255, 220, 220)
boxErro.Font = Enum.Font.Code
boxErro.TextSize = 10
boxErro.TextWrapped = true
boxErro.MultiLine = true
boxErro.ClearTextOnFocus = false
boxErro.TextXAlignment = Enum.TextXAlignment.Left
boxErro.TextYAlignment = Enum.TextYAlignment.Top
boxErro.Text = ""
boxErro.ZIndex = 21
boxErro.Parent = alertaFrame

local btnCopiarErro = Instance.new("TextButton")
btnCopiarErro.Size = UDim2.new(0.58, 0, 0, 30)
btnCopiarErro.Position = UDim2.new(0.04, 0, 0, 180)
btnCopiarErro.BackgroundColor3 = Color3.fromRGB(220, 60, 60)
btnCopiarErro.TextColor3 = Color3.fromRGB(255, 255, 255)
btnCopiarErro.Font = Enum.Font.GothamBold
btnCopiarErro.TextSize = 11
btnCopiarErro.Text = "COPIAR"
btnCopiarErro.ZIndex = 21
btnCopiarErro.Parent = alertaFrame

local cCop = Instance.new("UICorner")
cCop.CornerRadius = UDim.new(0, 6)
cCop.Parent = btnCopiarErro

local btnFecharAlerta = Instance.new("TextButton")
btnFecharAlerta.Size = UDim2.new(0.30, 0, 0, 30)
btnFecharAlerta.Position = UDim2.new(0.66, 0, 0, 180)
btnFecharAlerta.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
btnFecharAlerta.TextColor3 = Color3.fromRGB(255, 255, 255)
btnFecharAlerta.Font = Enum.Font.GothamBold
btnFecharAlerta.TextSize = 11
btnFecharAlerta.Text = "FECHAR"
btnFecharAlerta.ZIndex = 21
btnFecharAlerta.Parent = alertaFrame

local cFec = Instance.new("UICorner")
cFec.CornerRadius = UDim.new(0, 6)
cFec.Parent = btnFecharAlerta

local function DisparaAlertaErro(origem, msg)
    local textoErro = "[" .. origem .. "] " .. tostring(msg)
    if textoErro == ultimoErroCompleto then return end
    ultimoErroCompleto = textoErro

    stroke.Color = Color3.fromRGB(255, 65, 65)
    diagLbl.TextColor3 = Color3.fromRGB(255, 90, 90)
    diagLbl.Text = "ERRO! Veja o alerta na tela"

    boxErro.Text = textoErro
    alertaFrame.Visible = true
end

btnCopiarErro.MouseButton1Click:Connect(function()
    if CopiarTexto(boxErro.Text) then
        btnCopiarErro.Text = "COPIADO!"
        task.wait(1)
        btnCopiarErro.Text = "COPIAR"
    end
end)

btnFecharAlerta.MouseButton1Click:Connect(function()
    alertaFrame.Visible = false
end)

btnMelee.MouseButton1Click:Connect(function()
    getgenv().ArmaNatal = "Melee"
    Config.ArmaNatal = "Melee"
    btnMelee.BackgroundColor3 = Color3.fromRGB(45, 130, 230)
    btnMelee.TextColor3 = Color3.fromRGB(255, 255, 255)
    btnSword.BackgroundColor3 = Color3.fromRGB(35, 38, 48)
    btnSword.TextColor3 = Color3.fromRGB(180, 185, 200)
    SalvarConfiguracaoDelta()
end)

btnSword.MouseButton1Click:Connect(function()
    getgenv().ArmaNatal = "Sword"
    Config.ArmaNatal = "Sword"
    btnSword.BackgroundColor3 = Color3.fromRGB(45, 130, 230)
    btnSword.TextColor3 = Color3.fromRGB(255, 255, 255)
    btnMelee.BackgroundColor3 = Color3.fromRGB(35, 38, 48)
    btnMelee.TextColor3 = Color3.fromRGB(180, 185, 200)
    SalvarConfiguracaoDelta()
end)

-- =========================================================
-- MOTOR DE VOO
-- =========================================================
local function GarantirCorpoVoo(hrp)
    if not vooBV or not vooBV.Parent then
        vooBV = Instance.new("BodyVelocity")
        vooBV.Name = "NatalVooBV"
        vooBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        vooBV.Velocity = Vector3.zero
        vooBV.Parent = hrp
    end
    if not vooBG or not vooBG.Parent then
        vooBG = Instance.new("BodyGyro")
        vooBG.Name = "NatalVooBG"
        vooBG.P = 9e4
        vooBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        vooBG.CFrame = hrp.CFrame
        vooBG.Parent = hrp
    end
end

local function DestruirCorpoVoo()
    if vooBV then
        pcall(function() vooBV:Destroy() end)
        vooBV = nil
    end
    if vooBG then
        pcall(function() vooBG:Destroy() end)
        vooBG = nil
    end
end

local function PararVoo()
    vooDestino = nil
    vooOlharAlvo = nil
    vooVel = 0
    vooRoll = 0
end

local function AplicarDirecaoVoo(hrp, dir, velocidade, suavidade)
    if not vooBV or not vooBG then return end

    vooVel = vooVel + (velocidade - vooVel) * math.clamp(suavidade, 0, 1)
    vooBV.Velocity = dir * vooVel

    local cruz = vooDirecaoAnt:Cross(dir)
    local rollAlvo = math.clamp(cruz.Y * 12, -0.5, 0.5)
    vooRoll = vooRoll + (rollAlvo - vooRoll) * 0.15
    vooDirecaoAnt = dir

    local velMax = Config.VelocidadeTween or VELOCIDADE_PADRAO
    local forca = math.clamp(vooVel / math.max(velMax, 1), 0, 1)

    vooBG.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + dir) * CFrame.Angles(-INCLINACAO_MAX * forca, 0, vooRoll)
end

local function VoarPara(destino, olhar)
    if not destino then return end
    vooDestino = destino
    vooOlharAlvo = olhar
end

UserInputService.InputBegan:Connect(function(input, processado)
    if processado or not vooManual then return end
    local k = input.KeyCode
    if k == Enum.KeyCode.W then teclasVoo.f = 1
    elseif k == Enum.KeyCode.S then teclasVoo.b = -1
    elseif k == Enum.KeyCode.A then teclasVoo.l = -1
    elseif k == Enum.KeyCode.D then teclasVoo.r = 1
    elseif k == Enum.KeyCode.Space then teclasVoo.u = 1
    elseif k == Enum.KeyCode.LeftControl or k == Enum.KeyCode.LeftShift then teclasVoo.d = -1
    end
end)

UserInputService.InputEnded:Connect(function(input)
    local k = input.KeyCode
    if k == Enum.KeyCode.W then teclasVoo.f = 0
    elseif k == Enum.KeyCode.S then teclasVoo.b = 0
    elseif k == Enum.KeyCode.A then teclasVoo.l = 0
    elseif k == Enum.KeyCode.D then teclasVoo.r = 0
    elseif k == Enum.KeyCode.Space then teclasVoo.u = 0
    elseif k == Enum.KeyCode.LeftControl or k == Enum.KeyCode.LeftShift then teclasVoo.d = 0
    end
end)

btnVoar.MouseButton1Click:Connect(function()
    vooManual = not vooManual
    teclasVoo = {f = 0, b = 0, l = 0, r = 0, u = 0, d = 0}
    btnVoar.BackgroundColor3 = vooManual and Color3.fromRGB(35, 165, 85) or Color3.fromRGB(45, 48, 58)
    btnVoar.Text = vooManual and "VOAR LIVRE: ON (WASD + Espaço)" or "VOAR LIVRE: OFF (WASD + Espaço)"
    if vooManual then
        PararVoo()
        DefinirRadius(SIM_RADIUS)
    end
end)

btnBoss.MouseButton1Click:Connect(function()
    Config.AutoBoss = not Config.AutoBoss
    btnBoss.BackgroundColor3 = Config.AutoBoss and Color3.fromRGB(175, 55, 130) or Color3.fromRGB(45, 48, 58)
    btnBoss.Text = Config.AutoBoss and "AUTO BOSS DO EVENTO: ON" or "AUTO BOSS DO EVENTO: OFF"
    if not Config.AutoBoss then
        estado = "FARM"
        bossAlvo = nil
        alvoForcado = nil
        doceAtual = nil
    end
    SalvarConfiguracaoDelta()
end)

btnChamine.MouseButton1Click:Connect(function()
    Config.Chamine = not Config.Chamine
    btnChamine.BackgroundColor3 = Config.Chamine and Color3.fromRGB(200, 150, 45) or Color3.fromRGB(45, 48, 58)
    btnChamine.Text = Config.Chamine and "FARM DE CHAMINÉ: ON" or "FARM DE CHAMINÉ: OFF"
    if not Config.Chamine and estado ~= "FARM" then
        estado = "FARM"
        chaminePrompt = nil
    end
    SalvarConfiguracaoDelta()
end)

-- =========================================================
-- ESTADO SEGURO
-- =========================================================
local function LimparEstadoCombate()
    PararVoo()
    alvoMouseCFrame = nil
    alvoMousePart = nil
    boxAlvoAtual = nil
    partAlvoAtual = nil
    esperandoCaixaQuebrar = false
    cacheAlvos = {}
    cacheHoraAlvos = 0
    horaUltimoHaki = 0
    estado = "FARM"
    bossAlvo = nil
    alvoForcado = nil
    posMorteBoss = nil
    doceAtual = nil
    tentativasDoce = 0
    chaminePrompt = nil
    posAntesChamine = nil
    promptsUsados = setmetatable({}, {__mode = "k"})
    horaChamine = 0
    horaSaida = 0
end

local function AoMorrer()
    LimparEstadoCombate()
    getgenv().ModoViagem = false
    if btnIrNatal then
        btnIrNatal.Text = "IR ATÉ NATAL"
        btnIrNatal.BackgroundColor3 = Color3.fromRGB(35, 130, 165)
    end
    statusLbl.Text = "Status: Morreu - Aguardando respawn"
    SalvarConfiguracaoDelta()
end

local function LigarAntiMorte(char, hum)
    if not hum then return end
    pcall(function()
        hum.Died:Connect(function()
            if not Vivo() then return end
            AoMorrer()
        end)
    end)
end

pcall(function()
    lp.CharacterRemoving:Connect(function()
        if not Vivo() then return end
        AoMorrer()
    end)
end)

pcall(function()
    local charAtual = lp.Character
    if charAtual then
        LigarAntiMorte(charAtual, charAtual:FindFirstChildOfClass("Humanoid"))
    end
end)

lp.CharacterAdded:Connect(function(newChar)
    if not Vivo() then return end
    reconectandoAgora = false
    LimparEstadoCombate()
    DestruirCorpoVoo()

    local hum = newChar:WaitForChild("Humanoid", 8)
    LigarAntiMorte(newChar, hum)

    if getgenv().AutoNatalAtivo then
        statusLbl.Text = "Status: Renascendo..."
        local hrp = newChar:WaitForChild("HumanoidRootPart", 8)
        if hrp and hum then
            task.wait(0.8)
            if getgenv().AutoNatalAtivo and Vivo() then
                statusLbl.Text = "Status: Retomando..."
                pcall(function()
                    local commF = CommF()
                    if commF then
                        commF:InvokeServer("Buso")
                    end
                end)
            end
        end
    end
end)

-- =========================================================
-- NPCs DA CAIXA
-- =========================================================
local function ApagarRegistroNPC(npc, contarAbate)
    if not npc then return end
    if npcsDaMinhaCaixa[npc] then
        npcsDaMinhaCaixa[npc] = nil
        if contarAbate then
            Config.TotalNPCsGeral = Config.TotalNPCsGeral + 1
        end
    end
    pcall(function()
        local nHrp = npc:FindFirstChild("HumanoidRootPart")
        if nHrp then
            nHrp.Anchored = false
            nHrp.CanCollide = false
            if nHrp:FindFirstChild("NatalMobLockBP") then nHrp.NatalMobLockBP:Destroy() end
            if nHrp:FindFirstChild("NatalMobLockBV") then nHrp.NatalMobLockBV:Destroy() end
        end
    end)
end

local function TentarCapturarSpawnDaCaixa(npc)
    if not getgenv().AutoNatalAtivo then return end
    if not npc or not npc:IsA("Model") or npc == lp.Character then return end
    if npcsDaMinhaCaixa[npc] then return end

    local janelaValida = esperandoCaixaQuebrar or (posCaixaQuebrada ~= nil and (tick() - horaCaixaQuebrada) <= 4.5)
    if not janelaValida then return end

    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    local nHrp = npc:WaitForChild("HumanoidRootPart", 1.5)
    local hum = npc:FindFirstChildOfClass("Humanoid") or npc:WaitForChild("Humanoid", 1.5)
    if not nHrp or not hum or hum.Health <= 0 then return end

    local pontoRef = posCaixaQuebrada or (hrp and hrp.Position)
    if not pontoRef then return end

    if (nHrp.Position - pontoRef).Magnitude <= RAIO_SPAWN_CAIXA then
        npcsDaMinhaCaixa[npc] = true
        hum.Died:Connect(function()
            ApagarRegistroNPC(npc, true)
        end)
    end
end

task.spawn(function()
    while true do
        if not Vivo() then return end
        local enemies = Workspace:FindFirstChild("Enemies") or Workspace:WaitForChild("Enemies", 20)
        if enemies then
            local connAdd = enemies.ChildAdded:Connect(function(child)
                task.spawn(function()
                    TentarCapturarSpawnDaCaixa(child)
                end)
            end)
            local connRem = enemies.ChildRemoved:Connect(function(child)
                if npcsDaMinhaCaixa[child] then
                    ApagarRegistroNPC(child, true)
                end
            end)
            while enemies.Parent and Vivo() do
                task.wait(2)
            end
            connAdd:Disconnect()
            connRem:Disconnect()
        else
            task.wait(2)
        end
    end
end)

local function ObterApenasNPCsDaMinhaCaixa()
    local vivos = {}
    for npc, _ in pairs(npcsDaMinhaCaixa) do
        local hum = npc and npc:FindFirstChildOfClass("Humanoid")
        local nHrp = npc and npc:FindFirstChild("HumanoidRootPart")
        if npc and npc.Parent and hum and hum.Health > 0 and nHrp then
            table.insert(vivos, npc)
        else
            ApagarRegistroNPC(npc, hum and hum.Health <= 0)
        end
    end
    return vivos
end

-- =========================================================
-- SESSÃO DE COMBATE
-- =========================================================
local SessaoID = nil

local function ObterSessaoID()
    if SessaoID then return SessaoID end
    pcall(function()
        if not getrenv or not getupvalues then return end
        local sendHits = getrenv()._G and getrenv()._G.SendHitsToServer
        if not sendHits then return end
        local thread = getupvalues(sendHits)[1]
        if not thread then return end
        SessaoID = tostring(lp.UserId):sub(2, 4) .. tostring(thread):sub(11, 15)
    end)
    return SessaoID
end

task.spawn(function()
    while true do
        task.wait(25)
        if not Vivo() then return end
        SessaoID = nil
        ObterSessaoID()
    end
end)

-- =========================================================
-- HIT NA PILHA
-- =========================================================
local indiceRotacaoHit = 1

local function DispararHitEmTodos()
    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return end

    local regAttack, regHit = ObterRemotes()
    if not regAttack or not regHit then return end

    local lista = ObterApenasNPCsDaMinhaCaixa()
    if #lista == 0 then return end

    if indiceRotacaoHit > #lista then indiceRotacaoHit = 1 end
    local primeiro = lista[indiceRotacaoHit]
    indiceRotacaoHit = indiceRotacaoHit + 1
    if indiceRotacaoHit > #lista then indiceRotacaoHit = 1 end

    local primeiroHrp = primeiro and primeiro:FindFirstChild("HumanoidRootPart")
    if not primeiroHrp then return end

    local extras = {}
    for _, npc in ipairs(lista) do
        if npc ~= primeiro then
            local h = npc:FindFirstChild("HumanoidRootPart")
            if h then
                extras[#extras + 1] = {npc, h}
            end
        end
    end

    local sessao = ObterSessaoID()
    regAttack:FireServer(0.5)
    if sessao then
        regHit:FireServer(primeiroHrp, extras, nil, sessao)
    else
        regHit:FireServer(primeiroHrp, extras)
    end
end

-- =========================================================
-- BRING MOB
-- =========================================================
local function AplicarBringMobEStunReal(listaNPCs)
    if #listaNPCs == 0 then
        cframeGrupoTravado = nil
        return
    end

    if not cframeGrupoTravado then
        local baseHrp = listaNPCs[1]:FindFirstChild("HumanoidRootPart")
        if baseHrp then
            cframeGrupoTravado = CFrame.new(baseHrp.Position)
        end
    end

    if not cframeGrupoTravado then return end

    DefinirRadius(SIM_RADIUS)

    for _, npc in ipairs(listaNPCs) do
        local nHrp = npc:FindFirstChild("HumanoidRootPart")
        local nHum = npc:FindFirstChildOfClass("Humanoid")
        if nHrp and nHum and nHum.Health > 0 then
            pcall(function()
                nHum.WalkSpeed = 0
                nHum.JumpPower = 0
                nHum.AutoRotate = false
                nHum.PlatformStand = true
                nHum:ChangeState(Enum.HumanoidStateType.Physics)

                nHrp.CanCollide = false
                nHrp.Size = Vector3.new(32, 32, 32)
                nHrp.AssemblyLinearVelocity = Vector3.zero
                nHrp.AssemblyAngularVelocity = Vector3.zero
                nHrp.Velocity = Vector3.zero
                nHrp.RotVelocity = Vector3.zero

                local bp = nHrp:FindFirstChild("NatalMobLockBP")
                if not bp then
                    bp = Instance.new("BodyPosition")
                    bp.Name = "NatalMobLockBP"
                    bp.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                    bp.P = 100000
                    bp.D = 1000
                    bp.Parent = nHrp
                end
                bp.Position = cframeGrupoTravado.Position

                local bv = nHrp:FindFirstChild("NatalMobLockBV")
                if not bv then
                    bv = Instance.new("BodyVelocity")
                    bv.Name = "NatalMobLockBV"
                    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                    bv.Velocity = Vector3.zero
                    bv.Parent = nHrp
                end

                nHrp.CFrame = cframeGrupoTravado
            end)
        end
    end
end

RunService.Stepped:Connect(function()
    if not Vivo() then return end
    if not getgenv().AutoNatalAtivo then return end
    if estado ~= "FARM" then return end
    contadorFrames = contadorFrames + 1
    if contadorFrames % 3 ~= 0 then return end
    local lista = ObterApenasNPCsDaMinhaCaixa()
    if #lista > 0 then
        AplicarBringMobEStunReal(lista)
    else
        cframeGrupoTravado = nil
    end
end)

-- =========================================================
-- PRESENTES DO MAPA
-- =========================================================
local function ObterBasePartReal(obj)
    if not obj then return nil end
    if obj:IsA("BasePart") then
        return obj
    end
    if obj:IsA("Model") then
        if obj.PrimaryPart and obj.PrimaryPart:IsA("BasePart") then
            return obj.PrimaryPart
        end
        for _, desc in obj:GetDescendants() do
            if desc:IsA("BasePart") then
                return desc
            end
        end
    end
    return nil
end

local function PresenteAindaFechado(box)
    if not box or not box.Parent then return false end
    if presentesAbertosCache[box] then return false end
    if box.Name ~= "ChristmasGiftBox" then return false end

    if box:GetAttribute("Opened") == true or box:GetAttribute("Broken") == true then
        presentesAbertosCache[box] = true
        return false
    end

    local part = ObterBasePartReal(box)
    if not part or not part.Parent then
        return false
    end
    return true
end

local function ApagarPresenteAberto(box)
    if not box then return end
    presentesAbertosCache[box] = true
    if espMap[box] then
        pcall(function() espMap[box]:Destroy() end)
        espMap[box] = nil
    end
end

local function ColetarTodosPresentes()
    local encontrados = {}
    local vistos = {}

    local pasta = Workspace:FindFirstChild("ChristmasGiftBoxes")
    if pasta then
        for _, obj in ipairs(pasta:GetChildren()) do
            if not vistos[obj] and PresenteAindaFechado(obj) then
                vistos[obj] = true
                table.insert(encontrados, obj)
            end
        end
    end

    if #encontrados == 0 then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj.Name == "ChristmasGiftBox" and not vistos[obj] and PresenteAindaFechado(obj) then
                vistos[obj] = true
                table.insert(encontrados, obj)
            end
        end
    end

    return encontrados
end

local function LimparESP()
    for obj, bb in pairs(espMap) do
        if bb then pcall(function() bb:Destroy() end) end
        espMap[obj] = nil
    end
end

local function AtualizarLocaisEEsp()
    local ok, err = pcall(function()
        if Config.ModoLeve then
            if next(espMap) then LimparESP() end
        end

        local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")

        for obj, bb in pairs(espMap) do
            if not PresenteAindaFechado(obj) then
                ApagarPresenteAberto(obj)
            end
        end

        local npcsVivos = ObterApenasNPCsDaMinhaCaixa()

        if not getgenv().AutoNatalAtivo then return end

        local lista = ColetarTodosPresentes()

        if ultimoErroCompleto == "" then
            diagLbl.Text = "Mapa: " .. #lista .. " Pres. | Alvos: " .. #npcsVivos
        end

        if Config.ModoLeve then return end

        local itens = {}
        for _, box in ipairs(lista) do
            local part = ObterBasePartReal(box)
            if part and part:IsA("BasePart") then
                local d = hrp and (hrp.Position - part.Position).Magnitude or 0
                table.insert(itens, {box = box, part = part, dist = d})
            end
        end

        if Config.OtimizarJogo and #itens > LIMITE_ESP_OTIMIZADO then
            table.sort(itens, function(a, b) return a.dist < b.dist end)
            for i = #itens, LIMITE_ESP_OTIMIZADO + 1, -1 do
                local sobra = itens[i]
                if espMap[sobra.box] then
                    pcall(function() espMap[sobra.box]:Destroy() end)
                    espMap[sobra.box] = nil
                end
                itens[i] = nil
            end
        end

        for _, item in ipairs(itens) do
            local box, part = item.box, item.part
            if not espMap[box] then
                local bb = Instance.new("BillboardGui")
                bb.Name = "PresenteESP"
                bb.Size = UDim2.new(0, 105, 0, 20)
                bb.StudsOffset = Vector3.new(0, 3, 0)
                bb.AlwaysOnTop = true
                bb.Parent = part

                local lbl = Instance.new("TextLabel")
                lbl.Name = "Dist"
                lbl.Size = UDim2.new(1, 0, 1, 0)
                lbl.BackgroundTransparency = 1
                lbl.TextColor3 = Color3.fromRGB(0, 255, 130)
                lbl.TextStrokeTransparency = 0.2
                lbl.Font = Enum.Font.GothamBold
                lbl.TextSize = 11
                lbl.Text = "PRESENTE"
                lbl.Parent = bb

                espMap[box] = bb
            end
            if hrp and espMap[box]:FindFirstChild("Dist") then
                local d = math.floor((hrp.Position - part.Position).Magnitude)
                espMap[box].Dist.Text = "[" .. d .. "m]"
            end
        end
    end)
    if not ok then
        DisparaAlertaErro("AtualizarESP", err)
    end
end

task.spawn(function()
    while true do
        task.wait(IntervaloESP())
        if not Vivo() then return end
        AtualizarLocaisEEsp()
    end
end)

-- =========================================================
-- FLUTUAÇÃO + MOTOR DE VOO
-- =========================================================
RunService.Heartbeat:Connect(function(dt)
    if not Vivo() then return end
    local ok, err = pcall(function()
        local char = lp.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")

        local precisaVoar = getgenv().AutoNatalAtivo or getgenv().ModoViagem or vooManual

        if precisaVoar and hrp and hum and hum.Health > 0 then
            GarantirCorpoVoo(hrp)

            hum.PlatformStand = true
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero

            if contadorFrames % 4 == 0 then
                for _, v in ipairs(char:GetDescendants()) do
                    if v:IsA("BasePart") then
                        v.CanCollide = false
                    end
                end
            end

            local dtSeguro = math.min(dt, 0.1)
            local manualAtivo = false

            if vooManual then
                local cam = Workspace.CurrentCamera
                if cam then
                    local frente = cam.CFrame.LookVector
                    local direita = cam.CFrame.RightVector
                    local dir = frente * teclasVoo.f
                        + frente * teclasVoo.b
                        + direita * teclasVoo.r
                        + direita * teclasVoo.l
                        + Vector3.new(0, teclasVoo.u + teclasVoo.d, 0)

                    if dir.Magnitude > 0.05 then
                        manualAtivo = true
                        AplicarDirecaoVoo(hrp, dir.Unit, Config.VelocidadeTween or VELOCIDADE_PADRAO, dtSeguro * 6)
                    end
                end
            end

            if not manualAtivo then
                if vooDestino then
                    local paraAlvo = vooDestino - hrp.Position
                    local dist = paraAlvo.Magnitude
                    if dist <= 4 then
                        vooBV.Velocity = Vector3.zero
                        vooVel = 0
                        vooDestino = nil
                        if vooOlharAlvo then
                            vooBG.CFrame = CFrame.lookAt(hrp.Position, vooOlharAlvo)
                            vooOlharAlvo = nil
                        end
                    else
                        AplicarDirecaoVoo(hrp, paraAlvo.Unit, Config.VelocidadeTween or VELOCIDADE_PADRAO, dtSeguro * VOO_ACELERACAO)
                    end
                else
                    vooBV.Velocity = Vector3.zero
                    vooVel = 0
                    vooRoll = vooRoll * 0.9
                    if vooOlharAlvo then
                        vooBG.CFrame = CFrame.lookAt(hrp.Position, vooOlharAlvo)
                    else
                        vooBG.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + vooDirecaoAnt) * CFrame.Angles(0, 0, vooRoll)
                    end
                end
            end
        else
            vooDestino = nil
            vooVel = 0
            if hum and hum.PlatformStand then
                hum.PlatformStand = false
            end
            if hrp and hrp.Parent then
                if not hrp.CanCollide then
                    hrp.CanCollide = true
                end
            end
            if not precisaVoar then
                DestruirCorpoVoo()
            end
        end
    end)
    if not ok then
        DisparaAlertaErro("VooHeartbeat", err)
    end
end)

-- =========================================================
-- HAKI + ARMA
-- =========================================================
local function AutoHakiEArma()
    if (tick() - horaUltimoHaki) < 0.5 then return end
    horaUltimoHaki = tick()

    local ok, err = pcall(function()
        local char = lp.Character
        if not char or not char.Parent then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return end

        if not char:FindFirstChild("HasBuso") then
            local commF = CommF()
            if commF then
                commF:InvokeServer("Buso")
            end
        end

        local equipada = char:FindFirstChildOfClass("Tool")
        if not equipada or equipada.ToolTip ~= getgenv().ArmaNatal then
            local bp = lp:FindFirstChild("Backpack")
            if bp then
                for _, item in ipairs(bp:GetChildren()) do
                    if item:IsA("Tool") and item.ToolTip == getgenv().ArmaNatal then
                        hum:EquipTool(item)
                        break
                    end
                end
            end
        end
    end)
    if not ok then
        DisparaAlertaErro("AutoHakiEArma", err)
    end
end

-- =========================================================
-- FAST ATTACK NOS MEMBROS
-- =========================================================
local function PartesDoAlvo(modelo)
    local partes = {}
    for _, nome in ipairs(MEMBROS_HIT) do
        local p = modelo:FindFirstChild(nome)
        if p and p:IsA("BasePart") then
            partes[#partes + 1] = p
        end
    end
    if #partes == 0 then
        local h = modelo:FindFirstChild("HumanoidRootPart")
        if h then partes[#partes + 1] = h end
    end
    return partes
end

local function ColetarAlvosClick(hrp)
    local raio = Config.FaceClickRaio or 400
    local alvos = {}
    local vistos = {}

    local function adicionar(modelo, parte, dist)
        if vistos[modelo] then return end
        vistos[modelo] = true
        alvos[#alvos + 1] = {modelo, parte, dist}
    end

    local function adicionarMob(modelo)
        if not modelo or modelo == lp.Character then return end
        local hum = modelo:FindFirstChildOfClass("Humanoid")
        local h = modelo:FindFirstChild("HumanoidRootPart")
        if not hum or hum.Health <= 0 or not h then return end

        local dist = (h.Position - hrp.Position).Magnitude
        if dist > raio then return end

        adicionar(modelo, h, dist)
    end

    if alvoForcado and alvoForcado.Parent then
        adicionarMob(alvoForcado)
    end

    local enemies = Workspace:FindFirstChild("Enemies")
    if enemies then
        for _, o in ipairs(enemies:GetChildren()) do
            adicionarMob(o)
            if o:IsA("Model") then
                for _, d in ipairs(o:GetChildren()) do
                    if d:IsA("Model") then adicionarMob(d) end
                end
            end
        end
    end

    for _, o in ipairs(Workspace:GetChildren()) do
        if o:IsA("Model") then adicionarMob(o) end
    end

    local pastaCaixas = Workspace:FindFirstChild("ChristmasGiftBoxes")
    if pastaCaixas then
        for _, box in ipairs(pastaCaixas:GetChildren()) do
            if PresenteAindaFechado(box) then
                local part = ObterBasePartReal(box)
                if part then
                    local dist = (part.Position - hrp.Position).Magnitude
                    if dist <= raio then
                        adicionar(box, part, dist)
                    end
                end
            end
        end
    end

    table.sort(alvos, function(a, b) return a[3] < b[3] end)
    while #alvos > MAX_ALVOS_CLIQUE do
        table.remove(alvos)
    end

    return alvos
end

local function ObterAlvosRapido(hrp)
    local validade = Config.ModoLeve and 0.45 or VALIDADE_CACHE_ALVOS

    if (tick() - cacheHoraAlvos) > validade then
        cacheAlvos = ColetarAlvosClick(hrp)
        cacheHoraAlvos = tick()
        return cacheAlvos
    end

    local vivos = {}
    for _, alvo in ipairs(cacheAlvos) do
        local modelo, parte = alvo[1], alvo[2]
        if modelo and modelo.Parent and parte and parte.Parent then
            local hum = modelo:FindFirstChildOfClass("Humanoid")
            if (hum and hum.Health > 0) or PresenteAindaFechado(modelo) then
                vivos[#vivos + 1] = alvo
            end
        end
    end
    return vivos
end

local function FastAttackBater(completo)
    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hrp.Parent or not hum or hum.Health <= 0 then return 0 end

    local tool = char:FindFirstChildOfClass("Tool")
    local alvos = ObterAlvosRapido(hrp)

    if #alvos == 0 then
        alvoMouseCFrame = hrp.CFrame * CFrame.new(0, 0, -20)
        alvoMousePart = nil
    else
        local primeiroParte = alvos[1][2]
        alvoMouseCFrame = CFrame.lookAt(hrp.Position, primeiroParte.Position)
        alvoMousePart = primeiroParte
    end

    local regAttack, regHit = ObterRemotes()

    if regAttack and regHit and #alvos > 0 then
        local sessao = ObterSessaoID()
        regAttack:FireServer(0.5)

        local todasAsPartes = {}
        for i = 1, #alvos do
            local modelo = alvos[i][1]
            for _, parte in ipairs(PartesDoAlvo(modelo)) do
                todasAsPartes[#todasAsPartes + 1] = {modelo, parte}
            end
        end

        local primeiraParte = alvos[1][2]
        if sessao then
            regHit:FireServer(primeiraParte, todasAsPartes, nil, sessao)
        else
            regHit:FireServer(primeiraParte, todasAsPartes)
        end
    end

    if tool then
        local remote = tool:FindFirstChild("LeftClickRemote")
        if remote and remote:IsA("RemoteEvent") then
            if #alvos > 0 then
                pcall(function()
                    remote:FireServer((alvos[1][2].Position - hrp.Position).Unit, 1)
                end)
            else
                pcall(function()
                    remote:FireServer(hrp.CFrame.LookVector, 1)
                end)
            end
        end
        if completo then
            pcall(function() tool:Activate() end)
        end
    end

    if completo then
        for _, alvo in ipairs(alvos) do
            if alvo[1].Name == "ChristmasGiftBox" then
                for _, d in ipairs(alvo[1]:GetDescendants()) do
                    if d:IsA("ClickDetector") then
                        pcall(function() d.MaxActivationDistance = DIST_MAX_CLIQUE end)
                        FireClick(d)
                    elseif d:IsA("ProximityPrompt") and d.Enabled then
                        pcall(function()
                            d.MaxActivationDistance = DIST_MAX_CLIQUE
                            d.RequiresLineOfSight = false
                        end)
                        FirePrompt(d)
                    elseif d:IsA("TouchTransmitter") and d.Parent then
                        FireTouch(d.Parent, hrp)
                    end
                end
            end
        end
    end

    return #alvos
end

task.spawn(function()
    while Vivo() do
        if Config.FaceClick then
            local cfgModo = MODOS_CLICK[Config.ModoClick or "NORMAL"] or MODOS_CLICK.NORMAL
            local hits = cfgModo.hits
            if Config.ModoLeve and hits > 2 then hits = 2 end

            local ok, err = pcall(function()
                local char = lp.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")

                if not char or not char.Parent or not hrp or not hrp.Parent or not hum or hum.Health <= 0 then
                    return
                end

                AutoHakiEArma()

                local total = 0
                for i = 1, hits do
                    total = FastAttackBater(i == 1)
                end

                if ultimoErroCompleto == "" then
                    if total > 0 then
                        statusLbl.Text = "Status: FAST ATTACK [" .. cfgModo.nome .. "] em " .. total .. " alvos"
                    else
                        statusLbl.Text = "Status: FAST ATTACK [" .. cfgModo.nome .. "] batendo no vazio"
                    end
                end
            end)
            if not ok then
                DisparaAlertaErro("FastAttack", err)
            end

            if cfgModo.delay <= 0 then
                RunService.Heartbeat:Wait()
            else
                task.wait(cfgModo.delay + math.random() * 0.01)
            end
        else
            task.wait(0.1)
        end
    end
end)

-- =========================================================
-- SKILLS
-- =========================================================
local SKILLS_POR_TIPO = {
    Melee = {"Z", "X", "C"},
    Sword = {"Z", "X"},
    Gun   = {"Z", "X"}
}

local KEYCODE_SKILL = {
    Z = Enum.KeyCode.Z,
    X = Enum.KeyCode.X,
    C = Enum.KeyCode.C
}

local horaUltimaRotacaoSkill = 0

local function EnergiaBaixa(char)
    local energia = char:FindFirstChild("Energy")
    local maxE = char:FindFirstChild("MaxEnergy")
    if energia and maxE and maxE.Value > 0 then
        return (energia.Value / maxE.Value) < 0.15
    end
    return false
end

local function AcionarSkillCompleta(letra, keyCode, posAlvo)
    local cam = Workspace.CurrentCamera
    local screenPos = cam and cam:WorldToViewportPoint(posAlvo)
    local mx = (screenPos and screenPos.X) or 400
    local my = (screenPos and screenPos.Y) or 300

    pcall(function()
        VirtualInputManager:SendMouseMoveEvent(mx, my, game)
    end)

    pcall(function()
        VirtualInputManager:SendKeyEvent(true, keyCode, false, game)
    end)

    local playerGui = lp:FindFirstChild("PlayerGui")
    local skillsGui = playerGui and playerGui:FindFirstChild("Main") and playerGui.Main:FindFirstChild("Skills")
    if skillsGui then
        for _, obj in ipairs(skillsGui:GetDescendants()) do
            if obj:IsA("GuiButton") and obj.Visible then
                local n = string.upper(obj.Name)
                local t = string.upper(obj.Text or "")
                if n == letra or t == letra or string.find(n, "^" .. letra) then
                    pcall(function()
                        if firesignal then
                            firesignal(obj.MouseButton1Down)
                        end
                    end)
                end
            end
        end
    end

    task.wait(0.06)

    pcall(function()
        VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
        VirtualInputManager:SendMouseButtonEvent(mx, my, 0, true, game, 1)
        task.wait(0.02)
        VirtualInputManager:SendMouseButtonEvent(mx, my, 0, false, game, 1)
    end)

    if skillsGui then
        for _, obj in ipairs(skillsGui:GetDescendants()) do
            if obj:IsA("GuiButton") and obj.Visible then
                local n = string.upper(obj.Name)
                local t = string.upper(obj.Text or "")
                if n == letra or t == letra or string.find(n, "^" .. letra) then
                    pcall(function()
                        if firesignal then
                            firesignal(obj.MouseButton1Up)
                            firesignal(obj.MouseButton1Click)
                        end
                    end)
                end
            end
        end
    end
end

local function UsarSkillsComMouseNosNPCs(listaNPCs)
    local modo = Config.SkillModo or "NORMAL"
    local cfgModo = MODOS_SKILL[modo]
    if not cfgModo or modo == "OFF" then return end

    if (tick() - horaUltimaRotacaoSkill) < cfgModo.cooldown then return end

    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local tool = char and char:FindFirstChildOfClass("Tool")

    if not hrp or not hum or hum.Health <= 0 or not tool or #listaNPCs == 0 then
        alvoMouseCFrame = nil
        alvoMousePart = nil
        return
    end

    local tipo = tool.ToolTip
    local listaLetras = SKILLS_POR_TIPO[tipo]
    if not listaLetras then
        listaLetras = SKILLS_POR_TIPO.Melee
    end

    if EnergiaBaixa(char) then
        horaUltimaRotacaoSkill = tick()
        return
    end

    local refHrp = listaNPCs[1]:FindFirstChild("HumanoidRootPart")
    if not refHrp then return end

    local centro = cframeGrupoTravado or refHrp.CFrame

    for _, letra in ipairs(listaLetras) do
        if not getgenv().AutoNatalAtivo or hum.Health <= 0 or not Vivo() then break end

        local tAtual = char:FindFirstChildOfClass("Tool")
        if not tAtual then break end
        if tAtual.ToolTip ~= tipo then break end

        if EnergiaBaixa(char) then break end

        local baseAlvo = cframeGrupoTravado or centro
        alvoMouseCFrame = baseAlvo
        alvoMousePart = refHrp

        AcionarSkillCompleta(letra, KEYCODE_SKILL[letra], baseAlvo.Position)
        DispararHitEmTodos()

        task.wait(cfgModo.delay)
    end

    horaUltimaRotacaoSkill = tick()
    alvoMouseCFrame = nil
    alvoMousePart = nil
end

task.spawn(function()
    while Vivo() do
        if getgenv().AutoNatalAtivo
            and (Config.SkillModo or "NORMAL") ~= "OFF"
            and not getgenv().ModoViagem
            and estado ~= "IR_BOSS"
            and estado ~= "COLETAR"
            and estado ~= "VOLTAR"
            and estado ~= "CHAMINE_IR"
            and estado ~= "CHAMINE_SAIR" then
            local ok, err = pcall(function()
                local char = lp.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not hrp or not hum or hum.Health <= 0 then return end

                local lista = {}
                local limite = 25

                if estado == "MATAR" then
                    local b = bossAlvo
                    local bhum = b and b.Parent and b:FindFirstChildOfClass("Humanoid")
                    if b and bhum and bhum.Health > 0 then
                        lista = {b}
                        limite = 45
                    end
                else
                    lista = ObterApenasNPCsDaMinhaCaixa()
                end

                if #lista > 0 then
                    local alvoHrp = lista[1]:FindFirstChild("HumanoidRootPart")
                    if alvoHrp and (hrp.Position - alvoHrp.Position).Magnitude <= limite then
                        UsarSkillsComMouseNosNPCs(lista)
                    end
                end
            end)
            if not ok then
                DisparaAlertaErro("AutoSkillsMouse", err)
            end
            task.wait(0.2)
        else
            task.wait(0.1)
        end
    end
end)

-- =========================================================
-- CLICK NA CAIXA
-- =========================================================
task.spawn(function()
    local ciclo = 0
    while Vivo() do
        if getgenv().AutoNatalAtivo and not getgenv().ModoViagem and estado == "FARM" and not Config.Chamine then
            ciclo = ciclo + 1
            local ok, err = pcall(function()
                local char = lp.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local tool = char and char:FindFirstChildOfClass("Tool")
                if not hrp or not hrp.Parent or not hum or hum.Health <= 0 then return end

                if tool then
                    local remote = tool:FindFirstChild("LeftClickRemote")
                    if remote and remote:IsA("RemoteEvent") then
                        local alvoPos = partAlvoAtual and partAlvoAtual.Position
                            or (cframeGrupoTravado and cframeGrupoTravado.Position)
                        local dir = alvoPos and (alvoPos - hrp.Position).Unit or Vector3.new(0, -1, 0)
                        remote:FireServer(dir, 1)
                    end
                end

                for _ = 1, HITS_POR_FRAME do
                    DispararHitEmTodos()
                end

                if boxAlvoAtual and partAlvoAtual and (ciclo % 3 == 0) then
                    local regAttack, regHit = ObterRemotes()
                    if regAttack and regHit then
                        local todasPecas = {}
                        for _, desc in ipairs(boxAlvoAtual:GetDescendants()) do
                            if desc:IsA("BasePart") and desc ~= partAlvoAtual then
                                table.insert(todasPecas, {boxAlvoAtual, desc})
                            end
                        end
                        local sessao = ObterSessaoID()
                        regAttack:FireServer(0.5)
                        if sessao then
                            regHit:FireServer(partAlvoAtual, todasPecas, nil, sessao)
                        else
                            regHit:FireServer(partAlvoAtual, todasPecas)
                        end
                    end

                    for _, cd in ipairs(boxAlvoAtual:GetDescendants()) do
                        if cd:IsA("ClickDetector") then FireClick(cd) end
                    end
                    for _, pp in ipairs(boxAlvoAtual:GetDescendants()) do
                        if pp:IsA("ProximityPrompt") then FirePrompt(pp) end
                    end
                    for _, ti in ipairs(boxAlvoAtual:GetDescendants()) do
                        if ti:IsA("TouchTransmitter") and ti.Parent then
                            FireTouch(ti.Parent, hrp)
                        end
                    end
                end
            end)
            if not ok then
                DisparaAlertaErro("ClickCaixa", err)
            end
            task.wait()
        else
            task.wait(0.05)
        end
    end
end)

local function PegarPresenteMaisProximo()
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil, nil end

    local lista = ColetarTodosPresentes()
    local maisPerto, partMaisPerto = nil, nil
    local menorDist = math.huge

    for _, box in ipairs(lista) do
        local part = ObterBasePartReal(box)
        if part and part:IsA("BasePart") then
            local dist = (hrp.Position - part.Position).Magnitude
            if dist < menorDist then
                menorDist = dist
                maisPerto = box
                partMaisPerto = part
            end
        end
    end

    return maisPerto, partMaisPerto
end

-- =========================================================
-- BOSS DO EVENTO
-- =========================================================
local function BossVivo()
    local pastas = {}
    local pastaBoss = Workspace:FindFirstChild("Bosses")
    if pastaBoss then table.insert(pastas, pastaBoss) end
    local enemies = Workspace:FindFirstChild("Enemies")
    if enemies then table.insert(pastas, enemies) end

    for _, pasta in ipairs(pastas) do
        for _, obj in ipairs(pasta:GetChildren()) do
            if obj:IsA("Model") and obj ~= lp.Character then
                local hum = obj:FindFirstChildOfClass("Humanoid")
                local h = obj:FindFirstChild("HumanoidRootPart")
                if hum and h and hum.Health > 0 then
                    local n = string.lower(obj.Name)
                    local ehBoss = false

                    if hum.MaxHealth >= 1500 then
                        ehBoss = true
                    else
                        for _, p in ipairs(PALAVRAS_BOSS_FORTE) do
                            if n:find(p) and hum.MaxHealth >= 300 then
                                ehBoss = true
                                break
                            end
                        end
                        if not ehBoss then
                            for _, p in ipairs(PALAVRAS_BOSS_FRACA) do
                                if n:find(p) and hum.MaxHealth >= 700 then
                                    ehBoss = true
                                    break
                                end
                            end
                        end
                    end

                    if ehBoss then
                        if obj.Name == nomeUltimoBossMorto and (tick() - horaUltimoBossMorto) < COOLDOWN_MESMO_BOSS then
                            return nil
                        end
                        return obj
                    end
                end
            end
        end
    end
    return nil
end

local function AcharPortal()
    for _, obj in ipairs(Workspace:GetChildren()) do
        if obj.Name:lower():find("portal") then
            if obj:IsA("BasePart") then return obj end
            local p = obj:FindFirstChildWhichIsA("BasePart", true)
            if p then return p end
        end
    end
    return nil
end

local function AcharDoces(origem)
    local achados = {}
    if not origem then return achados end

    local function considerar(obj)
        if not obj or docesIgnorados[obj] then return end
        local part = ObterBasePartReal(obj)
        if not part or not part.Parent then return end
        if (part.Position - origem).Magnitude > 40 then return end

        local n = string.lower(obj.Name)
        local ehDoce = false
        for _, p in ipairs(PALAVRAS_DOCE) do
            if n:find(p) then
                ehDoce = true
                break
            end
        end

        if not ehDoce then
            for _, d in ipairs(obj:GetDescendants()) do
                if d:IsA("ClickDetector") or d:IsA("ProximityPrompt") then
                    ehDoce = true
                    break
                end
            end
        end

        if ehDoce then
            achados[#achados + 1] = {obj, part}
        end
    end

    for _, obj in ipairs(Workspace:GetChildren()) do
        if obj:IsA("Model") or obj:IsA("BasePart") then
            considerar(obj)
        end
    end

    local enemies = Workspace:FindFirstChild("Enemies")
    if enemies then
        for _, obj in ipairs(enemies:GetChildren()) do
            considerar(obj)
        end
    end

    return achados
end

-- =========================================================
-- FARM DE CHAMINÉ
-- =========================================================
local function TextoDoPrompt(p)
    return string.lower((p.ObjectText or "") .. " " .. (p.ActionText or ""))
end

local function PromptCombina(p, lista)
    local txt = TextoDoPrompt(p)
    if txt == " " then return false end
    for _, palavra in ipairs(lista) do
        if txt:find(palavra) then return true end
    end
    return false
end

local function PromptsProximos(origem, raio)
    local achados = {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") and obj.Enabled and obj.Parent then
            local part = obj.Parent:IsA("BasePart") and obj.Parent or obj.Parent:FindFirstChildWhichIsA("BasePart")
            if part and (part.Position - origem).Magnitude <= raio then
                achados[#achados + 1] = {obj, part}
            end
        end
    end
    return achados
end

local function AcharChamineEntrada(hrp)
    local melhor, melhorPart, menorDist = nil, nil, math.huge

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") and obj.Enabled and obj.Parent then
            local nomePai = string.lower(obj.Parent.Name)
            local combina = false
            for _, palavra in ipairs(PALAVRAS_CHAMINE) do
                if nomePai:find(palavra) or TextoDoPrompt(obj):find(palavra) then
                    combina = true
                    break
                end
            end
            if not combina then
                local txt = TextoDoPrompt(obj)
                if txt:find("present") or txt:find("gift") or txt:find("entregar") then
                    combina = true
                end
            end

            if combina then
                local part = obj.Parent:IsA("BasePart") and obj.Parent or obj.Parent:FindFirstChildWhichIsA("BasePart")
                if part then
                    local dist = (part.Position - hrp.Position).Magnitude
                    if dist < menorDist then
                        menorDist = dist
                        melhor = obj
                        melhorPart = part
                    end
                end
            end
        end
    end

    return melhor, melhorPart
end

local function AcharPromptSaida(origem)
    for _, par in ipairs(PromptsProximos(origem, 90)) do
        if PromptCombina(par[1], PALAVRAS_SAIDA) then
            return par[1], par[2]
        end
    end
    return nil, nil
end

local function ResetarPersonagem()
    local char = lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health > 0 then
        pcall(function()
            hum.Health = 0
        end)
    end
end

local function ProcessarChamine(hrp, hum)
    if estado == "CHAMINE_IR" then
        if (tick() - horaChamine) > TEMPO_MAX_CHAMINE_IR then
            estado = "FARM"
            chaminePrompt = nil
            return
        end

        if not chaminePrompt or not chaminePrompt.Parent then
            chaminePrompt = nil
            local prompt, part = AcharChamineEntrada(hrp)
            if not prompt then
                statusLbl.Text = "Status: Procurando chaminé"
                PararVoo()
                return
            end
            chaminePrompt = prompt
            posAntesChamine = part.Position
            VoarPara(part.Position + Vector3.new(0, 2, 0), part.Position)
            return
        end

        local partPai = chaminePrompt.Parent
        local part = partPai and (partPai:IsA("BasePart") and partPai or partPai:FindFirstChildWhichIsA("BasePart"))
        if not part then
            chaminePrompt = nil
            return
        end

        VoarPara(part.Position + Vector3.new(0, 2, 0), part.Position)

        if (hrp.Position - part.Position).Magnitude <= 9 then
            pcall(function()
                chaminePrompt.MaxActivationDistance = 400
                chaminePrompt.RequiresLineOfSight = false
            end)
            FirePrompt(chaminePrompt)
            FireTouch(part, hrp)

            statusLbl.Text = "Status: Entrando na chaminé"

            if (hrp.Position - posAntesChamine).Magnitude > 45 then
                estado = "CHAMINE_MISSAO"
                horaChamine = tick()
                horaUltimoPrompt = tick()
                promptsUsados = setmetatable({}, {__mode = "k"})
            end
        end
    elseif estado == "CHAMINE_MISSAO" then
        if (tick() - horaChamine) > TEMPO_MAX_MISSAO then
            estado = "CHAMINE_SAIR"
            horaSaida = tick()
            return
        end

        local prompts = PromptsProximos(hrp.Position, 110)
        local livres = {}
        for _, par in ipairs(prompts) do
            if not promptsUsados[par[1]] and not PromptCombina(par[1], PALAVRAS_SAIDA) then
                livres[#livres + 1] = par
            end
        end

        if #livres == 0 then
            if (tick() - horaUltimoPrompt) > ESPERA_MISSAO_VAZIA then
                Config.ChaminesFeitas = Config.ChaminesFeitas + 1
                atualizarContadorUI()
                estado = "CHAMINE_SAIR"
                horaSaida = tick()
            else
                statusLbl.Text = "Status: Missão concluída, saindo"
            end
            return
        end

        local alvo = livres[1]
        local part = alvo[2]
        VoarPara(part.Position, part.Position)

        if (hrp.Position - part.Position).Magnitude <= 9 then
            local usa = false
            for _, palavra in ipairs(PALAVRAS_MISSAO) do
                if PromptCombina(alvo[1], {palavra}) then
                    usa = true
                    break
                end
            end
            if not usa then usa = true end

            if usa then
                pcall(function()
                    alvo[1].MaxActivationDistance = 400
                    alvo[1].RequiresLineOfSight = false
                end)
                FirePrompt(alvo[1])
                FireTouch(part, hrp)
                promptsUsados[alvo[1]] = true
                horaUltimoPrompt = tick()
                statusLbl.Text = "Status: Fazendo a missão da chaminé"
            end
        end
    elseif estado == "CHAMINE_SAIR" then
        if (tick() - horaSaida) > TEMPO_MAX_SAIDA then
            ResetarPersonagem()
            estado = "FARM"
            chaminePrompt = nil
            statusLbl.Text = "Status: Resetando pra sair da chaminé"
            return
        end

        local promptSaida, partSaida = AcharPromptSaida(hrp.Position)
        if promptSaida and partSaida then
            VoarPara(partSaida.Position, partSaida.Position)
            if (hrp.Position - partSaida.Position).Magnitude <= 9 then
                pcall(function()
                    promptSaida.MaxActivationDistance = 400
                    promptSaida.RequiresLineOfSight = false
                end)
                FirePrompt(promptSaida)
                FireTouch(partSaida, hrp)
            end
            statusLbl.Text = "Status: Saindo da chaminé"
        else
            VoarPara(hrp.Position + Vector3.new(0, 60, 0), nil)
            statusLbl.Text = "Status: Subindo pra sair"
        end
    end
end

-- =========================================================
-- BOSS: PROCESSAMENTO
-- =========================================================
local function ProcessarBoss(hrp, hum)
    if estado == "IR_BOSS" then
        if (tick() - horaInicioBoss) > TEMPO_MAX_DESLOCAMENTO then
            estado = "VOLTAR"
            horaInicioBoss = tick()
            return
        end

        local boss = bossAlvo
        local bhrp = boss and boss.Parent and boss:FindFirstChild("HumanoidRootPart")
        local bhum = boss and boss.Parent and boss:FindFirstChildOfClass("Humanoid")

        if not bhrp or not bhum or bhum.Health <= 0 then
            estado = "VOLTAR"
            horaInicioBoss = tick()
            return
        end

        local portal = AcharPortal()
        if portal and horaPortal == 0 then
            VoarPara(portal + Vector3.new(0, 2, 0), portal)
            if (hrp.Position - portal).Magnitude <= 7 then
                horaPortal = tick()
            end
            statusLbl.Text = "Status: Indo ao portal do BOSS"
        elseif horaPortal ~= 0 then
            local portalPerto = AcharPortal()
            if portalPerto and (hrp.Position - portalPerto).Magnitude <= 10 then
                FireTouch(portalPerto, hrp)
                for _, d in ipairs(portalPerto:GetDescendants()) do
                    if d:IsA("ClickDetector") then FireClick(d) end
                    if d:IsA("ProximityPrompt") then FirePrompt(d) end
                end
            end
            statusLbl.Text = "Status: Entrando no portal"
            if (tick() - horaPortal) > 2.5 then
                estado = "MATAR"
                horaPortal = 0
                horaInicioBoss = tick()
            end
        else
            VoarPara(bhrp.Position + Vector3.new(0, ALTURA_EM_CIMA_BOSS, 0), bhrp.Position)
            statusLbl.Text = "Status: Indo ao BOSS (" .. math.floor((hrp.Position - bhrp.Position).Magnitude) .. "m)"
        end
    elseif estado == "MATAR" then
        local boss = bossAlvo
        local bhrp = boss and boss.Parent and boss:FindFirstChild("HumanoidRootPart")
        local bhum = boss and boss.Parent and boss:FindFirstChildOfClass("Humanoid")

        if not boss or not boss.Parent or not bhrp or not bhum or bhum.Health <= 0 then
            posMorteBoss = bhrp and bhrp.Position or hrp.Position
            nomeUltimoBossMorto = boss and boss.Name or ""
            horaUltimoBossMorto = tick()
            bossAlvo = nil
            alvoForcado = nil
            doceAtual = nil
            tentativasDoce = 0
            estado = "COLETAR"
            horaInicioBoss = tick()
            horaMorteBoss = tick()
            cacheHoraAlvos = 0
            statusLbl.Text = "Status: BOSS morto - coletando doces"
            return
        end

        alvoForcado = boss
        VoarPara(bhrp.Position + Vector3.new(0, ALTURA_EM_CIMA_BOSS, 0), bhrp.Position)
        statusLbl.Text = "Status: MATANDO BOSS (" .. math.floor(bhum.Health) .. " HP)"

        if (tick() - horaInicioBoss) > TEMPO_MAX_LUTA then
            estado = "VOLTAR"
            horaInicioBoss = tick()
            alvoForcado = nil
        end
    elseif estado == "COLETAR" then
        if (tick() - horaInicioBoss) > TEMPO_MAX_COLETA then
            estado = "VOLTAR"
            horaInicioBoss = tick()
            return
        end

        if doceAtual then
            local parte = doceAtual[2]
            if not doceAtual[1].Parent or not parte or not parte.Parent then
                docesIgnorados[doceAtual[1]] = true
                doceAtual = nil
                horaUltimoDoce = tick()
                return
            end

            VoarPara(parte.Position, parte.Position)

            if (hrp.Position - parte.Position).Magnitude <= 8 then
                FireTouch(parte, hrp)
                for _, d in ipairs(doceAtual[1]:GetDescendants()) do
                    if d:IsA("ClickDetector") then FireClick(d) end
                    if d:IsA("ProximityPrompt") then FirePrompt(d) end
                end

                if (tick() - horaUltimoDoce) >= PAUSA_ENTRE_DOCES then
                    tentativasDoce = tentativasDoce + 1
                    if tentativasDoce >= 2 or not parte.Parent then
                        docesIgnorados[doceAtual[1]] = true
                        doceAtual = nil
                        tentativasDoce = 0
                        horaUltimoDoce = tick()
                    else
                        horaUltimoDoce = tick()
                    end
                end
            end

            statusLbl.Text = "Status: Coletando doce"
            return
        end

        if (tick() - horaMorteBoss) < ESPERA_QUEDA_DOCE then
            statusLbl.Text = "Status: Aguardando os doces cairem"
            return
        end

        local doces = AcharDoces(posMorteBoss)
        if #doces == 0 then
            if (tick() - horaInicioBoss) > 6 then
                estado = "VOLTAR"
                horaInicioBoss = tick()
                statusLbl.Text = "Status: Doces coletados"
            end
            return
        end

        doceAtual = doces[1]
        tentativasDoce = 0
        horaUltimoDoce = tick()
    elseif estado == "VOLTAR" then
        local destino = posUltimoPresente
        if destino then
            VoarPara(destino + Vector3.new(0, ALTURA_EM_CIMA_PRESENTE, 0), destino)
        end
        statusLbl.Text = "Status: Voltando pro farm"

        if not destino or (hrp.Position - destino).Magnitude <= 12 or (tick() - horaInicioBoss) > 20 then
            estado = "FARM"
            posMorteBoss = nil
            doceAtual = nil
            alvoForcado = nil
            bossAlvo = nil
            horaInicioBoss = 0
            cacheHoraAlvos = 0
            tentativasDoce = 0
        end
    end
end

-- =========================================================
-- PONTO DO NATAL
-- =========================================================
local function AcharPorNome(nome)
    local achado = nil
    local function procurar(pai, nivel)
        if achado or nivel > 4 or not pai then return end
        for _, o in ipairs(pai:GetChildren()) do
            if o.Name == nome then
                achado = o
                return
            end
            procurar(o, nivel + 1)
            if achado then return end
        end
    end
    procurar(Workspace, 1)
    return achado
end

local function AcharIlhaNatal()
    local achada = nil
    local function procurar(pai, nivel)
        if achada or nivel > 3 or not pai then return end
        for _, o in ipairs(pai:GetChildren()) do
            if o:IsA("Model") or o:IsA("Folder") then
                local n = string.lower(o.Name)
                if o:IsA("Model") and (n:find("northpole") or n:find("north pole") or n:find("christmasisland")) then
                    achada = o
                    return
                end
                procurar(o, nivel + 1)
                if achada then return end
            end
        end
    end
    procurar(Workspace, 1)
    return achada
end

local function CentroDaIlha(ilha)
    if not ilha then return nil end
    local ok, cf = pcall(function()
        return ilha:GetBoundingBox()
    end)
    if ok and cf then
        return cf.Position
    end
    local base = ilha.PrimaryPart or ilha:FindFirstChildWhichIsA("BasePart")
    return base and base.Position or nil
end

local function PontoDoEvento()
    local ancora = AcharPorNome("PileAnchor")
    if ancora and ancora:IsA("BasePart") then
        return ancora.Position
    end

    local pilha = AcharPorNome("SantasGiftPile")
    if pilha then
        local ok, cf = pcall(function() return pilha:GetBoundingBox() end)
        if ok and cf then return cf.Position end
    end

    local pad = AcharPorNome("PresentPad")
    if pad and pad:IsA("BasePart") then
        return pad.Position
    end

    return CentroDaIlha(AcharIlhaNatal())
end

-- =========================================================
-- IR ATÉ NATAL
-- =========================================================
btnIrNatal.MouseButton1Click:Connect(function()
    if getgenv().ModoViagem then
        getgenv().ModoViagem = false
        PararVoo()
        btnIrNatal.Text = "IR ATÉ NATAL"
        btnIrNatal.BackgroundColor3 = Color3.fromRGB(35, 130, 165)
        return
    end

    getgenv().ModoViagem = true
    estado = "FARM"
    bossAlvo = nil
    alvoForcado = nil
    doceAtual = nil
    chaminePrompt = nil
    btnIrNatal.Text = "INDO... (clique p/ parar)"
    btnIrNatal.BackgroundColor3 = Color3.fromRGB(20, 95, 125)

    task.spawn(function()
        local tentativasIlha = 0
        while getgenv().ModoViagem and Vivo() do
            local ok, err = pcall(function()
                local char = lp.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not hrp or not hrp.Parent or not hum or hum.Health <= 0 then return end

                local destino = PontoDoEvento()
                if not destino then
                    local commF = CommF()
                    if commF then
                        pcall(function() commF:InvokeServer("NorthPole") end)
                    end
                    tentativasIlha = tentativasIlha + 1
                    statusLbl.Text = "Status: Abrindo caminho pra ilha (" .. tentativasIlha .. ")"
                    task.wait(2)
                    return
                end

                local dist = (hrp.Position - destino).Magnitude
                if dist <= DIST_CHEGADA_NATAL then
                    PararVoo()
                    statusLbl.Text = "Status: Chegou no evento de Natal"
                    getgenv().ModoViagem = false
                else
                    statusLbl.Text = "Status: Voando " .. (Config.VelocidadeTween or VELOCIDADE_PADRAO) .. " ate o Natal (" .. math.floor(dist) .. "m)"
                    VoarPara(destino + Vector3.new(0, 3, 0), destino)
                end
            end)
            if not ok then
                DisparaAlertaErro("IrAteNatal", err)
            end
            task.wait(0.12)
        end

        btnIrNatal.Text = "IR ATÉ NATAL"
        btnIrNatal.BackgroundColor3 = Color3.fromRGB(35, 130, 165)
    end)
end)

-- =========================================================
-- LOOP PRINCIPAL
-- =========================================================
local posUltimoPresente = nil

task.spawn(function()
    local esperandoSpawnNPC = false
    local tempoInicioPresente = 0
    local horaScanBoss = 0

    if getgenv().AutoNatalAtivo then
        task.wait(1.5)
        AtualizarLocaisEEsp()
    end

    while Vivo() do
        task.wait(0.05)

        if getgenv().AutoNatalAtivo then
            local ok, err = pcall(function()
                local char = lp.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")

                if not char or not char.Parent or not hrp or not hrp.Parent or not hum or hum.Health <= 0 then
                    esperandoSpawnNPC = false
                    tempoInicioPresente = 0
                    return
                end

                AutoHakiEArma()

                if getgenv().ModoViagem then
                    return
                end

                if Config.AutoBoss and estado == "FARM" and (tick() - horaScanBoss) > INTERVALO_SCAN_BOSS then
                    horaScanBoss = tick()
                    local boss = BossVivo()
                    if boss then
                        estado = "IR_BOSS"
                        bossAlvo = boss
                        alvoForcado = boss
                        horaInicioBoss = tick()
                        horaPortal = 0
                        esperandoCaixaQuebrar = false
                        cacheHoraAlvos = 0
                        statusLbl.Text = "Status: BOSS detectado - indo ate ele"
                        return
                    end
                end

                if estado == "FARM" and Config.Chamine then
                    estado = "CHAMINE_IR"
                    horaChamine = tick()
                    chaminePrompt = nil
                    esperandoCaixaQuebrar = false
                    return
                end

                if estado == "CHAMINE_IR" or estado == "CHAMINE_MISSAO" or estado == "CHAMINE_SAIR" then
                    ProcessarChamine(hrp, hum)
                    return
                end

                if estado ~= "FARM" then
                    ProcessarBoss(hrp, hum)
                    return
                end

                if boxAlvoAtual and not PresenteAindaFechado(boxAlvoAtual) then
                    if posUltimoPresente then
                        posCaixaQuebrada = posUltimoPresente
                        horaCaixaQuebrada = tick()
                    end
                    esperandoCaixaQuebrar = false
                    ApagarPresenteAberto(boxAlvoAtual)
                    boxAlvoAtual = nil
                    partAlvoAtual = nil
                    tempoInicioPresente = 0

                    esperandoSpawnNPC = true
                    AtualizarLocaisEEsp()
                end

                local listaNPCs = ObterApenasNPCsDaMinhaCaixa()
                if #listaNPCs > 0 then
                    esperandoSpawnNPC = false

                    AplicarBringMobEStunReal(listaNPCs)

                    local basePos = cframeGrupoTravado and cframeGrupoTravado.Position or listaNPCs[1].HumanoidRootPart.Position
                    local posFlutuarNPC = basePos + Vector3.new(0, ALTURA_EM_CIMA_NPC, 0)
                    VoarPara(posFlutuarNPC, basePos)

                    local distNPC = (hrp.Position - posFlutuarNPC).Magnitude
                    if distNPC <= 14 then
                        statusLbl.Text = "Status: Batendo em " .. #listaNPCs .. " NPCs"
                    else
                        statusLbl.Text = "Status: Indo aos NPCs (" .. math.floor(distNPC) .. "m)"
                    end
                    return
                end

                if esperandoSpawnNPC then
                    PararVoo()
                    local inicioEspera = tick()
                    while (tick() - inicioEspera) < 1.5 and getgenv().AutoNatalAtivo and Vivo() do
                        local cAtual = lp.Character
                        local hAtual = cAtual and cAtual:FindFirstChildOfClass("Humanoid")
                        if not hAtual or hAtual.Health <= 0 then break end

                        statusLbl.Text = "Status: Aguardando NPCs (" .. string.format("%.1f", 1.5 - (tick() - inicioEspera)) .. "s)"
                        if #ObterApenasNPCsDaMinhaCaixa() > 0 then
                            break
                        end
                        task.wait(0.08)
                    end
                    esperandoSpawnNPC = false
                    return
                end

                if not boxAlvoAtual or not PresenteAindaFechado(boxAlvoAtual) then
                    boxAlvoAtual, partAlvoAtual = PegarPresenteMaisProximo()
                    tempoInicioPresente = 0
                    esperandoCaixaQuebrar = false
                end

                if boxAlvoAtual and partAlvoAtual then
                    posUltimoPresente = partAlvoAtual.Position
                    local posFlutuarPresente = partAlvoAtual.Position + Vector3.new(0, ALTURA_EM_CIMA_PRESENTE, 0)
                    VoarPara(posFlutuarPresente, partAlvoAtual.Position)

                    local dist = (hrp.Position - posFlutuarPresente).Magnitude
                    if dist <= 8 then
                        esperandoCaixaQuebrar = true
                        posCaixaQuebrada = partAlvoAtual.Position
                        horaCaixaQuebrada = tick()

                        if tempoInicioPresente == 0 then
                            tempoInicioPresente = tick()
                        end

                        if (tick() - tempoInicioPresente) >= TEMPO_MAX_PRESENTE then
                            ApagarPresenteAberto(boxAlvoAtual)
                            boxAlvoAtual = nil
                            partAlvoAtual = nil
                            tempoInicioPresente = 0
                            esperandoCaixaQuebrar = false

                            Config.PresentesNoServerAtual = Config.PresentesNoServerAtual + 1
                            Config.TotalPresentesGeral = Config.TotalPresentesGeral + 1
                            atualizarContadorUI()

                            esperandoSpawnNPC = true
                            AtualizarLocaisEEsp()
                            return
                        end

                        statusLbl.Text = "Status: Quebrando (" .. string.format("%.1f", tick() - tempoInicioPresente) .. "s / 2.2s)"
                    else
                        esperandoCaixaQuebrar = false
                        statusLbl.Text = "Status: Voando " .. (Config.VelocidadeTween or VELOCIDADE_PADRAO) .. " (" .. math.floor(dist) .. "m)"
                    end
                else
                    esperandoCaixaQuebrar = false
                    statusLbl.Text = "Status: Nenhum presente fechado!"
                    AtualizarLocaisEEsp()
                end
            end)

            if not ok then
                DisparaAlertaErro("LoopPrincipal", err)
            end
        end
    end
end)

-- =========================================================
-- BOTÕES DE LIGA/DESLIGA
-- =========================================================
btn.MouseButton1Click:Connect(function()
    getgenv().AutoNatalAtivo = not getgenv().AutoNatalAtivo
    Config.AutoNatalAtivo = getgenv().AutoNatalAtivo

    if getgenv().AutoNatalAtivo then
        ultimoErroCompleto = ""
        npcsDaMinhaCaixa = {}
        indiceRotacaoHit = 1
        SessaoID = nil
        ObterSessaoID()
        horaUltimaRotacaoSkill = 0
        LimparEstadoCombate()
        stroke.Color = Color3.fromRGB(55, 65, 85)
        diagLbl.TextColor3 = Color3.fromRGB(255, 190, 110)
        btn.Text = "DESLIGAR FARM"
        btn.BackgroundColor3 = Color3.fromRGB(35, 165, 85)
        statusLbl.Text = "Status: Iniciando..."
        AtualizarLocaisEEsp()
    else
        LimparEstadoCombate()
        npcsDaMinhaCaixa = {}
        getgenv().ModoViagem = false
        btnIrNatal.Text = "IR ATÉ NATAL"
        btnIrNatal.BackgroundColor3 = Color3.fromRGB(35, 130, 165)
        btn.Text = "LIGAR FARM"
        btn.BackgroundColor3 = Color3.fromRGB(185, 45, 55)
        LimparESP()
        statusLbl.Text = "Status: Parado (config salva)"
    end

    SalvarConfiguracaoDelta()
end)

btnFaceClick.MouseButton1Click:Connect(function()
    Config.FaceClick = not Config.FaceClick
    btnFaceClick.BackgroundColor3 = Config.FaceClick and Color3.fromRGB(225, 130, 35) or Color3.fromRGB(45, 48, 58)
    btnFaceClick.Text = Config.FaceClick and "FAST ATTACK: ON" or "FAST ATTACK: OFF"

    cacheAlvos = {}
    cacheHoraAlvos = 0

    if Config.FaceClick then
        DefinirRadius(SIM_RADIUS)
        statusLbl.Text = "Status: FAST ATTACK ligado"
    else
        alvoMouseCFrame = nil
        alvoMousePart = nil
        statusLbl.Text = "Status: FAST ATTACK desligado"
    end

    SalvarConfiguracaoDelta()
end)

btnLeve.MouseButton1Click:Connect(function()
    Config.ModoLeve = not Config.ModoLeve
    btnLeve.BackgroundColor3 = Config.ModoLeve and Color3.fromRGB(120, 80, 190) or Color3.fromRGB(45, 48, 58)
    btnLeve.Text = Config.ModoLeve and "MODO LEVE: ON" or "MODO LEVE: OFF"
    cacheAlvos = {}
    cacheHoraAlvos = 0
    if Config.ModoLeve then
        LimparESP()
    end
    SalvarConfiguracaoDelta()
end)

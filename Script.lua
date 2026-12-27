-- Auto Natal 2026 Ultimate v3.1 (fix do nil + quebra rápida de presentes)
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
        task.wait((p.HoldDuration and p.HoldDuration > 0) and p.HoldDuration or 0.03)
        p:InputHoldEnd()
    end)
end

local function FireClick(d)
    if type(fireclickdetector) == "function" then
        if pcall(fireclickdetector, d, 1) then return true end
    end
    if type(fireclickdetectorwithargs) == "function" then
        if pcall(fireclickdetectorwithargs, d, 1) then return true end
    end
    local cam = Workspace.CurrentCamera
    local pai = d.Parent
    local pos = nil
    if pai then
        if pai:IsA("BasePart") then
            pos = pai.Position
        elseif pai:IsA("Model") and pai.PrimaryPart then
            pos = pai.PrimaryPart.Position
        end
    end
    if cam and pos then
        local sp, naTela = cam:WorldToViewportPoint(pos)
        if naTela then
            pcall(function()
                VirtualInputManager:SendMouseButtonEvent(sp.X, sp.Y, 0, true, game, 1)
                VirtualInputManager:SendMouseButtonEvent(sp.X, sp.Y, 0, false, game, 1)
            end)
            return true
        end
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

local VELOCIDADES_TWEEN = {240, 300, 360, 440}
local VELOCIDADE_PADRAO = 300

local MODOS_CLICK = {
    LENTO  = {nome = "LENTO"},
    NORMAL = {nome = "NORMAL"},
    RAPIDO = {nome = "RÁPIDO"},
    MAXIMO = {nome = "MÁXIMO"}
}
local ORDEM_CLICK = {"LENTO", "NORMAL", "RAPIDO", "MAXIMO"}
local FRAMES_MODO = {LENTO = 5, NORMAL = 2, RAPIDO = 1, MAXIMO = 1}
local HITS_MODO = {LENTO = 1, NORMAL = 1, RAPIDO = 2, MAXIMO = 4}
local CLICKS_QUEBRA = {LENTO = 2, NORMAL = 4, RAPIDO = 7, MAXIMO = 12}

local CAMPOS_SALVAR = {"ArmaNatal", "SkillModo", "OtimizarJogo", "ModoLeve", "FaceClick", "ModoClick", "FaceClickRaio", "VelocidadeTween", "QuebraRapida"}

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
    QuebraRapida = true,
    PresentesNoServerAtual = 0,
    TotalPresentesGeral = 0,
    TotalNPCsGeral = 0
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
Config.PresentesNoServerAtual = 0

local velocidadeValida = false
for _, v in ipairs(VELOCIDADES_TWEEN) do
    if Config.VelocidadeTween == v then velocidadeValida = true end
end
if not velocidadeValida then Config.VelocidadeTween = VELOCIDADE_PADRAO end

if not MODOS_CLICK[Config.ModoClick or ""] then Config.ModoClick = "NORMAL" end
if not Config.FaceClickRaio or Config.FaceClickRaio < 1 then Config.FaceClickRaio = 400 end
if Config.QuebraRapida == nil then Config.QuebraRapida = true end

getgenv().AutoNatalAtivo = false
getgenv().ArmaNatal = Config.ArmaNatal
getgenv().ModoViagem = false

-- =========================================================
-- CONSTANTES DE DESEMPENHO
-- =========================================================
local ALTURA_EM_CIMA_PRESENTE = 4.5
local ALTURA_EM_CIMA_NPC = 13
local RAIO_SPAWN_CAIXA = 45
local TEMPO_ESPERA_NPC = 1.2
local LIMITE_ESP_OTIMIZADO = 40
local DIST_CHEGADA_NATAL = 7
local SIM_RADIUS = 1000
local DIST_MAX_CLIQUE = 400
local MAX_ALVOS_CLIQUE = 32
local TAMANHO_HITBOX = Vector3.new(20, 20, 20)
local TAMANHO_HITBOX_ANDANDO = Vector3.new(10, 10, 10)
local VALIDADE_CACHE_ALVOS = 0.2
local INCLINACAO_MAX = math.rad(38)
local VOO_ACEL = 12.0
local VOO_CURVA = 9.0
local VOO_FREIO = 320
local VOO_PARADA = 1.5
local INTERVALO_VARREDURA = 1.0
local INTERVALO_VARREDURA_TOTAL = 2.0
local RAIO_CLIQUE_CAIXA = 40
local RAIO_MUNDO_FARM = 50
local RAIO_QUEBRA_RAPIDA = 22

local minimizado = false
local ultimoErroCompleto = ""
local reconectandoAgora = false
local horaInicioRejoin = 0

local presentesAbertosCache = setmetatable({}, {__mode = "k"})
local indiceCaixas = {}
local cacheClickaveis = setmetatable({}, {__mode = "k"})
local ultimaVarreduraTotal = 0
local npcsDaMinhaCaixa = setmetatable({}, {__mode = "k"})
local esperandoCaixaQuebrar = false
local posCaixaQuebrada = nil
local horaCaixaQuebrada = 0
local espMap = {}

local cframeFlutuarTrava = nil
local alvoMouseCFrame = nil
local alvoMousePart = nil
local boxAlvoAtual = nil
local partAlvoAtual = nil
local hitboxOriginal = nil
local cframeGrupoTravado = nil

local cacheAlvos = {}
local cacheHoraAlvos = 0
local extrasBuffer = {}
local frameClick = 0
local acumuladorQuebra = 0

local vooDestino = nil
local vooOlhar = nil
local vooDirecao = Vector3.zero
local vooDirecaoAnt = Vector3.new(0, 0, -1)
local vooVel = 0
local vooRoll = 0
local vooBob = 0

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
        if getgenv().AutoNatalAtivo or getgenv().ModoViagem or Config.FaceClick then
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
                if hrp.AssemblyLinearVelocity.Magnitude > 800 then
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
            if totalArgs > 0 and not checkcaller() and alvoMouseCFrame and self ~= CommRemote then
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
        elseif v:IsA("Light") or v:IsA("Highlight") then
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
            for eff, estado in pairs(luzGuardada.Efeitos) do
                if eff and eff.Parent then
                    eff.Enabled = estado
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
    return Config.ModoLeve and 1.4 or (Config.OtimizarJogo and 0.9 or 0.5)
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
local ALTURA_BASE = 358

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, LARGURA, 0, ALTURA_BASE)
frame.Position = UDim2.new(0.03, 0, 0.08, 0)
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
titulo.Text = "NATAL 2026 — AUTO FARM v3.1"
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
btnFaceClick.Text = Config.FaceClick and "CLICK LIVRE: ON" or "CLICK LIVRE: OFF"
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
        cacheHoraAlvos = 0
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

-- NOVO: QUEBRA RÁPIDA
local btnQuebra = Instance.new("TextButton")
btnQuebra.Size = UDim2.new(0.90, 0, 0, 18)
btnQuebra.Position = UDim2.new(0.05, 0, 0, 260)
btnQuebra.BackgroundColor3 = Config.QuebraRapida and Color3.fromRGB(205, 55, 55) or Color3.fromRGB(45, 48, 58)
btnQuebra.TextColor3 = Color3.fromRGB(255, 255, 255)
btnQuebra.Font = Enum.Font.GothamBold
btnQuebra.TextSize = 9
btnQuebra.Text = Config.QuebraRapida and "QUEBRA RÁPIDA: ON" or "QUEBRA RÁPIDA: OFF"
btnQuebra.Parent = frame

local cQb = Instance.new("UICorner")
cQb.CornerRadius = UDim.new(0, 6)
cQb.Parent = btnQuebra

local btnIrNatal = Instance.new("TextButton")
btnIrNatal.Size = UDim2.new(0.90, 0, 0, 18)
btnIrNatal.Position = UDim2.new(0.05, 0, 0, 282)
btnIrNatal.BackgroundColor3 = Color3.fromRGB(35, 130, 165)
btnIrNatal.TextColor3 = Color3.fromRGB(255, 255, 255)
btnIrNatal.Font = Enum.Font.GothamBold
btnIrNatal.TextSize = 9
btnIrNatal.Text = "IR ATÉ NATAL"
btnIrNatal.Parent = frame

local cIr = Instance.new("UICorner")
cIr.CornerRadius = UDim.new(0, 6)
cIr.Parent = btnIrNatal

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(0.92, 0, 0, 16)
statusLbl.Position = UDim2.new(0.04, 0, 0, 304)
statusLbl.BackgroundTransparency = 1
statusLbl.TextColor3 = Color3.fromRGB(130, 235, 255)
statusLbl.Font = Enum.Font.GothamSemibold
statusLbl.TextSize = 9
statusLbl.Text = "Status: Parado (config salva)"
statusLbl.Parent = frame

local diagLbl = Instance.new("TextLabel")
diagLbl.Size = UDim2.new(0.92, 0, 0, 14)
diagLbl.Position = UDim2.new(0.04, 0, 0, 322)
diagLbl.BackgroundTransparency = 1
diagLbl.TextColor3 = Color3.fromRGB(255, 190, 110)
diagLbl.Font = Enum.Font.Gotham
diagLbl.TextSize = 8
diagLbl.Text = "Arma: -- | Alvos: --"
diagLbl.Parent = frame

local contLbl = Instance.new("TextLabel")
contLbl.Size = UDim2.new(0.92, 0, 0, 14)
contLbl.Position = UDim2.new(0.04, 0, 0, 338)
contLbl.BackgroundTransparency = 1
contLbl.TextColor3 = Color3.fromRGB(190, 195, 210)
contLbl.Font = Enum.Font.Gotham
contLbl.TextSize = 8
contLbl.Text = ""
contLbl.Parent = frame

local function atualizarContadorUI()
    contLbl.Text = "Presentes: " .. Config.PresentesNoServerAtual .. " | Total: " .. Config.TotalPresentesGeral .. " | NPCs: " .. Config.TotalNPCsGeral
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

btnQuebra.MouseButton1Click:Connect(function()
    Config.QuebraRapida = not Config.QuebraRapida
    btnQuebra.BackgroundColor3 = Config.QuebraRapida and Color3.fromRGB(205, 55, 55) or Color3.fromRGB(45, 48, 58)
    btnQuebra.Text = Config.QuebraRapida and "QUEBRA RÁPIDA: ON" or "QUEBRA RÁPIDA: OFF"
    cacheClickaveis = setmetatable({}, {__mode = "k"})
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
alertaFrame.Position = UDim2.new(0.5, -150, 0.03, 0)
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
-- HITBOX
-- =========================================================
local function TamanhoHitboxAtual()
    if getgenv().AutoNatalAtivo or getgenv().ModoViagem then
        return TAMANHO_HITBOX
    end
    return TAMANHO_HITBOX_ANDANDO
end

local function AplicarHitboxGrande()
    local char = lp.Character
    if not char or not char.Parent then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp or not hrp.Parent then return end

    if not hitboxOriginal then
        hitboxOriginal = {size = hrp.Size, collide = hrp.CanCollide}
    end

    local alvo = TamanhoHitboxAtual()
    if hrp.Size ~= alvo then
        pcall(function()
            hrp.Size = alvo
        end)
    end
end

local function RestaurarHitbox()
    local char = lp.Character
    local hrp = char and char.Parent and char:FindFirstChild("HumanoidRootPart")

    if hrp and hrp.Parent then
        if hitboxOriginal then
            pcall(function()
                hrp.Size = hitboxOriginal.size
            end)
        end
        pcall(function()
            hrp.CanCollide = true
        end)
    end
    hitboxOriginal = nil
end

-- =========================================================
-- ESTADO SEGURO
-- =========================================================
local function PararVoo()
    vooDestino = nil
    vooOlhar = nil
    vooVel = 0
    vooRoll = 0
    vooDirecao = Vector3.zero
end

local function LimparEstadoCombate()
    PararVoo()
    cframeFlutuarTrava = nil
    alvoMouseCFrame = nil
    alvoMousePart = nil
    boxAlvoAtual = nil
    partAlvoAtual = nil
    cframeGrupoTravado = nil
    esperandoCaixaQuebrar = false
    cacheAlvos = {}
    cacheHoraAlvos = 0
    horaUltimoHaki = 0
    if not Config.FaceClick then
        RestaurarHitbox()
    end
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

    local hum = newChar:WaitForChild("Humanoid", 8)
    LigarAntiMorte(newChar, hum)

    if Config.FaceClick then
        task.spawn(function()
            task.wait(1.0)
            if not Vivo() or not Config.FaceClick then return end
            DefinirRadius(SIM_RADIUS)
            AplicarHitboxGrande()
        end)
    end

    if getgenv().AutoNatalAtivo then
        statusLbl.Text = "Status: Renascendo..."
        task.wait(0.6)
        if getgenv().AutoNatalAtivo and Vivo() then
            pcall(function()
                local commF = CommF()
                if commF then
                    commF:InvokeServer("Buso")
                end
            end)
        end
    end
end)

-- =========================================================
-- ÍNDICE DE PRESENTES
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

local function EhCaixa(obj)
    if not obj then return false end
    if obj.Name == "ChristmasGiftBox" then return true end
    local n = string.lower(obj.Name)
    if n:find("giftbox") then return true end
    return false
end

local function RegistrarCaixa(box)
    if not box or not box.Parent then return end
    if indiceCaixas[box] then return end
    if presentesAbertosCache[box] then return end
    if not EhCaixa(box) then return end
    local p = ObterBasePartReal(box)
    if not p then return end
    indiceCaixas[box] = p
end

local function RemoverCaixa(box)
    if not box then return end
    indiceCaixas[box] = nil
    presentesAbertosCache[box] = true
    if espMap[box] then
        pcall(function() espMap[box]:Destroy() end)
        espMap[box] = nil
    end
end

local function VarrerCaixas(forcar)
    local agora = tick()
    if not forcar and (agora - ultimaVarreduraTotal) < INTERVALO_VARREDURA_TOTAL then return end
    ultimaVarreduraTotal = agora

    local pastaExiste = false
    for _, nome in ipairs({"ChristmasGiftBoxes", "GiftBoxes"}) do
        local pasta = Workspace:FindFirstChild(nome)
        if pasta then
            pastaExiste = true
            for _, obj in ipairs(pasta:GetChildren()) do
                RegistrarCaixa(obj)
            end
        end
    end

    if not pastaExiste then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj.Name == "ChristmasGiftBox" then
                RegistrarCaixa(obj)
            end
        end
    end
end

local function PresenteAindaFechado(box)
    if not box or not box.Parent then return false end
    if presentesAbertosCache[box] then return false end
    if not EhCaixa(box) then return false end

    if box:GetAttribute("Opened") == true or box:GetAttribute("Broken") == true then
        presentesAbertosCache[box] = true
        return false
    end

    local hp = box:GetAttribute("Health") or box:GetAttribute("Hp")
    if type(hp) == "number" and hp <= 0 then
        presentesAbertosCache[box] = true
        return false
    end

    local part = indiceCaixas[box]
    if part and not part.Parent then
        presentesAbertosCache[box] = true
        return false
    end

    return true
end

local function ApagarPresenteAberto(box)
    if not box then return end
    presentesAbertosCache[box] = true
    indiceCaixas[box] = nil
    if espMap[box] then
        pcall(function() espMap[box]:Destroy() end)
        espMap[box] = nil
    end
end

local function ColetarPresentesFechados()
    local lista = {}
    for box, part in pairs(indiceCaixas) do
        if not box.Parent or not part.Parent then
            indiceCaixas[box] = nil
            presentesAbertosCache[box] = true
        elseif PresenteAindaFechado(box) then
            lista[#lista + 1] = box
        end
    end
    return lista
end

local function PegarPresenteMaisProximo()
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil, nil end

    local lista = ColetarPresentesFechados()
    if #lista == 0 then
        VarrerCaixas(true)
        lista = ColetarPresentesFechados()
    end

    local maisPerto, partMaisPerto = nil, nil
    local menorDist = math.huge

    for _, box in ipairs(lista) do
        local part = indiceCaixas[box]
        if part and part.Parent then
            local d = (hrp.Position - part.Position).Magnitude
            if d < menorDist then
                menorDist = d
                maisPerto = box
                partMaisPerto = part
            end
        end
    end

    return maisPerto, partMaisPerto
end

task.spawn(function()
    while Vivo() do
        for _, nome in ipairs({"ChristmasGiftBoxes", "GiftBoxes"}) do
            local pasta = Workspace:FindFirstChild(nome)
            if pasta then
                pasta.ChildAdded:Connect(function(c)
                    task.spawn(function() RegistrarCaixa(c) end)
                end)
                pasta.ChildRemoved:Connect(RemoverCaixa)
            end
        end
        task.wait(2)
    end
end)

pcall(function()
    Workspace.DescendantAdded:Connect(function(d)
        if not Vivo() then return end
        if d.Name == "ChristmasGiftBox" then
            task.spawn(function() RegistrarCaixa(d) end)
        end
    end)
end)

task.spawn(function()
    while task.wait(INTERVALO_VARREDURA) do
        if not Vivo() then return end
        VarrerCaixas()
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
            atualizarContadorUI()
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

    local janelaValida = esperandoCaixaQuebrar or (posCaixaQuebrada ~= nil and (tick() - horaCaixaQuebrada) <= 6.0)
    if not janelaValida then return end

    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    local nHrp = npc:WaitForChild("HumanoidRootPart", 1.2)
    local hum = npc:FindFirstChildOfClass("Humanoid") or npc:WaitForChild("Humanoid", 1.2)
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
    while Vivo() do
        local enemies = Workspace:FindFirstChild("Enemies")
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

pcall(function()
    Workspace.ChildAdded:Connect(function(child)
        task.spawn(function()
            TentarCapturarSpawnDaCaixa(child)
        end)
    end)
end)

local function ObterApenasNPCsDaMinhaCaixa()
    local vivos = {}
    for npc, _ in pairs(npcsDaMinhaCaixa) do
        local hum = npc and npc.Parent and npc:FindFirstChildOfClass("Humanoid")
        local nHrp = npc and npc.Parent and npc:FindFirstChild("HumanoidRootPart")
        if hum and hum.Health > 0 and nHrp then
            table.insert(vivos, npc)
        else
            ApagarRegistroNPC(npc, hum and hum.Health <= 0)
        end
    end
    return vivos
end

-- =========================================================
-- SESSÃO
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
                if not npc:GetAttribute("NatalTravado") then
                    npc:SetAttribute("NatalTravado", true)
                    nHum.WalkSpeed = 0
                    nHum.JumpPower = 0
                    nHum.AutoRotate = false
                    nHum.PlatformStand = true
                    nHum:ChangeState(Enum.HumanoidStateType.Physics)
                    nHrp.CanCollide = false
                    nHrp.Size = Vector3.new(30, 30, 30)
                end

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
-- VOO
-- =========================================================
local function VoarPara(destino, olhar)
    if not destino then return end
    if not vooDestino then
        vooDirecao = Vector3.zero
        vooVel = 0
        vooRoll = 0
    end
    vooDestino = destino
    vooOlhar = olhar
end

local function CFrameUpright(pos, dir)
    local plano = Vector3.new(dir.X, 0, dir.Z)
    if plano.Magnitude < 0.01 then
        plano = Vector3.new(0, 0, -1)
    end
    return CFrame.lookAt(pos, pos + plano.Unit, Vector3.yAxis)
end

local function ProcessarVoo(hrp, dt)
    local paraAlvo = vooDestino - hrp.Position
    local dist = paraAlvo.Magnitude

    if dist <= VOO_PARADA then
        local ultimaDir = vooDirecao
        local olhar = vooOlhar
        PararVoo()
        if olhar then
            cframeFlutuarTrava = CFrame.lookAt(hrp.Position, olhar)
        else
            cframeFlutuarTrava = CFrameUpright(hrp.Position, ultimaDir)
        end
        return
    end

    local dir = paraAlvo.Unit

    if vooDirecao.Magnitude < 0.05 then
        vooDirecao = dir
    else
        vooDirecao = vooDirecao:Lerp(dir, math.clamp(dt * VOO_CURVA, 0, 1)).Unit
    end

    local cruz = vooDirecaoAnt:Cross(dir)
    local rollAlvo = math.clamp(cruz.Y * 10, -0.45, 0.45)
    vooRoll = vooRoll + (rollAlvo - vooRoll) * math.clamp(dt * 6, 0, 1)
    vooDirecaoAnt = vooDirecao

    local velMax = Config.VelocidadeTween or VELOCIDADE_PADRAO
    local velFreio = math.sqrt(math.max(2 * VOO_FREIO * dist, 0))
    local velAlvo = math.min(velMax, math.max(velFreio, 22))
    vooVel = vooVel + (velAlvo - vooVel) * math.clamp(dt * VOO_ACEL, 0, 1)
    if vooVel > velMax then vooVel = velMax end

    if vooVel > 120 then
        vooBob = vooBob + dt * 5
    end

    local bob = (vooVel > 120) and 0 or (math.sin(vooBob) * 0.18)
    local passo = math.min(vooVel * dt, dist)
    local novaPos = hrp.Position + vooDirecao * passo + Vector3.new(0, bob, 0)

    local up = (math.abs(vooDirecao.Y) > 0.99) and Vector3.new(0, 0, 1) or Vector3.yAxis
    local base = CFrame.lookAt(novaPos, novaPos + vooDirecao, up)
    local forca = math.clamp(vooVel / math.max(velMax, 1), 0, 1)

    hrp.CFrame = base * CFrame.Angles(-INCLINACAO_MAX * forca, 0, vooRoll)
    cframeFlutuarTrava = nil
end

-- =========================================================
-- FLUTUAÇÃO
-- =========================================================
RunService.Heartbeat:Connect(function(dt)
    if not Vivo() then return end
    local ok, err = pcall(function()
        local char = lp.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")

        if (getgenv().AutoNatalAtivo or getgenv().ModoViagem) and hrp and hum and hum.Health > 0 then
            if not hum.PlatformStand then hum.PlatformStand = true end
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            hrp.CanCollide = false

            if vooDestino then
                ProcessarVoo(hrp, math.min(dt, 0.1))
            elseif cframeFlutuarTrava then
                hrp.CFrame = cframeFlutuarTrava
            end

            if contadorFrames % 4 == 0 then
                for _, v in ipairs(char:GetDescendants()) do
                    if v:IsA("BasePart") and v.CanCollide then
                        v.CanCollide = false
                    end
                end
            end
        else
            cframeFlutuarTrava = nil
            PararVoo()
            if hum and hum.PlatformStand then
                hum.PlatformStand = false
            end
            if hrp and hrp.Parent and not hrp.CanCollide then
                hrp.CanCollide = true
            end
        end
    end)
    if not ok then
        DisparaAlertaErro("FlutuarHeartbeat", err)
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
-- ALVOS DE CLIQUE
-- =========================================================
local function ColetarAlvosMundo()
    local agora = tick()
    if (agora - cacheHoraAlvos) < VALIDADE_CACHE_ALVOS and #cacheAlvos > 0 then
        return cacheAlvos
    end
    cacheHoraAlvos = agora
    cacheAlvos = {}

    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp or not hrp.Parent then return cacheAlvos end

    local raio = Config.FaceClickRaio or 400

    local function considerar(modelo)
        if not modelo or not modelo.Parent or modelo == char then return end
        local hum = modelo:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return end
        local h = modelo:FindFirstChild("HumanoidRootPart")
        if not h or not h.Parent then return end
        local d = (hrp.Position - h.Position).Magnitude
        if d > raio then return end
        table.insert(cacheAlvos, {parte = h, modelo = modelo, dist = d})
    end

    local enemies = Workspace:FindFirstChild("Enemies")
    if enemies then
        for _, npc in ipairs(enemies:GetChildren()) do
            considerar(npc)
        end
    end

    for _, obj in ipairs(Workspace:GetChildren()) do
        if obj:IsA("Model") then
            considerar(obj)
        end
    end

    table.sort(cacheAlvos, function(a, b)
        return a.dist < b.dist
    end)
    while #cacheAlvos > MAX_ALVOS_CLIQUE do
        table.remove(cacheAlvos)
    end
    return cacheAlvos
end

-- =========================================================
-- CICLO DE CLIQUE (farm e livre)
-- =========================================================
local function PreencherExtras(alvos)
    for i = #extrasBuffer, 1, -1 do
        extrasBuffer[i] = nil
    end
    for i = 2, #alvos do
        extrasBuffer[#extrasBuffer + 1] = {alvos[i].Parent, alvos[i]}
    end
end

local function DispararHits(alvos, hits, char, hrp)
    alvoMouseCFrame = CFrame.lookAt(hrp.Position, alvos[1].Position)
    alvoMousePart = alvos[1]

    local regAttack, regHit = ObterRemotes()
    local sessao = ObterSessaoID()
    local tool = char:FindFirstChildOfClass("Tool")
    local remote = tool and tool:FindFirstChild("LeftClickRemote")
    local dir = (alvos[1].Position - hrp.Position).Unit

    if regAttack and regHit and sessao then
        regAttack:FireServer(0.5)
        for _ = 1, hits do
            regHit:FireServer(alvos[1], extrasBuffer, nil, sessao)
        end
    end

    if remote and remote:IsA("RemoteEvent") then
        for _ = 1, hits do
            pcall(function()
                remote:FireServer(dir, 1)
            end)
        end
    end

    if tool then
        pcall(function()
            tool:Activate()
        end)
    end
end

-- helper de cache de clickáveis (reutilizado pela quebra rápida)
local function ObterClickaveis(box)
    local lista = cacheClickaveis[box]
    if lista then return lista end
    lista = {}
    for _, d in ipairs(box:GetDescendants()) do
        if d:IsA("ClickDetector") then
            pcall(function() d.MaxActivationDistance = DIST_MAX_CLIQUE end)
            lista[#lista + 1] = d
        elseif d:IsA("ProximityPrompt") then
            pcall(function()
                d.MaxActivationDistance = DIST_MAX_CLIQUE
                d.RequiresLineOfSight = false
                d.HoldDuration = 0
            end)
            lista[#lista + 1] = d
        end
    end
    cacheClickaveis[box] = lista
    return lista
end

local function QueimarCaixas(hrp, vezes, raio)
    for box, part in pairs(indiceCaixas) do
        if part and part.Parent and PresenteAindaFechado(box) then
            if (hrp.Position - part.Position).Magnitude <= raio then
                local lista = ObterClickaveis(box)
                for _ = 1, vezes do
                    for _, d in ipairs(lista) do
                        if d.Parent then
                            if d:IsA("ClickDetector") then
                                FireClick(d)
                            elseif d.Enabled then
                                FirePrompt(d)
                            end
                        end
                    end
                end
            end
        end
    end
end

-- =========================================================
-- QUEBRA RÁPIDA (novo): espama clicks + hits direto na caixa
-- =========================================================
local function QuebrarRapido()
    if not Config.QuebraRapida then return end
    if not (getgenv().AutoNatalAtivo or Config.FaceClick) then return end

    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hrp.Parent or not hum or hum.Health <= 0 then return end

    local modo = Config.ModoClick or "NORMAL"
    local vezes = CLICKS_QUEBRA[modo] or 4
    if Config.ModoLeve then vezes = math.max(2, math.floor(vezes / 2)) end

    local regAttack, regHit = ObterRemotes()
    local sessao = ObterSessaoID()
    local tool = char:FindFirstChildOfClass("Tool")

    for box, part in pairs(indiceCaixas) do
        if part and part.Parent and PresenteAindaFechado(box) then
            local dist = (hrp.Position - part.Position).Magnitude
            local alcance = (box == boxAlvoAtual) and math.huge or RAIO_QUEBRA_RAPIDA
            if dist <= alcance then
                local lista = ObterClickaveis(box)
                for _ = 1, vezes do
                    for _, d in ipairs(lista) do
                        if d.Parent then
                            if d:IsA("ClickDetector") then
                                FireClick(d)
                            elseif d.Enabled then
                                FirePrompt(d)
                            end
                        end
                    end
                end

                alvoMouseCFrame = CFrame.lookAt(hrp.Position, part.Position)
                alvoMousePart = part

                if regAttack and regHit and sessao then
                    regAttack:FireServer(0.5)
                    for _ = 1, 2 do
                        regHit:FireServer(part, {}, nil, sessao)
                    end
                end
                if tool then
                    pcall(function() tool:Activate() end)
                end
            end
        end
    end
end

RunService.Heartbeat:Connect(function(dt)
    if not Vivo() then return end
    if not Config.QuebraRapida then return end
    acumuladorQuebra = acumuladorQuebra + dt
    if acumuladorQuebra < 0.02 then return end
    acumuladorQuebra = 0
    local ok, err = pcall(QuebrarRapido)
    if not ok then
        DisparaAlertaErro("QuebrarRapido", err)
    end
end)

local function Clickar(modoFarm)
    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hrp.Parent or not hum or hum.Health <= 0 then return end

    AplicarHitboxGrande()
    AutoHakiEArma()

    local modo = Config.ModoClick or "NORMAL"
    local hits = HITS_MODO[modo] or 1
    local vezesCaixa = (modo == "LENTO" or modo == "NORMAL") and 1 or hits
    if Config.ModoLeve then
        hits = math.min(hits, 2)
        vezesCaixa = 1
    end

    local alvos = {}
    local visto = {}

    if boxAlvoAtual and PresenteAindaFechado(boxAlvoAtual) then
        local bp = indiceCaixas[boxAlvoAtual] or ObterBasePartReal(boxAlvoAtual)
        if bp and bp.Parent then
            alvos[#alvos + 1] = bp
            visto[bp] = true
        end
    end

    for _, npc in ipairs(ObterApenasNPCsDaMinhaCaixa()) do
        local h = npc:FindFirstChild("HumanoidRootPart")
        if h and not visto[h] then
            visto[h] = true
            alvos[#alvos + 1] = h
        end
    end

    for _, item in ipairs(ColetarAlvosMundo()) do
        if #alvos >= MAX_ALVOS_CLIQUE then break end
        if not visto[item.parte] then
            if modoFarm then
                if item.dist <= RAIO_MUNDO_FARM then
                    visto[item.parte] = true
                    alvos[#alvos + 1] = item.parte
                end
            else
                visto[item.parte] = true
                alvos[#alvos + 1] = item.parte
            end
        end
    end

    if #alvos > 0 then
        PreencherExtras(alvos)
        DispararHits(alvos, hits, char, hrp)
        if ultimoErroCompleto == "" then
            statusLbl.Text = (modoFarm and "Status: CLICK FARM [" or "Status: CLICK LIVRE [") .. modo .. "] em " .. #alvos
        end
    end

    QueimarCaixas(hrp, vezesCaixa, modoFarm and RAIO_CLIQUE_CAIXA or 60)
end

RunService.Heartbeat:Connect(function()
    if not Vivo() then return end
    if not (getgenv().AutoNatalAtivo or Config.FaceClick) then return end

    local char = lp.Character
    if not char or not char.Parent then return end

    frameClick = frameClick + 1
    local passo = FRAMES_MODO[Config.ModoClick or "NORMAL"] or 2
    if frameClick % passo ~= 0 then return end

    local ok, err = pcall(Clickar, getgenv().AutoNatalAtivo and true or false)
    if not ok then
        DisparaAlertaErro("Clickar", err)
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

local function AcionarSkill(letra, keyCode)
    local usouGui = false
    if firesignal then
        local playerGui = lp:FindFirstChild("PlayerGui")
        local skillsGui = playerGui and playerGui:FindFirstChild("Main") and playerGui.Main:FindFirstChild("Skills")
        if skillsGui then
            for _, obj in ipairs(skillsGui:GetDescendants()) do
                if obj:IsA("GuiButton") and obj.Visible then
                    local n = string.upper(obj.Name)
                    if n == letra or string.find(n, "^" .. letra) then
                        pcall(function() firesignal(obj.MouseButton1Down) end)
                        pcall(function() firesignal(obj.MouseButton1Up) end)
                        pcall(function() firesignal(obj.MouseButton1Click) end)
                        usouGui = true
                        break
                    end
                end
            end
        end
    end

    if not usouGui then
        pcall(function()
            VirtualInputManager:SendKeyEvent(true, keyCode, false, game)
        end)
        task.wait(0.03)
        pcall(function()
            VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
        end)
    end
end

local function UsarSkillsNosNPCs(listaNPCs)
    local modo = Config.SkillModo or "NORMAL"
    local cfgModo = MODOS_SKILL[modo]
    if not cfgModo or modo == "OFF" then return end
    if (tick() - horaUltimaRotacaoSkill) < cfgModo.cooldown then return end

    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local tool = char and char:FindFirstChildOfClass("Tool")
    if not hrp or not hum or hum.Health <= 0 or not tool or #listaNPCs == 0 then return end

    local listaLetras = SKILLS_POR_TIPO[tool.ToolTip] or SKILLS_POR_TIPO.Melee
    if EnergiaBaixa(char) then
        horaUltimaRotacaoSkill = tick()
        return
    end

    local refHrp = listaNPCs[1]:FindFirstChild("HumanoidRootPart")
    if not refHrp then return end

    local centro = cframeGrupoTravado or refHrp.CFrame
    alvoMouseCFrame = centro
    alvoMousePart = refHrp

    for _, letra in ipairs(listaLetras) do
        if not getgenv().AutoNatalAtivo or hum.Health <= 0 or not Vivo() then break end
        local tAtual = char:FindFirstChildOfClass("Tool")
        if not tAtual or tAtual.ToolTip ~= tool.ToolTip then break end
        if EnergiaBaixa(char) then break end

        AcionarSkill(letra, KEYCODE_SKILL[letra])
        DispararHitEmTodos()
        task.wait(cfgModo.delay)
    end

    horaUltimaRotacaoSkill = tick()
end

task.spawn(function()
    while Vivo() do
        if getgenv().AutoNatalAtivo
            and (Config.SkillModo or "NORMAL") ~= "OFF"
            and not getgenv().ModoViagem then
            local ok, err = pcall(function()
                local char = lp.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local npcsPerto = ObterApenasNPCsDaMinhaCaixa()

                if #npcsPerto > 0 and hrp and hum and hum.Health > 0 then
                    local alvoHrp = npcsPerto[1]:FindFirstChild("HumanoidRootPart")
                    if alvoHrp and (hrp.Position - alvoHrp.Position).Magnitude <= 30 then
                        UsarSkillsNosNPCs(npcsPerto)
                    end
                end
            end)
            if not ok then
                DisparaAlertaErro("AutoSkills", err)
            end
            task.wait(0.2)
        else
            task.wait(0.1)
        end
    end
end)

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

local cachePontoEvento = nil
local horaCachePontoEvento = 0

local function PontoDoEvento()
    if cachePontoEvento and (tick() - horaCachePontoEvento) < 15 then
        return cachePontoEvento
    end

    local ponto = nil
    local ancora = AcharPorNome("PileAnchor")
    if ancora and ancora:IsA("BasePart") then
        ponto = ancora.Position
    end
    if not ponto then
        local pilha = AcharPorNome("SantasGiftPile")
        if pilha then
            local ok, cf = pcall(function()
                return pilha:GetBoundingBox()
            end)
            if ok and cf then ponto = cf.Position end
        end
    end
    if not ponto then
        local pad = AcharPorNome("PresentPad")
        if pad and pad:IsA("BasePart") then
            ponto = pad.Position
        end
    end

    cachePontoEvento = ponto
    horaCachePontoEvento = tick()
    return ponto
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
    btnIrNatal.Text = "INDO... (clique p/ parar)"
    btnIrNatal.BackgroundColor3 = Color3.fromRGB(20, 95, 125)
    cachePontoEvento = nil

    task.spawn(function()
        local tentativas = 0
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
                        pcall(function()
                            commF:InvokeServer("NorthPole")
                        end)
                    end
                    tentativas = tentativas + 1
                    statusLbl.Text = "Status: Abrindo caminho (" .. tentativas .. ")"
                    task.wait(2)
                    return
                end

                local dist = (hrp.Position - destino).Magnitude
                if dist <= DIST_CHEGADA_NATAL then
                    PararVoo()
                    cframeFlutuarTrava = CFrameUpright(hrp.Position, vooDirecaoAnt)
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
-- FIX: declaração antecipada (antes era usada antes de existir -> nil)
local AtualizarLocaisEEsp

local estadoFarm = "PROCURA"
local estadoAte = 0
local tempoInicioCaixa = 0
local posUltimaCaixa = nil

local function TempoMaxPresente()
    if Config.QuebraRapida then
        return Config.ModoLeve and 0.6 or 0.35
    end
    return 1.0
end

local function ContarPresente()
    Config.PresentesNoServerAtual = Config.PresentesNoServerAtual + 1
    Config.TotalPresentesGeral = Config.TotalPresentesGeral + 1
    atualizarContadorUI()
end

task.spawn(function()
    while Vivo() do
        task.wait(0.035)

        if getgenv().AutoNatalAtivo then
            local ok, err = pcall(function()
                local char = lp.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")

                if not char or not char.Parent or not hrp or not hrp.Parent or not hum or hum.Health <= 0 then
                    estadoFarm = "PROCURA"
                    tempoInicioCaixa = 0
                    return
                end

                AutoHakiEArma()
                if getgenv().ModoViagem then return end

                if boxAlvoAtual and not PresenteAindaFechado(boxAlvoAtual) then
                    if posUltimaCaixa then
                        posCaixaQuebrada = posUltimaCaixa
                        horaCaixaQuebrada = tick()
                    end
                    esperandoCaixaQuebrar = false
                    ApagarPresenteAberto(boxAlvoAtual)
                    ContarPresente()
                    boxAlvoAtual = nil
                    partAlvoAtual = nil
                    tempoInicioCaixa = 0
                    estadoFarm = "ESPERA_NPC"
                    estadoAte = tick() + TEMPO_ESPERA_NPC
                    AtualizarLocaisEEsp()
                end

                local listaNPCs = ObterApenasNPCsDaMinhaCaixa()

                if estadoFarm == "ESPERA_NPC" then
                    PararVoo()
                    cframeFlutuarTrava = CFrameUpright(hrp.Position, vooDirecaoAnt)
                    if #listaNPCs > 0 then
                        estadoFarm = "MATA"
                    elseif tick() >= estadoAte then
                        estadoFarm = "PROCURA"
                    else
                        statusLbl.Text = "Status: Aguardando NPCs"
                        return
                    end
                end

                if estadoFarm == "MATA" then
                    if #listaNPCs == 0 then
                        estadoFarm = "PROCURA"
                    else
                        esperandoCaixaQuebrar = false
                        AplicarBringMobEStunReal(listaNPCs)
                        local base = (cframeGrupoTravado and cframeGrupoTravado.Position) or listaNPCs[1].HumanoidRootPart.Position
                        VoarPara(base + Vector3.new(0, ALTURA_EM_CIMA_NPC, 0), base)
                        statusLbl.Text = "Status: Matando " .. #listaNPCs .. " NPCs"
                        return
                    end
                end

                if not boxAlvoAtual or not PresenteAindaFechado(boxAlvoAtual) then
                    boxAlvoAtual, partAlvoAtual = PegarPresenteMaisProximo()
                    tempoInicioCaixa = 0
                    estadoFarm = boxAlvoAtual and "CAIXA" or "PROCURA"
                end

                if boxAlvoAtual and partAlvoAtual then
                    posUltimaCaixa = partAlvoAtual.Position
                    local posFlutuar = partAlvoAtual.Position + Vector3.new(0, ALTURA_EM_CIMA_PRESENTE, 0)
                    VoarPara(posFlutuar, partAlvoAtual.Position)

                    local dist = (hrp.Position - posFlutuar).Magnitude
                    if dist <= 8 then
                        esperandoCaixaQuebrar = true
                        posCaixaQuebrada = partAlvoAtual.Position
                        horaCaixaQuebrada = tick()

                        if tempoInicioCaixa == 0 then
                            tempoInicioCaixa = tick()
                        end

                        local tempoMax = TempoMaxPresente()
                        if (tick() - tempoInicioCaixa) >= tempoMax then
                            ApagarPresenteAberto(boxAlvoAtual)
                            ContarPresente()
                            boxAlvoAtual = nil
                            partAlvoAtual = nil
                            tempoInicioCaixa = 0
                            esperandoCaixaQuebrar = false
                            estadoFarm = "ESPERA_NPC"
                            estadoAte = tick() + TEMPO_ESPERA_NPC
                            AtualizarLocaisEEsp()
                            return
                        end

                        statusLbl.Text = string.format("Status: Quebrando (%.1f/%.1fs)", tick() - tempoInicioCaixa, tempoMax)
                    else
                        esperandoCaixaQuebrar = false
                        statusLbl.Text = "Status: Voando " .. (Config.VelocidadeTween or VELOCIDADE_PADRAO) .. " (" .. math.floor(dist) .. "m)"
                    end
                else
                    esperandoCaixaQuebrar = false
                    cframeFlutuarTrava = CFrameUpright(hrp.Position, vooDirecaoAnt)
                    statusLbl.Text = "Status: Nenhum presente fechado"
                end
            end)

            if not ok then
                DisparaAlertaErro("LoopPrincipal", err)
            end
        end
    end
end)

-- =========================================================
-- ESP
-- =========================================================
local function LimparESP()
    for obj, bb in pairs(espMap) do
        if bb then pcall(function() bb:Destroy() end) end
        espMap[obj] = nil
    end
end

AtualizarLocaisEEsp = function()
    local ok, err = pcall(function()
        if Config.ModoLeve then
            if next(espMap) then LimparESP() end
        end

        local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")

        for obj, bb in pairs(espMap) do
            if not obj.Parent or not PresenteAindaFechado(obj) then
                ApagarPresenteAberto(obj)
            end
        end

        local npcsVivos = ObterApenasNPCsDaMinhaCaixa()

        if not getgenv().AutoNatalAtivo then return end

        local lista = ColetarPresentesFechados()

        if ultimoErroCompleto == "" then
            diagLbl.Text = "Mapa: " .. #lista .. " Pres. | Alvos: " .. #npcsVivos
        end

        if Config.ModoLeve then return end

        local itens = {}
        for _, box in ipairs(lista) do
            local part = indiceCaixas[box]
            if part and part.Parent then
                local d = hrp and (hrp.Position - part.Position).Magnitude or 0
                table.insert(itens, {box = box, part = part, dist = d})
            end
        end

        if Config.OtimizarJogo and #itens > LIMITE_ESP_OTIMIZADO then
            table.sort(itens, function(a, b)
                return a.dist < b.dist
            end)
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
                local d = math.floor((hrp.Position - item.part.Position).Magnitude)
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
-- BOTÕES DE LIGA/DESLIGA
-- =========================================================
btn.MouseButton1Click:Connect(function()
    getgenv().AutoNatalAtivo = not getgenv().AutoNatalAtivo
    Config.AutoNatalAtivo = getgenv().AutoNatalAtivo

    if getgenv().AutoNatalAtivo then
        ultimoErroCompleto = ""
        npcsDaMinhaCaixa = setmetatable({}, {__mode = "k"})
        indiceRotacaoHit = 1
        SessaoID = nil
        ObterSessaoID()
        horaUltimaRotacaoSkill = 0
        estadoFarm = "PROCURA"
        estadoAte = 0
        LimparEstadoCombate()
        VarrerCaixas(true)
        stroke.Color = Color3.fromRGB(55, 65, 85)
        diagLbl.TextColor3 = Color3.fromRGB(255, 190, 110)
        btn.Text = "DESLIGAR FARM"
        btn.BackgroundColor3 = Color3.fromRGB(35, 165, 85)
        statusLbl.Text = "Status: Iniciando..."
        AtualizarLocaisEEsp()
    else
        LimparEstadoCombate()
        npcsDaMinhaCaixa = setmetatable({}, {__mode = "k"})
        estadoFarm = "PROCURA"
        getgenv().ModoViagem = false
        btnIrNatal.Text = "IR ATÉ NATAL"
        btnIrNatal.BackgroundColor3 = Color3.fromRGB(35, 130, 165)
        btn.Text = "LIGAR FARM"
        btn.BackgroundColor3 = Color3.fromRGB(185, 45, 55)
        LimparESP()

        if Config.FaceClick then
            statusLbl.Text = "Status: Farm off - CLICK LIVRE segue ligado"
            task.spawn(function()
                task.wait(0.3)
                AplicarHitboxGrande()
            end)
        else
            RestaurarHitbox()
            statusLbl.Text = "Status: Parado (config salva)"
        end
    end

    SalvarConfiguracaoDelta()
end)

btnFaceClick.MouseButton1Click:Connect(function()
    Config.FaceClick = not Config.FaceClick
    btnFaceClick.BackgroundColor3 = Config.FaceClick and Color3.fromRGB(225, 130, 35) or Color3.fromRGB(45, 48, 58)
    btnFaceClick.Text = Config.FaceClick and "CLICK LIVRE: ON" or "CLICK LIVRE: OFF"

    cacheHoraAlvos = 0

    if Config.FaceClick then
        DefinirRadius(SIM_RADIUS)
        AplicarHitboxGrande()
        statusLbl.Text = "Status: CLICK LIVRE ligado"
    else
        alvoMouseCFrame = nil
        alvoMousePart = nil
        if not getgenv().AutoNatalAtivo then
            RestaurarHitbox()
        end
        statusLbl.Text = "Status: CLICK LIVRE desligado"
    end

    SalvarConfiguracaoDelta()
end)

btnLeve.MouseButton1Click:Connect(function()
    Config.ModoLeve = not Config.ModoLeve
    btnLeve.BackgroundColor3 = Config.ModoLeve and Color3.fromRGB(120, 80, 190) or Color3.fromRGB(45, 48, 58)
    btnLeve.Text = Config.ModoLeve and "MODO LEVE: ON" or "MODO LEVE: OFF"
    cacheHoraAlvos = 0
    if Config.ModoLeve then
        LimparESP()
    end
    SalvarConfiguracaoDelta()
end)

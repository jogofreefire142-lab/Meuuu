-- Auto Natal 2026 Ultimate v9.2 (quebra restaurada + rastreio rápido de fruta)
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

local lp = Players.LocalPlayer or Players.PlayerAdded:Wait()
local mouse = lp:GetMouse()

-- =========================================================
-- CONFIG
-- =========================================================
local PASTA_DELTA = "AutoNatal2026_Config"
local ARQUIVO_CONFIG = PASTA_DELTA .. "/config.json"

local ConfigPadrao = {
    AutoNatalAtivo = false,
    ArmaNatal = "Melee",
    SkillsInteligentes = true,
    OtimizarJogo = true,
    ProtecaoSaude = true,
    ESPFrutas = false,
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
        if writefile then
            writefile(ARQUIVO_CONFIG, HttpService:JSONEncode(Config))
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
                for k, v in pairs(ConfigPadrao) do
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

getgenv().AutoNatalAtivo = Config.AutoNatalAtivo
getgenv().ArmaNatal = Config.ArmaNatal

-- =========================================================
-- CALIBRAGEM
-- =========================================================
local VELOCIDADE_TWEEN = 215
local VOO_ACEL = 11.0
local VOO_CURVA = 11.0
local VOO_FREIO = 700
local VOO_CHEGADA = 2.5
local VOO_VEL_MIN = 22
local INCLINACAO_MAX = math.rad(38)

local ALTURA_EM_CIMA_PRESENTE = 2.0
local RAIO_SPAWN_CAIXA = 45
local RAIO_CAPTURA_CERTA = 22
local JANELA_CAPTURA = 8.0
local TEMPO_MAX_PRESENTE = 1.2
local RAIO_QUEBRA = 16
local HITS_QUEBRA = 14
local HITS_ABATE = 6
local LIMITE_ESP_OTIMIZADO = 45
local SIM_RADIUS = 1000
local DIST_MAX_CLIQUE = 400

local LIMIAR_FUGA = 0.45
local LIMIAR_VOLTA = 0.85
local ALTURA_FUGA = 430
local DIST_FUGA = 340
local TEMPO_SEM_FRUTA = 8.0

local minimizado = false
local ultimoErroCompleto = ""
local reconectandoAgora = false
local horaInicioRejoin = 0

local presentesAbertosCache = setmetatable({}, {__mode = "k"})
local indiceCaixas = {}
local npcsDaMinhaCaixa = setmetatable({}, {__mode = "k"})
local cacheDisparadores = setmetatable({}, {__mode = "k"})
local refCaptura = nil
local horaCaptura = 0
local capturaAtiva = false
local espMap = {}
local espFrutas = {}
local ultimaVarredura = 0

local cframeFlutuarTrava = nil
local alvoMouseCFrame = nil
local alvoMousePart = nil
local boxAlvoAtual = nil
local partAlvoAtual = nil
local tamanhoHrpOriginal = nil
local cframeGrupoTravado = nil
local tempoCaixa = 0
local estado = "PROCURA"

local pontoFuga = nil
local pontoRetomada = nil
local frutaAlvo = nil
local horaSemFruta = 0

local vooDestino = nil
local vooOlhar = nil
local vooDirecao = Vector3.zero
local vooDirecaoAnt = Vector3.new(0, 0, -1)
local vooVel = 0
local vooRoll = 0

local horaUltimoHaki = 0
local RegAttack = nil
local RegHit = nil
local SessaoID = nil

local function CommF()
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    return remotes and remotes:FindFirstChild("CommF_")
end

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

local function ObterSessaoID()
    if SessaoID then return SessaoID end
    pcall(function()
        if not getrenv then return end
        local sendHits = getrenv()._G and getrenv()._G.SendHitsToServer
        if not sendHits then return end
        local thread = nil
        if getupvalues then
            local up = getupvalues(sendHits)
            thread = up and up[1]
        end
        if not thread and debug and debug.getupvalue then
            local _, v = debug.getupvalue(sendHits, 1)
            thread = v
        end
        if not thread then return end
        SessaoID = tostring(lp.UserId):sub(2, 4) .. tostring(thread):sub(11, 15)
    end)
    return SessaoID
end

local function DefinirRadius(v)
    pcall(function()
        if sethiddenproperty then
            sethiddenproperty(lp, "SimulationRadius", v)
        end
    end)
end

-- =========================================================
-- MOUSE VIRTUAL
-- =========================================================
local guiMouse = Instance.new("ScreenGui")
guiMouse.Name = "AutoNatalMouses"
guiMouse.ResetOnSpawn = false
guiMouse.IgnoreGuiInset = true
guiMouse.DisplayOrder = 5000
guiMouse.Parent = gethui and gethui() or lp:WaitForChild("PlayerGui")

local miniMouse = Instance.new("Frame")
miniMouse.Size = UDim2.new(0, 16, 0, 16)
miniMouse.Position = UDim2.new(0, -50, 0, -50)
miniMouse.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
miniMouse.BorderSizePixel = 0
miniMouse.Active = false
miniMouse.Visible = false
miniMouse.ZIndex = 5001
miniMouse.Parent = guiMouse

local cMouse = Instance.new("UICorner")
cMouse.CornerRadius = UDim.new(1, 0)
cMouse.Parent = miniMouse

local sMouse = Instance.new("UIStroke")
sMouse.Color = Color3.fromRGB(15, 15, 20)
sMouse.Thickness = 2
sMouse.Parent = miniMouse

local function MoverMouse(x, y)
    miniMouse.Visible = true
    TweenService:Create(miniMouse, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position = UDim2.new(0, math.floor(x) - 8, 0, math.floor(y) - 8)
    }):Play()
end

local function EsconderMouses()
    miniMouse.Visible = false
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
        while true do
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
        if reconectandoAgora and (os.clock() - horaInicioRejoin) > 25 then
            reconectandoAgora = false
        end
        local po = CoreGui:FindFirstChild("RobloxPromptGui") and CoreGui.RobloxPromptGui:FindFirstChild("promptOverlay")
        if po and po:FindFirstChild("ErrorPrompt") then
            ExecutarRejoinAutomatico()
        end
        if (tick() - ultimoPingServidor) > 18 then
            ExecutarRejoinAutomatico()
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
            if not checkcaller() and self == mouse and getgenv().AutoNatalAtivo and alvoMouseCFrame then
                if key == "Hit" then
                    return alvoMouseCFrame
                elseif key == "Target" and alvoMousePart then
                    return alvoMousePart
                end
            end
            return oldIndex(self, key)
        end)

        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
            local method = getnamecallmethod()
            local totalArgs = select("#", ...)
            if totalArgs > 0 and not checkcaller() and getgenv().AutoNatalAtivo and alvoMouseCFrame then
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
            for eff, e in pairs(luzGuardada.Efeitos) do
                if eff and eff.Parent then
                    eff.Enabled = e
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
    return 0.25
end

-- =========================================================
-- FRUTAS
-- =========================================================
local RARIDADE_COR = {
    Common = Color3.fromRGB(200, 200, 200),
    Uncommon = Color3.fromRGB(90, 220, 120),
    Rare = Color3.fromRGB(90, 160, 255),
    Legendary = Color3.fromRGB(205, 120, 255),
    Mythical = Color3.fromRGB(255, 85, 85),
    Desconhecida = Color3.fromRGB(180, 180, 180)
}

local FRUTAS = {
    Rocket = "Common", Spin = "Common", Chop = "Common", Spring = "Common",
    Bomb = "Common", Smoke = "Common", Spike = "Common", Flame = "Common",
    Falcon = "Uncommon", Ice = "Uncommon", Sand = "Uncommon", Dark = "Uncommon",
    Diamond = "Uncommon", Light = "Uncommon", Rubber = "Uncommon", Barrier = "Uncommon",
    Ghost = "Uncommon",
    Magma = "Rare", Door = "Rare", Quake = "Rare", Buddha = "Rare", Love = "Rare",
    Spider = "Rare", Sound = "Rare", Phoenix = "Rare",
    Rumble = "Legendary", Paw = "Legendary", Gravity = "Legendary", Dough = "Legendary",
    Shadow = "Legendary", Venom = "Legendary", Control = "Legendary", Portal = "Legendary",
    Dragon = "Mythical", Leopard = "Mythical", Kitsune = "Mythical", Mammoth = "Mythical",
    ["T-Rex"] = "Mythical", Gas = "Mythical", Yeti = "Mythical", Spirit = "Mythical"
}

local function NomeBaseFruta(nome)
    local n = string.gsub(nome, "%-Fruit", "")
    n = string.gsub(n, "Fruit", "")
    return (string.match(n, "^%s*(.-)%s*$"))
end

local function RaridadeDaFruta(base)
    for nome, rar in pairs(FRUTAS) do
        if string.lower(nome) == string.lower(base) then
            return rar
        end
    end
    return "Desconhecida"
end

local function EhFruta(obj)
    if not obj or not obj:IsA("Tool") then return false end
    if obj.Parent ~= Workspace then return false end
    return string.find(string.lower(obj.Name), "fruit") ~= nil
end

local function HandleDaFruta(obj)
    return obj and (obj:FindFirstChild("Handle") or obj.PrimaryPart)
end

local function ColetarFrutas()
    local lista = {}
    for _, obj in ipairs(Workspace:GetChildren()) do
        if EhFruta(obj) then
            local h = HandleDaFruta(obj)
            if h and h:IsA("BasePart") then
                lista[#lista + 1] = {obj = obj, handle = h}
            end
        end
    end
    return lista
end

local function FrutaMaisProxima()
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local melhor, menor = nil, math.huge
    for _, item in ipairs(ColetarFrutas()) do
        local d = (hrp.Position - item.handle.Position).Magnitude
        if d < menor then
            menor = d
            melhor = item.handle
        end
    end
    return melhor
end

local function IrParaFrutaMaisProxima()
    local alvo = FrutaMaisProxima()
    if not alvo then
        statusLbl.Text = "Status: Nenhuma fruta no mapa"
        return
    end
    frutaAlvo = alvo
    horaSemFruta = tick()
    estado = "FRUTA"
    PararVoo()
    statusLbl.Text = "Status: Indo até a fruta"
end

-- rastreio contínuo (retarget imediato)
task.spawn(function()
    while true do
        task.wait(0.1)
        if estado == "FRUTA" then
            local alvo = FrutaMaisProxima()
            if alvo then
                frutaAlvo = alvo
                horaSemFruta = tick()
            end
        end
    end
end)

-- =========================================================
-- INTERFACE
-- =========================================================
local gui = Instance.new("ScreenGui")
gui.Name = "AutoNatalUltimateSave"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = gethui and gethui() or lp:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 250, 0, 300)
frame.Position = UDim2.new(0.04, 0, 0.14, 0)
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
titulo.Size = UDim2.new(0.66, 0, 0, 24)
titulo.Position = UDim2.new(0.05, 0, 0, 0)
titulo.BackgroundTransparency = 1
titulo.Text = "AUTO NATAL v9.2"
titulo.TextColor3 = Color3.fromRGB(120, 255, 160)
titulo.Font = Enum.Font.GothamBold
titulo.TextSize = 9
titulo.TextXAlignment = Enum.TextXAlignment.Left
titulo.Parent = frame

local btnOculto = Instance.new("TextButton")
btnOculto.Size = UDim2.new(0, 16, 0, 18)
btnOculto.Position = UDim2.new(1, -46, 0, 2)
btnOculto.BackgroundColor3 = Color3.fromRGB(30, 34, 44)
btnOculto.BackgroundTransparency = 0.35
btnOculto.TextColor3 = Color3.fromRGB(140, 255, 180)
btnOculto.Font = Enum.Font.GothamBold
btnOculto.TextSize = 10
btnOculto.Text = "?"
btnOculto.Parent = frame

local cOc = Instance.new("UICorner")
cOc.CornerRadius = UDim.new(0, 5)
cOc.Parent = btnOculto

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

btnMin.MouseButton1Click:Connect(function()
    minimizado = not minimizado
    frame.Size = minimizado and UDim2.new(0, 250, 0, 25) or UDim2.new(0, 250, 0, 300)
    btnMin.Text = minimizado and "+" or "-"
end)

local function criarBotao(y, texto, cor)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.90, 0, 0, 20)
    b.Position = UDim2.new(0.05, 0, 0, y)
    b.BackgroundColor3 = cor
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 9
    b.Text = texto
    b.Parent = frame
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = b
    return b
end

local btn = criarBotao(25, Config.AutoNatalAtivo and "DESLIGAR FARM" or "LIGAR FARM", Config.AutoNatalAtivo and Color3.fromRGB(35, 165, 85) or Color3.fromRGB(185, 45, 55))
btn.Size = UDim2.new(0.90, 0, 0, 30)
btn.TextSize = 12
local cBtn = Instance.new("UICorner")
cBtn.CornerRadius = UDim.new(0, 7)
cBtn.Parent = btn

local btnMelee = criarBotao(61, "Estilo Luta", Config.ArmaNatal == "Melee" and Color3.fromRGB(45, 130, 230) or Color3.fromRGB(35, 38, 48))
btnMelee.Size = UDim2.new(0.43, 0, 0, 25)
local btnSword = criarBotao(61, "Espada", Config.ArmaNatal == "Sword" and Color3.fromRGB(45, 130, 230) or Color3.fromRGB(35, 38, 48))
btnSword.Position = UDim2.new(0.52, 0, 0, 61)
btnSword.Size = UDim2.new(0.43, 0, 0, 25)

local btnSkills = criarBotao(91, Config.SkillsInteligentes and "Skills: ON" or "Skills: OFF", Config.SkillsInteligentes and Color3.fromRGB(40, 135, 95) or Color3.fromRGB(45, 48, 58))
btnSkills.Size = UDim2.new(0.90, 0, 0, 22)
local btnOtimizar = criarBotao(118, Config.OtimizarJogo and "Otimizar: ON" or "Otimizar: OFF", Config.OtimizarJogo and Color3.fromRGB(55, 115, 195) or Color3.fromRGB(45, 48, 58))
btnOtimizar.Size = UDim2.new(0.90, 0, 0, 22)

local btnProtecao = criarBotao(146, Config.ProtecaoSaude and "Proteção de vida: ON" or "Proteção de vida: OFF", Config.ProtecaoSaude and Color3.fromRGB(35, 150, 120) or Color3.fromRGB(45, 48, 58))
local btnFrutas = criarBotao(170, Config.ESPFrutas and "Fruta ESP: ON" or "Fruta ESP: OFF", Config.ESPFrutas and Color3.fromRGB(150, 90, 200) or Color3.fromRGB(45, 48, 58))
local btnIrFruta = criarBotao(194, "IR ATÉ A FRUTA", Color3.fromRGB(60, 100, 60))

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(0.92, 0, 0, 18)
statusLbl.Position = UDim2.new(0.04, 0, 0, 218)
statusLbl.BackgroundTransparency = 1
statusLbl.TextColor3 = Color3.fromRGB(130, 235, 255)
statusLbl.Font = Enum.Font.GothamSemibold
statusLbl.TextSize = 10
statusLbl.Text = "Status: Parado"
statusLbl.Parent = frame

local diagLbl = Instance.new("TextLabel")
diagLbl.Size = UDim2.new(0.92, 0, 0, 16)
diagLbl.Position = UDim2.new(0.04, 0, 0, 238)
diagLbl.BackgroundTransparency = 1
diagLbl.TextColor3 = Color3.fromRGB(255, 190, 110)
diagLbl.Font = Enum.Font.Gotham
diagLbl.TextSize = 9
diagLbl.Text = "Arma: -- | Alvos: --"
diagLbl.Parent = frame

local contLbl = Instance.new("TextLabel")
contLbl.Size = UDim2.new(0.92, 0, 0, 16)
contLbl.Position = UDim2.new(0.04, 0, 0, 256)
contLbl.BackgroundTransparency = 1
contLbl.TextColor3 = Color3.fromRGB(190, 195, 210)
contLbl.Font = Enum.Font.Gotham
contLbl.TextSize = 9
contLbl.Text = ""
contLbl.Parent = frame

local infoLbl = Instance.new("TextLabel")
infoLbl.Size = UDim2.new(0.92, 0, 0, 26)
infoLbl.Position = UDim2.new(0.04, 0, 0, 274)
infoLbl.BackgroundTransparency = 1
infoLbl.TextColor3 = Color3.fromRGB(135, 145, 165)
infoLbl.Font = Enum.Font.Gotham
infoLbl.TextSize = 7
infoLbl.TextWrapped = true
infoLbl.Text = ("click:%s touch:%s hits:%d fuga:%d%%"):format(
    type(fireclickdetector) == "function" and "ok" or "nao",
    type(firetouchinterest) == "function" and "ok" or "nao",
    HITS_ABATE,
    math.floor(LIMIAR_FUGA * 100)
)
infoLbl.Parent = frame

local function atualizarContadorUI()
    contLbl.Text = "Presentes: " .. Config.PresentesNoServerAtual .. " | Total: " .. Config.TotalPresentesGeral .. " | NPCs: " .. Config.TotalNPCsGeral
end
atualizarContadorUI()

-- =========================================================
-- RELATÓRIO
-- =========================================================
local historicoErros = {}

local function RegistrarErro(origem, err)
    local tb = "sem traceback"
    pcall(function()
        if debug and debug.traceback then
            tb = debug.traceback(tostring(err), 2)
        end
    end)
    table.insert(historicoErros, 1, {
        hora = os.date("%H:%M:%S"),
        origem = tostring(origem),
        msg = tostring(err),
        tb = tb
    })
    while #historicoErros > 10 do
        table.remove(historicoErros)
    end
end

local function Contar(t)
    local n = 0
    for _ in pairs(t) do n = n + 1 end
    return n
end

local function GerarRelatorio()
    local l = {}
    local function add(s) table.insert(l, s) end
    add("=== RELATORIO NATAL v9.2 ===")
    add("hora: " .. os.date("%Y-%m-%d %H:%M:%S"))
    add("jogador: " .. lp.Name .. " (" .. tostring(lp.UserId) .. ")")
    add("")
    add("-- AMBIENTE --")
    add("fireclickdetector: " .. tostring(type(fireclickdetector) == "function"))
    add("firetouchinterest: " .. tostring(type(firetouchinterest) == "function"))
    add("fireproximityprompt: " .. tostring(type(fireproximityprompt) == "function"))
    add("sethiddenproperty: " .. tostring(type(sethiddenproperty) == "function"))
    add("getupvalues: " .. tostring(type(getupvalues) == "function"))
    add("")
    add("-- ESTADO --")
    add("auto: " .. tostring(getgenv().AutoNatalAtivo))
    add("estado: " .. tostring(estado))
    add("protecao: " .. tostring(Config.ProtecaoSaude))
    add("esp frutas: " .. tostring(Config.ESPFrutas))
    add("caixas: " .. Contar(indiceCaixas))
    add("mobs: " .. Contar(npcsDaMinhaCaixa))
    add("frutas no mapa: " .. #ColetarFrutas())
    add("sessao: " .. tostring(ObterSessaoID()))
    add("RegisterAttack: " .. tostring(RegAttack ~= nil))
    add("RegisterHit: " .. tostring(RegHit ~= nil))

    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    add("char: " .. tostring(char ~= nil) .. " hrp: " .. tostring(hrp ~= nil))
    add("vida: " .. tostring(hum and hum.Health) .. "/" .. tostring(hum and hum.MaxHealth))
    add("voando: " .. tostring(vooDestino ~= nil))
    add("ponto fuga: " .. tostring(pontoFuga and "definido" or "nada"))
    add("fruta alvo: " .. tostring(frutaAlvo and frutaAlvo.Name))

    if boxAlvoAtual then
        add("caixa alvo: " .. boxAlvoAtual.Name .. " parent=" .. tostring(boxAlvoAtual.Parent ~= nil))
        add("parte alvo: " .. tostring(partAlvoAtual ~= nil) .. " parent=" .. tostring(partAlvoAtual and partAlvoAtual.Parent ~= nil))
        if hrp and partAlvoAtual then
            add("dist caixa: " .. math.floor((hrp.Position - partAlvoAtual.Position).Magnitude))
        end
        add("disparadores: " .. tostring(partAlvoAtual and #(cacheDisparadores[boxAlvoAtual] or {})))
    else
        add("caixa alvo: nenhuma")
    end
    add("tempo no alvo: " .. string.format("%.2f", tempoCaixa > 0 and (tick() - tempoCaixa) or 0))
    add("")
    add("-- ERROS RECENTES --")
    if #historicoErros == 0 then
        add("(nenhum)")
    else
        for i, e in ipairs(historicoErros) do
            add(("#%d [%s] %s: %s"):format(i, e.hora, e.origem, e.msg))
            add(e.tb)
            add("")
        end
    end
    return table.concat(l, "\n")
end

local alertaFrame = Instance.new("Frame")
alertaFrame.Size = UDim2.new(0, 330, 0, 260)
alertaFrame.Position = UDim2.new(0.5, -165, 0.03, 0)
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
tituloAlerta.Size = UDim2.new(1, 0, 0, 24)
tituloAlerta.BackgroundTransparency = 1
tituloAlerta.Text = "RELATORIO"
tituloAlerta.TextColor3 = Color3.fromRGB(255, 110, 110)
tituloAlerta.Font = Enum.Font.GothamBold
tituloAlerta.TextSize = 11
tituloAlerta.ZIndex = 21
tituloAlerta.Parent = alertaFrame

local boxErro = Instance.new("TextBox")
boxErro.Size = UDim2.new(0.94, 0, 0, 186)
boxErro.Position = UDim2.new(0.03, 0, 0, 26)
boxErro.BackgroundColor3 = Color3.fromRGB(20, 10, 12)
boxErro.TextColor3 = Color3.fromRGB(255, 220, 220)
boxErro.Font = Enum.Font.Code
boxErro.TextSize = 9
boxErro.TextWrapped = true
boxErro.MultiLine = true
boxErro.ClearTextOnFocus = false
boxErro.TextXAlignment = Enum.TextXAlignment.Left
boxErro.TextYAlignment = Enum.TextYAlignment.Top
boxErro.Text = ""
boxErro.ZIndex = 21
boxErro.Parent = alertaFrame

local btnCopiarErro = Instance.new("TextButton")
btnCopiarErro.Size = UDim2.new(0.60, 0, 0, 30)
btnCopiarErro.Position = UDim2.new(0.03, 0, 0, 220)
btnCopiarErro.BackgroundColor3 = Color3.fromRGB(220, 60, 60)
btnCopiarErro.TextColor3 = Color3.fromRGB(255, 255, 255)
btnCopiarErro.Font = Enum.Font.GothamBold
btnCopiarErro.TextSize = 11
btnCopiarErro.Text = "COPIAR TUDO"
btnCopiarErro.ZIndex = 21
btnCopiarErro.Parent = alertaFrame

local cCop = Instance.new("UICorner")
cCop.CornerRadius = UDim.new(0, 6)
cCop.Parent = btnCopiarErro

local btnFecharAlerta = Instance.new("TextButton")
btnFecharAlerta.Size = UDim2.new(0.30, 0, 0, 30)
btnFecharAlerta.Position = UDim2.new(0.67, 0, 0, 220)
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
    RegistrarErro(origem, msg)
    ultimoErroCompleto = "[" .. tostring(origem) .. "] " .. tostring(msg)
    stroke.Color = Color3.fromRGB(255, 65, 65)
    diagLbl.TextColor3 = Color3.fromRGB(255, 90, 90)
    diagLbl.Text = "ERRO! aperte ? para copiar"
    boxErro.Text = GerarRelatorio()
    alertaFrame.Visible = true
end

btnCopiarErro.MouseButton1Click:Connect(function()
    boxErro.Text = GerarRelatorio()
    local ok = false
    if setclipboard then
        ok = pcall(setclipboard, boxErro.Text)
    elseif toclipboard then
        ok = pcall(toclipboard, boxErro.Text)
    end
    btnCopiarErro.Text = ok and "COPIADO!" or "SELECIONE E COPIE"
    task.wait(1.2)
    btnCopiarErro.Text = "COPIAR TUDO"
end)

btnFecharAlerta.MouseButton1Click:Connect(function()
    alertaFrame.Visible = false
end)

btnOculto.MouseButton1Click:Connect(function()
    boxErro.Text = GerarRelatorio()
    alertaFrame.Visible = true
end)

-- =========================================================
-- OPÇÕES
-- =========================================================
btnSkills.MouseButton1Click:Connect(function()
    Config.SkillsInteligentes = not Config.SkillsInteligentes
    btnSkills.BackgroundColor3 = Config.SkillsInteligentes and Color3.fromRGB(40, 135, 95) or Color3.fromRGB(45, 48, 58)
    btnSkills.Text = Config.SkillsInteligentes and "Skills: ON" or "Skills: OFF"
    SalvarConfiguracaoDelta()
end)

btnOtimizar.MouseButton1Click:Connect(function()
    Config.OtimizarJogo = not Config.OtimizarJogo
    if Config.OtimizarJogo then
        AplicarOtimizacao()
        btnOtimizar.Text = "Otimizar: ON"
        btnOtimizar.BackgroundColor3 = Color3.fromRGB(55, 115, 195)
    else
        RemoverOtimizacao()
        btnOtimizar.Text = "Otimizar: OFF"
        btnOtimizar.BackgroundColor3 = Color3.fromRGB(45, 48, 58)
    end
    SalvarConfiguracaoDelta()
end)

btnProtecao.MouseButton1Click:Connect(function()
    Config.ProtecaoSaude = not Config.ProtecaoSaude
    btnProtecao.BackgroundColor3 = Config.ProtecaoSaude and Color3.fromRGB(35, 150, 120) or Color3.fromRGB(45, 48, 58)
    btnProtecao.Text = Config.ProtecaoSaude and "Proteção de vida: ON" or "Proteção de vida: OFF"
    if not Config.ProtecaoSaude and estado == "FUGA" then
        estado = "PROCURA"
        pontoFuga = nil
    end
    SalvarConfiguracaoDelta()
end)

btnFrutas.MouseButton1Click:Connect(function()
    Config.ESPFrutas = not Config.ESPFrutas
    btnFrutas.BackgroundColor3 = Config.ESPFrutas and Color3.fromRGB(150, 90, 200) or Color3.fromRGB(45, 48, 58)
    btnFrutas.Text = Config.ESPFrutas and "Fruta ESP: ON" or "Fruta ESP: OFF"
    if not Config.ESPFrutas then
        for _, bb in pairs(espFrutas) do
            if bb then pcall(function() bb:Destroy() end) end
        end
        espFrutas = {}
    end
    SalvarConfiguracaoDelta()
end)

btnIrFruta.MouseButton1Click:Connect(function()
    IrParaFrutaMaisProxima()
end)

btnMelee.MouseButton1Click:Connect(function()
    getgenv().ArmaNatal = "Melee"
    Config.ArmaNatal = "Melee"
    btnMelee.BackgroundColor3 = Color3.fromRGB(45, 130, 230)
    btnSword.BackgroundColor3 = Color3.fromRGB(35, 38, 48)
    SalvarConfiguracaoDelta()
end)

btnSword.MouseButton1Click:Connect(function()
    getgenv().ArmaNatal = "Sword"
    Config.ArmaNatal = "Sword"
    btnSword.BackgroundColor3 = Color3.fromRGB(45, 130, 230)
    btnMelee.BackgroundColor3 = Color3.fromRGB(35, 38, 48)
    SalvarConfiguracaoDelta()
end)

if Config.OtimizarJogo then
    AplicarOtimizacao()
end

-- =========================================================
-- ESTADO / HITBOX / PROTEÇÃO
-- =========================================================
local function PararVoo()
    vooDestino = nil
    vooOlhar = nil
    vooVel = 0
    vooRoll = 0
    vooDirecao = Vector3.zero
end

local function CFrameUpright(pos, dir)
    local plano = Vector3.new(dir.X, 0, dir.Z)
    if plano.Magnitude < 0.01 then
        plano = Vector3.new(0, 0, -1)
    end
    return CFrame.lookAt(pos, pos + plano.Unit, Vector3.yAxis)
end

local function BlindarPersonagem()
    local char = lp.Character
    if not char then return end
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("BasePart") then
            v.CanCollide = false
            pcall(function() v.Massless = true end)
        end
    end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hrp then
        if not tamanhoHrpOriginal then
            tamanhoHrpOriginal = hrp.Size
        end
        if hrp.Size ~= Vector3.new(30, 30, 30) then
            pcall(function() hrp.Size = Vector3.new(30, 30, 30) end)
        end
        hrp.CanCollide = false
    end
    DefinirRadius(SIM_RADIUS)
end

local function ResetarEstado()
    PararVoo()
    cframeFlutuarTrava = nil
    cframeGrupoTravado = nil
    alvoMouseCFrame = nil
    alvoMousePart = nil
    boxAlvoAtual = nil
    partAlvoAtual = nil
    tempoCaixa = 0
    estado = "PROCURA"
    capturaAtiva = false
    refCaptura = nil
    pontoFuga = nil
    frutaAlvo = nil
    npcsDaMinhaCaixa = setmetatable({}, {__mode = "k"})
    EsconderMouses()
end

lp.CharacterAdded:Connect(function(newChar)
    reconectandoAgora = false
    ResetarEstado()
    if getgenv().AutoNatalAtivo then
        statusLbl.Text = "Status: Renascendo..."
        local hum = newChar:WaitForChild("Humanoid", 8)
        if hum then
            BlindarPersonagem()
            task.wait(1.0)
            if getgenv().AutoNatalAtivo then
                statusLbl.Text = "Status: Retomando farm..."
                pontoRetomada = pontoRetomada or (boxAlvoAtual and boxAlvoAtual.Position)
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

lp.CharacterRemoving:Connect(function()
    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp then
        pontoRetomada = hrp.Position
    end
end)

-- =========================================================
-- ÍNDICE DE PRESENTES
-- =========================================================
local function ObterBasePartReal(obj)
    if not obj then return nil end
    if obj:IsA("BasePart") then return obj end
    if obj:IsA("Model") then
        if obj.PrimaryPart and obj.PrimaryPart:IsA("BasePart") then
            return obj.PrimaryPart
        end
        for _, desc in ipairs(obj:GetDescendants()) do
            if desc:IsA("BasePart") then return desc end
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
    local hp = box:GetAttribute("Health")
    if type(hp) == "number" and hp <= 0 then
        presentesAbertosCache[box] = true
        return false
    end
    local part = indiceCaixas[box] or ObterBasePartReal(box)
    if not part or not part.Parent then
        return false
    end
    return true
end

local function RemoverCaixa(box)
    if not box then return end
    indiceCaixas[box] = nil
    cacheDisparadores[box] = nil
    if espMap[box] then
        pcall(function() espMap[box]:Destroy() end)
        espMap[box] = nil
    end
end

local function RegistrarCaixa(box)
    if not box or not box.Parent then return end
    if indiceCaixas[box] or presentesAbertosCache[box] then return end
    if box.Name ~= "ChristmasGiftBox" then return end
    local p = ObterBasePartReal(box)
    if not p or not p.Parent then return end
    indiceCaixas[box] = p
end

local function ApagarPresenteAberto(box)
    if not box then return end
    presentesAbertosCache[box] = true
    RemoverCaixa(box)
end

local function VarrerPresentes(forcar)
    local agora = tick()
    if not forcar and (agora - ultimaVarredura) < 0.25 then return end
    ultimaVarredura = agora

    local pasta = Workspace:FindFirstChild("ChristmasGiftBoxes")
    if pasta then
        for _, obj in ipairs(pasta:GetChildren()) do
            RegistrarCaixa(obj)
        end
    else
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj.Name == "ChristmasGiftBox" then
                RegistrarCaixa(obj)
            end
        end
    end

    for box, part in pairs(indiceCaixas) do
        if not box.Parent or not part.Parent or not PresenteAindaFechado(box) then
            ApagarPresenteAberto(box)
        end
    end
end

task.spawn(function()
    while true do
        task.wait(0.2)
        for box, part in pairs(indiceCaixas) do
            if not box.Parent or not part.Parent or not PresenteAindaFechado(box) then
                ApagarPresenteAberto(box)
            end
        end
        for box in pairs(presentesAbertosCache) do
            if not box.Parent then
                presentesAbertosCache[box] = nil
            end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.25)
        VarrerPresentes(true)
    end
end)

pcall(function()
    local pasta = Workspace:FindFirstChild("ChristmasGiftBoxes")
    if pasta then
        pasta.ChildAdded:Connect(function(c)
            task.spawn(function() RegistrarCaixa(c) end)
        end)
        pasta.ChildRemoved:Connect(function(c)
            ApagarPresenteAberto(c)
        end)
    end
end)

pcall(function()
    Workspace.DescendantAdded:Connect(function(d)
        if d.Name == "ChristmasGiftBox" then
            task.spawn(function() RegistrarCaixa(d) end)
        end
    end)
end)

local function ColetarPresentesFechados()
    local lista = {}
    for box, part in pairs(indiceCaixas) do
        if not box.Parent or not part.Parent then
            ApagarPresenteAberto(box)
        elseif PresenteAindaFechado(box) then
            lista[#lista + 1] = box
        end
    end
    return lista
end

local function PegarPresenteMaisProximo(ref)
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil, nil end
    local referencia = ref or hrp.Position

    local lista = ColetarPresentesFechados()
    if #lista == 0 then
        VarrerPresentes(true)
        lista = ColetarPresentesFechados()
    end

    local melhor, melhorPart, menor = nil, nil, math.huge
    for _, box in ipairs(lista) do
        local part = indiceCaixas[box]
        if part and part.Parent then
            local d = (referencia - part.Position).Magnitude
            if d < menor then
                menor = d
                melhor = box
                melhorPart = part
            end
        end
    end
    return melhor, melhorPart
end

local function ObterDisparadores(box)
    local lista = cacheDisparadores[box]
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
        elseif d:IsA("TouchTransmitter") then
            lista[#lista + 1] = d
        end
    end
    cacheDisparadores[box] = lista
    return lista
end

-- =========================================================
-- NPCs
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
    if not capturaAtiva or (tick() - horaCaptura) > JANELA_CAPTURA then return end

    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    local nHrp = npc:FindFirstChild("HumanoidRootPart")
    if not nHrp then
        nHrp = npc:WaitForChild("HumanoidRootPart", 0.6)
    end
    if not nHrp then return end

    local hum = npc:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end

    local ref = refCaptura or (hrp and hrp.Position)
    if not ref then return end
    local dist = (nHrp.Position - ref).Magnitude
    if dist > RAIO_SPAWN_CAIXA then return end
    if dist > RAIO_CAPTURA_CERTA and Players:GetPlayerFromCharacter(npc) then return end

    npcsDaMinhaCaixa[npc] = true
    hum.Died:Connect(function()
        ApagarRegistroNPC(npc, true)
    end)
end

task.spawn(function()
    while true do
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
            while enemies.Parent do
                task.wait(1)
            end
            connAdd:Disconnect()
            connRem:Disconnect()
        else
            task.wait(2)
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.02)
        if getgenv().AutoNatalAtivo and capturaAtiva then
            local enemies = Workspace:FindFirstChild("Enemies")
            if enemies then
                for _, npc in ipairs(enemies:GetChildren()) do
                    if not npcsDaMinhaCaixa[npc] then
                        TentarCapturarSpawnDaCaixa(npc)
                    end
                end
            end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.1)
        for npc in pairs(npcsDaMinhaCaixa) do
            local hum = npc and npc.Parent and npc:FindFirstChildOfClass("Humanoid")
            local nHrp = npc and npc.Parent and npc:FindFirstChild("HumanoidRootPart")
            if not hum or hum.Health <= 0 or not nHrp then
                ApagarRegistroNPC(npc, hum ~= nil)
            end
        end
    end
end)

local function ObterApenasNPCsDaMinhaCaixa()
    local vivos = {}
    for npc in pairs(npcsDaMinhaCaixa) do
        local hum = npc and npc.Parent and npc:FindFirstChildOfClass("Humanoid")
        local nHrp = npc and npc.Parent and npc:FindFirstChild("HumanoidRootPart")
        if hum and hum.Health > 0 and nHrp then
            table.insert(vivos, npc)
        else
            ApagarRegistroNPC(npc, hum ~= nil)
        end
    end
    return vivos
end

-- =========================================================
-- HIT
-- =========================================================
local indiceRotacaoHit = 1

local function DispararHitEmTodos(vezes)
    vezes = vezes or 1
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
    pcall(function() regAttack:FireServer(0.5) end)
    for _ = 1, vezes do
        if sessao then
            pcall(function() regHit:FireServer(primeiroHrp, extras, nil, sessao) end)
        else
            pcall(function() regHit:FireServer(primeiroHrp, extras) end)
        end
    end
end

local function DispararHitsCaixa(part, vezes)
    vezes = vezes or 1
    local regAttack, regHit = ObterRemotes()
    local sessao = ObterSessaoID()
    if regAttack then
        pcall(function() regAttack:FireServer(0.5) end)
    end
    if regHit then
        for _ = 1, vezes do
            if sessao then
                pcall(function() regHit:FireServer(part, {}, nil, sessao) end)
            else
                pcall(function() regHit:FireServer(part, {}) end)
            end
        end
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

    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local alvo = hrp.Position + Vector3.new(0, -3, 0)

    cframeGrupoTravado = CFrame.new(alvo)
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
                if nHrp.Size ~= Vector3.new(32, 32, 32) then
                    nHrp.Size = Vector3.new(32, 32, 32)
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
                bp.Position = alvo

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

-- =========================================================
-- VOO
-- =========================================================
local function VoarComTween(targetPos, olharPos)
    if not targetPos then return end
    if not vooDestino then
        vooDirecao = Vector3.zero
        vooVel = 0
        vooRoll = 0
    end
    vooDestino = targetPos
    vooOlhar = olharPos
end

local function ProcessarVoo(hrp, dt)
    local delta = vooDestino - hrp.Position
    local dist = delta.Magnitude

    if dist <= VOO_CHEGADA then
        local olhar = vooOlhar or (hrp.Position + vooDirecaoAnt)
        local cf = CFrame.lookAt(vooDestino, olhar)
        hrp.CFrame = cf
        cframeFlutuarTrava = cf
        PararVoo()
        return
    end

    local dir = delta.Unit
    if vooDirecao.Magnitude < 0.05 then
        vooDirecao = dir
    else
        vooDirecao = vooDirecao:Lerp(dir, math.clamp(dt * VOO_CURVA, 0, 1)).Unit
    end

    local cruz = vooDirecaoAnt:Cross(dir)
    local rollAlvo = math.clamp(cruz.Y * 11, -0.35, 0.35)
    vooRoll = vooRoll + (rollAlvo - vooRoll) * math.clamp(dt * 6, 0, 1)
    vooDirecaoAnt = vooDirecao

    local velFreio = math.sqrt(math.max(2 * VOO_FREIO * dist, 0))
    local velAlvo = math.clamp(math.min(VELOCIDADE_TWEEN, velFreio), VOO_VEL_MIN, VELOCIDADE_TWEEN)

    vooVel = vooVel + (velAlvo - vooVel) * math.clamp(dt * VOO_ACEL, 0, 1)
    if vooVel > VELOCIDADE_TWEEN then vooVel = VELOCIDADE_TWEEN end

    local passo = math.min(vooVel * dt, dist)
    local novaPos = hrp.Position + vooDirecao * passo

    local up = (math.abs(vooDirecao.Y) > 0.99) and Vector3.new(0, 0, 1) or Vector3.yAxis
    local base = CFrame.lookAt(novaPos, novaPos + vooDirecao, up)
    local forca = math.clamp(vooVel / VELOCIDADE_TWEEN, 0, 1)

    hrp.CFrame = base * CFrame.Angles(-INCLINACAO_MAX * forca, 0, vooRoll)
    cframeFlutuarTrava = nil
end

RunService.Heartbeat:Connect(function(dt)
    local ok, err = pcall(function()
        local char = lp.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")

        if getgenv().AutoNatalAtivo and hrp and hum and hum.Health > 0 then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            hum.PlatformStand = true
            hrp.CanCollide = false

            if estado ~= "MATA" then
                if vooDestino then
                    ProcessarVoo(hrp, math.min(dt, 0.1))
                elseif cframeFlutuarTrava then
                    hrp.CFrame = cframeFlutuarTrava
                end
            end
        else
            cframeFlutuarTrava = nil
            PararVoo()
            if hum and hum.PlatformStand then
                hum.PlatformStand = false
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
        if not char then return end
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
-- QUEBRA (gatilho restaurado: roda sempre que farm está on e não está matando)
-- =========================================================
local function QuebrarCaixa(box, part, hrp)
    if not box or not part or not part.Parent then return end

    local posCima = part.Position + Vector3.new(0, ALTURA_EM_CIMA_PRESENTE, 0)
    hrp.CFrame = CFrame.lookAt(posCima, part.Position)
    alvoMouseCFrame = CFrame.lookAt(posCima, part.Position)
    alvoMousePart = part

    local char = lp.Character
    local tool = char and char:FindFirstChildOfClass("Tool")
    local remote = tool and tool:FindFirstChild("LeftClickRemote")
    local dir = (part.Position - posCima).Unit

    DispararHitsCaixa(part, HITS_QUEBRA)

    local lista = ObterDisparadores(box)
    for _ = 1, math.max(4, HITS_QUEBRA // 2) do
        for _, d in ipairs(lista) do
            if d.Parent then
                if d:IsA("ClickDetector") then
                    if fireclickdetector then pcall(fireclickdetector, d) end
                elseif d:IsA("ProximityPrompt") then
                    if fireproximityprompt and d.Enabled then pcall(fireproximityprompt, d) end
                elseif d:IsA("TouchTransmitter") and firetouchinterest then
                    pcall(function()
                        firetouchinterest(hrp, d.Parent, 0)
                        firetouchinterest(hrp, d.Parent, 1)
                    end)
                end
            end
        end
    end

    if remote and remote:IsA("RemoteEvent") then
        for _ = 1, 4 do
            pcall(function() remote:FireServer(dir, 1) end)
        end
    end
    if tool then
        pcall(function() tool:Activate() end)
    end
    if firetouchinterest then
        pcall(function()
            firetouchinterest(hrp, part, 0)
            firetouchinterest(hrp, part, 1)
        end)
    end
end

RunService.Heartbeat:Connect(function()
    if not getgenv().AutoNatalAtivo then return end
    if estado == "MATA" then return end
    local ok, err = pcall(function()
        local char = lp.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum or hum.Health <= 0 then return end
        if boxAlvoAtual and partAlvoAtual and partAlvoAtual.Parent and PresenteAindaFechado(boxAlvoAtual) then
            if (hrp.Position - partAlvoAtual.Position).Magnitude <= RAIO_QUEBRA then
                QuebrarCaixa(boxAlvoAtual, partAlvoAtual, hrp)
            end
        end
    end)
    if not ok then
        DisparaAlertaErro("QuebrarCaixa", err)
    end
end)

-- =========================================================
-- ABATE
-- =========================================================
RunService.Heartbeat:Connect(function()
    if not getgenv().AutoNatalAtivo then return end
    if estado ~= "MATA" then return end

    local ok, err = pcall(function()
        local char = lp.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum or hum.Health <= 0 then return end

        local lista = ObterApenasNPCsDaMinhaCaixa()
        if #lista == 0 then
            estado = "PROCURA"
            capturaAtiva = false
            return
        end

        PararVoo()
        local cf = CFrameUpright(hrp.Position, vooDirecaoAnt)
        hrp.CFrame = cf
        cframeFlutuarTrava = cf

        AplicarBringMobEStunReal(lista)
        AutoHakiEArma()

        local ref = lista[1]:FindFirstChild("HumanoidRootPart")
        if ref then
            alvoMouseCFrame = CFrame.lookAt(hrp.Position, ref.Position)
            alvoMousePart = ref
        end

        DispararHitEmTodos(HITS_ABATE)

        local tool = char:FindFirstChildOfClass("Tool")
        if tool then
            local remote = tool:FindFirstChild("LeftClickRemote")
            if remote and remote:IsA("RemoteEvent") and ref then
                local dir = (ref.Position - hrp.Position).Unit
                for _ = 1, HITS_ABATE do
                    pcall(function() remote:FireServer(dir, 1) end)
                end
            end
            pcall(function() tool:Activate() end)
        end

        statusLbl.Text = "Status: Batendo em " .. #lista .. " NPC(s)"
    end)
    if not ok then
        DisparaAlertaErro("Abate", err)
    end
end)

-- =========================================================
-- SKILLS
-- =========================================================
local function AcionarSkillCompleta(letra, keyCode, posAlvo)
    local cam = Workspace.CurrentCamera
    local sp = cam and cam:WorldToViewportPoint(posAlvo)
    local mx = (sp and sp.X) or 400
    local my = (sp and sp.Y) or 300

    if sp then
        MoverMouse(mx, my)
    end
    pcall(function() VirtualInputManager:SendMouseMoveEvent(mx, my, game) end)
    pcall(function() VirtualInputManager:SendKeyEvent(true, keyCode, false, game) end)

    local pg = lp:FindFirstChild("PlayerGui")
    local sg = pg and pg:FindFirstChild("Main") and pg.Main:FindFirstChild("Skills")
    if sg and firesignal then
        for _, obj in ipairs(sg:GetDescendants()) do
            if obj:IsA("GuiButton") and obj.Visible then
                local n = string.upper(obj.Name)
                if n == letra or string.find(n, "^" .. letra) then
                    pcall(function() firesignal(obj.MouseButton1Down) end)
                end
            end
        end
    end

    task.wait(0.05)

    pcall(function()
        VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
        VirtualInputManager:SendMouseButtonEvent(mx, my, 0, true, game, 1)
        task.wait(0.02)
        VirtualInputManager:SendMouseButtonEvent(mx, my, 0, false, game, 1)
    end)
end

task.spawn(function()
    while true do
        if getgenv().AutoNatalAtivo and Config.SkillsInteligentes and estado == "MATA" then
            local ok, err = pcall(function()
                local char = lp.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local tool = char and char:FindFirstChildOfClass("Tool")
                local lista = ObterApenasNPCsDaMinhaCaixa()

                if #lista == 0 or not hrp or not hum or hum.Health <= 0 then return end
                if not tool or tool.ToolTip ~= getgenv().ArmaNatal then return end

                local ref = lista[1]:FindFirstChild("HumanoidRootPart")
                if not ref then return end
                local centro = cframeGrupoTravado or ref.CFrame

                for _, sk in ipairs({{letra = "Z", code = Enum.KeyCode.Z}, {letra = "X", code = Enum.KeyCode.X}, {letra = "C", code = Enum.KeyCode.C}}) do
                    if estado ~= "MATA" then break end
                    alvoMouseCFrame = centro
                    alvoMousePart = ref
                    AcionarSkillCompleta(sk.letra, sk.code, centro.Position)
                    DispararHitEmTodos(2)
                    task.wait(0.14)
                end
            end)
            if not ok then
                DisparaAlertaErro("Skills", err)
            end
            task.wait(0.1)
        else
            EsconderMouses()
            task.wait(0.1)
        end
    end
end)

-- =========================================================
-- ESP DE PRESENTE
-- =========================================================
local function AtualizarLocaisEEsp()
    local ok, err = pcall(function()
        local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")

        for obj in pairs(espMap) do
            if not PresenteAindaFechado(obj) then
                ApagarPresenteAberto(obj)
            end
        end

        local npcsVivos = ObterApenasNPCsDaMinhaCaixa()
        if not getgenv().AutoNatalAtivo then return end

        local lista = ColetarPresentesFechados()
        local itens = {}
        for _, box in ipairs(lista) do
            local part = indiceCaixas[box]
            if part and part.Parent then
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

        if not alertaFrame.Visible then
            diagLbl.Text = "Mapa: " .. #lista .. " Pres. | Alvos: " .. #npcsVivos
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
                espMap[box].Dist.Text = "[" .. math.floor((hrp.Position - part.Position).Magnitude) .. "m]"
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
        AtualizarLocaisEEsp()
    end
end)

-- =========================================================
-- ESP DE FRUTA
-- =========================================================
local function AtualizarESPFrutas()
    if not Config.ESPFrutas then return end
    local ok, err = pcall(function()
        local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        local vistos = {}

        for _, item in ipairs(ColetarFrutas()) do
            local obj, handle = item.obj, item.handle
            vistos[obj] = true
            local base = NomeBaseFruta(obj.Name)
            local rar = RaridadeDaFruta(base)
            local cor = RARIDADE_COR[rar] or RARIDADE_COR.Desconhecida

            if not espFrutas[obj] then
                local bb = Instance.new("BillboardGui")
                bb.Name = "FrutaESP"
                bb.Size = UDim2.new(0, 190, 0, 40)
                bb.StudsOffset = Vector3.new(0, 4, 0)
                bb.AlwaysOnTop = true
                bb.Parent = handle

                local nomeLbl = Instance.new("TextLabel")
                nomeLbl.Name = "Nome"
                nomeLbl.Size = UDim2.new(1, 0, 0.5, 0)
                nomeLbl.BackgroundTransparency = 1
                nomeLbl.TextColor3 = cor
                nomeLbl.TextStrokeTransparency = 0.2
                nomeLbl.Font = Enum.Font.GothamBold
                nomeLbl.TextSize = 13
                nomeLbl.Text = base .. " [" .. rar .. "]"
                nomeLbl.Parent = bb

                local distLbl = Instance.new("TextLabel")
                distLbl.Name = "Dist"
                distLbl.Size = UDim2.new(1, 0, 0.5, 0)
                distLbl.Position = UDim2.new(0, 0, 0.5, 0)
                distLbl.BackgroundTransparency = 1
                distLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
                distLbl.TextStrokeTransparency = 0.2
                distLbl.Font = Enum.Font.GothamBold
                distLbl.TextSize = 11
                distLbl.Text = "0m"
                distLbl.Parent = bb

                espFrutas[obj] = bb
            end

            local bb = espFrutas[obj]
            if bb then
                local nomeLbl = bb:FindFirstChild("Nome")
                local distLbl = bb:FindFirstChild("Dist")
                if nomeLbl then
                    nomeLbl.Text = base .. " [" .. rar .. "]"
                    nomeLbl.TextColor3 = cor
                end
                if distLbl and hrp then
                    distLbl.Text = math.floor((hrp.Position - handle.Position).Magnitude) .. "m"
                end
            end
        end

        for obj, bb in pairs(espFrutas) do
            if not vistos[obj] or not obj.Parent then
                if bb then pcall(function() bb:Destroy() end) end
                espFrutas[obj] = nil
                if frutaAlvo and not frutaAlvo.Parent then
                    frutaAlvo = nil
                end
            end
        end
    end)
    if not ok then
        DisparaAlertaErro("ESPFruta", err)
    end
end

task.spawn(function()
    while true do
        task.wait(0.12)
        if Config.ESPFrutas then
            AtualizarESPFrutas()
        end
    end
end)

-- =========================================================
-- REGISTRO DE QUEBRA
-- =========================================================
local function RegistrarQuebra(box, part)
    if part then
        refCaptura = part.Position
        pontoRetomada = part.Position
    else
        local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        refCaptura = hrp and hrp.Position
    end
    horaCaptura = tick()
    capturaAtiva = true

    ApagarPresenteAberto(box)
    boxAlvoAtual = nil
    partAlvoAtual = nil
    tempoCaixa = 0
    estado = "PROCURA"

    Config.PresentesNoServerAtual = Config.PresentesNoServerAtual + 1
    Config.TotalPresentesGeral = Config.TotalPresentesGeral + 1
    atualizarContadorUI()

    boxAlvoAtual, partAlvoAtual = PegarPresenteMaisProximo()
    AtualizarLocaisEEsp()
end

-- =========================================================
-- PROTEÇÃO DE VIDA
-- =========================================================
local function IniciarFuga(hrp, pct)
    estado = "FUGA"
    PararVoo()
    local ang = math.random() * math.pi * 2
    local desloc = Vector3.new(math.cos(ang) * DIST_FUGA, ALTURA_FUGA, math.sin(ang) * DIST_FUGA)
    pontoFuga = hrp.Position + desloc
    BlindarPersonagem()
    statusLbl.Text = string.format("Status: FUGA (vida %.0f%%)", pct * 100)
end

local function ManterFuga(hrp)
    if not pontoFuga then
        IniciarFuga(hrp, 0)
        return
    end
    local dist = (hrp.Position - pontoFuga).Magnitude
    if dist > 12 then
        VoarComTween(pontoFuga, nil)
    else
        if not vooDestino then
            cframeFlutuarTrava = hrp.CFrame
        end
        pontoFuga = hrp.Position
    end
    BlindarPersonagem()
end

local function FinalizarFuga()
    estado = "PROCURA"
    pontoFuga = nil
    boxAlvoAtual = nil
    partAlvoAtual = nil
    tempoCaixa = 0
    statusLbl.Text = "Status: Vida recuperada, voltando"
    boxAlvoAtual, partAlvoAtual = PegarPresenteMaisProximo(pontoRetomada)
end

-- =========================================================
-- LOOP PRINCIPAL
-- =========================================================
task.spawn(function()
    while true do
        task.wait(0.02)

        if getgenv().AutoNatalAtivo then
            local ok, err = pcall(function()
                local char = lp.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")

                if not hrp or not hum or hum.Health <= 0 then
                    estado = "PROCURA"
                    tempoCaixa = 0
                    return
                end

                AutoHakiEArma()

                local pct = (hum.MaxHealth > 0) and (hum.Health / hum.MaxHealth) or 1

                if Config.ProtecaoSaude then
                    if estado ~= "FUGA" and pct <= LIMIAR_FUGA then
                        IniciarFuga(hrp, pct)
                    end
                    if estado == "FUGA" then
                        if pct >= LIMIAR_VOLTA then
                            FinalizarFuga()
                        else
                            ManterFuga(hrp)
                            return
                        end
                    end
                end

                if estado == "FRUTA" then
                    if not frutaAlvo or not frutaAlvo.Parent then
                        if (tick() - horaSemFruta) >= TEMPO_SEM_FRUTA then
                            frutaAlvo = nil
                            estado = "PROCURA"
                            statusLbl.Text = "Status: Sem fruta no mapa"
                        else
                            statusLbl.Text = "Status: Procurando fruta..."
                        end
                        return
                    end
                    local posFruta = frutaAlvo.Position
                    VoarComTween(posFruta + Vector3.new(0, 2, 0), posFruta)
                    local d = (hrp.Position - posFruta).Magnitude
                    if d <= 5 then
                        hrp.CFrame = CFrame.lookAt(posFruta + Vector3.new(0, 2, 0), posFruta)
                        frutaAlvo = nil
                        estado = "PROCURA"
                        statusLbl.Text = "Status: Na fruta, pode guardar"
                    else
                        statusLbl.Text = "Status: Indo até fruta (" .. math.floor(d) .. "m)"
                    end
                    return
                end

                local listaNPCs = ObterApenasNPCsDaMinhaCaixa()
                if #listaNPCs > 0 then
                    if estado ~= "MATA" then
                        estado = "MATA"
                        PararVoo()
                    end
                    return
                end

                if estado == "MATA" then
                    estado = "PROCURA"
                end

                if boxAlvoAtual and not PresenteAindaFechado(boxAlvoAtual) then
                    RegistrarQuebra(boxAlvoAtual, partAlvoAtual)
                end

                if not boxAlvoAtual or not PresenteAindaFechado(boxAlvoAtual) then
                    boxAlvoAtual, partAlvoAtual = PegarPresenteMaisProximo(pontoRetomada)
                    pontoRetomada = nil
                    tempoCaixa = 0
                end

                if boxAlvoAtual and partAlvoAtual and partAlvoAtual.Parent then
                    local posFlutuar = partAlvoAtual.Position + Vector3.new(0, ALTURA_EM_CIMA_PRESENTE, 0)
                    VoarComTween(posFlutuar, partAlvoAtual.Position)

                    local dist = (hrp.Position - partAlvoAtual.Position).Magnitude
                    if dist <= RAIO_QUEBRA then
                        if tempoCaixa == 0 then
                            tempoCaixa = tick()
                        end
                        if (tick() - tempoCaixa) >= TEMPO_MAX_PRESENTE then
                            RegistrarQuebra(boxAlvoAtual, partAlvoAtual)
                            return
                        end
                        statusLbl.Text = "Status: Quebrando (" .. string.format("%.1f", tick() - tempoCaixa) .. "s)"
                    else
                        statusLbl.Text = "Status: Voando (" .. math.floor(dist) .. "m)"
                    end
                else
                    estado = "PROCURA"
                    if not vooDestino then
                        cframeFlutuarTrava = hrp.CFrame
                    end
                    statusLbl.Text = "Status: Nenhum presente fechado"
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
-- BOTÃO FARM
-- =========================================================
btn.MouseButton1Click:Connect(function()
    getgenv().AutoNatalAtivo = not getgenv().AutoNatalAtivo
    Config.AutoNatalAtivo = getgenv().AutoNatalAtivo
    SalvarConfiguracaoDelta()

    if getgenv().AutoNatalAtivo then
        ultimoErroCompleto = ""
        indiceRotacaoHit = 1
        SessaoID = nil
        ObterSessaoID()
        ResetarEstado()
        BlindarPersonagem()
        VarrerPresentes(true)
        stroke.Color = Color3.fromRGB(55, 65, 85)
        diagLbl.TextColor3 = Color3.fromRGB(255, 190, 110)
        btn.Text = "DESLIGAR FARM"
        btn.BackgroundColor3 = Color3.fromRGB(35, 165, 85)
        statusLbl.Text = "Status: Iniciando..."
        AtualizarLocaisEEsp()
    else
        ResetarEstado()
        btn.Text = "LIGAR FARM"
        btn.BackgroundColor3 = Color3.fromRGB(185, 45, 55)
        statusLbl.Text = "Status: Parado"
        for _, bb in pairs(espMap) do
            if bb then bb:Destroy() end
        end
        espMap = {}
    end
end)

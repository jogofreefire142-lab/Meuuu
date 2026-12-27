-- Auto Natal 2026 Ultimate v6 (quebra por hit na caixa + captura só do mob do presente)
repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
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
-- COMPAT
-- =========================================================
local TEM_FIRECLICK = (type(fireclickdetector) == "function") or (type(fireclickdetectorwithargs) == "function")
local TEM_FIRETOUCH = (type(firetouchinterest) == "function")
local TEM_FIREPROMPT = (type(fireproximityprompt) == "function")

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

local function FireClick(d)
    if type(fireclickdetector) == "function" then
        if pcall(fireclickdetector, d, 1) then return true end
    end
    if type(fireclickdetectorwithargs) == "function" then
        if pcall(fireclickdetectorwithargs, d, 1) then return true end
    end
    return false
end

local function FirePrompt(p)
    if TEM_FIREPROMPT then
        if pcall(fireproximityprompt, p) then return true end
    end
    return pcall(function()
        p:InputHoldBegin()
        task.wait(0.02)
        p:InputHoldEnd()
    end)
end

local function FireTouch(part, hrp)
    if not TEM_FIRETOUCH or not part then return false end
    pcall(firetouchinterest, hrp, part, 0)
    pcall(firetouchinterest, hrp, part, 1)
    return true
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

getgenv().AutoNatalGeracao = (getgenv().AutoNatalGeracao or 0) + 1
local MINHA_GERACAO = getgenv().AutoNatalGeracao
local function Vivo() return getgenv().AutoNatalGeracao == MINHA_GERACAO end

if getgenv().AutoNatalInstancia then
    local velho = PASTA_GUI:FindFirstChild("AutoNatalUltimateSave")
    if velho then pcall(function() velho:Destroy() end) end
end
getgenv().AutoNatalInstancia = true

-- =========================================================
-- NOMES DO MOB DO PRESENTE (edite aqui se precisar)
-- =========================================================
local PADROES_NPC = {
    "gift", "present", "presente", "elf", "elfo", "snow", "neve",
    "grinch", "reindeer", "rena", "candy", "doce", "nutcracker",
    "santa", "krampus", "frost", "natal", "xmas", "noel"
}

local function EhMobDoPresente(npc)
    if not npc then return false end
    local n = string.lower(npc.Name)
    for _, p in ipairs(PADROES_NPC) do
        if string.find(n, p, 1, true) then return true end
    end
    return false
end

-- =========================================================
-- CONFIG
-- =========================================================
local PASTA_DELTA = "AutoNatal2026_Config"
local ARQUIVO_CONFIG = PASTA_DELTA .. "/config.json"

local VELOCIDADES_TWEEN = {150, 200, 260, 330}
local VELOCIDADE_PADRAO = 200

local MODOS_CLICK = {
    LENTO  = {hits = 1, quebra = 4,  nome = "LENTO"},
    NORMAL = {hits = 2, quebra = 8,  nome = "NORMAL"},
    RAPIDO = {hits = 3, quebra = 14, nome = "RÁPIDO"},
    MAXIMO = {hits = 5, quebra = 22, nome = "MÁXIMO"}
}
local ORDEM_CLICK = {"LENTO", "NORMAL", "RAPIDO", "MAXIMO"}
local TEMPO_QUEBRA_MODO = {LENTO = 2.4, NORMAL = 1.8, RAPIDO = 1.3, MAXIMO = 1.0}

local CAMPOS_SALVAR = {"ArmaNatal", "SkillModo", "OtimizarJogo", "ModoLeve", "FaceClick", "ModoClick", "FaceClickRaio", "VelocidadeTween", "QuebraRapida"}

local ConfigPadrao = {
    AutoNatalAtivo = false,
    ArmaNatal = "Melee",
    SkillModo = "NORMAL",
    OtimizarJogo = true,
    ModoLeve = false,
    FaceClick = true,
    ModoClick = "MAXIMO",
    FaceClickRaio = 400,
    VelocidadeTween = VELOCIDADE_PADRAO,
    QuebraRapida = true,
    PresentesNoServerAtual = 0,
    TotalPresentesGeral = 0,
    TotalNPCsGeral = 0
}

local Config = {}
for k, v in pairs(ConfigPadrao) do Config[k] = v end

local function SalvarConfiguracaoDelta()
    pcall(function()
        if makefolder and isfolder and not isfolder(PASTA_DELTA) then makefolder(PASTA_DELTA) end
        local dados = {}
        for _, k in ipairs(CAMPOS_SALVAR) do dados[k] = Config[k] end
        if writefile then writefile(ARQUIVO_CONFIG, HttpService:JSONEncode(dados)) end
    end)
end

local function CarregarConfiguracaoDelta()
    pcall(function()
        if makefolder and isfolder and not isfolder(PASTA_DELTA) then makefolder(PASTA_DELTA) end
        if isfile and readfile and isfile(ARQUIVO_CONFIG) then
            local dados = HttpService:JSONDecode(readfile(ARQUIVO_CONFIG))
            if type(dados) == "table" then
                for _, k in ipairs(CAMPOS_SALVAR) do
                    if dados[k] ~= nil then Config[k] = dados[k] end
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
if not MODOS_CLICK[Config.ModoClick or ""] then Config.ModoClick = "MAXIMO" end
if not Config.FaceClickRaio or Config.FaceClickRaio < 1 then Config.FaceClickRaio = 400 end
if Config.QuebraRapida == nil then Config.QuebraRapida = true end

getgenv().AutoNatalAtivo = false
getgenv().ArmaNatal = Config.ArmaNatal
getgenv().ModoViagem = false

-- =========================================================
-- CONSTANTES
-- =========================================================
local ALTURA_EM_CIMA_PRESENTE = 1.2
local RAIO_QUEBRA = 16
local RAIO_CAPTURA_MOB = 34
local RAIO_CAPTURA_CERTA = 20
local JANELA_CAPTURA = 6.0
local SIM_RADIUS = 1000
local DIST_MAX_CLIQUE = 400
local TAMANHO_HITBOX = Vector3.new(30, 30, 30)

local VOO_CHEGADA = 2.5
local VOO_ACEL = 12.0
local VOO_CURVA = 10.0
local VOO_FREIO = 620
local VOO_VEL_MIN = 25
local INCLINACAO_MAX = math.rad(40)

local minimizado = false
local ultimoErroCompleto = ""
local reconectandoAgora = false
local horaInicioRejoin = 0

local presentesAbertosCache = setmetatable({}, {__mode = "k"})
local indiceCaixas = {}
local cacheDisparadores = setmetatable({}, {__mode = "k"})
local mobsDoPresente = setmetatable({}, {__mode = "k"})
local refCaptura = nil
local horaCaptura = 0
local capturaAtiva = false
local nomeUltimoMob = "--"
local espMap = {}

local cframeFlutuarTrava = nil
local alvoMouseCFrame = nil
local alvoMousePart = nil
local boxAlvoAtual = nil
local partAlvoAtual = nil
local tamanhoHrpOriginal = nil
local cframeGrupoTravado = nil

local vooDestino = nil
local vooOlhar = nil
local vooDirecao = Vector3.zero
local vooDirecaoAnt = Vector3.new(0, 0, -1)
local vooVel = 0
local vooRoll = 0
local vooBob = 0

local horaUltimoHaki = 0
local estado = "FARM"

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
-- SESSÃO
-- =========================================================
local SessaoID = nil

local function ObterSessaoID()
    if SessaoID then return SessaoID end
    pcall(function()
        if not getrenv then return end
        local env = getrenv()
        local sendHits = env._G and env._G.SendHitsToServer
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

task.spawn(function()
    while Vivo() do
        task.wait(10)
        if SessaoID == nil then ObterSessaoID() end
    end
end)

-- =========================================================
-- ANTI-AFK / REJOIN / ANTI-BAN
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
            pcall(function() TeleportService:Teleport(game.PlaceId, lp) end)
            task.wait(4)
        end
    end)
end

pcall(function()
    GuiService.ErrorMessageChanged:Connect(function(msg)
        if not Vivo() then return end
        if msg and msg ~= "" then ExecutarRejoinAutomatico() end
    end)
end)

task.spawn(function()
    local ultimoPing = tick()
    RunService.Stepped:Connect(function() ultimoPing = tick() end)
    while task.wait(2) do
        if not Vivo() then return end
        if reconectandoAgora and (os.clock() - horaInicioRejoin) > 25 then reconectandoAgora = false end
        local po = CoreGui:FindFirstChild("RobloxPromptGui") and CoreGui.RobloxPromptGui:FindFirstChild("promptOverlay")
        if po and po:FindFirstChild("ErrorPrompt") then ExecutarRejoinAutomatico() end
        if (tick() - ultimoPing) > 18 then ExecutarRejoinAutomatico() end
    end
end)

task.spawn(function()
    while task.wait(5) do
        if not Vivo() then return end
        if getgenv().AutoNatalAtivo or getgenv().ModoViagem or Config.FaceClick then
            DefinirRadius(SIM_RADIUS)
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
                if key == "Hit" then return alvoMouseCFrame end
                if key == "Target" then
                    if alvoMousePart and alvoMousePart.Parent then return alvoMousePart end
                    return nil
                end
            end
            return oldIndex(self, key)
        end)

        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
            local method = getnamecallmethod()
            local n = select("#", ...)
            if n > 0 and not checkcaller() and alvoMouseCFrame and self ~= CommRemote then
                local p = ...
                local t = typeof(p)
                if (method == "InvokeServer" or method == "FireServer") and (t == "Vector3" or t == "CFrame") then
                    local args = table.pack(...)
                    args[1] = (t == "Vector3") and alvoMouseCFrame.Position or alvoMouseCFrame
                    return oldNamecall(self, table.unpack(args, 1, n))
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
    if not t then t = {} guardado[inst] = t end
    if t[prop] == nil then t[prop] = {valor = valor} end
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
        elseif v:IsA("Light") or v:IsA("Highlight") then
            Guardar(v, "Enabled", v.Enabled)
            v.Enabled = false
        end
    end)
end

local function RestaurarTudo()
    for inst, props in pairs(guardado) do
        if inst then
            for prop, d in pairs(props) do
                pcall(function() inst[prop] = d.valor end)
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
            Efeitos = {}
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
    end)
    for _, obj in ipairs(Workspace:GetDescendants()) do OtimizarObjeto(obj) end
    if conexaoOtimizacao then conexaoOtimizacao:Disconnect() end
    conexaoOtimizacao = Workspace.DescendantAdded:Connect(OtimizarObjeto)
end

local function RemoverOtimizacao()
    if not otimizacaoAtiva then return end
    otimizacaoAtiva = false
    if conexaoOtimizacao then conexaoOtimizacao:Disconnect() conexaoOtimizacao = nil end
    RestaurarTudo()
    pcall(function()
        if luzGuardada then
            settings().Rendering.QualityLevel = luzGuardada.Qualidade
            Lighting.GlobalShadows = luzGuardada.Sombras
            Lighting.FogEnd = luzGuardada.FogEnd
            Lighting.Brightness = luzGuardada.Brilho
            for eff, e in pairs(luzGuardada.Efeitos) do
                if eff and eff.Parent then eff.Enabled = e end
            end
        end
    end)
    luzGuardada = nil
end

-- =========================================================
-- GUI
-- =========================================================
local gui = Instance.new("ScreenGui")
gui.Name = "AutoNatalUltimateSave"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = PASTA_GUI

local LARGURA = 240
local ALTURA_BASE = 336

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
titulo.Text = "NATAL 2026 — v6"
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

local arrastando, offsetArraste = false, nil

titulo.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        arrastando = true
        offsetArraste = i.Position - frame.AbsolutePosition
    end
end)
UserInputService.InputChanged:Connect(function(i)
    if arrastando and offsetArraste and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        frame.Position = UDim2.new(0, i.Position.X - offsetArraste.X, 0, i.Position.Y - offsetArraste.Y)
    end
end)
UserInputService.InputEnded:Connect(function()
    arrastando = false
    offsetArraste = nil
end)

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
btnMelee.TextColor3 = Color3.fromRGB(255, 255, 255)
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
btnSword.TextColor3 = Color3.fromRGB(255, 255, 255)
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
    OFF = {delay = 0, cooldown = 0},
    LENTO = {delay = 1.10, cooldown = 7},
    NORMAL = {delay = 0.45, cooldown = 3},
    RAPIDO = {delay = 0.20, cooldown = 1.4}
}
local ORDEM_SKILL = {"LENTO", "NORMAL", "RAPIDO", "OFF"}

local function CorSkill(m)
    if m == "OFF" then return Color3.fromRGB(45, 48, 58) end
    if m == "LENTO" then return Color3.fromRGB(60, 110, 70) end
    if m == "RAPIDO" then return Color3.fromRGB(200, 90, 40) end
    return Color3.fromRGB(40, 135, 95)
end
btnSkills.BackgroundColor3 = CorSkill(Config.SkillModo or "NORMAL")

local btnOtimizar = Instance.new("TextButton")
btnOtimizar.Size = UDim2.new(0.90, 0, 0, 22)
btnOtimizar.Position = UDim2.new(0.05, 0, 0, 118)
btnOtimizar.BackgroundColor3 = Config.OtimizarJogo and Color3.fromRGB(55, 115, 195) or Color3.fromRGB(45, 48, 58)
btnOtimizar.TextColor3 = Color3.fromRGB(255, 255, 255)
btnOtimizar.Font = Enum.Font.GothamBold
btnOtimizar.TextSize = 9
btnOtimizar.Text = Config.OtimizarJogo and "Otimizar: ON" or "Otimizar: OFF"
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

local function CorModoClick(m)
    if m == "LENTO" then return Color3.fromRGB(60, 100, 70) end
    if m == "RAPIDO" then return Color3.fromRGB(200, 100, 40) end
    if m == "MAXIMO" then return Color3.fromRGB(215, 45, 45) end
    return Color3.fromRGB(70, 85, 120)
end

local ROTULOS = {LENTO = "LENTO", NORMAL = "NORMAL", RAPIDO = "RÁPIDO", MAXIMO = "MÁXIMO"}
local botoesModo = {}
local POS_MODO = {0.05, 0.285, 0.52, 0.755}

local function AtualizarModos()
    for k, b in pairs(botoesModo) do
        if k == Config.ModoClick then
            b.BackgroundColor3 = CorModoClick(k)
            b.TextColor3 = Color3.fromRGB(255, 255, 255)
        else
            b.BackgroundColor3 = Color3.fromRGB(38, 41, 50)
            b.TextColor3 = Color3.fromRGB(155, 160, 175)
        end
    end
end

for i, k in ipairs(ORDEM_CLICK) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.195, 0, 0, 18)
    b.Position = UDim2.new(POS_MODO[i], 0, 0, 172)
    b.BackgroundColor3 = Color3.fromRGB(38, 41, 50)
    b.TextColor3 = Color3.fromRGB(155, 160, 175)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 8
    b.Text = ROTULOS[k]
    b.Parent = frame
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = b
    botoesModo[k] = b
    b.MouseButton1Click:Connect(function()
        Config.ModoClick = k
        AtualizarModos()
        SalvarConfiguracaoDelta()
    end)
end
AtualizarModos()

local btnVelocidade = Instance.new("TextButton")
btnVelocidade.Size = UDim2.new(0.90, 0, 0, 18)
btnVelocidade.Position = UDim2.new(0.05, 0, 0, 194)
btnVelocidade.BackgroundColor3 = Color3.fromRGB(50, 70, 110)
btnVelocidade.TextColor3 = Color3.fromRGB(210, 230, 255)
btnVelocidade.Font = Enum.Font.GothamBold
btnVelocidade.TextSize = 9
btnVelocidade.Text = "VELOCIDADE DO VOO: " .. Config.VelocidadeTween
btnVelocidade.Parent = frame

local cVel = Instance.new("UICorner")
cVel.CornerRadius = UDim.new(0, 6)
cVel.Parent = btnVelocidade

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

local btnIrNatal = Instance.new("TextButton")
btnIrNatal.Size = UDim2.new(0.90, 0, 0, 18)
btnIrNatal.Position = UDim2.new(0.05, 0, 0, 238)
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
statusLbl.Position = UDim2.new(0.04, 0, 0, 262)
statusLbl.BackgroundTransparency = 1
statusLbl.TextColor3 = Color3.fromRGB(130, 235, 255)
statusLbl.Font = Enum.Font.GothamSemibold
statusLbl.TextSize = 9
statusLbl.Text = "Status: Parado"
statusLbl.Parent = frame

local diagLbl = Instance.new("TextLabel")
diagLbl.Size = UDim2.new(0.92, 0, 0, 14)
diagLbl.Position = UDim2.new(0.04, 0, 0, 280)
diagLbl.BackgroundTransparency = 1
diagLbl.TextColor3 = Color3.fromRGB(255, 190, 110)
diagLbl.Font = Enum.Font.Gotham
diagLbl.TextSize = 8
diagLbl.Text = "Mob: --"
diagLbl.Parent = frame

local contLbl = Instance.new("TextLabel")
contLbl.Size = UDim2.new(0.92, 0, 0, 14)
contLbl.Position = UDim2.new(0.04, 0, 0, 296)
contLbl.BackgroundTransparency = 1
contLbl.TextColor3 = Color3.fromRGB(190, 195, 210)
contLbl.Font = Enum.Font.Gotham
contLbl.TextSize = 8
contLbl.Text = ""
contLbl.Parent = frame

local infoLbl = Instance.new("TextLabel")
infoLbl.Size = UDim2.new(0.92, 0, 0, 26)
infoLbl.Position = UDim2.new(0.04, 0, 0, 310)
infoLbl.BackgroundTransparency = 1
infoLbl.TextColor3 = Color3.fromRGB(140, 150, 170)
infoLbl.Font = Enum.Font.Gotham
infoLbl.TextSize = 7
infoLbl.TextWrapped = true
infoLbl.Text = ("click:%s touch:%s"):format(TEM_FIRECLICK and "ok" or "nao", TEM_FIRETOUCH and "ok" or "nao")
infoLbl.Parent = frame

local function atualizarContadorUI()
    contLbl.Text = "Pres: " .. Config.PresentesNoServerAtual .. " | Total: " .. Config.TotalPresentesGeral .. " | NPCs: " .. Config.TotalNPCsGeral
end
atualizarContadorUI()

btnSkills.MouseButton1Click:Connect(function()
    local atual = Config.SkillModo or "NORMAL"
    local prox = "NORMAL"
    for i, v in ipairs(ORDEM_SKILL) do
        if atual == v then prox = ORDEM_SKILL[(i % #ORDEM_SKILL) + 1] break end
    end
    Config.SkillModo = prox
    btnSkills.Text = "SKILLS: " .. prox
    btnSkills.BackgroundColor3 = CorSkill(prox)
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

btnVelocidade.MouseButton1Click:Connect(function()
    local idx = nil
    for i, v in ipairs(VELOCIDADES_TWEEN) do
        if Config.VelocidadeTween == v then idx = i break end
    end
    local prox = VELOCIDADES_TWEEN[idx and ((idx % #VELOCIDADES_TWEEN) + 1) or 1]
    Config.VelocidadeTween = prox
    btnVelocidade.Text = "VELOCIDADE DO VOO: " .. prox
    SalvarConfiguracaoDelta()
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

btnFaceClick.MouseButton1Click:Connect(function()
    Config.FaceClick = not Config.FaceClick
    btnFaceClick.BackgroundColor3 = Config.FaceClick and Color3.fromRGB(225, 130, 35) or Color3.fromRGB(45, 48, 58)
    btnFaceClick.Text = Config.FaceClick and "FAST ATTACK: ON" or "FAST ATTACK: OFF"
    if Config.FaceClick then
        DefinirRadius(SIM_RADIUS)
        AplicarHitboxGrande()
    else
        alvoMouseCFrame = nil
        alvoMousePart = nil
        if not getgenv().AutoNatalAtivo then RestaurarHitbox() end
    end
    SalvarConfiguracaoDelta()
end)

btnLeve.MouseButton1Click:Connect(function()
    Config.ModoLeve = not Config.ModoLeve
    btnLeve.BackgroundColor3 = Config.ModoLeve and Color3.fromRGB(120, 80, 190) or Color3.fromRGB(45, 48, 58)
    btnLeve.Text = Config.ModoLeve and "MODO LEVE: ON" or "MODO LEVE: OFF"
    if Config.ModoLeve then LimparESP() end
    SalvarConfiguracaoDelta()
end)

-- =========================================================
-- HITBOX
-- =========================================================
local function AplicarHitboxGrande()
    local char = lp.Character
    if not char or not char.Parent then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp or not hrp.Parent then return end
    if not tamanhoHrpOriginal then tamanhoHrpOriginal = hrp.Size end
    if hrp.Size ~= TAMANHO_HITBOX then pcall(function() hrp.Size = TAMANHO_HITBOX end) end
end

local function RestaurarHitbox()
    local char = lp.Character
    local hrp = char and char.Parent and char:FindFirstChild("HumanoidRootPart")
    if hrp and hrp.Parent then
        if tamanhoHrpOriginal then pcall(function() hrp.Size = tamanhoHrpOriginal end) end
        pcall(function() hrp.CanCollide = true end)
    end
    tamanhoHrpOriginal = nil
end

local function PararVoo()
    vooDestino = nil
    vooOlhar = nil
    vooVel = 0
    vooRoll = 0
    vooDirecao = Vector3.zero
end

local function CFrameUpright(pos, dir)
    local plano = Vector3.new(dir.X, 0, dir.Z)
    if plano.Magnitude < 0.01 then plano = Vector3.new(0, 0, -1) end
    return CFrame.lookAt(pos, pos + plano.Unit, Vector3.yAxis)
end

local function LimparEstadoCombate()
    PararVoo()
    cframeFlutuarTrava = nil
    alvoMouseCFrame = nil
    alvoMousePart = nil
    boxAlvoAtual = nil
    partAlvoAtual = nil
    cframeGrupoTravado = nil
    tamanhoHrpOriginal = nil
    horaUltimoHaki = 0
    estado = "FARM"
    capturaAtiva = false
    refCaptura = nil
    mobsDoPresente = setmetatable({}, {__mode = "k"})
    if not Config.FaceClick then RestaurarHitbox() end
end

lp.CharacterAdded:Connect(function(nc)
    if not Vivo() then return end
    reconectandoAgora = false
    LimparEstadoCombate()
    local hum = nc:WaitForChild("Humanoid", 8)
    if hum then
        hum.Died:Connect(function()
            if not Vivo() then return end
            LimparEstadoCombate()
            statusLbl.Text = "Status: Morreu"
        end)
    end
    if Config.FaceClick then
        task.spawn(function()
            task.wait(1)
            if not Vivo() or not Config.FaceClick then return end
            DefinirRadius(SIM_RADIUS)
            AplicarHitboxGrande()
        end)
    end
end)

-- =========================================================
-- PRESENTES
-- =========================================================
local function ObterBasePartReal(obj)
    if not obj then return nil end
    if obj:IsA("BasePart") then return obj end
    if obj:IsA("Model") then
        if obj.PrimaryPart and obj.PrimaryPart:IsA("BasePart") then return obj.PrimaryPart end
        for _, d in ipairs(obj:GetDescendants()) do
            if d:IsA("BasePart") then return d end
        end
    end
    return nil
end

local function EhCaixa(obj)
    if not obj then return false end
    if obj.Name == "ChristmasGiftBox" then return true end
    return string.lower(obj.Name):find("giftbox") ~= nil
end

local function RegistrarCaixa(box)
    if not box or not box.Parent then return end
    if indiceCaixas[box] or presentesAbertosCache[box] then return end
    if not EhCaixa(box) then return end
    local p = ObterBasePartReal(box)
    if not p then return end
    indiceCaixas[box] = p
end

local function ApagarPresente(box)
    if not box then return end
    presentesAbertosCache[box] = true
    indiceCaixas[box] = nil
    cacheDisparadores[box] = nil
    if espMap[box] then
        pcall(function() espMap[box]:Destroy() end)
        espMap[box] = nil
    end
end

local function PresenteFechado(box)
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
    if not part or not part.Parent then
        presentesAbertosCache[box] = true
        return false
    end
    return true
end

local function VarrerCaixas()
    local achouPasta = false
    for _, nome in ipairs({"ChristmasGiftBoxes", "GiftBoxes"}) do
        local pasta = Workspace:FindFirstChild(nome)
        if pasta then
            achouPasta = true
            for _, obj in ipairs(pasta:GetChildren()) do RegistrarCaixa(obj) end
        end
    end
    if not achouPasta then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj.Name == "ChristmasGiftBox" then RegistrarCaixa(obj) end
        end
    end
end

local function PegarPresenteMaisProximo()
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil, nil end
    local lista = {}
    for box, part in pairs(indiceCaixas) do
        if not box.Parent or not part.Parent then
            ApagarPresente(box)
        elseif PresenteFechado(box) then
            lista[#lista + 1] = box
        end
    end
    if #lista == 0 then
        VarrerCaixas()
        for box, part in pairs(indiceCaixas) do
            if PresenteFechado(box) then lista[#lista + 1] = box end
        end
    end
    local melhor, melhorPart, menor = nil, nil, math.huge
    for _, box in ipairs(lista) do
        local part = indiceCaixas[box]
        if part and part.Parent then
            local d = (hrp.Position - part.Position).Magnitude
            if d < menor then menor = d melhor = box melhorPart = part end
        end
    end
    return melhor, melhorPart
end

pcall(function()
    for _, nome in ipairs({"ChristmasGiftBoxes", "GiftBoxes"}) do
        local pasta = Workspace:FindFirstChild(nome)
        if pasta then
            pasta.ChildAdded:Connect(function(c) task.spawn(function() RegistrarCaixa(c) end) end)
            pasta.ChildRemoved:Connect(function(c) if c then ApagarPresente(c) end end)
        end
    end
end)

pcall(function()
    Workspace.DescendantAdded:Connect(function(d)
        if not Vivo() then return end
        if d.Name == "ChristmasGiftBox" then task.spawn(function() RegistrarCaixa(d) end) end
    end)
end)

task.spawn(function()
    while Vivo() do
        task.wait(0.8)
        if not Vivo() then return end
        VarrerCaixas()
    end
end)

-- disparadores
local function ObterDisparadores(box, part)
    local lista = cacheDisparadores[box]
    if lista then return lista end
    lista = {}
    local alvos = {}
    if part then alvos[1] = part end
    for _, d in ipairs(box:GetDescendants()) do alvos[#alvos + 1] = d end
    for _, d in ipairs(alvos) do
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
-- MOB DO PRESENTE (só ele)
-- =========================================================
local function AbrirCaptura(pos)
    mobsDoPresente = setmetatable({}, {__mode = "k"})
    refCaptura = pos
    horaCaptura = tick()
    capturaAtiva = true
end

local function FecharCaptura()
    capturaAtiva = false
    refCaptura = nil
end

local function EhPlayerChar(npc)
    if not npc then return false end
    return Players:GetPlayerFromCharacter(npc) ~= nil
end

local function CapturarMob(npc)
    if not capturaAtiva then return end
    if (tick() - horaCaptura) > JANELA_CAPTURA then
        FecharCaptura()
        return
    end
    if not npc or not npc:IsA("Model") then return end
    if npc == lp.Character or EhPlayerChar(npc) then return end
    if mobsDoPresente[npc] then return end

    local hum = npc:FindFirstChildOfClass("Humanoid")
    local nHrp = npc:FindFirstChild("HumanoidRootPart")
    if not hum or hum.Health <= 0 or not nHrp then return end

    local ref = refCaptura
    if not ref then return end
    local dist = (nHrp.Position - ref).Magnitude
    if dist > RAIO_CAPTURA_MOB then return end

    -- aceita se o nome parece mob de evento, ou se nasceu bem na caixa
    if not EhMobDoPresente(npc) and dist > RAIO_CAPTURA_CERTA then return end

    mobsDoPresente[npc] = true
    nomeUltimoMob = npc.Name
    diagLbl.Text = "Mob: " .. npc.Name
    hum.Died:Connect(function()
        if mobsDoPresente[npc] then
            mobsDoPresente[npc] = nil
            Config.TotalNPCsGeral = Config.TotalNPCsGeral + 1
            atualizarContadorUI()
        end
        pcall(function()
            if nHrp then
                if nHrp:FindFirstChild("NatalLockBP") then nHrp.NatalLockBP:Destroy() end
                if nHrp:FindFirstChild("NatalLockBV") then nHrp.NatalLockBV:Destroy() end
            end
        end)
    end)
end

task.spawn(function()
    while Vivo() do
        task.wait(0.05)
        if capturaAtiva and getgenv().AutoNatalAtivo then
            local enemies = Workspace:FindFirstChild("Enemies")
            if enemies then
                for _, npc in ipairs(enemies:GetChildren()) do
                    if not mobsDoPresente[npc] then CapturarMob(npc) end
                end
            end
            for _, npc in ipairs(Workspace:GetChildren()) do
                if npc:IsA("Model") and not mobsDoPresente[npc] and not EhPlayerChar(npc) then
                    local hum = npc:FindFirstChildOfClass("Humanoid")
                    if hum and hum.Health > 0 then CapturarMob(npc) end
                end
            end
        end
    end
end)

local function ObterMobs()
    local vivos = {}
    for npc in pairs(mobsDoPresente) do
        local hum = npc and npc.Parent and npc:FindFirstChildOfClass("Humanoid")
        local nHrp = npc and npc.Parent and npc:FindFirstChild("HumanoidRootPart")
        if hum and hum.Health > 0 and nHrp then
            vivos[#vivos + 1] = npc
        else
            mobsDoPresente[npc] = nil
        end
    end
    return vivos
end

-- =========================================================
-- ABATE
-- =========================================================
local rotacaoHit = 1

local function AtacarMobs()
    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return end

    local lista = ObterMobs()
    if #lista == 0 then return end

    if rotacaoHit > #lista then rotacaoHit = 1 end
    local primeiro = lista[rotacaoHit]
    rotacaoHit = rotacaoHit + 1
    if rotacaoHit > #lista then rotacaoHit = 1 end

    local pHrp = primeiro and primeiro:FindFirstChild("HumanoidRootPart")
    if not pHrp then return end

    alvoMouseCFrame = CFrame.lookAt(hrp.Position, pHrp.Position)
    alvoMousePart = pHrp

    local extras = {}
    for _, npc in ipairs(lista) do
        if npc ~= primeiro then
            local h = npc:FindFirstChild("HumanoidRootPart")
            if h then extras[#extras + 1] = {npc, h} end
        end
    end

    local modo = Config.ModoClick or "NORMAL"
    local hits = MODOS_CLICK[modo] and MODOS_CLICK[modo].hits or 1
    if Config.ModoLeve then hits = math.max(1, hits - 1) end

    local regAttack, regHit = ObterRemotes()
    local sessao = ObterSessaoID()
    local tool = char:FindFirstChildOfClass("Tool")
    local remote = tool and tool:FindFirstChild("LeftClickRemote")
    local dir = (pHrp.Position - hrp.Position).Unit

    if regAttack then pcall(function() regAttack:FireServer(0.5) end) end
    if regHit and sessao then
        for _ = 1, hits do
            pcall(function() regHit:FireServer(pHrp, extras, nil, sessao) end)
        end
    end
    if remote and remote:IsA("RemoteEvent") then
        for _ = 1, hits do pcall(function() remote:FireServer(dir, 1) end) end
    end
    if tool then pcall(function() tool:Activate() end) end
end

local function PrenderMobs(lista)
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local alvo = hrp.Position + Vector3.new(0, -3, 0)
    cframeGrupoTravado = CFrame.new(alvo)
    DefinirRadius(SIM_RADIUS)
    for _, npc in ipairs(lista) do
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
                if nHrp.Size ~= Vector3.new(30, 30, 30) then nHrp.Size = Vector3.new(30, 30, 30) end
                nHrp.AssemblyLinearVelocity = Vector3.zero
                nHrp.AssemblyAngularVelocity = Vector3.zero
                local bp = nHrp:FindFirstChild("NatalLockBP")
                if not bp then
                    bp = Instance.new("BodyPosition")
                    bp.Name = "NatalLockBP"
                    bp.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                    bp.P = 120000
                    bp.D = 1200
                    bp.Parent = nHrp
                end
                bp.Position = alvo
                local bv = nHrp:FindFirstChild("NatalLockBV")
                if not bv then
                    bv = Instance.new("BodyVelocity")
                    bv.Name = "NatalLockBV"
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
    local rollAlvo = math.clamp(cruz.Y * 12, -0.4, 0.4)
    vooRoll = vooRoll + (rollAlvo - vooRoll) * math.clamp(dt * 6, 0, 1)
    vooDirecaoAnt = vooDirecao

    local velMax = Config.VelocidadeTween or VELOCIDADE_PADRAO
    local velFreio = math.sqrt(math.max(2 * VOO_FREIO * dist, 0))
    local velAlvo = math.clamp(math.min(velMax, velFreio), VOO_VEL_MIN, velMax)

    vooVel = vooVel + (velAlvo - vooVel) * math.clamp(dt * VOO_ACEL, 0, 1)
    if vooVel > velMax then vooVel = velMax end

    vooBob = vooBob + dt * 4
    local passo = math.min(vooVel * dt, dist)
    local novaPos = hrp.Position + vooDirecao * passo + Vector3.new(0, math.sin(vooBob) * 0.15, 0)

    local up = (math.abs(vooDirecao.Y) > 0.99) and Vector3.new(0, 0, 1) or Vector3.yAxis
    local base = CFrame.lookAt(novaPos, novaPos + vooDirecao, up)
    local forca = math.clamp(vooVel / math.max(velMax, 1), 0, 1)

    hrp.CFrame = base * CFrame.Angles(-INCLINACAO_MAX * forca, 0, vooRoll)
    cframeFlutuarTrava = nil
end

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
            if hum and hum.PlatformStand then hum.PlatformStand = false end
            if hrp and hrp.Parent and not hrp.CanCollide then hrp.CanCollide = true end
        end
    end)
    if not ok then DisparaAlertaErro("Flutuar", err) end
end)

-- =========================================================
-- HAKI + ARMA
-- =========================================================
local function AutoHakiEArma()
    if (tick() - horaUltimoHaki) < 0.6 then return end
    horaUltimoHaki = tick()
    pcall(function()
        local char = lp.Character
        if not char or not char.Parent then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return end
        if not char:FindFirstChild("HasBuso") then
            local c = CommF()
            if c then c:InvokeServer("Buso") end
        end
        local eq = char:FindFirstChildOfClass("Tool")
        if not eq or eq.ToolTip ~= getgenv().ArmaNatal then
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
end

-- =========================================================
-- QUEBRA DA CAIXA (hit direto + click + touch)
-- =========================================================
local function QuebrarCaixa(box, part, hrp)
    if not box or not part or not part.Parent then return end

    local pos = part.Position + Vector3.new(0, ALTURA_EM_CIMA_PRESENTE, 0)
    hrp.CFrame = CFrame.lookAt(pos, part.Position)
    alvoMouseCFrame = CFrame.lookAt(pos, part.Position)
    alvoMousePart = part

    local modo = Config.ModoClick or "NORMAL"
    local vezes = MODOS_CLICK[modo] and MODOS_CLICK[modo].quebra or 8
    if Config.ModoLeve then vezes = math.max(3, math.floor(vezes / 2)) end

    local regAttack, regHit = ObterRemotes()
    local sessao = ObterSessaoID()
    local char = lp.Character
    local tool = char and char:FindFirstChildOfClass("Tool")
    local remote = tool and tool:FindFirstChild("LeftClickRemote")
    local dir = (part.Position - pos).Unit

    local lista = ObterDisparadores(box, part)

    for _ = 1, vezes do
        if regHit then
            if sessao then
                pcall(function() regHit:FireServer(part, {}, nil, sessao) end)
            else
                pcall(function() regHit:FireServer(part, {}) end)
            end
        end
        for _, d in ipairs(lista) do
            if d.Parent then
                if d:IsA("ClickDetector") then
                    FireClick(d)
                elseif d:IsA("ProximityPrompt") then
                    if d.Enabled then FirePrompt(d) end
                elseif d:IsA("TouchTransmitter") then
                    FireTouch(d.Parent, hrp)
                end
            end
        end
    end

    if regAttack then pcall(function() regAttack:FireServer(0.5) end) end
    if remote and remote:IsA("RemoteEvent") then
        for _ = 1, 2 do pcall(function() remote:FireServer(dir, 1) end) end
    end
    if tool then pcall(function() tool:Activate() end) end
    FireTouch(part, hrp)
end

RunService.Heartbeat:Connect(function()
    if not Vivo() then return end
    if not getgenv().AutoNatalAtivo then return end
    if estado == "MATA" then return end

    local ok, err = pcall(function()
        local char = lp.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum or hum.Health <= 0 then return end

        if boxAlvoAtual and partAlvoAtual and partAlvoAtual.Parent and PresenteFechado(boxAlvoAtual) then
            if (hrp.Position - partAlvoAtual.Position).Magnitude <= RAIO_QUEBRA then
                QuebrarCaixa(boxAlvoAtual, partAlvoAtual, hrp)
            end
        end
    end)
    if not ok then DisparaAlertaErro("QuebrarCaixa", err) end
end)

-- =========================================================
-- LOOP DE ABATE
-- =========================================================
RunService.Heartbeat:Connect(function()
    if not Vivo() then return end
    if not getgenv().AutoNatalAtivo then return end
    if estado ~= "MATA" then return end

    local ok, err = pcall(function()
        local char = lp.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local lista = ObterMobs()
        if #lista == 0 then
            estado = "FARM"
            FecharCaptura()
            return
        end
        PararVoo()
        local cf = CFrameUpright(hrp.Position, vooDirecaoAnt)
        hrp.CFrame = cf
        cframeFlutuarTrava = cf
        PrenderMobs(lista)
        AutoHakiEArma()
        AtacarMobs()
        statusLbl.Text = "Status: Matando " .. #lista .. " (" .. nomeUltimoMob .. ")"
    end)
    if not ok then DisparaAlertaErro("Abate", err) end
end)

-- =========================================================
-- SKILLS
-- =========================================================
local SKILLS_POR_TIPO = {Melee = {"Z", "X", "C"}, Sword = {"Z", "X"}, Gun = {"Z", "X"}}
local KEYCODE = {Z = Enum.KeyCode.Z, X = Enum.KeyCode.X, C = Enum.KeyCode.C}
local horaSkill = 0

local function EnergiaBaixa(char)
    local e = char:FindFirstChild("Energy")
    local m = char:FindFirstChild("MaxEnergy")
    if e and m and m.Value > 0 then return (e.Value / m.Value) < 0.15 end
    return false
end

local function AcionarSkill(letra)
    local kc = KEYCODE[letra]
    if not kc then return end
    pcall(function() VirtualInputManager:SendKeyEvent(true, kc, false, game) end)
    task.wait(0.03)
    pcall(function() VirtualInputManager:SendKeyEvent(false, kc, false, game) end)
end

task.spawn(function()
    while Vivo() do
        task.wait(0.15)
        if getgenv().AutoNatalAtivo and estado == "MATA" and (Config.SkillModo or "NORMAL") ~= "OFF" then
            pcall(function()
                local modo = Config.SkillModo or "NORMAL"
                local cfg = MODOS_SKILL[modo]
                if not cfg or (tick() - horaSkill) < cfg.cooldown then return end
                local char = lp.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local tool = char and char:FindFirstChildOfClass("Tool")
                if not hum or hum.Health <= 0 or not tool or EnergiaBaixa(char) then return end
                local lista = ObterMobs()
                if #lista == 0 then return end
                local ref = lista[1]:FindFirstChild("HumanoidRootPart")
                if not ref then return end
                alvoMouseCFrame = ref.CFrame
                alvoMousePart = ref
                for _, letra in ipairs(SKILLS_POR_TIPO[tool.ToolTip] or SKILLS_POR_TIPO.Melee) do
                    if estado ~= "MATA" then break end
                    AcionarSkill(letra)
                    AtacarMobs()
                    task.wait(cfg.delay)
                end
                horaSkill = tick()
            end)
        end
    end
end)

-- =========================================================
-- NATAL
-- =========================================================
local function AcharPorNome(nome)
    local achado = nil
    local function proc(pai, n)
        if achado or n > 4 or not pai then return end
        for _, o in ipairs(pai:GetChildren()) do
            if o.Name == nome then achado = o return end
            proc(o, n + 1)
            if achado then return end
        end
    end
    proc(Workspace, 1)
    return achado
end

local cachePonto, horaCachePonto = nil, 0

local function PontoEvento()
    if cachePonto and (tick() - horaCachePonto) < 15 then return cachePonto end
    local ponto = nil
    local a = AcharPorNome("PileAnchor")
    if a and a:IsA("BasePart") then ponto = a.Position end
    if not ponto then
        local p = AcharPorNome("SantasGiftPile")
        if p then
            local ok, cf = pcall(function() return p:GetBoundingBox() end)
            if ok and cf then ponto = cf.Position end
        end
    end
    cachePonto, horaCachePonto = ponto, tick()
    return ponto
end

btnIrNatal.MouseButton1Click:Connect(function()
    if getgenv().ModoViagem then
        getgenv().ModoViagem = false
        PararVoo()
        btnIrNatal.Text = "IR ATÉ NATAL"
        return
    end
    getgenv().ModoViagem = true
    btnIrNatal.Text = "INDO... (parar)"
    task.spawn(function()
        while getgenv().ModoViagem and Vivo() do
            pcall(function()
                local char = lp.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not hrp or not hum or hum.Health <= 0 then return end
                local d = PontoEvento()
                if not d then
                    local c = CommF()
                    if c then pcall(function() c:InvokeServer("NorthPole") end) end
                    task.wait(2)
                    return
                end
                if (hrp.Position - d).Magnitude <= 8 then
                    PararVoo()
                    getgenv().ModoViagem = false
                else
                    VoarPara(d + Vector3.new(0, 3, 0), d)
                end
            end)
            task.wait(0.1)
        end
        btnIrNatal.Text = "IR ATÉ NATAL"
    end)
end)

-- =========================================================
-- LOOP PRINCIPAL
-- =========================================================
local AtualizarESP
local tempoCaixa = 0

local function TempoMax()
    local b = TEMPO_QUEBRA_MODO[Config.ModoClick or "NORMAL"] or 1.5
    if not Config.QuebraRapida then b = b * 1.8 end
    return b
end

local function ContarPresente()
    Config.PresentesNoServerAtual = Config.PresentesNoServerAtual + 1
    Config.TotalPresentesGeral = Config.TotalPresentesGeral + 1
    atualizarContadorUI()
end

local function RegistrarQuebra(box, part)
    local pos = part and part.Position or (lp.Character and lp.Character.HumanoidRootPart.Position)
    if pos then AbrirCaptura(pos) end
    ApagarPresente(box)
    ContarPresente()
    boxAlvoAtual = nil
    partAlvoAtual = nil
    tempoCaixa = 0
    boxAlvoAtual, partAlvoAtual = PegarPresenteMaisProximo()
    AtualizarESP()
end

task.spawn(function()
    while Vivo() do
        task.wait(0.03)
        if getgenv().AutoNatalAtivo then
            local ok, err = pcall(function()
                local char = lp.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not char or not hrp or not hrp.Parent or not hum or hum.Health <= 0 then
                    tempoCaixa = 0
                    return
                end

                AutoHakiEArma()
                if getgenv().ModoViagem then return end

                -- mob do presente apareceu -> para e mata
                local mobs = ObterMobs()
                if #mobs > 0 then
                    estado = "MATA"
                    PararVoo()
                    return
                end
                if estado == "MATA" then estado = "FARM" end

                if boxAlvoAtual and not PresenteFechado(boxAlvoAtual) then
                    RegistrarQuebra(boxAlvoAtual, partAlvoAtual)
                end

                if not boxAlvoAtual or not PresenteFechado(boxAlvoAtual) then
                    boxAlvoAtual, partAlvoAtual = PegarPresenteMaisProximo()
                    tempoCaixa = 0
                end

                if boxAlvoAtual and partAlvoAtual and partAlvoAtual.Parent then
                    VoarPara(partAlvoAtual.Position + Vector3.new(0, ALTURA_EM_CIMA_PRESENTE, 0), partAlvoAtual.Position)
                    local dist = (hrp.Position - partAlvoAtual.Position).Magnitude
                    if dist <= RAIO_QUEBRA then
                        if tempoCaixa == 0 then tempoCaixa = tick() end
                        local tMax = TempoMax()
                        if (tick() - tempoCaixa) >= tMax then
                            RegistrarQuebra(boxAlvoAtual, partAlvoAtual)
                            return
                        end
                        statusLbl.Text = string.format("Quebrando %.2f/%.2fs", tick() - tempoCaixa, tMax)
                    else
                        statusLbl.Text = "Voando " .. math.floor(dist) .. "m"
                    end
                else
                    if not vooDestino then cframeFlutuarTrava = CFrameUpright(hrp.Position, vooDirecaoAnt) end
                    statusLbl.Text = "Nenhum presente"
                end
            end)
            if not ok then DisparaAlertaErro("Loop", err) end
        end
    end
end)

-- =========================================================
-- ESP
-- =========================================================
local function LimparESP()
    for o, bb in pairs(espMap) do
        if bb then pcall(function() bb:Destroy() end) end
        espMap[o] = nil
    end
end

AtualizarESP = function()
    if not getgenv().AutoNatalAtivo then return end
    if Config.ModoLeve then
        if next(espMap) then LimparESP() end
        return
    end
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    local c = 0
    for box, part in pairs(indiceCaixas) do
        if part and part.Parent and PresenteFechado(box) then
            c = c + 1
            if c <= 40 then
                if not espMap[box] then
                    local bb = Instance.new("BillboardGui")
                    bb.Size = UDim2.new(0, 90, 0, 18)
                    bb.StudsOffset = Vector3.new(0, 3, 0)
                    bb.AlwaysOnTop = true
                    bb.Parent = part
                    local l = Instance.new("TextLabel")
                    l.Name = "D"
                    l.Size = UDim2.new(1, 0, 1, 0)
                    l.BackgroundTransparency = 1
                    l.TextColor3 = Color3.fromRGB(0, 255, 130)
                    l.TextStrokeTransparency = 0.2
                    l.Font = Enum.Font.GothamBold
                    l.TextSize = 11
                    l.Text = "PRESENTE"
                    l.Parent = bb
                    espMap[box] = bb
                end
                if hrp and espMap[box]:FindFirstChild("D") then
                    espMap[box].D.Text = "[" .. math.floor((hrp.Position - part.Position).Magnitude) .. "m]"
                end
            end
        end
    end
end

task.spawn(function()
    while true do
        task.wait(0.7)
        if not Vivo() then return end
        AtualizarESP()
    end
end)

-- =========================================================
-- BOTÃO FARM
-- =========================================================
btn.MouseButton1Click:Connect(function()
    getgenv().AutoNatalAtivo = not getgenv().AutoNatalAtivo
    Config.AutoNatalAtivo = getgenv().AutoNatalAtivo
    if getgenv().AutoNatalAtivo then
        ultimoErroCompleto = ""
        rotacaoHit = 1
        SessaoID = nil
        ObterSessaoID()
        estado = "FARM"
        LimparEstadoCombate()
        VarrerCaixas()
        stroke.Color = Color3.fromRGB(55, 65, 85)
        btn.Text = "DESLIGAR FARM"
        btn.BackgroundColor3 = Color3.fromRGB(35, 165, 85)
        statusLbl.Text = "Iniciando..."
    else
        LimparEstadoCombate()
        getgenv().ModoViagem = false
        btnIrNatal.Text = "IR ATÉ NATAL"
        btn.Text = "LIGAR FARM"
        btn.BackgroundColor3 = Color3.fromRGB(185, 45, 55)
        LimparESP()
        if Config.FaceClick then
            task.spawn(function()
                task.wait(0.3)
                AplicarHitboxGrande()
            end)
        else
            RestaurarHitbox()
        end
        statusLbl.Text = "Parado"
    end
    SalvarConfiguracaoDelta()
end)

-- alerta simples
local alerta = Instance.new("Frame")
alerta.Size = UDim2.new(0, 280, 0, 120)
alerta.Position = UDim2.new(0.5, -140, 0.03, 0)
alerta.BackgroundColor3 = Color3.fromRGB(45, 12, 16)
alerta.Visible = false
alerta.Parent = gui
local cA = Instance.new("UICorner")
cA.CornerRadius = UDim.new(0, 8)
cA.Parent = alerta
local txtErro = Instance.new("TextBox")
txtErro.Size = UDim2.new(0.94, 0, 0, 70)
txtErro.Position = UDim2.new(0.03, 0, 0, 6)
txtErro.BackgroundColor3 = Color3.fromRGB(20, 10, 12)
txtErro.TextColor3 = Color3.fromRGB(255, 200, 200)
txtErro.Font = Enum.Font.Code
txtErro.TextSize = 10
txtErro.TextWrapped = true
txtErro.MultiLine = true
txtErro.Text = ""
txtErro.Parent = alerta
local btnX = Instance.new("TextButton")
btnX.Size = UDim2.new(0.94, 0, 0, 26)
btnX.Position = UDim2.new(0.03, 0, 0, 82)
btnX.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
btnX.TextColor3 = Color3.fromRGB(255, 255, 255)
btnX.Font = Enum.Font.GothamBold
btnX.TextSize = 10
btnX.Text = "FECHAR"
btnX.Parent = alerta
btnX.MouseButton1Click:Connect(function() alerta.Visible = false end)

function DisparaAlertaErro(origem, msg)
    local t = "[" .. origem .. "] " .. tostring(msg)
    if t == ultimoErroCompleto then return end
    ultimoErroCompleto = t
    txtErro.Text = t
    alerta.Visible = true
end

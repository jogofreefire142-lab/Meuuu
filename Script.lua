--[[
    Auto Natal 2026 Ultimate V7
    Estilos: Fruta, Espada, Luta. Fruta equipada por slot. Voo com yaw travado.
]]

-- =========================================================
-- 01. SERVIÇOS
-- =========================================================
repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local VirtualInputManager = game:GetService("VirtualInputManager")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local VirtualUser = nil
pcall(function() VirtualUser = game:GetService("VirtualUser") end)

local CoreGui = nil
pcall(function() CoreGui = game:GetService("CoreGui") end)

local lp = Players.LocalPlayer or Players.PlayerAdded:Wait()
local mouse = nil
pcall(function() mouse = lp:GetMouse() end)
local playerGui = lp:WaitForChild("PlayerGui")

-- =========================================================
-- 02. INSTÂNCIA E LIMPEZA
-- =========================================================
local GENV = (getgenv and getgenv()) or _G

local CHAVE_INSTANCIA = "__AutoNatalV7_Instancia"
local minhaInstancia = (tonumber(GENV[CHAVE_INSTANCIA]) or 0) + 1
GENV[CHAVE_INSTANCIA] = minhaInstancia

local function Vivo()
    return GENV[CHAVE_INSTANCIA] == minhaInstancia
end

local teardownAnterior = GENV.__AutoNatalV7_Teardown
if type(teardownAnterior) == "function" then pcall(teardownAnterior) end

local acoesLimpeza = {}
local function RegistrarLimpeza(fn)
    acoesLimpeza[#acoesLimpeza + 1] = fn
end

GENV.__AutoNatalV7_Teardown = function()
    for i = #acoesLimpeza, 1, -1 do pcall(acoesLimpeza[i]) end
    table.clear(acoesLimpeza)
end

local function Conectar(sinal, callback)
    local conexao = sinal:Connect(callback)
    RegistrarLimpeza(function() conexao:Disconnect() end)
    return conexao
end

-- =========================================================
-- 03. COMPATIBILIDADE E EXECUTORES
-- =========================================================
local Compat = {faltando = {}, Executor = "Desconhecido", Mobile = false}

pcall(function() Compat.Mobile = UserInputService.TouchEnabled end)

local EXECUTORES_CONHECIDOS = {
    "Delta", "Fluxus", "Hydrogen", "AWP", "KRNL", "Wave", "Codex",
    "Arceus X", "Evon", "Cryptic", "Trigon", "Valyse", "Solara", "Nihon",
    "MacSploit", "Synapse X", "Script-Ware", "SirHurt", "Electron",
    "Oxygen U", "Vega X", "Kiwi X", "Rift", "Xeno", "Swift", "Nezur",
    "Bunni", "Vortex", "Proxo", "Seliware", "Aether", "Ronix", "Nova",
    "Velocity", "Matcha", "Plutonium", "Frost", "Samsung"
}

local function DetectarExecutor()
    local nome = "Desconhecido"
    pcall(function()
        if identifyexecutor then
            local a, b = identifyexecutor()
            nome = tostring(b or a or nome)
        elseif getexecutorname then
            nome = tostring(getexecutorname())
        elseif syn and syn.identifyexecutor then
            local a, b = syn.identifyexecutor()
            nome = tostring(b or a or nome)
        elseif fluxus and fluxus.identifyexecutor then
            local a, b = fluxus.identifyexecutor()
            nome = tostring(b or a or nome)
        elseif is_sirhurt_closure then
            nome = "SirHurt"
        elseif KRNL_LOADED or KRNL_VER then
            nome = "KRNL"
        elseif secure_load and is_protosmasher_closure then
            nome = "ProtoSmasher"
        elseif AWP then
            nome = "AWP"
        elseif Vega then
            nome = "Vega X"
        end
    end)
    if nome == "Desconhecido" then
        for _, marca in ipairs(EXECUTORES_CONHECIDOS) do
            local chave = string.lower(marca):gsub("%s+", "")
            if rawget(getfenv(), chave) ~= nil then
                nome = marca
                break
            end
        end
    end
    return nome
end

Compat.Executor = DetectarExecutor()

local function Existe(nome)
    local ok, valor = pcall(function() return rawget(getfenv(), nome) end)
    if ok and valor ~= nil then return true end
    local g = getgenv and getgenv()
    if g and g[nome] ~= nil then return true end
    return false
end

function Compat.Http(url, metodo)
    local tentativas = {
        function() return game:HttpGet(url) end,
        function() return request({Url = url, Method = metodo or "GET"}).Body end,
        function() return syn.request({Url = url, Method = metodo or "GET"}).Body end,
        function() return http_request({Url = url, Method = metodo or "GET"}).Body end,
        function() return http.request({Url = url, Method = metodo or "GET"}).Body end,
        function() return fluxus.request({Url = url, Method = metodo or "GET"}).Body end,
        function() return krnl.request({Url = url, Method = metodo or "GET"}).Body end
    }
    for _, fn in ipairs(tentativas) do
        local ok, corpo = pcall(fn)
        if ok and type(corpo) == "string" and #corpo > 0 then return corpo end
    end
    return nil
end

function Compat.Copiar(texto)
    local tentativas = {
        function() setclipboard(texto) end,
        function() toclipboard(texto) end,
        function() writeclipboard(texto) end,
        function() syn.setclipboard(texto) end
    }
    for _, fn in ipairs(tentativas) do
        if pcall(fn) then return true end
    end
    return false
end

function Compat.Sinal(sinal)
    if not sinal then return end
    if firesignal then
        if pcall(firesignal, sinal) then return end
    end
    if getconnections then
        local ok, conexoes = pcall(getconnections, sinal)
        if ok and conexoes then
            for _, c in ipairs(conexoes) do
                if c.Fire then
                    pcall(c.Fire, c)
                elseif c.Function then
                    task.spawn(c.Function)
                end
            end
        end
    end
end

function Compat.Clique(x, y)
    if VirtualUser and VirtualUser.ClickButton1 then
        local ok = pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton1(Vector2.new(x, y), Workspace.CurrentCamera.CFrame)
        end)
        if ok then return true end
    end
    if VirtualInputManager then
        local ok = pcall(function()
            VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1)
            task.wait(0.015)
            VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1)
        end)
        if ok then return true end
    end
    if mousemoveabs and mouse1click then
        local ok = pcall(function()
            mousemoveabs(x, y)
            mouse1click()
        end)
        if ok then return true end
    end
    return false
end

function Compat.Toque(hrp, part)
    if not hrp or not part then return end
    if firetouchinterest then
        pcall(firetouchinterest, hrp, part, 0)
        pcall(firetouchinterest, hrp, part, 1)
        return
    end
    if firetouchtransmitter then
        for _, t in ipairs(part:GetChildren()) do
            if t:IsA("TouchTransmitter") then pcall(firetouchtransmitter, t) end
        end
    end
end

function Compat.Prompt(pp)
    if not pp then return end
    if fireproximityprompt then
        if pcall(fireproximityprompt, pp) then return end
    end
    pcall(function()
        pp:InputHoldBegin()
        task.wait(0.06)
        pp:InputHoldEnd()
    end)
end

function Compat.ClickDetector(cd)
    if not cd then return end
    if fireclickdetector then
        if pcall(fireclickdetector, cd) then return end
    end
    local pai = cd.Parent
    local part = pai and (pai:IsA("BasePart") and pai or pai:FindFirstChildWhichIsA("BasePart"))
    if part then
        local cam = Workspace.CurrentCamera
        if cam then
            local sp, ok = cam:WorldToViewportPoint(part.Position)
            if ok then Compat.Clique(sp.X, sp.Y) end
        end
    end
end

function Compat.PropriedadeOculta(inst, prop, valor)
    if sethiddenproperty then
        if pcall(sethiddenproperty, inst, prop, valor) then return true end
    end
    if set_hidden_property then
        if pcall(set_hidden_property, inst, prop, valor) then return true end
    end
    if setpropvalue then
        if pcall(setpropvalue, inst, prop, valor) then return true end
    end
    return false
end

function Compat.TetoFps(valor)
    if setfpscap then return pcall(setfpscap, valor) end
    if set_fps_cap then return pcall(set_fps_cap, valor) end
    return false
end

function Compat.HookMetodo(inst, metodo, fn)
    if hookmetamethod then
        local ok, antigo = pcall(hookmetamethod, inst, metodo, fn)
        if ok then return antigo end
    end
    if getrawmetatable then
        local ok, mt = pcall(getrawmetatable, inst)
        if ok and mt and mt[metodo] then
            local antigo = mt[metodo]
            if setreadonly then pcall(setreadonly, mt, false) end
            mt[metodo] = fn
            if setreadonly then pcall(setreadonly, mt, true) end
            return antigo
        end
    end
    return nil
end

function Compat.CheckCaller()
    if checkcaller then return checkcaller() end
    return false
end

function Compat.ArquivoSalvar(caminho, conteudo)
    local tentativas = {
        function() writefile(caminho, conteudo) end,
        function() syn.write_file(caminho, conteudo) end,
        function() write_file(caminho, conteudo) end
    }
    for _, fn in ipairs(tentativas) do
        if pcall(fn) then return true end
    end
    return false
end

function Compat.ArquivoLer(caminho)
    local tentativas = {
        function() return readfile(caminho) end,
        function() return syn.read_file(caminho) end,
        function() return read_file(caminho) end
    }
    for _, fn in ipairs(tentativas) do
        local ok, dados = pcall(fn)
        if ok and type(dados) == "string" then return dados end
    end
    return nil
end

function Compat.ArquivoExiste(caminho)
    if isfile then return pcall(isfile, caminho) and isfile(caminho) end
    if syn and syn.is_file then return pcall(syn.is_file, caminho) and syn.is_file(caminho) end
    return false
end

function Compat.Pasta(caminho)
    local fn = makefolder or (syn and syn.make_folder)
    if fn then pcall(fn, caminho) end
end

function Compat.Hud()
    local candidatos = {}
    if gethui then
        local ok, h = pcall(gethui)
        if ok and h then candidatos[#candidatos + 1] = h end
    end
    if CoreGui then candidatos[#candidatos + 1] = CoreGui end
    candidatos[#candidatos + 1] = playerGui

    for _, container in ipairs(candidatos) do
        local ok = pcall(function()
            local teste = Instance.new("ScreenGui")
            teste.Name = "__testeHud"
            teste.Parent = container
            teste:Destroy()
        end)
        if ok then return container end
    end
    return playerGui
end

local temPersistencia = (isfile or (syn and syn.is_file)) and (writefile or (syn and syn.write_file))
local temHook = getnamecallmethod and (hookmetamethod or getrawmetatable)

for _, nome in ipairs({
    "gethui", "hookmetamethod", "getnamecallmethod", "checkcaller", "firesignal",
    "getconnections", "getrawmetatable", "firetouchinterest", "fireproximityprompt",
    "fireclickdetector", "setclipboard", "writefile", "readfile", "setfpscap",
    "sethiddenproperty", "getrenv", "getupvalues", "identifyexecutor"
}) do
    if not Existe(nome) then Compat.faltando[#Compat.faltando + 1] = nome end
end

function Compat.Relatorio()
    local linhas = {
        "Executor: " .. Compat.Executor,
        "Mobile: " .. tostring(Compat.Mobile),
        "Faltando: " .. (#Compat.faltando > 0 and table.concat(Compat.faltando, ", ") or "nada"),
        "PlaceId: " .. game.PlaceId,
        "FPS: " .. math.floor(Perf and Perf.fps or 0)
    }
    return table.concat(linhas, "\n")
end

-- =========================================================
-- 04. CONFIGURAÇÃO
-- =========================================================
local PASTA_DELTA = "AutoNatal2026_Config"
local ARQUIVO_CONFIG = PASTA_DELTA .. "/config.json"

local ConfigPadrao = {
    AutoNatalAtivo = false,
    ArmaNatal = "Melee",
    SlotFruta = 2,
    SkillsInteligentes = true,
    OtimizarJogo = true,
    EspFrutas = true,
    AutoV4 = false,
    ModoSeguro = true,
    NivelClique = "Equilibrado",
    ModoDesempenho = "Equilibrado",
    PresentesNoServerAtual = 0,
    TotalPresentesGeral = 0,
    TotalNPCsGeral = 0
}

local Config = {}
for k, v in pairs(ConfigPadrao) do Config[k] = v end

-- =========================================================
-- 05. PERFORMANCE
-- =========================================================
local MODOS = {
    Economico = {esp = 0.80, frutas = 1.00, reancorar = 0.40, loteMin = 8, loteMax = 20, limiteEsp = 16, orcamentoNPC = 6},
    Equilibrado = {esp = 0.55, frutas = 0.70, reancorar = 0.28, loteMin = 16, loteMax = 40, limiteEsp = 28, orcamentoNPC = 10},
    Desempenho = {esp = 0.40, frutas = 0.55, reancorar = 0.22, loteMin = 24, loteMax = 70, limiteEsp = 40, orcamentoNPC = 14}
}

local NIVEIS_CLIQUE = {
    Leve = {npc = 12, caixa = 6, visual = 0.30, tetoQuadro = 1},
    Equilibrado = {npc = 22, caixa = 11, visual = 0.20, tetoQuadro = 2},
    Forte = {npc = 34, caixa = 16, visual = 0.14, tetoQuadro = 3}
}

local ORDEM_MODOS = {"Economico", "Equilibrado", "Desempenho"}
local ORDEM_CLIQUE = {"Leve", "Equilibrado", "Forte"}

local Perf = {fps = 60, modo = Config.ModoDesempenho}
if not MODOS[Perf.modo] then
    Perf.modo = "Equilibrado"
    Config.ModoDesempenho = "Equilibrado"
end

local nivelClique = Config.NivelClique
if not NIVEIS_CLIQUE[nivelClique] then
    nivelClique = "Equilibrado"
    Config.NivelClique = "Equilibrado"
end

function Perf.Cfg()
    return MODOS[Perf.modo] or MODOS.Equilibrado
end

function Perf.Clique()
    return NIVEIS_CLIQUE[nivelClique] or NIVEIS_CLIQUE.Equilibrado
end

function Perf.Lote()
    local c = Perf.Cfg()
    return math.clamp(math.floor(Perf.fps * 0.5), c.loteMin, c.loteMax)
end

Conectar(RunService.Heartbeat, function(dt)
    if dt > 0 then
        Perf.fps = Perf.fps * 0.92 + (1 / math.max(dt, 0.001)) * 0.08
    end
end)

-- =========================================================
-- 06. CONFIG MANAGER
-- =========================================================
local function SalvarConfiguracaoDelta()
    if not temPersistencia then return end
    Compat.Pasta(PASTA_DELTA)
    Compat.ArquivoSalvar(ARQUIVO_CONFIG, HttpService:JSONEncode(Config))
end

local salvamentoPendente = false
local function SolicitarSalvamento()
    if salvamentoPendente then return end
    salvamentoPendente = true
    task.delay(2, function()
        salvamentoPendente = false
        SalvarConfiguracaoDelta()
    end)
end

local function CarregarConfiguracaoDelta()
    if not temPersistencia then return end
    Compat.Pasta(PASTA_DELTA)
    if not Compat.ArquivoExiste(ARQUIVO_CONFIG) then
        SalvarConfiguracaoDelta()
        return
    end
    local dados = Compat.ArquivoLer(ARQUIVO_CONFIG)
    if not dados then return end
    local ok, tabela = pcall(HttpService.JSONDecode, HttpService, dados)
    if not ok or type(tabela) ~= "table" then return end
    for k in pairs(ConfigPadrao) do
        if tabela[k] ~= nil then Config[k] = tabela[k] end
    end
end

CarregarConfiguracaoDelta()

Config.PresentesNoServerAtual = 0
if type(Config.AutoNatalAtivo) ~= "boolean" then Config.AutoNatalAtivo = false end
if type(Config.SkillsInteligentes) ~= "boolean" then Config.SkillsInteligentes = true end
if type(Config.OtimizarJogo) ~= "boolean" then Config.OtimizarJogo = true end
if type(Config.EspFrutas) ~= "boolean" then Config.EspFrutas = true end
if type(Config.AutoV4) ~= "boolean" then Config.AutoV4 = false end
if type(Config.ModoSeguro) ~= "boolean" then Config.ModoSeguro = true end

local ESTILOS = {Melee = "Luta", Sword = "Espada", Fruit = "Fruta"}
local ORDEM_ESTILO = {"Melee", "Sword", "Fruit"}

if not ESTILOS[Config.ArmaNatal] then Config.ArmaNatal = "Melee" end
if not MODOS[Config.ModoDesempenho] then Config.ModoDesempenho = "Equilibrado" end
if not NIVEIS_CLIQUE[Config.NivelClique] then Config.NivelClique = "Equilibrado" end
Config.SlotFruta = math.clamp(tonumber(Config.SlotFruta) or 2, 1, 4)
Perf.modo = Config.ModoDesempenho
nivelClique = Config.NivelClique
Config.TotalPresentesGeral = tonumber(Config.TotalPresentesGeral) or 0
Config.TotalNPCsGeral = tonumber(Config.TotalNPCsGeral) or 0

GENV.AutoNatalAtivo = Config.AutoNatalAtivo
GENV.ArmaNatal = Config.ArmaNatal
GENV.IndoParaFruta = false

-- =========================================================
-- 07. CONSTANTES
-- =========================================================
local VELOCIDADE_VOO = 235
local VELOCIDADE_FRUTA = 265
local DISTANCIA_CHEGADA = 1.6
local REEMIRAR = 6
local INTERVALO_VOO = 0.008
local ALTURA_EM_CIMA_PRESENTE = 3.5
local ALTURA_EM_CIMA_NPC = 15
local RAIO_QUEBRA_PRESENTE = 14
local RAIO_SPAWN_CAIXA = 38
local DESVIO_REANCORAR = 4
local TTL_LISTA_NPC = 0.1
local TEMPO_MAX_PRESENTE = 1.4
local TENTATIVAS_MAX_CAIXA = 2
local INTERVALO_V4 = 12
local ALCANCE_SKILL = 25
local ALCANCE_SKILL_FRUTA = 48
local MAX_ALVOS_RAJADA = 2
local ESPERA_EQUIPAR = 1.1

local TECLAS_SLOT = {
    [1] = Enum.KeyCode.One,
    [2] = Enum.KeyCode.Two,
    [3] = Enum.KeyCode.Three,
    [4] = Enum.KeyCode.Four
}

local NOMES_PRESENTE = {
    "christmasgiftbox", "christmasgift", "christmaspresent", "giftbox", "presente", "present"
}

local PLACES_BLOX = {[2753915549] = true, [4442272183] = true, [7449423635] = true}

-- =========================================================
-- 08. ESTADO
-- =========================================================
local ultimoErroCompleto = ""
local horaUltimoErro = 0
local reconectandoAgora = false
local horaInicioRejoin = 0
local pausaHumana = false
local proximaPausaHumana = 0
local interfaceAtiva = true
local proximaTentativaEquipar = 0

local presentesAbertosCache = setmetatable({}, {__mode = "k"})
local presentesVivos = {}
local totalPresentesVivos = 0
local npcsDaMinhaCaixa = {}
local estadoNPC = setmetatable({}, {__mode = "k"})
local esperandoCaixaQuebrar = false
local posCaixaQuebrada = nil
local horaCaixaQuebrada = 0
local espMap = {}

local cframeGrupoTravado = nil
local alvoMouseCFrame = nil
local alvoMousePart = nil
local boxAlvoAtual = nil
local partAlvoAtual = nil
local tentativasCaixa = 0

local indoParaFruta = nil
local frutasConhecidas = {}
local totalFrutasConhecidas = 0
local espFrutasAtivo = Config.EspFrutas
local autoV4Ativo = Config.AutoV4
local modoSeguro = Config.ModoSeguro
local proximaTentativaV4 = 0
local cooldownsSkill = {Z = 0, X = 0, C = 0}
local temposSkill = {Z = 4, X = 7, C = 10}

local function ExecucaoAtiva()
    return interfaceAtiva and Vivo()
end

local function CommF()
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    return remotes and remotes:FindFirstChild("CommF_")
end

local function LimparVisuais()
    for obj, bb in pairs(espMap) do
        if bb then pcall(function() bb:Destroy() end) end
        espMap[obj] = nil
    end
    for obj, info in pairs(frutasConhecidas) do
        if info and info.bb then pcall(function() info.bb:Destroy() end) end
        frutasConhecidas[obj] = nil
    end
    totalFrutasConhecidas = 0
end

local function AgendarPausa()
    proximaPausaHumana = os.clock() + math.random(780, 1200)
end
AgendarPausa()

-- =========================================================
-- 09. MINI MOUSE
-- =========================================================
local guiMouse = Instance.new("ScreenGui")
guiMouse.Name = "AutoNatalMiniMouse"
guiMouse.ResetOnSpawn = false
guiMouse.IgnoreGuiInset = true
guiMouse.DisplayOrder = 5000
guiMouse.Parent = Compat.Hud()

local miniMouse = Instance.new("Frame")
miniMouse.Size = UDim2.new(0, 16, 0, 16)
miniMouse.Position = UDim2.new(0, -50, 0, -50)
miniMouse.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
miniMouse.BorderSizePixel = 0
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

local TWEEN_MOVER = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_REDUZIR = TweenInfo.new(0.08, Enum.EasingStyle.Quad)
local TWEEN_VOLTAR = TweenInfo.new(0.11, Enum.EasingStyle.Quad)
local tweenMov, tweenTam, geracaoPulso = nil, nil, 0

local function MoverMiniMouse(x, y)
    miniMouse.Visible = true
    if tweenMov then pcall(function() tweenMov:Cancel() end) end
    tweenMov = TweenService:Create(miniMouse, TWEEN_MOVER, {
        Position = UDim2.new(0, math.floor(x) - 8, 0, math.floor(y) - 8)
    })
    tweenMov:Play()
end

local function PosicionarMiniMouseDireto(x, y)
    miniMouse.Visible = true
    if tweenMov then
        pcall(function() tweenMov:Cancel() end)
        tweenMov = nil
    end
    miniMouse.Position = UDim2.new(0, math.floor(x) - 8, 0, math.floor(y) - 8)
end

local function PulsarMiniMouse()
    geracaoPulso = geracaoPulso + 1
    local g = geracaoPulso
    if tweenTam then pcall(function() tweenTam:Cancel() end) end
    tweenTam = TweenService:Create(miniMouse, TWEEN_REDUZIR, {Size = UDim2.new(0, 10, 0, 10)})
    tweenTam:Play()
    task.delay(0.11, function()
        if g ~= geracaoPulso then return end
        if tweenTam then pcall(function() tweenTam:Cancel() end) end
        tweenTam = TweenService:Create(miniMouse, TWEEN_VOLTAR, {Size = UDim2.new(0, 16, 0, 16)})
        tweenTam:Play()
    end)
end

-- =========================================================
-- 10. ANTI-AFK E REJOIN
-- =========================================================
local function EmpurrarAntiAFK()
    if not VirtualUser then return end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end

pcall(function() Conectar(lp.Idled, EmpurrarAntiAFK) end)

task.spawn(function()
    while Vivo() do
        task.wait(math.random(52, 68))
        if not Vivo() then break end
        EmpurrarAntiAFK()
    end
end)

local function ExecutarRejoin()
    if reconectandoAgora then return end
    reconectandoAgora = true
    horaInicioRejoin = os.clock()
    SalvarConfiguracaoDelta()
    task.spawn(function()
        while Vivo() and reconectandoAgora do
            pcall(function()
                if #Players:GetPlayers() <= 1 then
                    TeleportService:Teleport(game.PlaceId, lp)
                else
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, lp)
                end
            end)
            task.wait(math.random(7, 10))
        end
    end)
end

pcall(function()
    Conectar(GuiService.ErrorMessageChanged, function(msg)
        if msg and msg ~= "" then ExecutarRejoin() end
    end)
end)

task.spawn(function()
    local ultimoSinal = tick()
    Conectar(RunService.Stepped, function() ultimoSinal = tick() end)
    while Vivo() do
        task.wait(2)
        if not Vivo() then break end
        if reconectandoAgora and (os.clock() - horaInicioRejoin) > 25 then
            reconectandoAgora = false
        end
        if CoreGui then
            local pg = CoreGui:FindFirstChild("RobloxPromptGui")
            local ov = pg and pg:FindFirstChild("promptOverlay")
            if ov and ov:FindFirstChild("ErrorPrompt") then ExecutarRejoin() end
        end
        if (tick() - ultimoSinal) > 18 then ExecutarRejoin() end
    end
end)

-- =========================================================
-- 11. HOOK DE MIRA
-- =========================================================
local REMOTES_MIRA = {
    ["RE/RegisterHit"] = true,
    ["RE/RegisterAttack"] = true,
    ["LeftClickRemote"] = true,
    ["RE/RegisterHit2"] = true
}

if temHook then
    pcall(function()
        local oldIndex = nil
        oldIndex = Compat.HookMetodo(game, "__index", function(self, chave)
            if not Vivo() or not oldIndex then return self[chave] end
            if not Compat.CheckCaller() and self == mouse and GENV.AutoNatalAtivo and alvoMouseCFrame then
                if chave == "Hit" then return alvoMouseCFrame end
                if chave == "Target" and alvoMousePart then return alvoMousePart end
            end
            return oldIndex(self, chave)
        end)

        if getnamecallmethod then
            local oldNamecall = nil
            oldNamecall = Compat.HookMetodo(game, "__namecall", function(self, ...)
                if not Vivo() or not oldNamecall then return self:__namecall(...) end
                local metodo = getnamecallmethod()
                if (metodo == "InvokeServer" or metodo == "FireServer")
                    and not Compat.CheckCaller()
                    and GENV.AutoNatalAtivo
                    and alvoMouseCFrame
                    and REMOTES_MIRA[self.Name] then
                    local total = select("#", ...)
                    if total > 0 then
                        local primeiro = ...
                        local tipo = typeof(primeiro)
                        if tipo == "Vector3" or tipo == "CFrame" then
                            local args = table.pack(...)
                            args[1] = (tipo == "Vector3") and alvoMouseCFrame.Position or alvoMouseCFrame
                            return oldNamecall(self, table.unpack(args, 1, total))
                        end
                    end
                end
                return oldNamecall(self, ...)
            end)
        end
    end)
end

-- =========================================================
-- 12. OTIMIZADOR
-- =========================================================
local otimizacaoAtiva = false
local guardado = setmetatable({}, {__mode = "k"})
local filaOtimizacao = {}
local naFila = setmetatable({}, {__mode = "k"})
local drenandoFila = false
local passadaEmAndamento = false
local conexaoOtimizacao = nil
local conexaoLuz = nil
local luzGuardada = nil
local cacheModeloNPC = setmetatable({}, {__mode = "k"})

local function EhDeNPC(v)
    local atual = v.Parent
    local voltas = 0
    while atual and atual ~= Workspace and voltas < 5 do
        if atual:IsA("Model") then
            local filhos = #atual:GetChildren()
            local cache = cacheModeloNPC[atual]
            if not cache or cache.filhos ~= filhos then
                cache = {filhos = filhos, temHumanoide = atual:FindFirstChildOfClass("Humanoid") ~= nil}
                cacheModeloNPC[atual] = cache
            end
            if cache.temHumanoide then return true end
        end
        atual = atual.Parent
        voltas = voltas + 1
    end
    return false
end

local function Guardar(inst, prop, valor)
    local t = guardado[inst]
    if not t then
        t = {}
        guardado[inst] = t
    end
    if t[prop] == nil then t[prop] = valor end
end

local function OtimizarObjeto(v)
    if not otimizacaoAtiva or not v or guardado[v] then return end
    pcall(function()
        if v:IsA("BasePart") then
            if v == lp.Character or EhDeNPC(v) then return end
            Guardar(v, "Material", v.Material)
            Guardar(v, "Reflectance", v.Reflectance)
            Guardar(v, "CastShadow", v.CastShadow)
            v.Material = Enum.Material.SmoothPlastic
            v.Reflectance = 0
            v.CastShadow = false
            if v:IsA("MeshPart") then
                Guardar(v, "RenderFidelity", v.RenderFidelity)
                v.RenderFidelity = Enum.RenderFidelity.Performance
            end
        elseif v:IsA("Decal") or v:IsA("Texture") then
            Guardar(v, "Transparency", v.Transparency)
            v.Transparency = 1
        elseif v:IsA("SurfaceGui") then
            Guardar(v, "Enabled", v.Enabled)
            v.Enabled = false
        elseif v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke")
            or v:IsA("Fire") or v:IsA("Sparkles") or v:IsA("Beam") then
            Guardar(v, "Enabled", v.Enabled)
            v.Enabled = false
        elseif v:IsA("Explosion") then
            Guardar(v, "BlastPressure", v.BlastPressure)
            Guardar(v, "BlastRadius", v.BlastRadius)
            v.BlastPressure = 1
            v.BlastRadius = 1
        elseif v:IsA("Light") or v:IsA("Highlight") or v:IsA("PostEffect") then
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
            Guardar(v, "Glare", v.Glare)
            v.Density = 0
            v.Haze = 0
            v.Glare = 0
        end
    end)
end

local function Enfileirar(obj)
    if not otimizacaoAtiva or not obj or naFila[obj] or guardado[obj] then return end
    if #filaOtimizacao >= 800 then return end
    naFila[obj] = true
    filaOtimizacao[#filaOtimizacao + 1] = obj
end

local function DrenarFila()
    if drenandoFila then return end
    drenandoFila = true
    task.spawn(function()
        while #filaOtimizacao > 0 do
            if not otimizacaoAtiva or not Vivo() then
                table.clear(filaOtimizacao)
                table.clear(naFila)
                break
            end
            local lote = Perf.Lote()
            for _ = 1, math.min(#filaOtimizacao, lote) do
                local obj = filaOtimizacao[#filaOtimizacao]
                filaOtimizacao[#filaOtimizacao] = nil
                if obj then
                    naFila[obj] = nil
                    OtimizarObjeto(obj)
                end
            end
            task.wait()
        end
        drenandoFila = false
    end)
end

local function PassadaCompleta()
    if passadaEmAndamento then return end
    passadaEmAndamento = true
    task.spawn(function()
        local pilha = {{itens = Workspace:GetChildren(), indice = 1}}
        local processados = 0
        local lote = Perf.Lote()
        while #pilha > 0 do
            if not otimizacaoAtiva or not Vivo() then break end
            local quadro = pilha[#pilha]
            local obj = quadro.itens[quadro.indice]
            if obj then
                quadro.indice = quadro.indice + 1
                OtimizarObjeto(obj)
                processados = processados + 1
                local filhos = obj:GetChildren()
                if #filhos > 0 then pilha[#pilha + 1] = {itens = filhos, indice = 1} end
                if processados >= lote then
                    processados = 0
                    task.wait()
                    lote = Perf.Lote()
                end
            else
                pilha[#pilha] = nil
            end
        end
        passadaEmAndamento = false
    end)
end

local function RestaurarEmLotes()
    local lista = {}
    for inst, props in pairs(guardado) do lista[#lista + 1] = {inst, props} end
    table.clear(guardado)
    task.spawn(function()
        local i = 1
        while i <= #lista do
            local fim = math.min(i + 39, #lista)
            for k = i, fim do
                local inst, props = lista[k][1], lista[k][2]
                if inst then
                    for prop, valor in pairs(props) do
                        pcall(function() inst[prop] = valor end)
                    end
                end
            end
            i = fim + 1
            task.wait()
        end
    end)
end

local function AplicarOtimizacao()
    if otimizacaoAtiva then return end
    otimizacaoAtiva = true
    pcall(function()
        luzGuardada = {
            Qualidade = settings().Rendering.QualityLevel,
            Sombras = Lighting.GlobalShadows,
            FogEnd = Lighting.FogEnd,
            FogStart = Lighting.FogStart,
            Brilho = Lighting.Brightness,
            Ambiente = Lighting.Ambient,
            AmbienteExterno = Lighting.OutdoorAmbient,
            Difusa = Lighting.EnvironmentDiffuseScale,
            Especular = Lighting.EnvironmentSpecularScale,
            Efeitos = {},
            Terreno = {}
        }
        for _, eff in ipairs(Lighting:GetChildren()) do
            if eff:IsA("PostEffect") then
                luzGuardada.Efeitos[eff] = eff.Enabled
                eff.Enabled = false
            end
        end
        pcall(function() settings().Rendering.MeshPartDetail = Enum.MeshDetailLevel.Low end)
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        Lighting.FogStart = 9e9
        Lighting.Brightness = 2
        Lighting.Ambient = Color3.fromRGB(178, 178, 178)
        Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
        Lighting.EnvironmentDiffuseScale = 0
        Lighting.EnvironmentSpecularScale = 0
        local terreno = Workspace:FindFirstChildOfClass("Terrain")
        if terreno then
            luzGuardada.Terreno = {
                WaterWaveSize = terreno.WaterWaveSize,
                WaterWaveSpeed = terreno.WaterWaveSpeed,
                WaterReflectance = terreno.WaterReflectance,
                WaterTransparency = terreno.WaterTransparency,
                Decoration = terreno.Decoration
            }
            terreno.WaterWaveSize = 0
            terreno.WaterWaveSpeed = 0
            terreno.WaterReflectance = 0
            terreno.WaterTransparency = 1
            terreno.Decoration = false
        end
    end)

    if conexaoOtimizacao then conexaoOtimizacao:Disconnect() end
    conexaoOtimizacao = Workspace.DescendantAdded:Connect(function(obj)
        Enfileirar(obj)
        DrenarFila()
    end)

    if conexaoLuz then conexaoLuz:Disconnect() end
    conexaoLuz = Lighting.ChildAdded:Connect(function(eff)
        if otimizacaoAtiva and eff:IsA("PostEffect") then
            pcall(function() eff.Enabled = false end)
        end
    end)

    PassadaCompleta()
end

local function RemoverOtimizacao()
    if not otimizacaoAtiva then return end
    otimizacaoAtiva = false
    table.clear(filaOtimizacao)
    table.clear(naFila)
    if conexaoOtimizacao then
        conexaoOtimizacao:Disconnect()
        conexaoOtimizacao = nil
    end
    if conexaoLuz then
        conexaoLuz:Disconnect()
        conexaoLuz = nil
    end
    pcall(function()
        if luzGuardada then
            settings().Rendering.QualityLevel = luzGuardada.Qualidade
            Lighting.GlobalShadows = luzGuardada.Sombras
            Lighting.FogEnd = luzGuardada.FogEnd
            Lighting.FogStart = luzGuardada.FogStart
            Lighting.Brightness = luzGuardada.Brilho
            Lighting.Ambient = luzGuardada.Ambiente
            Lighting.OutdoorAmbient = luzGuardada.AmbienteExterno
            Lighting.EnvironmentDiffuseScale = luzGuardada.Difusa
            Lighting.EnvironmentSpecularScale = luzGuardada.Especificar
            for eff, estado in pairs(luzGuardada.Efeitos) do
                if eff and eff.Parent then eff.Enabled = estado end
            end
            local terreno = Workspace:FindFirstChildOfClass("Terrain")
            if terreno then
                for prop, valor in pairs(luzGuardada.Terreno) do terreno[prop] = valor end
            end
        end
    end)
    luzGuardada = nil
    RestaurarEmLotes()
end

RegistrarLimpeza(RemoverOtimizacao)

-- =========================================================
-- 13. INTERFACE
-- =========================================================
local gui = Instance.new("ScreenGui")
gui.Name = "AutoNatalUltimateSave"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 100
gui.Parent = Compat.Hud()

Conectar(gui.Destroying, function()
    interfaceAtiva = false
    LimparVisuais()
end)

local LARGURA, ALTURA = 232, 382

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, LARGURA, 0, ALTURA)
frame.Position = UDim2.new(0, 12, 0.5, -math.floor(ALTURA / 2))
frame.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
frame.BorderSizePixel = 0
frame.Active = true
frame.ClipsDescendants = true
frame.Parent = gui

local cFrame = Instance.new("UICorner")
cFrame.CornerRadius = UDim.new(0, 9)
cFrame.Parent = frame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(55, 65, 85)
stroke.Thickness = 1.5
stroke.Parent = frame

local header = Instance.new("TextButton")
header.Size = UDim2.new(1, 0, 0, 28)
header.BackgroundColor3 = Color3.fromRGB(26, 29, 38)
header.BorderSizePixel = 0
header.AutoButtonColor = false
header.Text = ""
header.Active = true
header.Parent = frame

local cHeader = Instance.new("UICorner")
cHeader.CornerRadius = UDim.new(0, 9)
cHeader.Parent = header

local titulo = Instance.new("TextLabel")
titulo.Size = UDim2.new(1, -70, 1, 0)
titulo.Position = UDim2.new(0, 12, 0, 0)
titulo.BackgroundTransparency = 1
titulo.Text = "≡  NATAL V7"
titulo.TextColor3 = Color3.fromRGB(120, 255, 160)
titulo.Font = Enum.Font.GothamBold
titulo.TextSize = 10
titulo.TextXAlignment = Enum.TextXAlignment.Left
titulo.Parent = header

local btnMin = Instance.new("TextButton")
btnMin.Size = UDim2.new(0, 26, 0, 22)
btnMin.Position = UDim2.new(1, -30, 0, 3)
btnMin.BackgroundColor3 = Color3.fromRGB(38, 43, 56)
btnMin.TextColor3 = Color3.fromRGB(255, 255, 255)
btnMin.Font = Enum.Font.GothamBold
btnMin.TextSize = 14
btnMin.Text = "-"
btnMin.Parent = header

local cMin = Instance.new("UICorner")
cMin.CornerRadius = UDim.new(0, 5)
cMin.Parent = btnMin

local arrastando, inicioArrasto, posArrasto = false, Vector2.zero, Vector2.zero

local function Clampar(x, y)
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(800, 400)
    x = math.clamp(x, -(frame.AbsoluteSize.X - 46), vp.X - 46)
    y = math.clamp(y, -(frame.AbsoluteSize.Y - 46), vp.Y - 46)
    return x, y
end

Conectar(header.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        arrastando = true
        inicioArrasto = Vector2.new(input.Position.X, input.Position.Y)
        posArrasto = Vector2.new(frame.AbsolutePosition.X, frame.AbsolutePosition.Y)
    end
end)

Conectar(UserInputService.InputChanged, function(input)
    if not arrastando then return end
    if input.UserInputType ~= Enum.UserInputType.MouseMovement
        and input.UserInputType ~= Enum.UserInputType.Touch then return end
    local d = Vector2.new(input.Position.X, input.Position.Y) - inicioArrasto
    local nx, ny = Clampar(posArrasto.X + d.X, posArrasto.Y + d.Y)
    frame.Position = UDim2.fromOffset(math.floor(nx), math.floor(ny))
end)

Conectar(UserInputService.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        arrastando = false
    end
end)

local lista = Instance.new("ScrollingFrame")
lista.Size = UDim2.new(1, 0, 1, -66)
lista.Position = UDim2.new(0, 0, 0, 28)
lista.BackgroundTransparency = 1
lista.BorderSizePixel = 0
lista.ScrollBarThickness = 3
lista.CanvasSize = UDim2.new(0, 0, 0, 0)
lista.AutomaticCanvasSize = Enum.AutomaticSize.Y
lista.Parent = frame

local pilhaUI = Instance.new("UIListLayout")
pilhaUI.Padding = UDim.new(0, 4)
pilhaUI.SortOrder = Enum.SortOrder.LayoutOrder
pilhaUI.Parent = lista

local padUI = Instance.new("UIPadding")
padUI.PaddingLeft = UDim.new(0, 8)
padUI.PaddingRight = UDim.new(0, 8)
padUI.PaddingTop = UDim.new(0, 4)
padUI.Parent = lista

local ordem = 0
local COR_ON = Color3.fromRGB(40, 150, 90)
local COR_OFF = Color3.fromRGB(45, 48, 58)
local COR_AZUL = Color3.fromRGB(45, 115, 200)
local COR_ROXO = Color3.fromRGB(72, 56, 122)
local COR_VERMELHO = Color3.fromRGB(190, 50, 58)

local function NovoBotao(texto, cor, altura)
    ordem = ordem + 1
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, altura or 26)
    b.BackgroundColor3 = cor or COR_OFF
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10
    b.Text = texto
    b.LayoutOrder = ordem
    b.Parent = lista
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = b
    return b
end

local rodape = Instance.new("Frame")
rodape.Size = UDim2.new(1, 0, 0, 36)
rodape.Position = UDim2.new(0, 0, 1, -36)
rodape.BackgroundTransparency = 1
rodape.Parent = frame

local lblStatus = Instance.new("TextLabel")
lblStatus.Size = UDim2.new(1, -16, 0, 12)
lblStatus.Position = UDim2.new(0, 8, 0, 0)
lblStatus.BackgroundTransparency = 1
lblStatus.TextColor3 = Color3.fromRGB(130, 235, 255)
lblStatus.Font = Enum.Font.GothamSemibold
lblStatus.TextSize = 9
lblStatus.TextXAlignment = Enum.TextXAlignment.Left
lblStatus.TextTruncate = Enum.TextTruncate.AtEnd
lblStatus.Text = "Status: Parado"
lblStatus.Parent = rodape

local lblDiag = Instance.new("TextLabel")
lblDiag.Size = UDim2.new(1, -16, 0, 11)
lblDiag.Position = UDim2.new(0, 8, 0, 12)
lblDiag.BackgroundTransparency = 1
lblDiag.TextColor3 = Color3.fromRGB(255, 190, 110)
lblDiag.Font = Enum.Font.Gotham
lblDiag.TextSize = 8
lblDiag.TextXAlignment = Enum.TextXAlignment.Left
lblDiag.TextTruncate = Enum.TextTruncate.AtEnd
lblDiag.Text = "FPS: --"
lblDiag.Parent = rodape

local lblCont = Instance.new("TextLabel")
lblCont.Size = UDim2.new(1, -16, 0, 11)
lblCont.Position = UDim2.new(0, 8, 0, 24)
lblCont.BackgroundTransparency = 1
lblCont.TextColor3 = Color3.fromRGB(190, 195, 210)
lblCont.Font = Enum.Font.Gotham
lblCont.TextSize = 9
lblCont.TextXAlignment = Enum.TextXAlignment.Left
lblCont.Text = ""
lblCont.Parent = rodape

local function AtualizarContadorUI()
    lblCont.Text = "P: " .. Config.PresentesNoServerAtual .. " | Total: " .. Config.TotalPresentesGeral
end
AtualizarContadorUI()

Conectar(btnMin.MouseButton1Click, function()
    local mini = frame.Size.Y.Offset <= 28
    frame.Size = mini and UDim2.new(0, LARGURA, 0, ALTURA) or UDim2.new(0, LARGURA, 0, 28)
    btnMin.Text = mini and "-" or "+"
end)

local function Notificar(texto, duracao)
    local n = Instance.new("TextLabel")
    n.Size = UDim2.new(0, 250, 0, 32)
    n.Position = UDim2.new(0.5, -125, 0, 40)
    n.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
    n.TextColor3 = Color3.fromRGB(140, 255, 180)
    n.Font = Enum.Font.GothamBold
    n.TextSize = 10
    n.TextWrapped = true
    n.Text = texto
    n.ZIndex = 60
    n.Parent = gui
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = n
    task.delay(duracao or 3, function()
        if not n.Parent then return end
        pcall(function()
            TweenService:Create(n, TweenInfo.new(0.4), {BackgroundTransparency = 1, TextTransparency = 1}):Play()
        end)
        task.wait(0.5)
        if n.Parent then n:Destroy() end
    end)
end

local function Alertar(origem, msg)
    local texto = "[" .. origem .. "] " .. tostring(msg)
    if texto == ultimoErroCompleto then return end
    ultimoErroCompleto = texto
    horaUltimoErro = os.clock()
    stroke.Color = Color3.fromRGB(255, 65, 65)
    lblDiag.TextColor3 = Color3.fromRGB(255, 90, 90)
    lblDiag.Text = "ERRO: " .. texto:sub(1, 54)
    Notificar(texto, 6)
end

local function Status(t)
    lblStatus.Text = t
end

-- =========================================================
-- 14. PERSONAGEM
-- =========================================================
local conexaoPartesChar = nil

local function RegistrarPartesChar(char)
    if conexaoPartesChar then
        conexaoPartesChar:Disconnect()
        conexaoPartesChar = nil
    end
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") then pcall(function() d.CanCollide = false end) end
    end
    conexaoPartesChar = char.DescendantAdded:Connect(function(d)
        if d:IsA("BasePart") then pcall(function() d.CanCollide = false end) end
    end)
end

local function ResetarEstado()
    Voo.Limpar()
    cframeGrupoTravado = nil
    alvoMouseCFrame = nil
    alvoMousePart = nil
    esperandoCaixaQuebrar = false
    boxAlvoAtual = nil
    partAlvoAtual = nil
    tentativasCaixa = 0
    GENV.IndoParaFruta = false
    indoParaFruta = nil
end

Conectar(lp.CharacterAdded, function(newChar)
    reconectandoAgora = false
    ResetarEstado()
    proximaTentativaEquipar = 0
    RegistrarPartesChar(newChar)
    if GENV.AutoNatalAtivo then
        Status("Status: Renascendo")
        local hrp = newChar:WaitForChild("HumanoidRootPart", 7)
        local hum = newChar:WaitForChild("Humanoid", 7)
        if hrp and hum then
            task.wait(0.7)
            if GENV.AutoNatalAtivo and Vivo() then
                Status("Status: Retomando")
                pcall(function()
                    local c = CommF()
                    if c then c:InvokeServer("Buso") end
                end)
            end
        end
    end
end)

if lp.Character then RegistrarPartesChar(lp.Character) end

-- =========================================================
-- 15. NPCs
-- =========================================================
local cacheListaNPC = {t = 0, lista = {}}

local function RemoverStun(npc)
    if not npc then return end
    local est = estadoNPC[npc]
    estadoNPC[npc] = nil
    pcall(function()
        local nHrp = npc:FindFirstChild("HumanoidRootPart")
        local nHum = npc:FindFirstChildOfClass("Humanoid")
        if nHrp then
            for _, nome in ipairs({"NatalMobLockBP", "NatalMobLockBV"}) do
                local o = nHrp:FindFirstChild(nome)
                if o then o:Destroy() end
            end
            if est and est.tamanho then nHrp.Size = est.tamanho end
            nHrp.Anchored = est and est.ancorado or false
        end
        if nHum then
            nHum.PlatformStand = false
            if est then
                nHum.WalkSpeed = est.velocidade or 16
                nHum.JumpPower = est.pulo or 50
            end
        end
    end)
end

local function ApagarRegistroNPC(npc, contar)
    if not npc then return end
    if npcsDaMinhaCaixa[npc] then
        npcsDaMinhaCaixa[npc] = nil
        if contar then
            Config.TotalNPCsGeral = Config.TotalNPCsGeral + 1
            SolicitarSalvamento()
        end
    end
    RemoverStun(npc)
    cacheListaNPC.t = 0
end

local function RemoverTodosStuns()
    for npc in pairs(npcsDaMinhaCaixa) do RemoverStun(npc) end
    table.clear(npcsDaMinhaCaixa)
    table.clear(estadoNPC)
    cacheListaNPC.lista = {}
    cacheListaNPC.t = 0
end

RegistrarLimpeza(RemoverTodosStuns)

local function TentarCapturarSpawnDaCaixa(npc)
    if not GENV.AutoNatalAtivo then return end
    if not npc or not npc:IsA("Model") or npc == lp.Character then return end
    if npcsDaMinhaCaixa[npc] then return end

    local janela = esperandoCaixaQuebrar
        or (posCaixaQuebrada ~= nil and (tick() - horaCaixaQuebrada) <= 2.4)
    if not janela then return end

    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    local nHrp = npc:WaitForChild("HumanoidRootPart", 1.4)
    local hum = npc:FindFirstChildOfClass("Humanoid") or npc:WaitForChild("Humanoid", 1.4)
    if not nHrp or not hum or hum.Health <= 0 then return end

    local ref = posCaixaQuebrada or (hrp and hrp.Position)
    if not ref then return end

    if (nHrp.Position - ref).Magnitude <= RAIO_SPAWN_CAIXA then
        npcsDaMinhaCaixa[npc] = true
        cacheListaNPC.t = 0
        Conectar(hum.Died, function() ApagarRegistroNPC(npc, true) end)
    end
end

task.spawn(function()
    while Vivo() do
        local enemies = Workspace:FindFirstChild("Enemies") or Workspace:WaitForChild("Enemies", 20)
        if not Vivo() then break end
        if enemies then
            local a = enemies.ChildAdded:Connect(TentarCapturarSpawnDaCaixa)
            local r = enemies.ChildRemoved:Connect(function(c)
                if npcsDaMinhaCaixa[c] then ApagarRegistroNPC(c, true) end
            end)
            while Vivo() and enemies.Parent do task.wait(2) end
            a:Disconnect()
            r:Disconnect()
        else
            task.wait(2)
        end
    end
end)

local function NPCsVivos()
    local agora = os.clock()
    if (agora - cacheListaNPC.t) < TTL_LISTA_NPC then return cacheListaNPC.lista end
    cacheListaNPC.t = agora
    local vivos = {}
    for npc in pairs(npcsDaMinhaCaixa) do
        local hum = npc and npc:FindFirstChildOfClass("Humanoid")
        local nHrp = npc and npc:FindFirstChild("HumanoidRootPart")
        if npc and npc.Parent and hum and hum.Health > 0 and nHrp then
            vivos[#vivos + 1] = npc
        else
            ApagarRegistroNPC(npc, hum and hum.Health <= 0)
        end
    end
    cacheListaNPC.lista = vivos
    return vivos
end

-- =========================================================
-- 16. SESSÃO E REMOTES
-- =========================================================
local SessaoID = nil

local function ObterSessaoID()
    if SessaoID then return SessaoID end
    pcall(function()
        if not getrenv or not getupvalues then return end
        local g = getrenv()._G
        local sendHits = g and g.SendHitsToServer
        if not sendHits then return end
        local thread = getupvalues(sendHits)[1]
        if not thread then return end
        SessaoID = tostring(lp.UserId):sub(2, 4) .. tostring(thread):sub(10, 15)
    end)
    return SessaoID
end

task.spawn(function()
    while Vivo() do
        task.wait(25)
        if not Vivo() then break end
        SessaoID = nil
        ObterSessaoID()
    end
end)

local cacheRemotes, cacheRemotesTempo = nil, 0

local function ObterRemotes()
    if cacheRemotes and (os.clock() - cacheRemotesTempo) < 5 then return cacheRemotes end
    cacheRemotesTempo = os.clock()
    local m = ReplicatedStorage:FindFirstChild("Modules")
    local n = m and m:FindFirstChild("Net")
    cacheRemotes = {
        attack = n and n:FindFirstChild("RE/RegisterAttack"),
        hit = n and n:FindFirstChild("RE/RegisterHit")
    }
    return cacheRemotes
end

local function PrepararExtras(lista)
    local e = {}
    for _, o in ipairs(lista) do
        local h = o:FindFirstChild("HumanoidRootPart")
        if h then e[#e + 1] = {o, h} end
    end
    return e
end

local function DispararHitEmTodos(lista, extras)
    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return end
    local r = ObterRemotes()
    if not r.attack or not r.hit then return end
    lista = lista or NPCsVivos()
    if #lista == 0 then return end
    extras = extras or PrepararExtras(lista)
    local sessao = ObterSessaoID()
    r.attack:FireServer(0.4 + math.random() * 0.04)
    for _, npc in ipairs(lista) do
        local h = npc:FindFirstChild("HumanoidRootPart")
        if h then
            if sessao then r.hit:FireServer(h, extras, nil, sessao) else r.hit:FireServer(h, extras) end
        end
    end
end

-- =========================================================
-- 17. STUN
-- =========================================================
local function AplicarStunCompleto(npc)
    if not cframeGrupoTravado then return end
    local nHrp = npc:FindFirstChild("HumanoidRootPart")
    local nHum = npc:FindFirstChildOfClass("Humanoid")
    if not nHrp or not nHum or nHum.Health <= 0 then return end
    if estadoNPC[npc] and estadoNPC[npc].aplicado then return end
    local est = {}
    estadoNPC[npc] = est
    pcall(function()
        est.tamanho = nHrp.Size
        est.ancorado = nHrp.Anchored
        est.velocidade = nHum.WalkSpeed
        est.pulo = nHum.JumpPower
        nHum.WalkSpeed = 0
        nHum.JumpPower = 0
        nHum.AutoRotate = false
        nHum.PlatformStand = true
        nHum:ChangeState(Enum.HumanoidStateType.Physics)
        nHrp.CanCollide = false
        if nHrp.Size ~= Vector3.new(32, 32, 32) then nHrp.Size = Vector3.new(32, 32, 32) end
        nHrp.AssemblyLinearVelocity = Vector3.zero
        nHrp.AssemblyAngularVelocity = Vector3.zero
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
        est.aplicado = true
    end)
end

local function ManutencaoNPCs()
    if not cframeGrupoTravado then return end
    local lista = NPCsVivos()
    if #lista == 0 then return end
    local orc = Perf.Cfg().orcamentoNPC
    for _, npc in ipairs(lista) do
        if orc <= 0 then break end
        local nHrp = npc:FindFirstChild("HumanoidRootPart")
        if nHrp then
            local est = estadoNPC[npc]
            local desvio = (nHrp.Position - cframeGrupoTravado.Position).Magnitude
            if not est or not est.aplicado then
                orc -= 1
                AplicarStunCompleto(npc)
            elseif desvio > DESVIO_REANCORAR then
                orc -= 1
                pcall(function()
                    local bp = nHrp:FindFirstChild("NatalMobLockBP")
                    if bp then bp.Position = cframeGrupoTravado.Position end
                    nHrp.CFrame = cframeGrupoTravado
                end)
            end
        end
    end
end

local function DefinirGrupoTravado(lista)
    if #lista == 0 then
        cframeGrupoTravado = nil
        return
    end
    if cframeGrupoTravado then return end
    local h = lista[1]:FindFirstChild("HumanoidRootPart")
    if h then
        cframeGrupoTravado = CFrame.new(h.Position)
        Compat.PropriedadeOculta(lp, "SimulationRadius", math.huge)
    end
end

local ultimoCicloNPC = 0

Conectar(RunService.Stepped, function()
    if not GENV.AutoNatalAtivo then return end
    local agora = os.clock()
    if (agora - ultimoCicloNPC) < Perf.Cfg().reancorar then return end
    ultimoCicloNPC = agora
    local lista = NPCsVivos()
    if #lista == 0 then
        cframeGrupoTravado = nil
        return
    end
    DefinirGrupoTravado(lista)
    ManutencaoNPCs()
end)

-- =========================================================
-- 18. PRESENTES
-- =========================================================
local refreshSujo = false
local function MarcarSujo() refreshSujo = true end

local function TemNomeDePresente(nome)
    local n = string.lower(nome)
    for _, alvo in ipairs(NOMES_PRESENTE) do
        if string.find(n, alvo, 1, true) then return true end
    end
    return false
end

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

local function PresenteAindaFechado(box)
    if not box or not box.Parent then return false end
    if presentesAbertosCache[box] then return false end
    if not TemNomeDePresente(box.Name) then return false end
    if box:GetAttribute("Opened") == true or box:GetAttribute("Broken") == true
        or box:GetAttribute("Open") == true then
        presentesAbertosCache[box] = true
        return false
    end
    local p = ObterBasePartReal(box)
    if not p or not p.Parent then return false end
    return true
end

local function PresenteJaQuebrou(box)
    if not box or not box.Parent then return true end
    if presentesAbertosCache[box] then return true end
    if not TemNomeDePresente(box.Name) then return true end
    if box:GetAttribute("Opened") == true or box:GetAttribute("Broken") == true
        or box:GetAttribute("Open") == true then return true end
    for _, d in ipairs(box:GetChildren()) do
        local n = string.lower(d.Name)
        if n == "opened" or n == "broken" or n == "open" or n == "aberto" then return true end
    end
    return false
end

local function RemoverPresente(obj)
    if presentesVivos[obj] then
        presentesVivos[obj] = nil
        totalPresentesVivos = math.max(totalPresentesVivos - 1, 0)
        if espMap[obj] then
            pcall(function() espMap[obj]:Destroy() end)
            espMap[obj] = nil
        end
    end
end

local function ApagarPresenteAberto(box)
    if not box then return end
    presentesAbertosCache[box] = true
    RemoverPresente(box)
end

local function RegistrarPresente(obj)
    if not obj or presentesVivos[obj] then return end
    if not obj:IsDescendantOf(Workspace) then return end
    if not PresenteAindaFechado(obj) then return end
    presentesVivos[obj] = {part = ObterBasePartReal(obj)}
    totalPresentesVivos = totalPresentesVivos + 1
    MarcarSujo()
end

local conexaoNovos, conexaoSaida

local function LigarRegistroPresentes()
    if conexaoNovos then conexaoNovos:Disconnect() end
    if conexaoSaida then conexaoSaida:Disconnect() end
    conexaoNovos = Workspace.DescendantAdded:Connect(function(desc)
        if TemNomeDePresente(desc.Name) then
            RegistrarPresente(desc)
            return
        end
        if desc:IsA("BasePart") then
            local atual, voltas = desc.Parent, 0
            while atual and atual ~= Workspace and voltas < 4 do
                local info = presentesVivos[atual]
                if info then
                    if not info.part then
                        info.part = desc
                        MarcarSujo()
                    end
                    break
                end
                atual = atual.Parent
                voltas = voltas + 1
            end
        end
    end)
    conexaoSaida = Workspace.DescendantRemoving:Connect(function(desc)
        if presentesVivos[desc] then RemoverPresente(desc) end
    end)
    RegistrarLimpeza(function()
        if conexaoNovos then conexaoNovos:Disconnect() end
        if conexaoSaida then conexaoSaida:Disconnect() end
    end)
end

LigarRegistroPresentes()

task.spawn(function()
    local descs = Workspace:GetDescendants()
    local i = 1
    while i <= #descs and Vivo() do
        local fim = math.min(i + 399, #descs)
        for k = i, fim do
            if TemNomeDePresente(descs[k].Name) then RegistrarPresente(descs[k]) end
        end
        i = fim + 1
        task.wait()
    end
end)

task.spawn(function()
    while Vivo() do
        task.wait(1.5)
        if not Vivo() then break end
        for _, c in ipairs(Workspace:GetChildren()) do
            local n = string.lower(c.Name)
            if c:IsA("Folder") and (string.find(n, "gift") or string.find(n, "present")) then
                for _, obj in ipairs(c:GetChildren()) do
                    if not presentesVivos[obj] then RegistrarPresente(obj) end
                end
            end
        end
    end
end)

-- =========================================================
-- 19. ESP DE PRESENTES
-- =========================================================
local LIMITE_ESP = 40
local pool = {}
for i = 1, LIMITE_ESP do pool[i] = {box = nil, part = nil, dist = math.huge} end

local function ValidoESP(obj, part)
    if not obj or not obj.Parent or not part or not part.Parent then return false end
    if presentesAbertosCache[obj] then return false end
    if not TemNomeDePresente(obj.Name) then return false end
    if obj:GetAttribute("Opened") == true or obj:GetAttribute("Broken") == true then return false end
    return true
end

local function AtualizarLocaisEEsp()
    if not ExecucaoAtiva() then return end
    local ok, err = pcall(function()
        local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")

        for obj, bb in pairs(espMap) do
            local info = presentesVivos[obj]
            if not info or not ValidoESP(obj, info.part) then
                pcall(function() bb:Destroy() end)
                espMap[obj] = nil
            end
        end

        if not GENV.AutoNatalAtivo then return end

        local limite = math.min(Perf.Cfg().limiteEsp, LIMITE_ESP)
        local qtd = 0

        for obj, info in pairs(presentesVivos) do
            local part = info.part
            if ValidoESP(obj, part) then
                local dist = hrp and (hrp.Position - part.Position).Magnitude or 0
                local baixo, alto = 1, qtd
                while baixo <= alto do
                    local meio = math.floor((baixo + alto) / 2)
                    if pool[meio].dist <= dist then baixo = meio + 1 else alto = meio - 1 end
                end
                if baixo <= limite then
                    if qtd < limite then qtd = qtd + 1 end
                    for i = qtd, baixo + 1, -1 do
                        pool[i].box = pool[i - 1].box
                        pool[i].part = pool[i - 1].part
                        pool[i].dist = pool[i - 1].dist
                    end
                    pool[baixo].box = obj
                    pool[baixo].part = part
                    pool[baixo].dist = dist
                end
            end
        end

        for i = qtd + 1, LIMITE_ESP do
            pool[i].box = nil
            pool[i].part = nil
            pool[i].dist = math.huge
        end

        for obj, bb in pairs(espMap) do
            local sel = false
            for i = 1, qtd do
                if pool[i].box == obj then
                    sel = true
                    break
                end
            end
            if not sel then
                pcall(function() bb:Destroy() end)
                espMap[obj] = nil
            end
        end

        if ultimoErroCompleto == "" or (os.clock() - horaUltimoErro) > 6 then
            ultimoErroCompleto = ""
            lblDiag.Text = string.format("FPS: %d | %s | %s | %s",
                math.floor(Perf.fps), nivelClique, ESTILOS[GENV.ArmaNatal] or "?", Compat.Executor)
            lblDiag.TextColor3 = Color3.fromRGB(255, 190, 110)
        end

        for i = 1, qtd do
            local box, part = pool[i].box, pool[i].part
            local bb = espMap[box]
            if not bb then
                bb = Instance.new("BillboardGui")
                bb.Size = UDim2.new(0, 100, 0, 18)
                bb.StudsOffset = Vector3.new(0, 3, 0)
                bb.AlwaysOnTop = true
                bb.Parent = part
                local lbl = Instance.new("TextLabel")
                lbl.Name = "D"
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
            local lbl = bb:FindFirstChild("D")
            if lbl and hrp then
                local t = "[" .. math.floor((hrp.Position - part.Position).Magnitude) .. "m]"
                if lbl.Text ~= t then lbl.Text = t end
            end
        end
    end)
    if not ok then Alertar("ESP", err) end
end

task.spawn(function()
    while ExecucaoAtiva() do
        if refreshSujo then
            refreshSujo = false
            AtualizarLocaisEEsp()
            task.wait(0.05)
        else
            task.wait(Perf.Cfg().esp)
            if ExecucaoAtiva() then AtualizarLocaisEEsp() end
        end
    end
end)

-- =========================================================
-- 20. ESP DE FRUTAS
-- =========================================================
local RARIDADES = {
    {"kitsune", "MITICA", Color3.fromRGB(255, 90, 190)}, {"dragon", "MITICA", Color3.fromRGB(255, 90, 190)},
    {"leopard", "MITICA", Color3.fromRGB(255, 90, 190)}, {"yeti", "MITICA", Color3.fromRGB(255, 90, 190)},
    {"gas", "MITICA", Color3.fromRGB(255, 90, 190)}, {"dough", "MITICA", Color3.fromRGB(255, 90, 190)},
    {"venom", "MITICA", Color3.fromRGB(255, 90, 190)}, {"spirit", "MITICA", Color3.fromRGB(255, 90, 190)},
    {"control", "MITICA", Color3.fromRGB(255, 90, 190)}, {"shadow", "MITICA", Color3.fromRGB(255, 90, 190)},
    {"mammoth", "MITICA", Color3.fromRGB(255, 90, 190)}, {"rex", "MITICA", Color3.fromRGB(255, 90, 190)},
    {"quake", "LENDARIA", Color3.fromRGB(255, 200, 60)}, {"gravity", "LENDARIA", Color3.fromRGB(255, 200, 60)},
    {"paw", "LENDARIA", Color3.fromRGB(255, 200, 60)}, {"portal", "LENDARIA", Color3.fromRGB(255, 200, 60)},
    {"rumble", "LENDARIA", Color3.fromRGB(255, 200, 60)}, {"blizzard", "LENDARIA", Color3.fromRGB(255, 200, 60)},
    {"phoenix", "LENDARIA", Color3.fromRGB(255, 200, 60)}, {"sound", "LENDARIA", Color3.fromRGB(255, 200, 60)},
    {"spider", "LENDARIA", Color3.fromRGB(255, 200, 60)}, {"buddha", "LENDARIA", Color3.fromRGB(255, 200, 60)},
    {"love", "LENDARIA", Color3.fromRGB(255, 200, 60)}, {"magma", "RARA", Color3.fromRGB(90, 170, 255)},
    {"barrier", "RARA", Color3.fromRGB(90, 170, 255)}, {"ghost", "RARA", Color3.fromRGB(90, 170, 255)},
    {"light", "RARA", Color3.fromRGB(90, 170, 255)}, {"rubber", "RARA", Color3.fromRGB(90, 170, 255)},
    {"diamond", "RARA", Color3.fromRGB(90, 170, 255)}, {"dark", "RARA", Color3.fromRGB(90, 170, 255)},
    {"sand", "RARA", Color3.fromRGB(90, 170, 255)}, {"ice", "RARA", Color3.fromRGB(90, 170, 255)},
    {"falcon", "RARA", Color3.fromRGB(90, 170, 255)}, {"flame", "COMUM", Color3.fromRGB(210, 210, 210)},
    {"spike", "COMUM", Color3.fromRGB(210, 210, 210)}, {"smoke", "COMUM", Color3.fromRGB(210, 210, 210)},
    {"bomb", "COMUM", Color3.fromRGB(210, 210, 210)}, {"spring", "COMUM", Color3.fromRGB(210, 210, 210)},
    {"chop", "COMUM", Color3.fromRGB(210, 210, 210)}, {"spin", "COMUM", Color3.fromRGB(210, 210, 210)},
    {"rocket", "COMUM", Color3.fromRGB(210, 210, 210)}
}

local function ObterRaridade(nome)
    local n = string.lower(nome)
    for _, item in ipairs(RARIDADES) do
        if string.find(n, item[1], 1, true) then return item[2], item[3] end
    end
    return "FRUTA", Color3.fromRGB(220, 220, 220)
end

local function DirecaoFlecha(de, para)
    local dir = Vector3.new(para.X - de.X, 0, para.Z - de.Z)
    if dir.Magnitude < 0.05 then return "•" end
    local cam = Workspace.CurrentCamera
    if not cam then return "•" end
    local look = cam.CFrame.LookVector
    local flat = Vector3.new(look.X, 0, look.Z)
    if flat.Magnitude < 0.05 then flat = Vector3.new(0, 0, -1) end
    local ang = math.deg(math.atan2(flat:Cross(dir).Y, flat:Dot(dir)))
    if ang > -22.5 and ang <= 22.5 then return "↑"
    elseif ang > 22.5 and ang <= 67.5 then return "↖"
    elseif ang > 67.5 and ang <= 112.5 then return "←"
    elseif ang > 112.5 and ang <= 157.5 then return "↙"
    elseif ang > 157.5 or ang <= -157.5 then return "↓"
    elseif ang > -67.5 and ang <= -22.5 then return "↗"
    elseif ang > -112.5 and ang <= -67.5 then return "→"
    else return "↘" end
end

local function ParteDaFruta(obj)
    if not obj or not obj.Parent then return nil end
    if obj:IsA("BasePart") then return obj end
    if obj:IsA("Model") then
        local h = obj:FindFirstChild("Handle")
        if h and h:IsA("BasePart") then return h end
        for _, d in ipairs(obj:GetDescendants()) do
            if d:IsA("BasePart") then return d end
        end
    end
    return nil
end

local function EhFruta(obj)
    if not obj or not obj.Parent then return false end
    if obj == lp.Character or obj:IsA("Tool") then return false end
    if not (obj:IsA("Model") or obj:IsA("BasePart")) then return false end
    local n = string.lower(obj.Name)
    if not (string.find(n, "fruit") or string.find(n, "fruta")) then return false end
    for _, ex in ipairs({"dealer", "gacha", "spawner", "shop", "stand", "vendor", "citizen", "blox fruit"}) do
        if string.find(n, ex) then return false end
    end
    if not obj:FindFirstChild("Handle") then
        if not obj:FindFirstChildOfClass("ProximityPrompt")
            and not obj:GetAttribute("FruitId") and not obj:GetAttribute("Fruit") then
            return false
        end
    end
    return true
end

local function VoarAteFruta(obj)
    local info = frutasConhecidas[obj]
    if not info or not info.part or not info.part.Parent then return end
    GENV.IndoParaFruta = true
    indoParaFruta = obj

    task.spawn(function()
        while GENV.IndoParaFruta and indoParaFruta == obj and Vivo() do
            local char = lp.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if not hrp or not hum or hum.Health <= 0 or not info.part.Parent then break end
            local alvo = info.part.Position + Vector3.new(0, 3.2, 0)
            if (alvo - hrp.Position).Magnitude <= 4 then
                Voo.Travar(alvo, info.part.Position)
                break
            end
            Voo.Ir(alvo, info.part.Position, VELOCIDADE_FRUTA)
            task.wait(0.05)
        end
        while GENV.IndoParaFruta and indoParaFruta == obj and Vivo() do
            local char = lp.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if not hrp or not info.part.Parent then break end
            Voo.Travar(info.part.Position + Vector3.new(0, 3.2, 0), info.part.Position)
            task.wait(0.06)
        end
    end)
end

local function RemoverFruta(obj, motivo)
    local info = frutasConhecidas[obj]
    if not info then return end
    frutasConhecidas[obj] = nil
    totalFrutasConhecidas = math.max(totalFrutasConhecidas - 1, 0)
    if info.bb then pcall(function() info.bb:Destroy() end) end
    if indoParaFruta == obj then
        indoParaFruta = nil
        GENV.IndoParaFruta = false
        if motivo then Status("Status: " .. motivo) end
    end
end

local function CriarEspFruta(obj, part)
    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.new(0, 220, 0, 30)
    bb.StudsOffset = Vector3.new(0, 3.4, 0)
    bb.AlwaysOnTop = true
    bb.MaxDistance = 6000
    bb.Parent = part
    local tit = Instance.new("TextLabel")
    tit.Name = "T"
    tit.Size = UDim2.new(1, 0, 0, 15)
    tit.BackgroundTransparency = 1
    tit.TextStrokeTransparency = 0.15
    tit.Font = Enum.Font.GothamBold
    tit.TextSize = 11
    tit.Text = obj.Name
    tit.Parent = bb
    local inf = Instance.new("TextLabel")
    inf.Name = "I"
    inf.Size = UDim2.new(0, 0, 0, 13)
    inf.Position = UDim2.new(0, 0, 0, 15)
    inf.BackgroundTransparency = 1
    inf.TextColor3 = Color3.fromRGB(255, 255, 255)
    inf.TextStrokeTransparency = 0.15
    inf.Font = Enum.Font.GothamSemibold
    inf.TextSize = 10
    inf.Text = "--"
    inf.Parent = bb
    return bb
end

local contadorScan = 0
local LIMITE_FRUTAS = 12

local function AtualizarFrutas()
    if not ExecucaoAtiva() or not espFrutasAtivo then return end
    local ok, err = pcall(function()
        local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        for obj, info in pairs(frutasConhecidas) do
            if not obj.Parent or not info.part or not info.part.Parent then
                RemoverFruta(obj, "Fruta pega — retomando")
            end
        end
        contadorScan = contadorScan + 1
        if contadorScan % 4 == 0 or totalFrutasConhecidas == 0 then
            local function avaliar(obj)
                if frutasConhecidas[obj] or totalFrutasConhecidas >= LIMITE_FRUTAS then return end
                if not EhFruta(obj) then return end
                local part = ParteDaFruta(obj)
                if not part then return end
                frutasConhecidas[obj] = {part = part, bb = CriarEspFruta(obj, part)}
                totalFrutasConhecidas = totalFrutasConhecidas + 1
            end
            for _, c in ipairs(Workspace:GetChildren()) do avaliar(c) end
        end
        for obj, info in pairs(frutasConhecidas) do
            local part = info.part
            if part and part.Parent and info.bb and info.bb.Parent then
                local pos = part.Position
                local d = hrp and math.floor((hrp.Position - pos).Magnitude) or 0
                local rar, cor = ObterRaridade(obj.Name)
                local t = obj.Name .. "  [" .. rar .. "]"
                local iT = DirecaoFlecha(hrp and hrp.Position or pos, pos) .. " " .. d .. "m"
                if info.bb.T.Text ~= t then info.bb.T.Text = t end
                if info.bb.T.TextColor3 ~= cor then info.bb.T.TextColor3 = cor end
                if info.bb.I.Text ~= iT then info.bb.I.Text = iT end
            end
        end
    end)
    if not ok then Alertar("Frutas", err) end
end

task.spawn(function()
    while ExecucaoAtiva() do
        task.wait(Perf.Cfg().frutas)
        if ExecucaoAtiva() then AtualizarFrutas() end
    end
end)

-- =========================================================
-- 21. VOO ESTÁVEL COM YAW TRAVADO
-- =========================================================
local Voo = {
    alvoPos = nil,
    olharPos = nil,
    trava = nil,
    yaw = 0,
    velocidade = VELOCIDADE_VOO
}

local function YawDe(de, para)
    local d = Vector3.new(para.X - de.X, 0, para.Z - de.Z)
    if d.Magnitude < 0.15 then return nil end
    return math.atan2(-d.X, -d.Z)
end

local function AproximarAngulo(atual, alvo, passo)
    local dif = (alvo - atual + math.pi) % (2 * math.pi) - math.pi
    return atual + dif * math.clamp(passo, 0, 1)
end

local function CFrameYaw(pos, yaw)
    return CFrame.new(pos) * CFrame.Angles(0, yaw, 0)
end

function Voo.Ir(pos, olhar, vel)
    if not pos then return end
    Voo.alvoPos = pos
    Voo.olharPos = olhar or pos
    Voo.velocidade = vel or VELOCIDADE_VOO
    Voo.trava = nil
end

function Voo.Travar(pos, olhar)
    if not pos then return end
    local y = (olhar and YawDe(pos, olhar)) or Voo.yaw
    Voo.alvoPos = nil
    Voo.olharPos = nil
    Voo.yaw = y
    Voo.trava = CFrameYaw(pos, y)
end

function Voo.Limpar()
    Voo.alvoPos = nil
    Voo.olharPos = nil
    Voo.trava = nil
end

local function MoverPara(pos, olhar)
    if not pos then return end
    if Voo.alvoPos then
        if (Voo.alvoPos - pos).Magnitude < REEMIRAR then return end
    elseif Voo.trava then
        if (Voo.trava.Position - pos).Magnitude < 1.5 then return end
    end
    Voo.Ir(pos, olhar)
end

local ultimoPassoVoo = 0

Conectar(RunService.Heartbeat, function(dt)
    if not ExecucaoAtiva() then return end
    local agora = os.clock()
    if (agora - ultimoPassoVoo) < INTERVALO_VOO then return end
    ultimoPassoVoo = agora
    if dt <= 0 then return end

    local ok, err = pcall(function()
        local char = lp.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")

        if not GENV.AutoNatalAtivo or not hrp or not hum or hum.Health <= 0 then
            Voo.Limpar()
            if hum and hum.PlatformStand then hum.PlatformStand = false end
            return
        end

        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        if not hum.PlatformStand then hum.PlatformStand = true end

        if Voo.alvoPos then
            local delta = Voo.alvoPos - hrp.Position
            local dist = delta.Magnitude
            local passo = Voo.velocidade * dt

            if dist <= math.max(passo, DISTANCIA_CHEGADA) then
                Voo.Travar(Voo.alvoPos, Voo.olharPos)
                hrp.CFrame = Voo.trava
                return
            end

            local freio = math.clamp(dist / 28, 0.32, 1)
            local nova = hrp.Position + delta.Unit * passo * freio
            local yawAlvo = YawDe(nova, Voo.olharPos)
            if yawAlvo then
                Voo.yaw = AproximarAngulo(Voo.yaw, yawAlvo, dt * 9)
            end
            hrp.CFrame = CFrameYaw(nova, Voo.yaw)
        elseif Voo.trava then
            hrp.CFrame = CFrameYaw(hrp.Position, Voo.yaw)
        end
    end)
    if not ok then Alertar("Voo", err) end
end)

-- =========================================================
-- 22. HAKI E EQUIPAMENTO POR SLOT
-- =========================================================
local function TemClickUtil(tool)
    if not tool then return false end
    if tool:FindFirstChild("LeftClickRemote") then return true end
    for _, d in ipairs(tool:GetChildren()) do
        if d:IsA("RemoteEvent") and string.find(string.lower(d.Name), "click") then return true end
    end
    return false
end

local function EhFrutaEquipada()
    local char = lp.Character
    local tool = char and char:FindFirstChildOfClass("Tool")
    return tool ~= nil and tool.ToolTip == "Fruit"
end

local function FrutaNaMochila()
    local bp = lp:FindFirstChild("Backpack")
    if not bp then return nil end
    local reserva = nil
    for _, item in ipairs(bp:GetChildren()) do
        if item:IsA("Tool") and item.ToolTip == "Fruit" then
            if TemClickUtil(item) then return item end
            reserva = reserva or item
        end
    end
    return reserva
end

local function PressionarSlot(n)
    local tecla = TECLAS_SLOT[n]
    if not tecla then return false end
    local ok = pcall(function()
        VirtualInputManager:SendKeyEvent(true, tecla, false, game)
        task.wait(0.06)
        VirtualInputManager:SendKeyEvent(false, tecla, false, game)
    end)
    return ok
end

local function ClicarSlotHotbar(n)
    local main = playerGui:FindFirstChild("Main")
    if not main then return false end
    local hotbar = main:FindFirstChild("Hotbar")
        or main:FindFirstChild("HotbarFrames")
        or main:FindFirstChild("HotbarFrame")
    local procurar = hotbar or main
    for _, obj in ipairs(procurar:GetDescendants()) do
        if obj:IsA("GuiButton") and obj.Visible then
            local idx = tonumber((obj.Name:match("%d+")) or "")
            local texto = tonumber((tostring(obj.Text):match("%d+")))
            if idx == n or texto == n then
                Compat.Sinal(obj.MouseButton1Down)
                Compat.Sinal(obj.MouseButton1Up)
                Compat.Sinal(obj.MouseButton1Click)
                return true
            end
        end
    end
    return false
end

local function EquiparFruta()
    local char = lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end

    local equipada = char:FindFirstChildOfClass("Tool")
    if equipada and equipada.ToolTip == "Fruit" and TemClickUtil(equipada) then return end

    local agora = os.clock()
    if agora < proximaTentativaEquipar then return end
    proximaTentativaEquipar = agora + ESPERA_EQUIPAR

    if PressionarSlot(Config.SlotFruta) then
        task.wait(0.12)
        equipada = char:FindFirstChildOfClass("Tool")
        if equipada and equipada.ToolTip == "Fruit" then return end
    end

    if ClicarSlotHotbar(Config.SlotFruta) then
        task.wait(0.12)
        equipada = char:FindFirstChildOfClass("Tool")
        if equipada and equipada.ToolTip == "Fruit" then return end
    end

    local fruta = FrutaNaMochila()
    if fruta then pcall(function() hum:EquipTool(fruta) end) end
end

local function EquiparOutro()
    local char = lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end
    local equipada = char:FindFirstChildOfClass("Tool")
    if equipada and equipada.ToolTip == GENV.ArmaNatal then return end
    local bp = lp:FindFirstChild("Backpack")
    if not bp then return end
    for _, item in ipairs(bp:GetChildren()) do
        if item:IsA("Tool") and item.ToolTip == GENV.ArmaNatal then
            pcall(function() hum:EquipTool(item) end)
            return
        end
    end
end

local function AutoHakiEArma()
    local ok, err = pcall(function()
        local char = lp.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return end
        if not char:FindFirstChild("HasBuso") then
            local c = CommF()
            if c then c:InvokeServer("Buso") end
        end
        if GENV.ArmaNatal == "Fruit" then
            EquiparFruta()
        else
            EquiparOutro()
        end
    end)
    if not ok then Alertar("Equipar", err) end
end

local function AtivarV4()
    local char = lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end
    pcall(function()
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.V, false, game)
        task.wait(0.05)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.V, false, game)
    end)
    local main = playerGui:FindFirstChild("Main")
    if main then
        for _, obj in ipairs(main:GetDescendants()) do
            if obj:IsA("GuiButton") and obj.Visible then
                local n = string.upper(obj.Name)
                local t = string.upper(obj.Text or "")
                if string.find(n, "RACE") or string.find(t, "RACE")
                    or string.find(n, "V4") or string.find(t, "V4") then
                    Compat.Sinal(obj.MouseButton1Down)
                    Compat.Sinal(obj.MouseButton1Up)
                    Compat.Sinal(obj.MouseButton1Click)
                end
            end
        end
    end
end

task.spawn(function()
    while Vivo() do
        if GENV.AutoNatalAtivo and autoV4Ativo and not GENV.IndoParaFruta and not pausaHumana then
            local agora = os.clock()
            if agora >= proximaTentativaV4 then
                proximaTentativaV4 = agora + INTERVALO_V4 + math.random(-2, 3)
                local ok, err = pcall(AtivarV4)
                if not ok then Alertar("V4", err) end
            end
            task.wait(0.5)
        else
            task.wait(0.4)
        end
    end
end)

-- =========================================================
-- 23. SKILLS
-- =========================================================
local function OlharPara(pos)
    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local y = YawDe(hrp.Position, pos)
    if y then Voo.yaw = y end
    hrp.CFrame = CFrameYaw(hrp.Position, Voo.yaw)
end

local function AcionarSkill(letra, code, pos)
    local cam = Workspace.CurrentCamera
    local sp = cam and cam:WorldToViewportPoint(pos)
    local mx = (sp and sp.X) or 400
    local my = (sp and sp.Y) or 300
    if sp then
        MoverMiniMouse(mx, my)
        PulsarMiniMouse()
    end
    pcall(function() VirtualInputManager:SendMouseMoveEvent(mx, my, game) end)
    pcall(function() VirtualInputManager:SendKeyEvent(true, code, false, game) end)

    local main = playerGui:FindFirstChild("Main")
    local skills = main and main:FindFirstChild("Skills")
    if skills then
        for _, obj in ipairs(skills:GetDescendants()) do
            if obj:IsA("GuiButton") and obj.Visible then
                local n = string.upper(obj.Name)
                local t = string.upper(obj.Text or "")
                if n == letra or t == letra or string.find(n, "^" .. letra) then
                    Compat.Sinal(obj.MouseButton1Down)
                end
            end
        end
    end

    task.wait(0.05 + math.random() * 0.03)
    pcall(function() VirtualInputManager:SendKeyEvent(false, code, false, game) end)
    Compat.Clique(mx, my)

    if skills then
        for _, obj in ipairs(skills:GetDescendants()) do
            if obj:IsA("GuiButton") and obj.Visible then
                local n = string.upper(obj.Name)
                local t = string.upper(obj.Text or "")
                if n == letra or t == letra or string.find(n, "^" .. letra) then
                    Compat.Sinal(obj.MouseButton1Up)
                    Compat.Sinal(obj.MouseButton1Click)
                end
            end
        end
    end
end

local function EstiloEquipado()
    local char = lp.Character
    local tool = char and char:FindFirstChildOfClass("Tool")
    if not tool then return false end
    if GENV.ArmaNatal == "Fruit" then return tool.ToolTip == "Fruit" end
    return tool.ToolTip == GENV.ArmaNatal
end

task.spawn(function()
    while Vivo() do
        if GENV.AutoNatalAtivo and Config.SkillsInteligentes
            and not GENV.GirandoGacha and not GENV.IndoParaFruta and not pausaHumana then
            local ok, err = pcall(function()
                local char = lp.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local lista = NPCsVivos()
                local alcance = (GENV.ArmaNatal == "Fruit") and ALCANCE_SKILL_FRUTA or ALCANCE_SKILL

                if #lista > 0 and hrp and hum and hum.Health > 0 and EstiloEquipado() then
                    local alvo = lista[1]:FindFirstChild("HumanoidRootPart")
                    if alvo and (hrp.Position - alvo.Position).Magnitude <= alcance then
                        local base = cframeGrupoTravado or CFrame.new(alvo.Position)
                        for _, sk in ipairs({{"Z", Enum.KeyCode.Z}, {"X", Enum.KeyCode.X}, {"C", Enum.KeyCode.C}}) do
                            if tick() < (cooldownsSkill[sk[1]] or 0) then continue end
                            if #NPCsVivos() == 0 then break end
                            alvoMouseCFrame = base
                            alvoMousePart = alvo
                            OlharPara(base.Position)
                            cooldownsSkill[sk[1]] = tick() + (temposSkill[sk[1]] or 6) * (0.85 + math.random() * 0.3)
                            AcionarSkill(sk[1], sk[2], base.Position)
                            DispararHitEmTodos()
                            task.wait(0.12)
                        end
                        alvoMouseCFrame = nil
                        alvoMousePart = nil
                    end
                else
                    alvoMouseCFrame = nil
                    alvoMousePart = nil
                end
            end)
            if not ok then Alertar("Skills", err) end
            task.wait(0.32 + math.random() * 0.16)
        else
            alvoMouseCFrame = nil
            alvoMousePart = nil
            task.wait(0.1)
        end
    end
end)

-- =========================================================
-- 24. RAJADA MULTI-ALVO
-- =========================================================
local ultimoVisual = 0
local indiceAlvo = 1

local function PosTela(part)
    if not part or not part.Parent then return nil end
    local cam = Workspace.CurrentCamera
    if not cam then return nil end
    local sp, ok = cam:WorldToViewportPoint(part.Position)
    if not ok then return nil end
    local vp = cam.ViewportSize
    if sp.X < 0 or sp.Y < 0 or sp.X > vp.X or sp.Y > vp.Y then return nil end
    return sp
end

local function SobrePainel(x, y)
    local p, s = frame.AbsolutePosition, frame.AbsoluteSize
    return x >= p.X and x <= p.X + s.X and y >= p.Y and y <= p.Y + s.Y
end

local function ClickNoAlvo(part, vezes)
    local sp = PosTela(part)
    if not sp then return false end
    if SobrePainel(sp.X, sp.Y) then return false end
    if (os.clock() - ultimoVisual) >= Perf.Clique().visual then
        ultimoVisual = os.clock()
        PosicionarMiniMouseDireto(sp.X, sp.Y)
    end
    for _ = 1, (vezes or 1) do Compat.Clique(sp.X, sp.Y) end
    return true
end

local function AlvosDaRajada(hrp, lista)
    local naTela = {}
    for _, npc in ipairs(lista) do
        local h = npc:FindFirstChild("HumanoidRootPart")
        local hum = npc:FindFirstChildOfClass("Humanoid")
        if h and hum and hum.Health > 0 and PosTela(h) then
            naTela[#naTela + 1] = h
        end
    end
    if #naTela == 0 then return {} end
    indiceAlvo = (indiceAlvo % #naTela) + 1
    local escolhidos = {naTela[indiceAlvo]}
    if #naTela > 1 and MAX_ALVOS_RAJADA > 1 then
        escolhidos[2] = naTela[(indiceAlvo % #naTela) + 1]
    end
    return escolhidos
end

local function RemoteDoTool(tool)
    if not tool then return nil end
    local r = tool:FindFirstChild("LeftClickRemote")
    if r and r:IsA("RemoteEvent") then return r end
    for _, d in ipairs(tool:GetChildren()) do
        if d:IsA("RemoteEvent") and string.find(string.lower(d.Name), "click") then return d end
    end
    return nil
end

local function DispararCliqueTool(remote, hrp, part, disparos)
    if not remote or not hrp or not part then return end
    local dir = (part.Position - hrp.Position)
    dir = dir.Magnitude > 0.01 and dir.Unit or Vector3.new(0, -1, 0)
    for _ = 1, disparos do remote:FireServer(dir, 1) end
end

local function ExecutarRajada(disparos)
    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return end
    local tool = char:FindFirstChildOfClass("Tool")
    local remote = RemoteDoTool(tool)
    local lista = NPCsVivos()
    local r = ObterRemotes()

    if #lista > 0 then
        local extras = PrepararExtras(lista)
        local sessao = ObterSessaoID()
        if r.attack then r.attack:FireServer(0.4 + math.random() * 0.04) end
        if r.hit then
            for _ = 1, disparos do
                for _, npc in ipairs(lista) do
                    local h = npc:FindFirstChild("HumanoidRootPart")
                    if h then
                        if sessao then r.hit:FireServer(h, extras, nil, sessao) else r.hit:FireServer(h, extras) end
                    end
                end
            end
        end
        local escolhidos = AlvosDaRajada(hrp, lista)
        for _, alvo in ipairs(escolhidos) do
            alvoMouseCFrame = CFrame.new(alvo.Position)
            alvoMousePart = alvo
            DispararCliqueTool(remote, hrp, alvo, disparos)
            ClickNoAlvo(alvo, 1)
        end
        return
    end

    if not boxAlvoAtual or not partAlvoAtual then return end
    alvoMouseCFrame = CFrame.new(partAlvoAtual.Position)
    alvoMousePart = partAlvoAtual
    DispararCliqueTool(remote, hrp, partAlvoAtual, disparos)
    ClickNoAlvo(partAlvoAtual, 1)

    if r.attack and r.hit then
        local pecas = {}
        for _, d in ipairs(boxAlvoAtual:GetDescendants()) do
            if d:IsA("BasePart") and d ~= partAlvoAtual then pecas[#pecas + 1] = {boxAlvoAtual, d} end
        end
        local sessao = ObterSessaoID()
        r.attack:FireServer(0.4 + math.random() * 0.04)
        for _ = 1, disparos do
            if sessao then r.hit:FireServer(partAlvoAtual, pecas, nil, sessao)
            else r.hit:FireServer(partAlvoAtual, pecas) end
        end
    end
    for _, pp in ipairs(boxAlvoAtual:GetDescendants()) do
        if pp:IsA("ProximityPrompt") then Compat.Prompt(pp) end
    end
    for _, ti in ipairs(boxAlvoAtual:GetDescendants()) do
        if ti:IsA("TouchTransmitter") and ti.Parent then Compat.Toque(hrp, ti.Parent) end
    end
end

task.spawn(function()
    local acumuladoNPC, acumuladoCaixa = 0, 0
    local ultimoTempo = os.clock()
    local jitter = 1

    while Vivo() do
        local agora = os.clock()
        local dt = math.min(agora - ultimoTempo, 0.25)
        ultimoTempo = agora

        if GENV.AutoNatalAtivo and not GENV.GirandoGacha and not pausaHumana then
            local cfg = Perf.Clique()
            if math.random() < 0.08 then jitter = 0.85 + math.random() * 0.3 end

            acumuladoNPC = acumuladoNPC + dt * cfg.npc * jitter
            local disparos = math.min(math.floor(acumuladoNPC), cfg.tetoQuadro)
            acumuladoNPC = acumuladoNPC - disparos

            acumuladoCaixa = acumuladoCaixa + dt * cfg.caixa * jitter
            local cliquesCaixa = math.min(math.floor(acumuladoCaixa), cfg.tetoQuadro)
            acumuladoCaixa = acumuladoCaixa - cliquesCaixa

            if disparos > 0 or cliquesCaixa > 0 then
                local ok, err = pcall(function()
                    if disparos > 0 and #NPCsVivos() > 0 then
                        ExecutarRajada(disparos)
                    elseif cliquesCaixa > 0 and boxAlvoAtual and partAlvoAtual then
                        ExecutarRajada(cliquesCaixa)
                    end
                end)
                if not ok then Alertar("Rajada", err) end
            end
            task.wait()
        else
            acumuladoNPC, acumuladoCaixa = 0, 0
            task.wait(0.05)
        end
    end
end)

-- =========================================================
-- 25. MICRO-PAUSA
-- =========================================================
task.spawn(function()
    while Vivo() do
        task.wait(5)
        if not Vivo() then break end
        if not GENV.AutoNatalAtivo or not modoSeguro then
            AgendarPausa()
            pausaHumana = false
            continue
        end
        if not pausaHumana and os.clock() >= proximaPausaHumana then
            pausaHumana = true
            local dur = math.random(20, 45)
            Status("Status: Pausa humana (" .. dur .. "s)")
            task.wait(dur)
            pausaHumana = false
            AgendarPausa()
        end
    end
end)

-- =========================================================
-- 26. LOOP PRINCIPAL
-- =========================================================
local function PresenteMaisProximo()
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil, nil end
    local obj, part, menor = nil, nil, math.huge
    for o, info in pairs(presentesVivos) do
        local p = info.part
        if p and p.Parent and PresenteAindaFechado(o) then
            local d = (hrp.Position - p.Position).Magnitude
            if d < menor then
                menor = d
                obj = o
                part = p
            end
        end
    end
    return obj, part
end

task.spawn(function()
    local tempoInicio, posUltimo, proximoEsp = 0, nil, 0

    if GENV.AutoNatalAtivo then
        task.wait(1.4)
        AtualizarLocaisEEsp()
    end

    while Vivo() do
        task.wait(0.03)
        if not Vivo() then break end
        if not GENV.AutoNatalAtivo or pausaHumana then continue end

        local ok, err = pcall(function()
            local char = lp.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if not hrp or not hum or hum.Health <= 0 then
                ResetarEstado()
                tempoInicio = 0
                Status("Status: Morreu - aguardando respawn")
                return
            end

            AutoHakiEArma()

            if GENV.IndoParaFruta then
                Status("Status: Indo até a fruta")
                return
            end
            if GENV.GirandoGacha then
                Status("Status: Girando gacha")
                return
            end

            if boxAlvoAtual and (not PresenteAindaFechado(boxAlvoAtual) or PresenteJaQuebrou(boxAlvoAtual)) then
                if posUltimo then
                    posCaixaQuebrada = posUltimo
                    horaCaixaQuebrada = tick()
                end
                esperandoCaixaQuebrar = false
                ApagarPresenteAberto(boxAlvoAtual)
                boxAlvoAtual, partAlvoAtual = nil, nil
                tempoInicio, tentativasCaixa = 0, 0
                Config.PresentesNoServerAtual = Config.PresentesNoServerAtual + 1
                Config.TotalPresentesGeral = Config.TotalPresentesGeral + 1
                AtualizarContadorUI()
                SolicitarSalvamento()
                boxAlvoAtual, partAlvoAtual = PresenteMaisProximo()
                AtualizarLocaisEEsp()
            end

            local lista = NPCsVivos()
            if #lista > 0 then
                DefinirGrupoTravado(lista)
                local base = cframeGrupoTravado and cframeGrupoTravado.Position
                    or lista[1].HumanoidRootPart.Position
                local pos = base + Vector3.new(0, ALTURA_EM_CIMA_NPC, 0)
                MoverPara(pos, base)
                local d = (hrp.Position - pos).Magnitude
                Status(d <= 14 and ("Status: Batendo em " .. #lista .. " NPCs")
                    or ("Status: Indo aos NPCs (" .. math.floor(d) .. "m)"))
                return
            end

            if not boxAlvoAtual or not PresenteAindaFechado(boxAlvoAtual) then
                boxAlvoAtual, partAlvoAtual = PresenteMaisProximo()
                tempoInicio, tentativasCaixa = 0, 0
                esperandoCaixaQuebrar = false
            end

            if boxAlvoAtual and partAlvoAtual then
                posUltimo = partAlvoAtual.Position
                local pos = partAlvoAtual.Position + Vector3.new(0, ALTURA_EM_CIMA_PRESENTE, 0)
                MoverPara(pos, partAlvoAtual.Position)
                local d = (hrp.Position - pos).Magnitude
                if d <= RAIO_QUEBRA_PRESENTE then
                    esperandoCaixaQuebrar = true
                    posCaixaQuebrada = partAlvoAtual.Position
                    horaCaixaQuebrada = tick()
                    if tempoInicio == 0 then tempoInicio = tick() end
                    if (tick() - tempoInicio) >= TEMPO_MAX_PRESENTE then
                        if PresenteAindaFechado(boxAlvoAtual) and tentativasCaixa < TENTATIVAS_MAX_CAIXA then
                            tentativasCaixa += 1
                            tempoInicio = 0
                        else
                            local ref = partAlvoAtual.Position
                            ApagarPresenteAberto(boxAlvoAtual)
                            boxAlvoAtual, partAlvoAtual = nil, nil
                            tempoInicio, tentativasCaixa = 0, 0
                            esperandoCaixaQuebrar = false
                            posCaixaQuebrada, horaCaixaQuebrada = ref, tick()
                            Config.PresentesNoServerAtual = Config.PresentesNoServerAtual + 1
                            Config.TotalPresentesGeral = Config.TotalPresentesGeral + 1
                            AtualizarContadorUI()
                            SolicitarSalvamento()
                            boxAlvoAtual, partAlvoAtual = PresenteMaisProximo()
                            AtualizarLocaisEEsp()
                            return
                        end
                    end
                    Status("Status: Quebrando (" .. string.format("%.1f", tick() - tempoInicio)
                        .. "s / " .. string.format("%.1f", TEMPO_MAX_PRESENTE) .. "s)")
                else
                    esperandoCaixaQuebrar = false
                    Status("Status: Voando (" .. math.floor(d) .. "m)")
                end
            else
                esperandoCaixaQuebrar = false
                Voo.Travar(hrp.Position, hrp.Position + hrp.CFrame.LookVector * 10)
                Status("Status: Nenhum presente fechado")
                local agora = os.clock()
                if agora >= proximoEsp then
                    proximoEsp = agora + Perf.Cfg().esp
                    AtualizarLocaisEEsp()
                end
            end
        end)
        if not ok then Alertar("Loop", err) end
    end
end)

-- =========================================================
-- 27. CONTROLES
-- =========================================================
local AlternarFarm
local handleFarm

local function ZerarVelocidade()
    pcall(function()
        local char = lp.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end
    end)
end

function AlternarFarm(forcar)
    local novo = forcar
    if novo == nil then novo = not GENV.AutoNatalAtivo end
    GENV.AutoNatalAtivo = novo
    Config.AutoNatalAtivo = novo
    SalvarConfiguracaoDelta()

    if novo then
        ultimoErroCompleto = ""
        RemoverTodosStuns()
        SessaoID = nil
        ObterSessaoID()
        ResetarEstado()
        proximaTentativaEquipar = 0
        pausaHumana = false
        AgendarPausa()
        Status("Status: Iniciando")
        AtualizarLocaisEEsp()
    else
        ResetarEstado()
        RemoverTodosStuns()
        ZerarVelocidade()
        pausaHumana = false
        miniMouse.Visible = false
        Status("Status: Parado")
        LimparVisuais()
    end

    if handleFarm then pcall(handleFarm) end
end

local bFarm, bNivel, bSeguro, bSkills, bV4, bLeve, bEspF, bModo, bIr, bDiag, bSlot
local bEstilo = {}

local function MontarControles()
    bFarm = NovoBotao("LIGAR FARM", GENV.AutoNatalAtivo and COR_VERMELHO or COR_ON, 32)
    handleFarm = function()
        bFarm.Text = GENV.AutoNatalAtivo and "DESLIGAR FARM" or "LIGAR FARM"
        bFarm.BackgroundColor3 = GENV.AutoNatalAtivo and COR_VERMELHO or COR_ON
    end
    Conectar(bFarm.MouseButton1Click, function() AlternarFarm() end)

    local linha = Instance.new("Frame")
    linha.Size = UDim2.new(1, 0, 0, 26)
    linha.BackgroundTransparency = 1
    linha.LayoutOrder = 99
    linha.Parent = lista
    local ll = Instance.new("UIListLayout")
    ll.FillDirection = Enum.FillDirection.Horizontal
    ll.Padding = UDim.new(0, 4)
    ll.Parent = linha

    for _, chave in ipairs(ORDEM_ESTILO) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0.333, -3, 1, 0)
        b.BackgroundColor3 = (Config.ArmaNatal == chave) and COR_AZUL or COR_OFF
        b.TextColor3 = Color3.fromRGB(255, 255, 255)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 9
        b.Text = ESTILOS[chave]
        b.Parent = linha
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 6)
        c.Parent = b
        bEstilo[chave] = b
        Conectar(b.MouseButton1Click, function()
            GENV.ArmaNatal = chave
            Config.ArmaNatal = chave
            proximaTentativaEquipar = 0
            for k, botao in pairs(bEstilo) do
                botao.BackgroundColor3 = (k == chave) and COR_AZUL or COR_OFF
            end
            local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
            if hum then pcall(function() hum:UnequipTools() end) end
            SolicitarSalvamento()
        end)
    end

    bSlot = NovoBotao("Slot fruta: " .. Config.SlotFruta, COR_OFF)
    Conectar(bSlot.MouseButton1Click, function()
        Config.SlotFruta = (Config.SlotFruta % 4) + 1
        bSlot.Text = "Slot fruta: " .. Config.SlotFruta
        proximaTentativaEquipar = 0
        SolicitarSalvamento()
    end)

    bNivel = NovoBotao("Cliques: " .. nivelClique, COR_ROXO)
    Conectar(bNivel.MouseButton1Click, function()
        local idx = 1
        for i, n in ipairs(ORDEM_CLIQUE) do
            if n == nivelClique then
                idx = i
                break
            end
        end
        nivelClique = ORDEM_CLIQUE[(idx % #ORDEM_CLIQUE) + 1]
        Config.NivelClique = nivelClique
        bNivel.Text = "Cliques: " .. nivelClique
        SolicitarSalvamento()
    end)

    bSkills = NovoBotao(Config.SkillsInteligentes and "Skills: ON" or "Skills: OFF",
        Config.SkillsInteligentes and COR_ON or COR_OFF)
    Conectar(bSkills.MouseButton1Click, function()
        Config.SkillsInteligentes = not Config.SkillsInteligentes
        bSkills.Text = Config.SkillsInteligentes and "Skills: ON" or "Skills: OFF"
        bSkills.BackgroundColor3 = Config.SkillsInteligentes and COR_ON or COR_OFF
        SolicitarSalvamento()
    end)

    bSeguro = NovoBotao(modoSeguro and "Modo Seguro: ON" or "Modo Seguro: OFF", modoSeguro and COR_ON or COR_OFF)
    Conectar(bSeguro.MouseButton1Click, function()
        modoSeguro = not modoSeguro
        Config.ModoSeguro = modoSeguro
        bSeguro.Text = modoSeguro and "Modo Seguro: ON" or "Modo Seguro: OFF"
        bSeguro.BackgroundColor3 = modoSeguro and COR_ON or COR_OFF
        AgendarPausa()
        SolicitarSalvamento()
    end)

    bV4 = NovoBotao(autoV4Ativo and "Auto V4: ON" or "Auto V4: OFF", autoV4Ativo and COR_ON or COR_OFF)
    Conectar(bV4.MouseButton1Click, function()
        autoV4Ativo = not autoV4Ativo
        Config.AutoV4 = autoV4Ativo
        bV4.Text = autoV4Ativo and "Auto V4: ON" or "Auto V4: OFF"
        bV4.BackgroundColor3 = autoV4Ativo and COR_ON or COR_OFF
        proximaTentativaV4 = 0
        SolicitarSalvamento()
    end)

    bLeve = NovoBotao(Config.OtimizarJogo and "Deixa Leve: ON" or "Deixa Leve: OFF",
        Config.OtimizarJogo and COR_AZUL or COR_OFF)
    Conectar(bLeve.MouseButton1Click, function()
        Config.OtimizarJogo = not Config.OtimizarJogo
        if Config.OtimizarJogo then AplicarOtimizacao() else RemoverOtimizacao() end
        bLeve.Text = Config.OtimizarJogo and "Deixa Leve: ON" or "Deixa Leve: OFF"
        bLeve.BackgroundColor3 = Config.OtimizarJogo and COR_AZUL or COR_OFF
        SolicitarSalvamento()
    end)

    bEspF = NovoBotao(espFrutasAtivo and "ESP fruta: ON" or "ESP fruta: OFF", espFrutasAtivo and COR_ON or COR_OFF)
    Conectar(bEspF.MouseButton1Click, function()
        espFrutasAtivo = not espFrutasAtivo
        Config.EspFrutas = espFrutasAtivo
        bEspF.Text = espFrutasAtivo and "ESP fruta: ON" or "ESP fruta: OFF"
        bEspF.BackgroundColor3 = espFrutasAtivo and COR_ON or COR_OFF
        if not espFrutasAtivo then LimparVisuais() end
        SolicitarSalvamento()
    end)

    bModo = NovoBotao("Modo: " .. Perf.modo, COR_ROXO)
    Conectar(bModo.MouseButton1Click, function()
        local idx = 1
        for i, n in ipairs(ORDEM_MODOS) do
            if n == Perf.modo then
                idx = i
                break
            end
        end
        Perf.modo = ORDEM_MODOS[(idx % #ORDEM_MODOS) + 1]
        Config.ModoDesempenho = Perf.modo
        bModo.Text = "Modo: " .. Perf.modo
        SolicitarSalvamento()
    end)

    bIr = NovoBotao("IR ATÉ A FRUTA", Color3.fromRGB(36, 96, 152))
    Conectar(bIr.MouseButton1Click, function()
        if GENV.IndoParaFruta then
            GENV.IndoParaFruta = false
            indoParaFruta = nil
            Status("Status: Retomando")
            return
        end
        local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local melhor, menor = nil, math.huge
        for obj, info in pairs(frutasConhecidas) do
            if info.part and info.part.Parent then
                local d = (info.part.Position - hrp.Position).Magnitude
                if d < menor then
                    menor = d
                    melhor = obj
                end
            end
        end
        if melhor then VoarAteFruta(melhor) else Status("Status: Nenhuma fruta") end
    end)

    bDiag = NovoBotao("COPIAR DIAGNÓSTICO", Color3.fromRGB(60, 64, 80))
    Conectar(bDiag.MouseButton1Click, function()
        local ok = Compat.Copiar(Compat.Relatorio())
        bDiag.Text = ok and "COPIADO!" or "SEM CLIPBOARD"
        task.delay(1.2, function()
            if bDiag.Parent then bDiag.Text = "COPIAR DIAGNÓSTICO" end
        end)
    end)

    if Config.OtimizarJogo then AplicarOtimizacao() end
end

-- =========================================================
-- 28. MONTAGEM
-- =========================================================
local okMontagem = pcall(MontarControles)

if not okMontagem then
    local b = NovoBotao("LIGAR FARM", COR_ON, 34)
    handleFarm = function()
        b.Text = GENV.AutoNatalAtivo and "DESLIGAR" or "LIGAR FARM"
        b.BackgroundColor3 = GENV.AutoNatalAtivo and COR_VERMELHO or COR_ON
    end
    Conectar(b.MouseButton1Click, function() AlternarFarm() end)
    if Config.OtimizarJogo then pcall(AplicarOtimizacao) end
end

AtualizarContadorUI()
Status(Config.AutoNatalAtivo and "Status: Ativo" or "Status: Parado")

task.delay(0.6, function()
    Notificar("Executado | " .. Compat.Executor, 3)
end)

if #Compat.faltando > 0 then
    task.delay(1.6, function()
        Notificar("Sem suporte: " .. table.concat(Compat.faltando, ", "), 5)
    end)
end

if not PLACES_BLOX[game.PlaceId] then
    task.delay(1.8, function()
        Notificar("PlaceId desconhecido: " .. game.PlaceId, 5)
    end)
end

Conectar(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function()
    local nx, ny = Clampar(frame.AbsolutePosition.X, frame.AbsolutePosition.Y)
    frame.Position = UDim2.fromOffset(math.floor(nx), math.floor(ny))
end)

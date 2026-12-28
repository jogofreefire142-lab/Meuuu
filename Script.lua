-- Auto Natal 2026 Ultimate V4.2 (base V4: fruta por slot, yaw travado, multi-alvo, compat)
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
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local VirtualUser = nil
pcall(function() VirtualUser = game:GetService("VirtualUser") end)

local lp = Players.LocalPlayer or Players.PlayerAdded:Wait()
local mouse = lp:GetMouse()

-- =========================================================
-- COMPATIBILIDADE (fallback por executor, PC e mobile)
-- =========================================================
local Compat = {faltando = {}, Mobile = false}
pcall(function() Compat.Mobile = UserInputService.TouchEnabled end)

local EXECUTORES = {
    "Delta", "Fluxus", "Hydrogen", "AWP", "KRNL", "Wave", "Codex", "Arceus X",
    "Evon", "Cryptic", "Trigon", "Valyse", "Solara", "Nihon", "MacSploit",
    "Synapse X", "Script-Ware", "SirHurt", "Electron", "Oxygen U", "Vega X",
    "Kiwi X", "Rift", "Xeno", "Swift", "Nezur", "Bunni", "Vortex", "Proxo",
    "Seliware", "Aether", "Ronix", "Nova", "Velocity", "Matcha", "Frost"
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
        elseif AWP then
            nome = "AWP"
        end
    end)
    if nome == "Desconhecido" then
        for _, marca in ipairs(EXECUTORES) do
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
    return (ok and valor ~= nil) or false
end

for _, nome in ipairs({
    "gethui", "hookmetamethod", "checkcaller", "firesignal", "getconnections",
    "firetouchinterest", "fireproximityprompt", "fireclickdetector",
    "setclipboard", "writefile", "readfile", "sethiddenproperty",
    "getrenv", "getupvalues", "identifyexecutor"
}) do
    if not Existe(nome) then Compat.faltando[#Compat.faltando + 1] = nome end
end

function Compat.Hud()
    local tentativas = {}
    if gethui then
        local ok, h = pcall(gethui)
        if ok and h then tentativas[#tentativas + 1] = h end
    end
    tentativas[#tentativas + 1] = CoreGui
    tentativas[#tentativas + 1] = lp:WaitForChild("PlayerGui")

    for _, container in ipairs(tentativas) do
        local ok = pcall(function()
            local teste = Instance.new("ScreenGui")
            teste.Parent = container
            teste:Destroy()
        end)
        if ok then return container end
    end
    return lp:WaitForChild("PlayerGui")
end

function Compat.Clique(x, y)
    local ponto = Vector2.new(x, y)
    local camCF = Workspace.CurrentCamera and Workspace.CurrentCamera.CFrame
    if VirtualUser and VirtualUser.ClickButton1 and camCF then
        local ok = pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton1(ponto, camCF)
        end)
        if ok then return true end
    end
    local ok = pcall(function()
        VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1)
        task.wait(0.015)
        VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1)
    end)
    if ok then return true end
    if mousemoveabs and mouse1click then
        return pcall(function()
            mousemoveabs(x, y)
            mouse1click()
        end)
    end
    return false
end

function Compat.Sinal(sinal)
    if not sinal then return end
    if firesignal and pcall(firesignal, sinal) then return end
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

function Compat.Copiar(texto)
    if setclipboard then return pcall(setclipboard, texto) end
    if toclipboard then return pcall(toclipboard, texto) end
    if writeclipboard then return pcall(writeclipboard, texto) end
    return false
end

function Compat.PropOculta(inst, prop, valor)
    if sethiddenproperty then
        if pcall(sethiddenproperty, inst, prop, valor) then return end
    end
    if setpropvalue then pcall(setpropvalue, inst, prop, valor) end
end

function Compat.Toque(hrp, part)
    if not hrp or not part then return end
    if firetouchinterest then
        pcall(firetouchinterest, hrp, part, 0)
        pcall(firetouchinterest, hrp, part, 1)
    end
end

function Compat.Prompt(pp)
    if not pp then return end
    if fireproximityprompt and pcall(fireproximityprompt, pp) then return end
    pcall(function()
        pp:InputHoldBegin()
        task.wait(0.06)
        pp:InputHoldEnd()
    end)
end

function Compat.ClickDetector(cd)
    if not cd then return end
    if fireclickdetector and pcall(fireclickdetector, cd) then return end
end

-- =========================================================
-- CONFIG + MODULOS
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
    ModoDesempenho = "Equilibrado",
    PresentesNoServerAtual = 0,
    TotalPresentesGeral = 0,
    TotalNPCsGeral = 0
}

local Config = {}
for k, v in pairs(ConfigPadrao) do
    Config[k] = v
end

-- =========================================================
-- PERFORMANCE MANAGER
-- =========================================================
local MODOS = {
    Economico = {
        esp = 0.75, frutas = 1.0, reancorar = 0.40, stun = 0.70,
        loteMin = 8, loteMax = 20, visualClique = 0.20, limiteEsp = 16,
        hits = 10, hitsCaixa = 5, orcamentoNPC = 6
    },
    Equilibrado = {
        esp = 0.50, frutas = 0.70, reancorar = 0.28, stun = 0.50,
        loteMin = 16, loteMax = 40, visualClique = 0.16, limiteEsp = 30,
        hits = 18, hitsCaixa = 9, orcamentoNPC = 10
    },
    Desempenho = {
        esp = 0.38, frutas = 0.50, reancorar = 0.20, stun = 0.35,
        loteMin = 24, loteMax = 70, visualClique = 0.12, limiteEsp = 45,
        hits = 26, hitsCaixa = 13, orcamentoNPC = 14
    }
}
local ORDEM_MODOS = {"Economico", "Equilibrado", "Desempenho"}

local Perf = {
    fps = 60,
    modo = Config.ModoDesempenho
}
if not MODOS[Perf.modo] then Perf.modo = "Equilibrado" end

function Perf.Cfg()
    return MODOS[Perf.modo] or MODOS.Equilibrado
end

function Perf.Lote()
    local cfg = Perf.Cfg()
    return math.clamp(math.floor(Perf.fps * 0.5), cfg.loteMin, cfg.loteMax)
end

RunService.Heartbeat:Connect(function(dt)
    if dt > 0 then
        Perf.fps = Perf.fps * 0.92 + (1 / math.max(dt, 0.001)) * 0.08
    end
end)

local Modulos = {}

-- =========================================================
-- CONFIG MANAGER (com debounce)
-- =========================================================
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
Config.PresentesNoServerAtual = 0

if Config.ArmaNatal ~= "Melee" and Config.ArmaNatal ~= "Sword" and Config.ArmaNatal ~= "Fruit" then
    Config.ArmaNatal = "Melee"
end
Config.SlotFruta = math.clamp(tonumber(Config.SlotFruta) or 2, 1, 4)

Modulos.ConfigManager = {
    Salvar = SalvarConfiguracaoDelta,
    SalvarDebounced = SolicitarSalvamento,
    Carregar = CarregarConfiguracaoDelta
}

getgenv().AutoNatalAtivo = Config.AutoNatalAtivo
getgenv().ArmaNatal = Config.ArmaNatal
getgenv().IndoParaFruta = false

-- =========================================================
-- CONSTANTES
-- =========================================================
local VELOCIDADE_TWEEN = 215
local SALTO_INSTANTANEO = 9
local ALTURA_EM_CIMA_PRESENTE = 3.5
local RAIO_QUEBRA_PRESENTE = 14
local ALTURA_EM_CIMA_NPC = 15
local RAIO_SPAWN_CAIXA = 38
local TEMPO_MAX_PRESENTE = 1.0
local TENTATIVAS_MAX_CAIXA = 2
local DESVIO_REANCORAR = 4
local TTL_LISTA_NPC = 0.1
local ALCANCE_SKILL = 25
local ALCANCE_SKILL_FRUTA = 46
local MAX_ALVOS_POR_RAJADA = 2
local ESPERA_EQUIPAR = 1.1

local TECLAS_SLOT = {
    [1] = Enum.KeyCode.One,
    [2] = Enum.KeyCode.Two,
    [3] = Enum.KeyCode.Three,
    [4] = Enum.KeyCode.Four
}

local CLICK_FANTASMA_ATIVO = true
local CLICKS_VIRTUAIS_NPC = 1
local CLICKS_VIRTUAIS_CAIXA = 1
local PULAR_CLIQUE_SOBRE_UI = false

local minimizado = false
local ultimoErroCompleto = ""
local reconectandoAgora = false
local horaInicioRejoin = 0
local proximaTentativaEquipar = 0
local yawAtual = 0
local indiceAlvoRajada = 1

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
local tweenAtual = nil
local destinoAtual = nil
local cframeFlutuarTrava = nil
local alvoMouseCFrame = nil
local alvoMousePart = nil
local boxAlvoAtual = nil
local partAlvoAtual = nil
local tentativasCaixa = 0

local indoParaFruta = nil
local frutasConhecidas = {}
local totalFrutasConhecidas = 0
local espFrutasAtivo = Config.EspFrutas
local cooldownsSkill = {Z = 0, X = 0, C = 0}
local temposSkill = {Z = 4, X = 7, C = 10}

local function CommF()
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    return remotes and remotes:FindFirstChild("CommF_")
end

-- =========================================================
-- YAW ESTAVEL (evita o boneco girar em alvo vertical)
-- =========================================================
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
    return CFrame.new(pos) * CFrame.Angles(0, yaw or yawAtual, 0)
end

local function CFramePara(pos, olhar)
    local y = olhar and YawDe(pos, olhar)
    if y then
        yawAtual = AproximarAngulo(yawAtual, y, 0.45)
    end
    return CFrameYaw(pos, yawAtual)
end

-- =========================================================
-- MINI MOUSE
-- =========================================================
local guiMouse = Instance.new("ScreenGui")
guiMouse.Name = "AutoNatalMiniMouse"
guiMouse.ResetOnSpawn = false
guiMouse.IgnoreGuiInset = true
guiMouse.DisplayOrder = 5000
guiMouse.Parent = Compat.Hud()

local miniMouse = Instance.new("Frame")
miniMouse.Name = "MiniMouse"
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

local anelMouse = Instance.new("Frame")
anelMouse.Name = "Anel"
anelMouse.Size = UDim2.new(0, 26, 0, 26)
anelMouse.Position = UDim2.new(0.5, -13, 0.5, -13)
anelMouse.BackgroundTransparency = 1
anelMouse.Active = false
anelMouse.ZIndex = 5000
anelMouse.Parent = miniMouse

local cAnel = Instance.new("UICorner")
cAnel.CornerRadius = UDim.new(1, 0)
cAnel.Parent = anelMouse

local sAnel = Instance.new("UIStroke")
sAnel.Color = Color3.fromRGB(90, 255, 170)
sAnel.Thickness = 1.4
sAnel.Transparency = 0.3
sAnel.Parent = anelMouse

local function MoverMiniMouse(x, y)
    miniMouse.Visible = true
    TweenService:Create(miniMouse, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position = UDim2.new(0, math.floor(x) - 8, 0, math.floor(y) - 8)
    }):Play()
end

local function PosicionarMiniMouseDireto(x, y)
    miniMouse.Visible = true
    miniMouse.Position = UDim2.new(0, math.floor(x) - 8, 0, math.floor(y) - 8)
end

local function PulsarMiniMouse()
    TweenService:Create(miniMouse, TweenInfo.new(0.09, Enum.EasingStyle.Quad), {
        Size = UDim2.new(0, 10, 0, 10)
    }):Play()
    task.delay(0.12, function()
        TweenService:Create(miniMouse, TweenInfo.new(0.12, Enum.EasingStyle.Quad), {
            Size = UDim2.new(0, 16, 0, 16)
        }):Play()
    end)
end

-- =========================================================
-- ANTI-AFK + REJOIN
-- =========================================================
pcall(function()
    lp.Idled:Connect(function()
        if not VirtualUser then return end
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end)

task.spawn(function()
    while task.wait(60) do
        pcall(function()
            if not VirtualUser then return end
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
-- GRAPHICS OPTIMIZER (nunca toca em NPC)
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
            local cache = cacheModeloNPC[atual]
            if cache == nil then
                cache = atual:FindFirstChildOfClass("Humanoid") ~= nil
                cacheModeloNPC[atual] = cache
            end
            if cache then return true end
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
    if t[prop] == nil then
        t[prop] = {valor = valor}
    end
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
        elseif v:IsA("Light") then
            Guardar(v, "Enabled", v.Enabled)
            v.Enabled = false
        elseif v:IsA("Highlight") then
            Guardar(v, "Enabled", v.Enabled)
            v.Enabled = false
        elseif v:IsA("PostEffect") then
            Guardar(v, "Enabled", v.Enabled)
            v.Enabled = false
        elseif v:IsA("Sky") then
            Guardar(v, "StarCount", v.StarCount)
            Guardar(v, "CelestialBodiesShown", v.CelestialBodiesShown)
            Guardar(v, "MoonAngularSize", v.MoonAngularSize)
            v.StarCount = 0
            v.CelestialBodiesShown = false
            v.MoonAngularSize = 0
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
            if not otimizacaoAtiva then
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
        local descs = Workspace:GetDescendants()
        local i = 1
        while i <= #descs do
            if not otimizacaoAtiva then break end
            local lote = Perf.Lote()
            local fim = math.min(i + lote - 1, #descs)
            for k = i, fim do
                OtimizarObjeto(descs[k])
            end
            i = fim + 1
            task.wait()
        end
        descs = nil
        passadaEmAndamento = false
    end)
end

local function RestaurarEmLotes(callback)
    local lista = {}
    for inst, props in pairs(guardado) do
        lista[#lista + 1] = {inst, props}
    end
    table.clear(guardado)

    task.spawn(function()
        local i = 1
        while i <= #lista do
            local fim = math.min(i + 39, #lista)
            for k = i, fim do
                local inst, props = lista[k][1], lista[k][2]
                if inst then
                    for prop, dados in pairs(props) do
                        pcall(function()
                            inst[prop] = dados.valor
                        end)
                    end
                end
            end
            i = fim + 1
            task.wait()
        end
        lista = nil
        if callback then callback() end
    end)
end

local function AplicarOtimizacao()
    if otimizacaoAtiva then return end
    otimizacaoAtiva = true

    pcall(function()
        luzGuardada = {
            Qualidade = settings().Rendering.QualityLevel,
            Detalhe = settings().Rendering.MeshPartDetail,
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

        pcall(function()
            settings().Rendering.MeshPartDetail = Enum.MeshDetailLevel.Low
        end)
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

    if conexaoOtimizacao then
        conexaoOtimizacao:Disconnect()
        conexaoOtimizacao = nil
    end
    conexaoOtimizacao = Workspace.DescendantAdded:Connect(Enfileirar)

    if conexaoLuz then
        conexaoLuz:Disconnect()
        conexaoLuz = nil
    end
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
            pcall(function()
                settings().Rendering.MeshPartDetail = luzGuardada.Detalhe
            end)
            Lighting.GlobalShadows = luzGuardada.Sombras
            Lighting.FogEnd = luzGuardada.FogEnd
            Lighting.FogStart = luzGuardada.FogStart
            Lighting.Brightness = luzGuardada.Brilho
            Lighting.Ambient = luzGuardada.Ambiente
            Lighting.OutdoorAmbient = luzGuardada.AmbienteExterno
            Lighting.EnvironmentDiffuseScale = luzGuardada.Difusa
            Lighting.EnvironmentSpecularScale = luzGuardada.Especular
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
    RestaurarEmLotes()
end

Modulos.GraphicsOptimizer = {
    Aplicar = AplicarOtimizacao,
    Remover = RemoverOtimizacao,
    Enfileirar = Enfileirar
}

-- =========================================================
-- INTERFACE
-- =========================================================
local gui = Instance.new("ScreenGui")
gui.Name = "AutoNatalUltimateSave"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = Compat.Hud()

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 240, 0, 322)
frame.Position = UDim2.new(0.04, 0, 0.16, 0)
frame.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.ClipsDescendants = true
frame.Parent = gui

local cFrame = Instance.new("UICorner")
cFrame.CornerRadius = UDim.new(0, 8)
cFrame.Parent = frame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(55, 65, 85)
stroke.Thickness = 1.5
stroke.Parent = frame

local titulo = Instance.new("TextLabel")
titulo.Size = UDim2.new(0.80, 0, 0, 24)
titulo.Position = UDim2.new(0.05, 0, 0, 0)
titulo.BackgroundTransparency = 1
titulo.Text = "NATAL FAST V4.2 + FRUTA"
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
cMin.CornerRadius = UDim.new(0, 4)
cMin.Parent = btnMin

btnMin.MouseButton1Click:Connect(function()
    minimizado = not minimizado
    frame.Size = minimizado and UDim2.new(0, 240, 0, 25) or UDim2.new(0, 240, 0, 322)
    btnMin.Text = minimizado and "+" or "-"
end)

local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0.90, 0, 0, 30)
btn.Position = UDim2.new(0.05, 0, 0, 25)
btn.BackgroundColor3 = Config.AutoNatalAtivo and Color3.fromRGB(35, 165, 85) or Color3.fromRGB(185, 45, 55)
btn.TextColor3 = Color3.fromRGB(255, 255, 255)
btn.Font = Enum.Font.GothamBold
btn.TextSize = 12
btn.Text = Config.AutoNatalAtivo and "DESLIGAR FARM" or "LIGAR FARM"
btn.Parent = frame

local cBtn = Instance.new("UICorner")
cBtn.CornerRadius = UDim.new(0, 6)
cBtn.Parent = btn

local LARG_ESTILO = 0.28
local POS_ESTILO = {0.05, 0.36, 0.67}

local btnMelee = Instance.new("TextButton")
btnMelee.Size = UDim2.new(LARG_ESTILO, 0, 0, 25)
btnMelee.Position = UDim2.new(POS_ESTILO[1], 0, 0, 61)
btnMelee.BackgroundColor3 = (Config.ArmaNatal == "Melee") and Color3.fromRGB(45, 130, 230) or Color3.fromRGB(35, 38, 48)
btnMelee.TextColor3 = (Config.ArmaNatal == "Melee") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 185, 200)
btnMelee.Font = Enum.Font.GothamBold
btnMelee.TextSize = 9
btnMelee.Text = "Luta"
btnMelee.Parent = frame

local cMelee = Instance.new("UICorner")
cMelee.CornerRadius = UDim.new(0, 5)
cMelee.Parent = btnMelee

local btnSword = Instance.new("TextButton")
btnSword.Size = UDim2.new(LARG_ESTILO, 0, 0, 25)
btnSword.Position = UDim2.new(POS_ESTILO[2], 0, 0, 61)
btnSword.BackgroundColor3 = (Config.ArmaNatal == "Sword") and Color3.fromRGB(45, 130, 230) or Color3.fromRGB(35, 38, 48)
btnSword.TextColor3 = (Config.ArmaNatal == "Sword") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 185, 200)
btnSword.Font = Enum.Font.GothamBold
btnSword.TextSize = 9
btnSword.Text = "Espada"
btnSword.Parent = frame

local cSword = Instance.new("UICorner")
cSword.CornerRadius = UDim.new(0, 5)
cSword.Parent = btnSword

local btnFruta = Instance.new("TextButton")
btnFruta.Size = UDim2.new(LARG_ESTILO, 0, 0, 25)
btnFruta.Position = UDim2.new(POS_ESTILO[3], 0, 0, 61)
btnFruta.BackgroundColor3 = (Config.ArmaNatal == "Fruit") and Color3.fromRGB(45, 130, 230) or Color3.fromRGB(35, 38, 48)
btnFruta.TextColor3 = (Config.ArmaNatal == "Fruit") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 185, 200)
btnFruta.Font = Enum.Font.GothamBold
btnFruta.TextSize = 9
btnFruta.Text = "Fruta"
btnFruta.Parent = frame

local cFruta = Instance.new("UICorner")
cFruta.CornerRadius = UDim.new(0, 5)
cFruta.Parent = btnFruta

local btnSlot = Instance.new("TextButton")
btnSlot.Size = UDim2.new(0.90, 0, 0, 22)
btnSlot.Position = UDim2.new(0.05, 0, 0, 92)
btnSlot.BackgroundColor3 = Color3.fromRGB(45, 48, 58)
btnSlot.TextColor3 = Color3.fromRGB(255, 255, 255)
btnSlot.Font = Enum.Font.GothamBold
btnSlot.TextSize = 9
btnSlot.Text = "Slot da fruta: " .. Config.SlotFruta
btnSlot.Parent = frame

local cSlot = Instance.new("UICorner")
cSlot.CornerRadius = UDim.new(0, 5)
cSlot.Parent = btnSlot

local btnSkills = Instance.new("TextButton")
btnSkills.Size = UDim2.new(0.90, 0, 0, 22)
btnSkills.Position = UDim2.new(0.05, 0, 0, 120)
btnSkills.BackgroundColor3 = Config.SkillsInteligentes and Color3.fromRGB(40, 135, 95) or Color3.fromRGB(45, 48, 58)
btnSkills.TextColor3 = Color3.fromRGB(255, 255, 255)
btnSkills.Font = Enum.Font.GothamBold
btnSkills.TextSize = 9
btnSkills.Text = Config.SkillsInteligentes and "Skills: ON" or "Skills: OFF"
btnSkills.Parent = frame

local cSk = Instance.new("UICorner")
cSk.CornerRadius = UDim.new(0, 5)
cSk.Parent = btnSkills

local btnOtimizar = Instance.new("TextButton")
btnOtimizar.Size = UDim2.new(0.90, 0, 0, 22)
btnOtimizar.Position = UDim2.new(0.05, 0, 0, 147)
btnOtimizar.BackgroundColor3 = Config.OtimizarJogo and Color3.fromRGB(55, 115, 195) or Color3.fromRGB(45, 48, 58)
btnOtimizar.TextColor3 = Color3.fromRGB(255, 255, 255)
btnOtimizar.Font = Enum.Font.GothamBold
btnOtimizar.TextSize = 9
btnOtimizar.Text = Config.OtimizarJogo and "Deixa Leve: ON" or "Deixa Leve: OFF"
btnOtimizar.Parent = frame

local cOtim = Instance.new("UICorner")
cOtim.CornerRadius = UDim.new(0, 5)
cOtim.Parent = btnOtimizar

local btnEspFruta = Instance.new("TextButton")
btnEspFruta.Size = UDim2.new(0.90, 0, 0, 22)
btnEspFruta.Position = UDim2.new(0.05, 0, 0, 174)
btnEspFruta.BackgroundColor3 = espFrutasAtivo and Color3.fromRGB(40, 135, 95) or Color3.fromRGB(45, 48, 58)
btnEspFruta.TextColor3 = Color3.fromRGB(255, 255, 255)
btnEspFruta.Font = Enum.Font.GothamBold
btnEspFruta.TextSize = 9
btnEspFruta.Text = espFrutasAtivo and "ESP fruta: ON" or "ESP fruta: OFF"
btnEspFruta.Parent = frame

local cEf = Instance.new("UICorner")
cEf.CornerRadius = UDim.new(0, 5)
cEf.Parent = btnEspFruta

local btnModo = Instance.new("TextButton")
btnModo.Size = UDim2.new(0.90, 0, 0, 22)
btnModo.Position = UDim2.new(0.05, 0, 0, 201)
btnModo.BackgroundColor3 = Color3.fromRGB(70, 55, 120)
btnModo.TextColor3 = Color3.fromRGB(255, 255, 255)
btnModo.Font = Enum.Font.GothamBold
btnModo.TextSize = 9
btnModo.Text = "Modo: " .. Perf.modo
btnModo.Parent = frame

local cModo = Instance.new("UICorner")
cModo.CornerRadius = UDim.new(0, 5)
cModo.Parent = btnModo

local btnIrFruta = Instance.new("TextButton")
btnIrFruta.Size = UDim2.new(0.90, 0, 0, 22)
btnIrFruta.Position = UDim2.new(0.05, 0, 0, 228)
btnIrFruta.BackgroundColor3 = Color3.fromRGB(35, 95, 150)
btnIrFruta.TextColor3 = Color3.fromRGB(255, 255, 255)
btnIrFruta.Font = Enum.Font.GothamBold
btnIrFruta.TextSize = 9
btnIrFruta.Text = "IR ATÉ A FRUTA"
btnIrFruta.Parent = frame

local cIf = Instance.new("UICorner")
cIf.CornerRadius = UDim.new(0, 5)
cIf.Parent = btnIrFruta

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(0.92, 0, 0, 18)
statusLbl.Position = UDim2.new(0.04, 0, 0, 255)
statusLbl.BackgroundTransparency = 1
statusLbl.TextColor3 = Color3.fromRGB(130, 235, 255)
statusLbl.Font = Enum.Font.GothamSemibold
statusLbl.TextSize = 10
statusLbl.Text = Config.AutoNatalAtivo and "Status: Auto-Resume Ativo!" or "Status: Parado (Save Delta ON)"
statusLbl.Parent = frame

local diagLbl = Instance.new("TextLabel")
diagLbl.Size = UDim2.new(0.92, 0, 0, 18)
diagLbl.Position = UDim2.new(0.04, 0, 0, 275)
diagLbl.BackgroundTransparency = 1
diagLbl.TextColor3 = Color3.fromRGB(255, 190, 110)
diagLbl.Font = Enum.Font.Gotham
diagLbl.TextSize = 9
diagLbl.Text = "FPS: -- | Alvos: -- | Modo: " .. Perf.modo
diagLbl.Parent = frame

local contLbl = Instance.new("TextLabel")
contLbl.Size = UDim2.new(0.92, 0, 0, 18)
contLbl.Position = UDim2.new(0.04, 0, 0, 295)
contLbl.BackgroundTransparency = 1
contLbl.TextColor3 = Color3.fromRGB(190, 195, 210)
contLbl.Font = Enum.Font.Gotham
contLbl.TextSize = 10
contLbl.Text = ""
contLbl.Parent = frame

local function atualizarContadorUI()
    contLbl.Text = "Presentes: " .. Config.PresentesNoServerAtual .. " | Total: " .. Config.TotalPresentesGeral
end
atualizarContadorUI()

btnSkills.MouseButton1Click:Connect(function()
    Config.SkillsInteligentes = not Config.SkillsInteligentes
    btnSkills.BackgroundColor3 = Config.SkillsInteligentes and Color3.fromRGB(40, 135, 95) or Color3.fromRGB(45, 48, 58)
    btnSkills.Text = Config.SkillsInteligentes and "Skills: ON" or "Skills: OFF"
    SolicitarSalvamento()
end)

btnOtimizar.MouseButton1Click:Connect(function()
    Config.OtimizarJogo = not Config.OtimizarJogo

    if Config.OtimizarJogo then
        AplicarOtimizacao()
        btnOtimizar.Text = "Deixa Leve: ON"
        btnOtimizar.BackgroundColor3 = Color3.fromRGB(55, 115, 195)
    else
        RemoverOtimizacao()
        btnOtimizar.Text = "Deixa Leve: OFF"
        btnOtimizar.BackgroundColor3 = Color3.fromRGB(45, 48, 58)
    end

    SolicitarSalvamento()
end)

btnModo.MouseButton1Click:Connect(function()
    local idx = 1
    for i, nome in ipairs(ORDEM_MODOS) do
        if nome == Perf.modo then idx = i break end
    end
    idx = (idx % #ORDEM_MODOS) + 1
    Perf.modo = ORDEM_MODOS[idx]
    Config.ModoDesempenho = Perf.modo
    btnModo.Text = "Modo: " .. Perf.modo
    diagLbl.Text = "FPS: " .. math.floor(Perf.fps) .. " | Alvos: -- | Modo: " .. Perf.modo
    SolicitarSalvamento()
end)

if Config.OtimizarJogo then
    AplicarOtimizacao()
end

-- =========================================================
-- CLIQUE FANTASMA
-- =========================================================
local ultimoVisualClique = 0

local function ClickFantasma(ponto)
    if not CLICK_FANTASMA_ATIVO or not ponto then return end
    Compat.Clique(ponto.X, ponto.Y)
end

local function PosTelaDe(part)
    if not part or not part.Parent then return nil end
    local cam = Workspace.CurrentCamera
    if not cam then return nil end
    local sp, naTela = cam:WorldToViewportPoint(part.Position)
    if not naTela then return nil end
    local vp = cam.ViewportSize
    if sp.X < 0 or sp.Y < 0 or sp.X > vp.X or sp.Y > vp.Y then return nil end
    return sp
end

local function MouseSobrePainel()
    if not PULAR_CLIQUE_SOBRE_UI then return false end
    local mx, my = mouse.X, mouse.Y
    local p, s = frame.AbsolutePosition, frame.AbsoluteSize
    return mx >= p.X and mx <= p.X + s.X and my >= p.Y and my <= p.Y + s.Y
end

local function ClickNoAlvo(part, vezes, comPulso)
    if MouseSobrePainel() then return false end
    local sp = PosTelaDe(part)
    if not sp then return false end

    local agora = os.clock()
    if (agora - ultimoVisualClique) >= Perf.Cfg().visualClique then
        ultimoVisualClique = agora
        if comPulso then
            MoverMiniMouse(sp.X, sp.Y)
            PulsarMiniMouse()
        else
            PosicionarMiniMouseDireto(sp.X, sp.Y)
        end
    end

    local ponto = Vector2.new(sp.X, sp.Y)
    for _ = 1, (vezes or 1) do
        ClickFantasma(ponto)
    end
    return true
end

Modulos.ClickVisualManager = {
    NoAlvo = ClickNoAlvo,
    PosTela = PosTelaDe
}

-- =========================================================
-- ALERTA
-- =========================================================
local alertaFrame = Instance.new("Frame")
alertaFrame.Size = UDim2.new(0, 280, 0, 170)
alertaFrame.Position = UDim2.new(0.5, -140, 0.03, 0)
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
tituloAlerta.Text = "ALERTA DE ERRO DETECTADO!"
tituloAlerta.TextColor3 = Color3.fromRGB(255, 110, 110)
tituloAlerta.Font = Enum.Font.GothamBold
tituloAlerta.TextSize = 12
tituloAlerta.ZIndex = 21
tituloAlerta.Parent = alertaFrame

local boxErro = Instance.new("TextBox")
boxErro.Size = UDim2.new(0.92, 0, 0, 96)
boxErro.Position = UDim2.new(0.04, 0, 0, 28)
boxErro.BackgroundColor3 = Color3.fromRGB(20, 10, 12)
boxErro.TextColor3 = Color3.fromRGB(255, 220, 220)
boxErro.Font = Enum.Font.Code
boxErro.TextSize = 11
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
btnCopiarErro.Position = UDim2.new(0.04, 0, 0, 132)
btnCopiarErro.BackgroundColor3 = Color3.fromRGB(220, 60, 60)
btnCopiarErro.TextColor3 = Color3.fromRGB(255, 255, 255)
btnCopiarErro.Font = Enum.Font.GothamBold
btnCopiarErro.TextSize = 11
btnCopiarErro.Text = "COPIAR ERRO"
btnCopiarErro.ZIndex = 21
btnCopiarErro.Parent = alertaFrame

local cCop = Instance.new("UICorner")
cCop.CornerRadius = UDim.new(0, 5)
cCop.Parent = btnCopiarErro

local btnFecharAlerta = Instance.new("TextButton")
btnFecharAlerta.Size = UDim2.new(0.30, 0, 0, 30)
btnFecharAlerta.Position = UDim2.new(0.66, 0, 0, 132)
btnFecharAlerta.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
btnFecharAlerta.TextColor3 = Color3.fromRGB(255, 255, 255)
btnFecharAlerta.Font = Enum.Font.GothamBold
btnFecharAlerta.TextSize = 11
btnFecharAlerta.Text = "FECHAR"
btnFecharAlerta.ZIndex = 21
btnFecharAlerta.Parent = alertaFrame

local cFec = Instance.new("UICorner")
cFec.CornerRadius = UDim.new(0, 5)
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

Modulos.ErrorManager = { Alertar = DisparaAlertaErro }

btnCopiarErro.MouseButton1Click:Connect(function()
    Compat.Copiar(boxErro.Text)
    btnCopiarErro.Text = "COPIADO!"
    task.wait(1)
    btnCopiarErro.Text = "COPIAR ERRO"
end)

btnFecharAlerta.MouseButton1Click:Connect(function()
    alertaFrame.Visible = false
end)

local function AplicarEstiloVisual(chave)
    btnMelee.BackgroundColor3 = (chave == "Melee") and Color3.fromRGB(45, 130, 230) or Color3.fromRGB(35, 38, 48)
    btnMelee.TextColor3 = (chave == "Melee") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 185, 200)
    btnSword.BackgroundColor3 = (chave == "Sword") and Color3.fromRGB(45, 130, 230) or Color3.fromRGB(35, 38, 48)
    btnSword.TextColor3 = (chave == "Sword") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 185, 200)
    btnFruta.BackgroundColor3 = (chave == "Fruit") and Color3.fromRGB(45, 130, 230) or Color3.fromRGB(35, 38, 48)
    btnFruta.TextColor3 = (chave == "Fruit") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 185, 200)
end

local function TrocarEstilo(chave)
    getgenv().ArmaNatal = chave
    Config.ArmaNatal = chave
    proximaTentativaEquipar = 0
    AplicarEstiloVisual(chave)

    local char = lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then pcall(function() hum:UnequipTools() end) end

    SolicitarSalvamento()
end

btnMelee.MouseButton1Click:Connect(function() TrocarEstilo("Melee") end)
btnSword.MouseButton1Click:Connect(function() TrocarEstilo("Sword") end)
btnFruta.MouseButton1Click:Connect(function() TrocarEstilo("Fruit") end)

btnSlot.MouseButton1Click:Connect(function()
    Config.SlotFruta = (Config.SlotFruta % 4) + 1
    btnSlot.Text = "Slot da fruta: " .. Config.SlotFruta
    proximaTentativaEquipar = 0
    SolicitarSalvamento()
end)

-- =========================================================
-- CACHE DE PARTES DO PERSONAGEM (sem varredura por frame)
-- =========================================================
local partesChar = setmetatable({}, {__mode = "k"})
local conexaoPartesChar = nil

local function RegistrarPartesChar(char)
    if conexaoPartesChar then
        conexaoPartesChar:Disconnect()
        conexaoPartesChar = nil
    end
    partesChar = setmetatable({}, {__mode = "k"})

    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") then
            partesChar[d] = true
            pcall(function() d.CanCollide = false end)
        end
    end

    conexaoPartesChar = char.DescendantAdded:Connect(function(d)
        if d:IsA("BasePart") then
            partesChar[d] = true
            pcall(function() d.CanCollide = false end)
        end
    end)
end

-- =========================================================
-- RESPAWN
-- =========================================================
local function ResetarEstadoParaNovoVida()
    if tweenAtual then
        pcall(function() tweenAtual:Cancel() end)
        tweenAtual = nil
    end
    destinoAtual = nil
    cframeFlutuarTrava = nil
    cframeGrupoTravado = nil
    alvoMouseCFrame = nil
    alvoMousePart = nil
    esperandoCaixaQuebrar = false
    boxAlvoAtual = nil
    partAlvoAtual = nil
    tentativasCaixa = 0
    getgenv().IndoParaFruta = false
    indoParaFruta = nil
    proximaTentativaEquipar = 0
end

lp.CharacterAdded:Connect(function(newChar)
    reconectandoAgora = false
    ResetarEstadoParaNovoVida()
    RegistrarPartesChar(newChar)

    if getgenv().AutoNatalAtivo then
        statusLbl.Text = "Status: Renascendo..."
        local hrp = newChar:WaitForChild("HumanoidRootPart", 7)
        local hum = newChar:WaitForChild("Humanoid", 7)
        if hrp and hum then
            task.wait(0.7)
            if getgenv().AutoNatalAtivo then
                statusLbl.Text = "Status: Retomando farm..."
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

if lp.Character then
    RegistrarPartesChar(lp.Character)
end

-- =========================================================
-- NPC TRACKER
-- =========================================================
local cacheListaNPC = {t = 0, lista = {}}

local function ApagarRegistroNPC(npc, contarAbate)
    if not npc then return end
    if npcsDaMinhaCaixa[npc] then
        npcsDaMinhaCaixa[npc] = nil
        estadoNPC[npc] = nil
        if contarAbate then
            Config.TotalNPCsGeral = Config.TotalNPCsGeral + 1
            SolicitarSalvamento()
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

    local janelaValida = esperandoCaixaQuebrar or (posCaixaQuebrada ~= nil and (tick() - horaCaixaQuebrada) <= 2.4)
    if not janelaValida then return end

    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    local nHrp = npc:WaitForChild("HumanoidRootPart", 1.4)
    local hum = npc:FindFirstChildOfClass("Humanoid") or npc:WaitForChild("Humanoid", 1.4)
    if not nHrp or not hum or hum.Health <= 0 then return end

    local pontoRef = posCaixaQuebrada or (hrp and hrp.Position)
    if not pontoRef then return end

    if (nHrp.Position - pontoRef).Magnitude <= RAIO_SPAWN_CAIXA then
        npcsDaMinhaCaixa[npc] = true
        cacheListaNPC.t = 0
        hum.Died:Connect(function()
            ApagarRegistroNPC(npc, true)
        end)
    end
end

task.spawn(function()
    while true do
        local enemies = Workspace:FindFirstChild("Enemies") or Workspace:WaitForChild("Enemies", 20)
        if enemies then
            local connAdd = enemies.ChildAdded:Connect(TentarCapturarSpawnDaCaixa)
            local connRem = enemies.ChildRemoved:Connect(function(child)
                if npcsDaMinhaCaixa[child] then
                    ApagarRegistroNPC(child, true)
                end
            end)
            while enemies.Parent do
                task.wait(2)
            end
            connAdd:Disconnect()
            connRem:Disconnect()
        else
            task.wait(2)
        end
    end
end)

local function NPCsVivos()
    local agora = os.clock()
    if (agora - cacheListaNPC.t) < TTL_LISTA_NPC then
        return cacheListaNPC.lista
    end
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

local ObterApenasNPCsDaMinhaCaixa = NPCsVivos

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
        SessaoID = tostring(lp.UserId):sub(2, 4) .. tostring(thread):sub(10, 15)
    end)
    return SessaoID
end

task.spawn(function()
    while true do
        task.wait(25)
        SessaoID = nil
        ObterSessaoID()
    end
end)

local cacheRemotes = nil
local cacheRemotesTempo = 0

local function ObterRemotes()
    if cacheRemotes and (os.clock() - cacheRemotesTempo) < 5 then
        return cacheRemotes
    end
    cacheRemotesTempo = os.clock()
    local modules = ReplicatedStorage:FindFirstChild("Modules")
    local net = modules and modules:FindFirstChild("Net")
    cacheRemotes = {
        attack = net and net:FindFirstChild("RE/RegisterAttack"),
        hit = net and net:FindFirstChild("RE/RegisterHit")
    }
    return cacheRemotes
end

local function PrepararExtras(lista)
    local extras = {}
    for _, outro in ipairs(lista) do
        local h = outro:FindFirstChild("HumanoidRootPart")
        if h then
            extras[#extras + 1] = {outro, h}
        end
    end
    return extras
end

local function DispararHitEmTodos(lista, extras)
    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return end

    local remotes = ObterRemotes()
    local regAttack, regHit = remotes.attack, remotes.hit
    if not regAttack or not regHit then return end

    lista = lista or NPCsVivos()
    if #lista == 0 then return end
    extras = extras or PrepararExtras(lista)

    local sessao = ObterSessaoID()
    regAttack:FireServer(0.4)

    for _, npc in ipairs(lista) do
        local alvoHrp = npc:FindFirstChild("HumanoidRootPart")
        if alvoHrp then
            if sessao then
                regHit:FireServer(alvoHrp, extras, nil, sessao)
            else
                regHit:FireServer(alvoHrp, extras)
            end
        end
    end
end

-- =========================================================
-- NPC: STUN ÚNICO + MANUTENÇÃO COM ORÇAMENTO
-- =========================================================
local function AplicarStunCompleto(npc)
    if not cframeGrupoTravado then return end
    local nHrp = npc:FindFirstChild("HumanoidRootPart")
    local nHum = npc:FindFirstChildOfClass("Humanoid")
    if not nHrp or not nHum or nHum.Health <= 0 then return end

    local est = estadoNPC[npc]
    if est and est.aplicado then return end
    est = {}
    estadoNPC[npc] = est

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

    local orcamento = Perf.Cfg().orcamentoNPC
    for _, npc in ipairs(lista) do
        if orcamento <= 0 then break end
        local nHrp = npc:FindFirstChild("HumanoidRootPart")
        if nHrp then
            local est = estadoNPC[npc]
            local desvio = (nHrp.Position - cframeGrupoTravado.Position).Magnitude
            if not est or not est.aplicado then
                orcamento -= 1
                AplicarStunCompleto(npc)
            elseif desvio > DESVIOS_REANCORAR_ou_4 then
                orcamento -= 1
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
    local baseHrp = lista[1]:FindFirstChild("HumanoidRootPart")
    if baseHrp then
        cframeGrupoTravado = CFrame.new(baseHrp.Position)
        Compat.PropOculta(lp, "SimulationRadius", math.huge)
    end
end

local ultimoCicloNPC = 0

RunService.Stepped:Connect(function()
    if not getgenv().AutoNatalAtivo then return end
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

Modulos.NPCTracker = {
    Vivos = NPCsVivos,
    Apagar = ApagarRegistroNPC
}

-- =========================================================
-- PRESENTES
-- =========================================================
local refreshSujo = false
local function MarcarSujo()
    refreshSujo = true
end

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

    local part = ObterBasePartReal(box)
    if not part or not part.Parent then return false end
    return true
end

local function PresenteJaQuebrou(box)
    if not box or not box.Parent then return true end
    if presentesAbertosCache[box] then return true end
    if box.Name ~= "ChristmasGiftBox" then return true end
    if box:GetAttribute("Opened") == true or box:GetAttribute("Broken") == true or box:GetAttribute("Open") == true then
        return true
    end
    for _, d in ipairs(box:GetChildren()) do
        if d.Name == "Opened" or d.Name == "Broken" or d.Name == "Open" then return true end
        if d:IsA("ProximityPrompt") and d.Enabled == false then return true end
    end
    return false
end

local function ApagarPresenteAberto(box)
    if not box then return end
    presentesAbertosCache[box] = true
    if espMap[box] then
        pcall(function() espMap[box]:Destroy() end)
        espMap[box] = nil
    end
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

local function RegistrarPresente(obj)
    if not obj or presentesVivos[obj] then return end
    if not obj:IsDescendantOf(Workspace) then return end
    if not PresenteAindaFechado(obj) then return end

    presentesVivos[obj] = {part = ObterBasePartReal(obj)}
    totalPresentesVivos = totalPresentesVivos + 1
    MarcarSujo()
end

local conexaoNovosPresentes = nil
local conexaoSaidaPresentes = nil

local function LigarRegistroPresentes()
    if conexaoNovosPresentes then conexaoNovosPresentes:Disconnect() end
    if conexaoSaidaPresentes then conexaoSaidaPresentes:Disconnect() end

    conexaoNovosPresentes = Workspace.DescendantAdded:Connect(function(desc)
        if desc.Name == "ChristmasGiftBox" then
            RegistrarPresente(desc)
            return
        end
        if desc:IsA("BasePart") then
            local atual = desc.Parent
            local voltas = 0
            while atual and atual ~= Workspace and voltas < 4 do
                local info = presentesVivos[atual]
                if info then
                    if not info.part then info.part = desc end
                    break
                end
                atual = atual.Parent
                voltas = voltas + 1
            end
        end
    end)

    conexaoSaidaPresentes = Workspace.DescendantRemoving:Connect(function(desc)
        if presentesVivos[desc] then
            RemoverPresente(desc)
        end
    end)
end

LigarRegistroPresentes()

task.spawn(function()
    local descs = Workspace:GetDescendants()
    local i = 1
    while i <= #descs do
        local fim = math.min(i + 399, #descs)
        for k = i, fim do
            local d = descs[k]
            if d.Name == "ChristmasGiftBox" then
                RegistrarPresente(d)
            end
        end
        i = fim + 1
        task.wait()
    end
end)

task.spawn(function()
    while true do
        task.wait(1.5)
        local pasta = Workspace:FindFirstChild("ChristmasGiftBoxes")
        if pasta then
            for _, obj in ipairs(pasta:GetChildren()) do
                if not presentesVivos[obj] then
                    RegistrarPresente(obj)
                end
            end
        end
    end
end)

local function AtualizarLocaisEEsp()
    local ok, err = pcall(function()
        local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")

        for obj, bb in pairs(espMap) do
            if not presentesVivos[obj] or not PresenteAindaFechado(obj) then
                pcall(function() bb:Destroy() end)
                espMap[obj] = nil
            end
        end

        if not getgenv().AutoNatalAtivo then return end

        local itens = {}
        for obj, info in pairs(presentesVivos) do
            local part = info.part
            if part and part.Parent and PresenteAindaFechado(obj) then
                local d = hrp and (hrp.Position - part.Position).Magnitude or 0
                itens[#itens + 1] = {box = obj, part = part, dist = d}
            end
        end

        local limite = Config.OtimizarJogo and Perf.Cfg().limiteEsp or 999
        if #itens > limite then
            table.sort(itens, function(a, b) return a.dist < b.dist end)
            for i = #itens, limite + 1, -1 do
                local sobra = itens[i]
                if espMap[sobra.box] then
                    pcall(function() espMap[sobra.box]:Destroy() end)
                    espMap[sobra.box] = nil
                end
                itens[i] = nil
            end
        end

        if ultimoErroCompleto == "" then
            diagLbl.Text = "FPS: " .. math.floor(Perf.fps) .. " | Alvos: " .. #NPCsVivos()
                .. " | " .. (getgenv().ArmaNatal == "Fruit" and "Fruta" or getgenv().ArmaNatal)
                .. " | " .. Compat.Executor
        end

        for _, item in ipairs(itens) do
            local box, part = item.box, item.part
            local bb = espMap[box]
            if not bb then
                bb = Instance.new("BillboardGui")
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

            local lbl = bb:FindFirstChild("Dist")
            if lbl and hrp then
                lbl.Text = "[" .. math.floor((hrp.Position - part.Position).Magnitude) .. "m]"
            end
        end
    end)
    if not ok then
        DisparaAlertaErro("AtualizarESP", err)
    end
end

task.spawn(function()
    while true do
        if refreshSujo then
            refreshSujo = false
            AtualizarLocaisEEsp()
            task.wait(0.05)
        else
            task.wait(Perf.Cfg().esp)
            AtualizarLocaisEEsp()
        end
    end
end)

-- =========================================================
-- FRUTAS
-- =========================================================
local RARIDADES = {
    {"kitsune", "MITICA", Color3.fromRGB(255, 90, 190)},
    {"dragon", "MITICA", Color3.fromRGB(255, 90, 190)},
    {"leopard", "MITICA", Color3.fromRGB(255, 90, 190)},
    {"yeti", "MITICA", Color3.fromRGB(255, 90, 190)},
    {"gas", "MITICA", Color3.fromRGB(255, 90, 190)},
    {"dough", "MITICA", Color3.fromRGB(255, 90, 190)},
    {"venom", "MITICA", Color3.fromRGB(255, 90, 190)},
    {"spirit", "MITICA", Color3.fromRGB(255, 90, 190)},
    {"control", "MITICA", Color3.fromRGB(255, 90, 190)},
    {"shadow", "MITICA", Color3.fromRGB(255, 90, 190)},
    {"mammoth", "MITICA", Color3.fromRGB(255, 90, 190)},
    {"rex", "MITICA", Color3.fromRGB(255, 90, 190)},
    {"quake", "LENDARIA", Color3.fromRGB(255, 200, 60)},
    {"gravity", "LENDARIA", Color3.fromRGB(255, 200, 60)},
    {"paw", "LENDARIA", Color3.fromRGB(255, 200, 60)},
    {"portal", "LENDARIA", Color3.fromRGB(255, 200, 60)},
    {"rumble", "LENDARIA", Color3.fromRGB(255, 200, 60)},
    {"blizzard", "LENDARIA", Color3.fromRGB(255, 200, 60)},
    {"phoenix", "LENDARIA", Color3.fromRGB(255, 200, 60)},
    {"sound", "LENDARIA", Color3.fromRGB(255, 200, 60)},
    {"spider", "LENDARIA", Color3.fromRGB(255, 200, 60)},
    {"buddha", "LENDARIA", Color3.fromRGB(255, 200, 60)},
    {"love", "LENDARIA", Color3.fromRGB(255, 200, 60)},
    {"magma", "RARA", Color3.fromRGB(90, 170, 255)},
    {"barrier", "RARA", Color3.fromRGB(90, 170, 255)},
    {"ghost", "RARA", Color3.fromRGB(90, 170, 255)},
    {"light", "RARA", Color3.fromRGB(90, 170, 255)},
    {"rubber", "RARA", Color3.fromRGB(90, 170, 255)},
    {"diamond", "RARA", Color3.fromRGB(90, 170, 255)},
    {"dark", "RARA", Color3.fromRGB(90, 170, 255)},
    {"sand", "RARA", Color3.fromRGB(90, 170, 255)},
    {"ice", "RARA", Color3.fromRGB(90, 170, 255)},
    {"falcon", "RARA", Color3.fromRGB(90, 170, 255)},
    {"flame", "COMUM", Color3.fromRGB(210, 210, 210)},
    {"spike", "COMUM", Color3.fromRGB(210, 210, 210)},
    {"smoke", "COMUM", Color3.fromRGB(210, 210, 210)},
    {"bomb", "COMUM", Color3.fromRGB(210, 210, 210)},
    {"spring", "COMUM", Color3.fromRGB(210, 210, 210)},
    {"chop", "COMUM", Color3.fromRGB(210, 210, 210)},
    {"spin", "COMUM", Color3.fromRGB(210, 210, 210)},
    {"rocket", "COMUM", Color3.fromRGB(210, 210, 210)}
}

local function ObterRaridade(nome)
    local n = string.lower(nome)
    for _, item in ipairs(RARIDADES) do
        if string.find(n, item[1], 1, true) then
            return item[2], item[3]
        end
    end
    return "FRUTA", Color3.fromRGB(220, 220, 220)
end

local function DirecaoFlecha(de, para)
    local dir = Vector3.new(para.X - de.X, 0, para.Z - de.Z)
    if dir.Magnitude < 0.05 then return "•" end
    local cam = Workspace.CurrentCamera
    if not cam then return "•" end
    local look = cam.CFrame.LookVector
    local flatLook = Vector3.new(look.X, 0, look.Z)
    if flatLook.Magnitude < 0.05 then flatLook = Vector3.new(0, 0, -1) end
    local cross = flatLook:Cross(dir).Y
    local dot = flatLook:Dot(dir)
    local ang = math.deg(math.atan2(cross, dot))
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
    if obj == lp.Character then return false end
    if obj:IsA("Tool") then return false end
    if not (obj:IsA("Model") or obj:IsA("BasePart")) then return false end

    local n = string.lower(obj.Name)
    if not (string.find(n, "fruit") or string.find(n, "fruta")) then return false end

    for _, ex in ipairs({"dealer", "gacha", "spawner", "shop", "stand", "vendor", "citizen", "blox fruit"}) do
        if string.find(n, ex) then return false end
    end

    if not obj:FindFirstChild("Handle") then
        if not obj:FindFirstChildOfClass("ProximityPrompt") and not obj:GetAttribute("FruitId") and not obj:GetAttribute("Fruit") then
            return false
        end
    end

    return true
end

local function VoarAteFruta(obj)
    local info = frutasConhecidas[obj]
    if not info or not info.part or not info.part.Parent then return end

    if tweenAtual then
        pcall(function() tweenAtual:Cancel() end)
        tweenAtual = nil
    end
    destinoAtual = nil
    cframeFlutuarTrava = nil

    getgenv().IndoParaFruta = true
    indoParaFruta = obj

    task.spawn(function()
        local alvo = info.part.Position + Vector3.new(0, 3.2, 0)

        while getgenv().IndoParaFruta and indoParaFruta == obj do
            local char = lp.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if not hrp or not hum or hum.Health <= 0 then break end
            if not info.part.Parent then break end

            alvo = info.part.Position + Vector3.new(0, 3.2, 0)
            local dist = (alvo - hrp.Position).Magnitude

            if dist <= 4 then
                hrp.CFrame = CFramePara(alvo, info.part.Position)
                hrp.AssemblyLinearVelocity = Vector3.zero
                break
            end

            local passo = math.clamp(300 / math.max(dist, 1) * 0.03, 0.06, 1)
            hrp.CFrame = CFramePara(hrp.Position:Lerp(alvo, passo), info.part.Position)
            hrp.AssemblyLinearVelocity = Vector3.zero
            task.wait(0.03)
        end

        while getgenv().IndoParaFruta and indoParaFruta == obj do
            local char = lp.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if not hrp then break end
            if not info.part.Parent then break end
            hrp.CFrame = CFramePara(info.part.Position + Vector3.new(0, 3.2, 0), info.part.Position)
            hrp.AssemblyLinearVelocity = Vector3.zero
            task.wait(0.05)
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
        getgenv().IndoParaFruta = false
        if motivo then
            statusLbl.Text = "Status: " .. motivo
        end
    end
end

local function CriarEspFruta(obj, part)
    local bb = Instance.new("BillboardGui")
    bb.Name = "FrutaESP"
    bb.Size = UDim2.new(0, 230, 0, 32)
    bb.StudsOffset = Vector3.new(0, 3.4, 0)
    bb.AlwaysOnTop = true
    bb.MaxDistance = 6000
    bb.Parent = part

    local tit = Instance.new("TextLabel")
    tit.Name = "Tit"
    tit.Size = UDim2.new(1, 0, 0, 16)
    tit.BackgroundTransparency = 1
    tit.TextStrokeTransparency = 0.15
    tit.Font = Enum.Font.GothamBold
    tit.TextSize = 11
    tit.Text = obj.Name
    tit.Parent = bb

    local inf = Instance.new("TextLabel")
    inf.Name = "Inf"
    inf.Size = UDim2.new(0, 0, 0, 14)
    inf.Position = UDim2.new(0, 0, 0, 16)
    inf.BackgroundTransparency = 1
    inf.TextColor3 = Color3.fromRGB(255, 255, 255)
    inf.TextStrokeTransparency = 0.15
    inf.Font = Enum.Font.GothamSemibold
    inf.TextSize = 10
    inf.Text = "--"
    inf.Parent = bb

    return bb
end

local function DefinirEspFrutas(ativo)
    espFrutasAtivo = ativo
    Config.EspFrutas = ativo
    btnEspFruta.Text = ativo and "ESP fruta: ON" or "ESP fruta: OFF"
    btnEspFruta.BackgroundColor3 = ativo and Color3.fromRGB(40, 135, 95) or Color3.fromRGB(45, 48, 58)

    if not ativo then
        for obj, info in pairs(frutasConhecidas) do
            if info.bb then pcall(function() info.bb:Destroy() end) end
        end
        frutasConhecidas = {}
        totalFrutasConhecidas = 0
    end

    SolicitarSalvamento()
end

btnEspFruta.MouseButton1Click:Connect(function()
    DefinirEspFrutas(not espFrutasAtivo)
end)

local contadorScanFruta = 0
local LIMITE_FRUTAS = 40

local function AtualizarFrutas()
    if not espFrutasAtivo then return end

    local ok, err = pcall(function()
        local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")

        for obj, info in pairs(frutasConhecidas) do
            if not obj.Parent or not info.part or not info.part.Parent then
                RemoverFruta(obj, "Fruta pega — retomando farm")
            end
        end

        contadorScanFruta = contadorScanFruta + 1
        if contadorScanFruta % 4 == 0 or totalFrutasConhecidas == 0 then
            local function avaliar(obj)
                if frutasConhecidas[obj] then return end
                if totalFrutasConhecidas >= LIMITE_FRUTAS then return end
                if not EhFruta(obj) then return end
                local part = ParteDaFruta(obj)
                if not part then return end

                frutasConhecidas[obj] = {part = part, bb = CriarEspFruta(obj, part)}
                totalFrutasConhecidas = totalFrutasConhecidas + 1
            end

            local pastaFrutas = Workspace:FindFirstChild("Fruits") or Workspace:FindFirstChild("Fruit")
            if pastaFrutas then
                for _, c in ipairs(pastaFrutas:GetChildren()) do
                    avaliar(c)
                end
            end
            for _, c in ipairs(Workspace:GetChildren()) do
                avaliar(c)
            end
        end

        for obj, info in pairs(frutasConhecidas) do
            local part = info.part
            if part and part.Parent and info.bb and info.bb.Parent then
                local pos = part.Position
                local d = hrp and math.floor((hrp.Position - pos).Magnitude) or 0
                local rar, cor = ObterRaridade(obj.Name)
                local alvoAtual = (indoParaFruta == obj)

                info.bb.Tit.Text = obj.Name .. "  [" .. rar .. "]"
                info.bb.Tit.TextColor3 = alvoAtual and Color3.fromRGB(255, 230, 120) or cor
                info.bb.Inf.Text = DirecaoFlecha(hrp and hrp.Position or pos, pos)
                    .. " " .. d .. "m  ("
                    .. math.floor(pos.X) .. ", " .. math.floor(pos.Y) .. ", " .. math.floor(pos.Z) .. ")"
            end
        end
    end)
    if not ok then
        DisparaAlertaErro("AtualizarFrutas", err)
    end
end

task.spawn(function()
    while true do
        task.wait(Perf.Cfg().frutas)
        AtualizarFrutas()
    end
end)

Modulos.FruitESP = { Atualizar = AtualizarFrutas, Ir = VoarAteFruta, Definir = DefinirEspFrutas }

btnIrFruta.MouseButton1Click:Connect(function()
    if getgenv().IndoParaFruta then
        getgenv().IndoParaFruta = false
        indoParaFruta = nil
        statusLbl.Text = "Status: Retomando farm"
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

    if melhor then
        VoarAteFruta(melhor)
    else
        statusLbl.Text = "Status: Nenhuma fruta no mapa"
    end
end)

-- =========================================================
-- FLUTUAÇÃO (limitada a ~30Hz, sem varredura de descendentes)
-- =========================================================
local intervaloFlutuar = 1 / 30
local ultimoFlutuar = 0

RunService.Heartbeat:Connect(function()
    local agora = os.clock()
    if (agora - ultimoFlutuar) < intervaloFlutuar then return end
    ultimoFlutuar = agora

    local ok, err = pcall(function()
        local char = lp.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")

        if getgenv().AutoNatalAtivo and hrp and hum and hum.Health > 0 then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero

            if not hum.PlatformStand then
                hum.PlatformStand = true
            end

            if not hrp:FindFirstChild("NatalFlutuarBV") then
                local bv = Instance.new("BodyVelocity")
                bv.Name = "NatalFlutuarBV"
                bv.MaxForce = Vector3.new(100000, 100000, 100000)
                bv.Velocity = Vector3.zero
                bv.Parent = hrp
            end

            if cframeFlutuarTrava and not getgenv().IndoParaFruta then
                hrp.CFrame = CFrameYaw(cframeFlutuarTrava.Position, yawAtual)
            end
        else
            cframeFlutuarTrava = nil
            if hum and hum.PlatformStand then
                hum.PlatformStand = false
            end
            if hrp then
                local bv = hrp:FindFirstChild("NatalFlutuarBV")
                if bv then bv:Destroy() end
            end
        end
    end)
    if not ok then
        DisparaAlertaErro("FlutuarHeartbeat", err)
    end
end)

-- =========================================================
-- VOO (yaw fixo)
-- =========================================================
local function VoarComTween(targetPos, olharPos)
    local ok, err = pcall(function()
        local char = lp.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum or hum.Health <= 0 then return end

        local targetCF = CFramePara(targetPos, olharPos)
        local dist = (targetPos - hrp.Position).Magnitude

        if dist <= SALTO_INSTANTANEO then
            if tweenAtual then
                tweenAtual:Cancel()
                tweenAtual = nil
            end
            destinoAtual = nil
            cframeFlutuarTrava = targetCF
            hrp.CFrame = targetCF
            return
        end

        cframeFlutuarTrava = nil

        if tweenAtual and tweenAtual.PlaybackState == Enum.PlaybackState.Playing and destinoAtual
            and (destinoAtual - targetPos).Magnitude < 4 then
            return
        end

        if tweenAtual then tweenAtual:Cancel() end
        destinoAtual = targetPos
        local tempo = math.max(dist / VELOCIDADE_TWEEN, 0.04)
        tweenAtual = TweenService:Create(hrp, TweenInfo.new(tempo, Enum.EasingStyle.Linear), {CFrame = targetCF})
        tweenAtual:Play()
    end)
    if not ok then
        DisparaAlertaErro("VoarComTween", err)
    end
end

-- =========================================================
-- HAKI + EQUIPAMENTO (ramo de fruta por slot)
-- =========================================================
local function TemClickUtil(tool)
    if not tool then return false end
    if tool:FindFirstChild("LeftClickRemote") then return true end
    for _, d in ipairs(tool:GetChildren()) do
        if d:IsA("RemoteEvent") and string.find(string.lower(d.Name), "click") then return true end
    end
    return false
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
    return pcall(function()
        VirtualInputManager:SendKeyEvent(true, tecla, false, game)
        task.wait(0.06)
        VirtualInputManager:SendKeyEvent(false, tecla, false, game)
    end)
end

local function ClicarSlotHotbar(n)
    local playerGui = lp:FindFirstChild("PlayerGui")
    local main = playerGui and playerGui:FindFirstChild("Main")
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

local function AutoHakiEArma()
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

        if getgenv().ArmaNatal == "Fruit" then
            EquiparFruta()
            return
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
-- SKILLS
-- =========================================================
local function AcionarSkillCompleta(letra, keyCode, posAlvo)
    local cam = Workspace.CurrentCamera
    local screenPos = cam and cam:WorldToViewportPoint(posAlvo)
    local mx = (screenPos and screenPos.X) or 400
    local my = (screenPos and screenPos.Y) or 300

    if screenPos then
        MoverMiniMouse(mx, my)
        PulsarMiniMouse()
    end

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
                    Compat.Sinal(obj.MouseButton1Down)
                end
            end
        end
    end

    task.wait(0.05)

    pcall(function()
        VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
        VirtualInputManager:SendMouseButtonEvent(mx, my, 0, true, game, 1)
        task.wait(0.03)
        VirtualInputManager:SendMouseButtonEvent(mx, my, 0, false, game, 1)
    end)

    if skillsGui then
        for _, obj in ipairs(skillsGui:GetDescendants()) do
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

local function UsarSkillsComMouseNosNPCs(listaNPCs)
    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local tool = char and char:FindFirstChildOfClass("Tool")

    if not hrp or not hum or hum.Health <= 0 or not tool or tool.ToolTip ~= getgenv().ArmaNatal or #listaNPCs == 0 then
        return false
    end

    local refHrp = listaNPCs[1]:FindFirstChild("HumanoidRootPart")
    if not refHrp then return false end

    local centro = cframeGrupoTravado or refHrp.CFrame
    local usouAlguma = false

    local listaSkills = {
        {letra = "Z", code = Enum.KeyCode.Z},
        {letra = "X", code = Enum.KeyCode.X},
        {letra = "C", code = Enum.KeyCode.C}
    }

    for _, sk in ipairs(listaSkills) do
        if not getgenv().AutoNatalAtivo or hum.Health <= 0 then break end
        if tick() < (cooldownsSkill[sk.letra] or 0) then continue end

        local vivosAgora = NPCsVivos()
        if #vivosAgora == 0 then break end

        local tAtual = char:FindFirstChildOfClass("Tool")
        if not tAtual or tAtual.ToolTip ~= getgenv().ArmaNatal then break end

        local baseAlvo = cframeGrupoTravado or centro
        alvoMouseCFrame = baseAlvo
        alvoMousePart = refHrp

        local y = YawDe(hrp.Position, baseAlvo.Position)
        if y then yawAtual = AproximarAngulo(yawAtual, y, 0.6) end
        cframeFlutuarTrava = CFrameYaw(hrp.Position, yawAtual)
        hrp.CFrame = cframeFlutuarTrava

        cooldownsSkill[sk.letra] = tick() + (temposSkill[sk.letra] or 6)
        usouAlguma = true

        AcionarSkillCompleta(sk.letra, sk.code, baseAlvo.Position)
        DispararHitEmTodos()
        task.wait(0.1)
    end

    alvoMouseCFrame = nil
    alvoMousePart = nil
    return usouAlguma
end

task.spawn(function()
    while true do
        if getgenv().AutoNatalAtivo and Config.SkillsInteligentes and not getgenv().GirandoGacha and not getgenv().IndoParaFruta then
            local ok, err = pcall(function()
                local char = lp.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local npcsPerto = NPCsVivos()
                local alcance = (getgenv().ArmaNatal == "Fruit") and ALCANCE_SKILL_FRUTA or ALCANCE_SKILL

                if #npcsPerto > 0 and hrp and hum and hum.Health > 0 then
                    local alvoHrp = npcsPerto[1]:FindFirstChild("HumanoidRootPart")
                    if alvoHrp and (hrp.Position - alvoHrp.Position).Magnitude <= alcance then
                        UsarSkillsComMouseNosNPCs(npcsPerto)
                    end
                else
                    alvoMouseCFrame = nil
                    alvoMousePart = nil
                end
            end)
            if not ok then
                DisparaAlertaErro("AutoSkillsMouse", err)
            end
            task.wait(0.3)
        else
            alvoMouseCFrame = nil
            alvoMousePart = nil
            task.wait(0.1)
        end
    end
end)

-- =========================================================
-- MELHOR ALVO NA TELA + MULTI-ALVO
-- =========================================================
local function MelhorParteNPC(root, lista)
    local melhor, menor = nil, math.huge
    for _, npc in ipairs(lista) do
        local hrp = npc:FindFirstChild("HumanoidRootPart")
        local hum = npc:FindFirstChildOfClass("Humanoid")
        if hrp and hum and hum.Health > 0 then
            local d = (hrp.Position - root.Position).Magnitude
            if d < menor then
                local sp = PosTelaDe(hrp)
                if sp then
                    melhor, menor = hrp, d
                end
            end
        end
    end
    return melhor
end

-- Dois alvos por rajada, em rodizio, para acertar mais de um NPC por ciclo.
local function AlvosDaRajada(root, lista)
    local naTela = {}
    for _, npc in ipairs(lista) do
        local h = npc:FindFirstChild("HumanoidRootPart")
        local hum = npc:FindFirstChildOfClass("Humanoid")
        if h and hum and hum.Health > 0 and PosTelaDe(h) then
            naTela[#naTela + 1] = h
        end
    end
    if #naTela == 0 then return {} end

    indiceAlvoRajada = (indiceAlvoRajada % #naTela) + 1
    local escolhidos = {naTela[indiceAlvoRajada]}
    if #naTela > 1 and MAX_ALVOS_POR_RAJADA > 1 then
        escolhidos[2] = naTela[(indiceAlvoRajada % #naTela) + 1]
    end
    return escolhidos
end

-- =========================================================
-- FAST CLICK COM TAXA DINÂMICA
-- =========================================================
task.spawn(function()
    local acumuladorNPC = 0
    local acumuladorCaixa = 0
    local ultimoTempo = os.clock()
    local jitter = 1

    while true do
        local agora = os.clock()
        local dt = agora - ultimoTempo
        ultimoTempo = agora

        if getgenv().AutoNatalAtivo and not getgenv().GirandoGacha then
            if dt > 0.25 then dt = 0.25 end
            local cfg = Perf.Cfg()
            if math.random() < 0.08 then jitter = 0.85 + math.random() * 0.3 end

            acumuladorNPC = acumuladorNPC + dt * cfg.hits * jitter
            local disparosNPC = math.min(math.floor(acumuladorNPC), 3)
            acumuladorNPC = acumuladorNPC - disparosNPC

            acumuladorCaixa = acumuladorCaixa + dt * cfg.hitsCaixa * jitter
            local cliquesCaixa = math.min(math.floor(acumuladorCaixa), 2)
            acumuladorCaixa = acumuladorCaixa - cliquesCaixa

            local ok, err = pcall(function()
                local char = lp.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local tool = char and char:FindFirstChildOfClass("Tool")
                if not hrp or not hum or hum.Health <= 0 then return end

                if tool then
                    local remote = tool:FindFirstChild("LeftClickRemote")
                    if remote and remote:IsA("RemoteEvent") then
                        local alvoPos = partAlvoAtual and partAlvoAtual.Position
                            or (cframeGrupoTravado and cframeGrupoTravado.Position)
                        local dir = alvoPos and (alvoPos - hrp.Position).Unit or Vector3.new(0, -1, 0)
                        remote:FireServer(dir, 1)
                    end
                end

                if disparosNPC > 0 then
                    local listaAgora = NPCsVivos()
                    if #listaAgora > 0 then
                        local remotes = ObterRemotes()
                        local regAttack, regHit = remotes.attack, remotes.hit
                        if regAttack and regHit then
                            local extras = PrepararExtras(listaAgora)
                            local sessao = ObterSessaoID()
                            regAttack:FireServer(0.4)
                            for _ = 1, disparosNPC do
                                for _, npc in ipairs(listaAgora) do
                                    local alvoHrp = npc:FindFirstChild("HumanoidRootPart")
                                    if alvoHrp then
                                        if sessao then
                                            regHit:FireServer(alvoHrp, extras, nil, sessao)
                                        else
                                            regHit:FireServer(alvoHrp, extras)
                                        end
                                    end
                                end
                            end
                        end

                        local escolhidos = AlvosDaRajada(hrp, listaAgora)
                        for _, alvoNPC in ipairs(escolhidos) do
                            alvoMouseCFrame = cframeGrupoTravado or CFrame.new(alvoNPC.Position)
                            alvoMousePart = alvoNPC
                            ClickNoAlvo(alvoNPC, CLICKS_VIRTUAIS_NPC, false)
                        end
                    end
                end

                if cliquesCaixa > 0 and boxAlvoAtual and partAlvoAtual then
                    alvoMouseCFrame = CFrame.new(partAlvoAtual.Position)
                    alvoMousePart = partAlvoAtual
                    ClickNoAlvo(partAlvoAtual, CLICKS_VIRTUAIS_CAIXA, false)

                    local remotes = ObterRemotes()
                    local regAttack, regHit = remotes.attack, remotes.hit

                    if regAttack and regHit then
                        local todasPecas = {}
                        for _, desc in ipairs(boxAlvoAtual:GetDescendants()) do
                            if desc:IsA("BasePart") and desc ~= partAlvoAtual then
                                todasPecas[#todasPecas + 1] = {boxAlvoAtual, desc}
                            end
                        end
                        local sessao = ObterSessaoID()
                        regAttack:FireServer(0.4)
                        for _ = 1, cliquesCaixa do
                            if sessao then
                                regHit:FireServer(partAlvoAtual, todasPecas, nil, sessao)
                            else
                                regHit:FireServer(partAlvoAtual, todasPecas)
                            end
                        end
                    end

                    for _, cd in ipairs(boxAlvoAtual:GetDescendants()) do
                        if cd:IsA("ClickDetector") then Compat.ClickDetector(cd) end
                    end
                    for _, pp in ipairs(boxAlvoAtual:GetDescendants()) do
                        if pp:IsA("ProximityPrompt") then Compat.Prompt(pp) end
                    end
                    for _, ti in ipairs(boxAlvoAtual:GetDescendants()) do
                        if ti:IsA("TouchTransmitter") and ti.Parent then
                            Compat.Toque(hrp, ti.Parent)
                        end
                    end
                end
            end)
            if not ok then
                DisparaAlertaErro("FastClick", err)
            end

            task.wait()
        else
            acumuladorNPC = 0
            acumuladorCaixa = 0
            task.wait(0.04)
        end
    end
end)

-- =========================================================
-- PRESENTE MAIS PRÓXIMO
-- =========================================================
local function PegarPresenteMaisProximo()
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil, nil end

    local maisPerto, partMaisPerto = nil, nil
    local menorDist = math.huge

    for obj, info in pairs(presentesVivos) do
        local part = info.part
        if part and part.Parent and PresenteAindaFechado(obj) then
            local dist = (hrp.Position - part.Position).Magnitude
            if dist < menorDist then
                menorDist = dist
                maisPerto = obj
                partMaisPerto = part
            end
        end
    end

    return maisPerto, partMaisPerto
end

-- =========================================================
-- LOOP PRINCIPAL
-- =========================================================
task.spawn(function()
    local tempoInicioPresente = 0
    local posUltimoPresente = nil

    if getgenv().AutoNatalAtivo then
        task.wait(1.4)
        AtualizarLocaisEEsp()
    end

    while task.wait(0.03) do
        if not getgenv().AutoNatalAtivo then
            continue
        end

        local ok, err = pcall(function()
            local char = lp.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")

            if not hrp or not hum or hum.Health <= 0 then
                ResetarEstadoParaNovoVida()
                tempoInicioPresente = 0
                statusLbl.Text = "Status: Morreu - Aguardando Respawn"
                return
            end

            AutoHakiEArma()

            if getgenv().IndoParaFruta then
                statusLbl.Text = "Status: Indo até a fruta (botão volta)"
                return
            end

            if getgenv().GirandoGacha then
                statusLbl.Text = "Status: Girando gacha..."
                return
            end

            if boxAlvoAtual and (not PresenteAindaFechado(boxAlvoAtual) or PresenteJaQuebrou(boxAlvoAtual)) then
                if posUltimoPresente then
                    posCaixaQuebrada = posUltimoPresente
                    horaCaixaQuebrada = tick()
                end
                esperandoCaixaQuebrar = false
                ApagarPresenteAberto(boxAlvoAtual)
                boxAlvoAtual = nil
                partAlvoAtual = nil
                tempoInicioPresente = 0
                tentativasCaixa = 0

                Config.PresentesNoServerAtual = Config.PresentesNoServerAtual + 1
                Config.TotalPresentesGeral = Config.TotalPresentesGeral + 1
                atualizarContadorUI()
                SolicitarSalvamento()

                boxAlvoAtual, partAlvoAtual = PegarPresenteMaisProximo()
                AtualizarLocaisEEsp()
            end

            local listaNPCs = NPCsVivos()
            if #listaNPCs > 0 then
                if tweenAtual then
                    tweenAtual:Cancel()
                    tweenAtual = nil
                end

                DefinirGrupoTravado(listaNPCs)

                local basePos = cframeGrupoTravado and cframeGrupoTravado.Position
                    or listaNPCs[1].HumanoidRootPart.Position
                local posFlutuarNPC = basePos + Vector3.new(0, ALTURA_EM_CIMA_NPC, 0)
                VoarComTween(posFlutuarNPC, basePos)

                local distNPC = (hrp.Position - posFlutuarNPC).Magnitude
                if distNPC <= 14 then
                    statusLbl.Text = "Status: Batendo em " .. #listaNPCs .. " NPCs (todos)"
                else
                    statusLbl.Text = "Status: Indo aos NPCs (" .. math.floor(distNPC) .. "m)"
                end
                return
            end

            if not boxAlvoAtual or not PresenteAindaFechado(boxAlvoAtual) then
                boxAlvoAtual, partAlvoAtual = PegarPresenteMaisProximo()
                tempoInicioPresente = 0
                tentativasCaixa = 0
                esperandoCaixaQuebrar = false
            end

            if boxAlvoAtual and partAlvoAtual then
                posUltimoPresente = partAlvoAtual.Position
                local posFlutuarPresente = partAlvoAtual.Position + Vector3.new(0, ALTURA_EM_CIMA_PRESENTE, 0)
                VoarComTween(posFlutuarPresente, partAlvoAtual.Position)

                local dist = (hrp.Position - posFlutuarPresente).Magnitude
                if dist <= RAIO_QUEBRA_PRESENTE then
                    esperandoCaixaQuebrar = true
                    posCaixaQuebrada = partAlvoAtual.Position
                    horaCaixaQuebrada = tick()

                    if tempoInicioPresente == 0 then
                        tempoInicioPresente = tick()
                    end

                    if (tick() - tempoInicioPresente) >= TEMPO_MAX_PRESENTE then
                        if PresenteAindaFechado(boxAlvoAtual) and tentativasCaixa < TENTATIVAS_MAX_CAIXA then
                            tentativasCaixa = tentativasCaixa + 1
                            tempoInicioPresente = 0
                        else
                            local posRef = partAlvoAtual.Position
                            ApagarPresenteAberto(boxAlvoAtual)
                            boxAlvoAtual = nil
                            partAlvoAtual = nil
                            tempoInicioPresente = 0
                            tentativasCaixa = 0
                            esperandoCaixaQuebrar = false
                            posCaixaQuebrada = posRef
                            horaCaixaQuebrada = tick()

                            Config.PresentesNoServerAtual = Config.PresentesNoServerAtual + 1
                            Config.TotalPresentesGeral = Config.TotalPresentesGeral + 1
                            atualizarContadorUI()
                            SolicitarSalvamento()

                            boxAlvoAtual, partAlvoAtual = PegarPresenteMaisProximo()
                            AtualizarLocaisEEsp()
                            return
                        end
                    end

                    cframeFlutuarTrava = CFrameYaw(posFlutuarPresente, yawAtual)
                    hrp.CFrame = cframeFlutuarTrava
                    statusLbl.Text = "Status: Quebrando (" .. string.format("%.1f", tick() - tempoInicioPresente) .. "s / 1.0s)"
                else
                    esperandoCaixaQuebrar = false
                    statusLbl.Text = "Status: Voando (" .. math.floor(dist) .. "m)"
                end
            else
                esperandoCaixaQuebrar = false
                cframeFlutuarTrava = CFrameYaw(hrp.Position, yawAtual)
                statusLbl.Text = "Status: Nenhum presente fechado!"
                AtualizarLocaisEEsp()
            end
        end)

        if not ok then
            DisparaAlertaErro("LoopPrincipal", err)
        end
    end
end)

-- =========================================================
-- LIGA / DESLIGA
-- =========================================================
btn.MouseButton1Click:Connect(function()
    getgenv().AutoNatalAtivo = not getgenv().AutoNatalAtivo
    Config.AutoNatalAtivo = getgenv().AutoNatalAtivo
    SalvarConfiguracaoDelta()

    if getgenv().AutoNatalAtivo then
        ultimoErroCompleto = ""
        npcsDaMinhaCaixa = {}
        estadoNPC = setmetatable({}, {__mode = "k"})
        cacheListaNPC.t = 0
        SessaoID = nil
        ObterSessaoID()
        ResetarEstadoParaNovoVida()
        stroke.Color = Color3.fromRGB(55, 65, 85)
        diagLbl.TextColor3 = Color3.fromRGB(255, 190, 110)
        btn.Text = "DESLIGAR FARM"
        btn.BackgroundColor3 = Color3.fromRGB(35, 165, 85)
        statusLbl.Text = "Status: Iniciando..."
        AtualizarLocaisEEsp()
    else
        ResetarEstadoParaNovoVida()
        npcsDaMinhaCaixa = {}
        estadoNPC = setmetatable({}, {__mode = "k"})
        cacheListaNPC.lista = {}
        miniMouse.Visible = false
        btn.Text = "LIGAR FARM"
        btn.BackgroundColor3 = Color3.fromRGB(185, 45, 55)
        statusLbl.Text = "Status: Parado (Salvo no Delta)"
        for obj, bb in pairs(espMap) do
            if bb then bb:Destroy() end
        end
        espMap = {}
    end
end)

-- Auto Natal 2026 Ultimate (ItemId + EffectReferences + ConsumeEvent + Entregas + Modo Inteligente)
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
local ARQUIVO_ANALISE = PASTA_DELTA .. "/presente_analise.txt"

local RARIDADES = {"Uncommon", "Rare", "Legendary", "Mythical", "Admin"}

local ConfigPadrao = {
    AutoNatalAtivo = false,
    ArmaNatal = "Melee",
    SkillsInteligentes = true,
    OtimizarJogo = true,
    EventoPresente = true,
    AbrirSeCheio = true,
    AutoChamine = false,
    AutoInteligente = false,
    MetaMeias = 10,
    MeiasManual = 0,
    ReservaMeias = 0,
    UsarMeiasParaTroca = true,
    EsperaSemMeias = 480,
    TempoMaxCasa = 50,
    PresentesNoServerAtual = 0,
    TotalPresentesGeral = 0,
    TotalNPCsGeral = 0,
    GiftsGuardados = 0,
    FrutasGuardadas = 0,
    GiftsPorRaridade = {},
    MapaItemId = {["1284"] = "Uncommon"}
}

for _, r in ipairs(RARIDADES) do
    ConfigPadrao.GiftsPorRaridade[r] = 0
end

local Config = {}
for k, v in pairs(ConfigPadrao) do
    Config[k] = v
end
Config.GiftsPorRaridade = {}
for _, r in ipairs(RARIDADES) do
    Config.GiftsPorRaridade[r] = 0
end
Config.MapaItemId = {["1284"] = "Uncommon"}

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
                    if k ~= "GiftsPorRaridade" and k ~= "MapaItemId" and dados[k] ~= nil then
                        Config[k] = dados[k]
                    end
                end
                if type(dados.GiftsPorRaridade) == "table" then
                    for _, r in ipairs(RARIDADES) do
                        local v = dados.GiftsPorRaridade[r]
                        if type(v) == "number" then
                            Config.GiftsPorRaridade[r] = v
                        end
                    end
                end
                if type(dados.MapaItemId) == "table" then
                    for id, r in pairs(dados.MapaItemId) do
                        if type(r) == "string" then
                            Config.MapaItemId[tostring(id)] = r
                        end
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

-- Configurações calibradas
local VELOCIDADE_TWEEN = 215
local ALTURA_EM_CIMA_PRESENTE = 5.5
local ALTURA_EM_CIMA_NPC = 15
local RAIO_SPAWN_CAIXA = 35
local TEMPO_MAX_PRESENTE = 2.2
local LIMITE_ESP_OTIMIZADO = 45
local HITS_POR_FRAME = 3
local MINUTO_EVENTO = 55
local MINUTO_EVENTO_FIM = 2
local ANTECEDENCIA_EVENTO = 300
local RAIO_EVENTO = 800
local TEMPO_SEGURAR = 2.5
local TEMPO_MAX_COLETA = 15
local MAX_TENTATIVAS_GUARDAR = 6
local MAX_TENTATIVAS_PEGAR = 5
local MAX_TENTATIVAS_ABRIR = 3
local DIST_APROXIMAR = 7
local DIST_STORAGE = 8
local PAUSA_ENTRE_CICLOS = 90
local CAPACIDADE_POR_RARIDADE = 5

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

local cframeGrupoTravado = nil
local tweenAtual = nil
local destinoAtual = nil
local cframeFlutuarTrava = nil
local alvoMouseCFrame = nil
local alvoMousePart = nil
local boxAlvoAtual = nil
local partAlvoAtual = nil

local function CommF()
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    return remotes and remotes:FindFirstChild("CommF_")
end

local function ClicarEm(x, y)
    pcall(function() VirtualInputManager:SendMouseMoveEvent(x, y, game) end)
    task.wait(0.04)
    pcall(function() VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1) end)
    task.wait(0.04)
    pcall(function() VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1) end)
end

-- =========================================================
-- MOUSE VIRTUAL 1: PEGAR
-- =========================================================
local guiMouse = Instance.new("ScreenGui")
guiMouse.Name = "AutoNatalMouses"
guiMouse.ResetOnSpawn = false
guiMouse.IgnoreGuiInset = true
guiMouse.DisplayOrder = 5000
guiMouse.Parent = gethui and gethui() or lp:WaitForChild("PlayerGui")

local miniMouse = Instance.new("Frame")
miniMouse.Name = "MiniMousePegar"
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
sAnel.Thickness = 1.5
sAnel.Transparency = 0.4
sAnel.Parent = anelMouse

-- =========================================================
-- MOUSE VIRTUAL 2: GUARDAR
-- =========================================================
local mouseGuardar = Instance.new("Frame")
mouseGuardar.Name = "MiniMouseGuardar"
mouseGuardar.Size = UDim2.new(0, 18, 0, 18)
mouseGuardar.Position = UDim2.new(0, -50, 0, -50)
mouseGuardar.BackgroundColor3 = Color3.fromRGB(60, 235, 130)
mouseGuardar.BorderSizePixel = 0
mouseGuardar.Active = false
mouseGuardar.Visible = false
mouseGuardar.ZIndex = 5002
mouseGuardar.Parent = guiMouse

local cGuardar = Instance.new("UICorner")
cGuardar.CornerRadius = UDim.new(0, 3)
cGuardar.Parent = mouseGuardar

local sGuardar = Instance.new("UIStroke")
sGuardar.Color = Color3.fromRGB(10, 40, 20)
sGuardar.Thickness = 2
sGuardar.Parent = mouseGuardar

local rotuloGuardar = Instance.new("TextLabel")
rotuloGuardar.Size = UDim2.new(1, 0, 1, 0)
rotuloGuardar.BackgroundTransparency = 1
rotuloGuardar.Text = "S"
rotuloGuardar.TextColor3 = Color3.fromRGB(10, 40, 20)
rotuloGuardar.Font = Enum.Font.GothamBlack
rotuloGuardar.TextSize = 10
rotuloGuardar.ZIndex = 5003
rotuloGuardar.Parent = mouseGuardar

local function MoverMousePegar(x, y)
    mouseGuardar.Visible = false
    miniMouse.Visible = true
    local tween = TweenService:Create(miniMouse, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position = UDim2.new(0, math.floor(x) - 8, 0, math.floor(y) - 8)
    })
    tween:Play()
end

local function PulsarMousePegar()
    local t = TweenService:Create(miniMouse, TweenInfo.new(0.09, Enum.EasingStyle.Quad), {
        Size = UDim2.new(0, 10, 0, 10)
    })
    t:Play()
    task.delay(0.12, function()
        local t2 = TweenService:Create(miniMouse, TweenInfo.new(0.12, Enum.EasingStyle.Quad), {
            Size = UDim2.new(0, 16, 0, 16)
        })
        t2:Play()
    end)
end

local function MoverMouseGuardar(x, y)
    miniMouse.Visible = false
    mouseGuardar.Visible = true
    local tween = TweenService:Create(mouseGuardar, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position = UDim2.new(0, math.floor(x) - 9, 0, math.floor(y) - 9)
    })
    tween:Play()
end

local function PulsarMouseGuardar()
    local t = TweenService:Create(mouseGuardar, TweenInfo.new(0.08, Enum.EasingStyle.Quad), {
        Size = UDim2.new(0, 11, 0, 11)
    })
    t:Play()
    task.delay(0.1, function()
        local t2 = TweenService:Create(mouseGuardar, TweenInfo.new(0.1, Enum.EasingStyle.Quad), {
            Size = UDim2.new(0, 18, 0, 18)
        })
        t2:Play()
    end)
end

local function EsconderMouses()
    miniMouse.Visible = false
    mouseGuardar.Visible = false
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

pcall(function()
    local promptOverlay = CoreGui:FindFirstChild("RobloxPromptGui") and CoreGui.RobloxPromptGui:FindFirstChild("promptOverlay")
    if promptOverlay then
        promptOverlay.ChildAdded:Connect(function(child)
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
-- OTIMIZAÇÃO (preserva arco-íris do gift)
-- =========================================================
local otimizacaoAtiva = false
local guardado = setmetatable({}, {__mode = "k"})
local conexaoOtimizacao = nil
local luzGuardada = nil

local function EhGiftTool(o)
    if not o or not o:IsA("Tool") then return false end
    local tipo = o:GetAttribute("ToolType")
    if tipo == "HolidayGift" then return true end
    return string.find(string.lower(o.Name), "holiday gift") ~= nil
end

local function DentroDeGift(inst)
    local atual = inst
    local nivel = 0
    while atual and nivel < 4 do
        if EhGiftTool(atual) then return true end
        atual = atual.Parent
        nivel = nivel + 1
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
    if not otimizacaoAtiva then return end
    pcall(function()
        if v:IsA("Highlight") then
            if DentroDeGift(v) then return end
            Guardar(v, "Enabled", v.Enabled)
            v.Enabled = false
            return
        end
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
    return Config.OtimizarJogo and 0.8 or 0.35
end

-- =========================================================
-- INTERFACE
-- =========================================================
local gui = Instance.new("ScreenGui")
gui.Name = "AutoNatalUltimateSave"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = gethui and gethui() or lp:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 240, 0, 302)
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
titulo.Size = UDim2.new(0.80, 0, 0, 24)
titulo.Position = UDim2.new(0.05, 0, 0, 0)
titulo.BackgroundTransparency = 1
titulo.Text = "NATAL 2026 ULTIMATE"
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

btnMin.MouseButton1Click:Connect(function()
    minimizado = not minimizado
    frame.Size = minimizado and UDim2.new(0, 240, 0, 25) or UDim2.new(0, 240, 0, 302)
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
btnSkills.BackgroundColor3 = Config.SkillsInteligentes and Color3.fromRGB(40, 135, 95) or Color3.fromRGB(45, 48, 58)
btnSkills.TextColor3 = Color3.fromRGB(255, 255, 255)
btnSkills.Font = Enum.Font.GothamBold
btnSkills.TextSize = 9
btnSkills.Text = Config.SkillsInteligentes and "Skills: ON" or "Skills: OFF"
btnSkills.Parent = frame

local cSk = Instance.new("UICorner")
cSk.CornerRadius = UDim.new(0, 6)
cSk.Parent = btnSkills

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

local btnEvento = Instance.new("TextButton")
btnEvento.Size = UDim2.new(0.43, 0, 0, 22)
btnEvento.Position = UDim2.new(0.05, 0, 0, 145)
btnEvento.BackgroundColor3 = Config.EventoPresente and Color3.fromRGB(190, 45, 60) or Color3.fromRGB(45, 48, 58)
btnEvento.TextColor3 = Color3.fromRGB(255, 255, 255)
btnEvento.Font = Enum.Font.GothamBold
btnEvento.TextSize = 8
btnEvento.Text = Config.EventoPresente and "Evento: ON" or "Evento: OFF"
btnEvento.Parent = frame

local cEv = Instance.new("UICorner")
cEv.CornerRadius = UDim.new(0, 6)
cEv.Parent = btnEvento

local btnAbrirCheio = Instance.new("TextButton")
btnAbrirCheio.Size = UDim2.new(0.43, 0, 0, 22)
btnAbrirCheio.Position = UDim2.new(0.52, 0, 0, 145)
btnAbrirCheio.BackgroundColor3 = Config.AbrirSeCheio and Color3.fromRGB(160, 110, 30) or Color3.fromRGB(45, 48, 58)
btnAbrirCheio.TextColor3 = Color3.fromRGB(255, 255, 255)
btnAbrirCheio.Font = Enum.Font.GothamBold
btnAbrirCheio.TextSize = 8
btnAbrirCheio.Text = Config.AbrirSeCheio and "Cheio: Abrir" or "Cheio: Parar"
btnAbrirCheio.Parent = frame

local cAbr = Instance.new("UICorner")
cAbr.CornerRadius = UDim.new(0, 6)
cAbr.Parent = btnAbrirCheio

local btnAnalisar = Instance.new("TextButton")
btnAnalisar.Size = UDim2.new(0.43, 0, 0, 20)
btnAnalisar.Position = UDim2.new(0.05, 0, 0, 171)
btnAnalisar.BackgroundColor3 = Color3.fromRGB(120, 90, 20)
btnAnalisar.TextColor3 = Color3.fromRGB(255, 240, 200)
btnAnalisar.Font = Enum.Font.GothamBold
btnAnalisar.TextSize = 8
btnAnalisar.Text = "ANALISAR"
btnAnalisar.Parent = frame

local cAn = Instance.new("UICorner")
cAn.CornerRadius = UDim.new(0, 6)
cAn.Parent = btnAnalisar

local btnSync = Instance.new("TextButton")
btnSync.Size = UDim2.new(0.43, 0, 0, 20)
btnSync.Position = UDim2.new(0.52, 0, 0, 171)
btnSync.BackgroundColor3 = Color3.fromRGB(60, 120, 90)
btnSync.TextColor3 = Color3.fromRGB(230, 255, 240)
btnSync.Font = Enum.Font.GothamBold
btnSync.TextSize = 8
btnSync.Text = "SYNC ESTOQUE"
btnSync.Parent = frame

local cSync = Instance.new("UICorner")
cSync.CornerRadius = UDim.new(0, 6)
cSync.Parent = btnSync

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(0.92, 0, 0, 18)
statusLbl.Position = UDim2.new(0.04, 0, 0, 195)
statusLbl.BackgroundTransparency = 1
statusLbl.TextColor3 = Color3.fromRGB(130, 235, 255)
statusLbl.Font = Enum.Font.GothamSemibold
statusLbl.TextSize = 10
statusLbl.Text = Config.AutoNatalAtivo and "Status: Auto-Resume Ativo!" or "Status: Parado (Save Delta ON)"
statusLbl.Parent = frame

local diagLbl = Instance.new("TextLabel")
diagLbl.Size = UDim2.new(0.92, 0, 0, 16)
diagLbl.Position = UDim2.new(0.04, 0, 0, 213)
diagLbl.BackgroundTransparency = 1
diagLbl.TextColor3 = Color3.fromRGB(255, 190, 110)
diagLbl.Font = Enum.Font.Gotham
diagLbl.TextSize = 8
diagLbl.Text = "Arma: -- | Alvos: --"
diagLbl.Parent = frame

local contLbl = Instance.new("TextLabel")
contLbl.Size = UDim2.new(0.92, 0, 0, 16)
contLbl.Position = UDim2.new(0.04, 0, 0, 229)
contLbl.BackgroundTransparency = 1
contLbl.TextColor3 = Color3.fromRGB(190, 195, 210)
contLbl.Font = Enum.Font.Gotham
contLbl.TextSize = 8
contLbl.Text = ""
contLbl.Parent = frame

local btnChamine = Instance.new("TextButton")
btnChamine.Size = UDim2.new(0.90, 0, 0, 22)
btnChamine.Position = UDim2.new(0.05, 0, 0, 248)
btnChamine.BackgroundColor3 = Config.AutoChamine and Color3.fromRGB(150, 60, 190) or Color3.fromRGB(45, 48, 58)
btnChamine.TextColor3 = Color3.fromRGB(255, 255, 255)
btnChamine.Font = Enum.Font.GothamBold
btnChamine.TextSize = 9
btnChamine.Text = Config.AutoChamine and "ENTREGAS CHAMINE: ON" or "ENTREGAS CHAMINE: OFF"
btnChamine.Parent = frame

local cChm = Instance.new("UICorner")
cChm.CornerRadius = UDim.new(0, 6)
cChm.Parent = btnChamine

local btnSmart = Instance.new("TextButton")
btnSmart.Size = UDim2.new(0.90, 0, 0, 22)
btnSmart.Position = UDim2.new(0.05, 0, 0, 274)
btnSmart.BackgroundColor3 = Config.AutoInteligente and Color3.fromRGB(200, 140, 30) or Color3.fromRGB(45, 48, 58)
btnSmart.TextColor3 = Color3.fromRGB(255, 255, 255)
btnSmart.Font = Enum.Font.GothamBold
btnSmart.TextSize = 9
btnSmart.Text = Config.AutoInteligente and "INTELIGENTE: ON (meias<->chamine)" or "INTELIGENTE: OFF"
btnSmart.Parent = frame

local cSm = Instance.new("UICorner")
cSm.CornerRadius = UDim.new(0, 6)
cSm.Parent = btnSmart

local lblMeias = Instance.new("TextLabel")
lblMeias.Size = UDim2.new(0.52, 0, 0, 20)
lblMeias.Position = UDim2.new(0.05, 0, 0, 300)
lblMeias.BackgroundTransparency = 1
lblMeias.TextColor3 = Color3.fromRGB(255, 240, 170)
lblMeias.Font = Enum.Font.GothamBold
lblMeias.TextSize = 9
lblMeias.TextXAlignment = Enum.TextXAlignment.Left
lblMeias.Text = "MEIAS: 0/10"
lblMeias.Parent = frame

local function criarMiniBotao(texto, x)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 30, 0, 20)
    b.Position = UDim2.new(x, 0, 0, 300)
    b.BackgroundColor3 = Color3.fromRGB(60, 60, 75)
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.Text = texto
    b.Parent = frame
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 5)
    c.Parent = b
    return b
end

local btnMeiasMenos = criarMiniBotao("-", 0.60)
local btnMeiasMais = criarMiniBotao("+", 0.72)

local entregasFeitas = 0

local function atualizarContadorUI()
    local partes = {}
    for _, r in ipairs(RARIDADES) do
        table.insert(partes, string.sub(r, 1, 1) .. ":" .. (Config.GiftsPorRaridade[r] or 0) .. "/" .. CAPACIDADE_POR_RARIDADE)
    end
    contLbl.Text = table.concat(partes, " ") .. " | Frutas: " .. Config.FrutasGuardadas .. " | Entr: " .. entregasFeitas .. "/8"
end
atualizarContadorUI()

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
        btnOtimizar.Text = "Otimizar: ON (Farm Leve)"
        btnOtimizar.BackgroundColor3 = Color3.fromRGB(55, 115, 195)
    else
        RemoverOtimizacao()
        btnOtimizar.Text = "Otimizar: OFF"
        btnOtimizar.BackgroundColor3 = Color3.fromRGB(45, 48, 58)
    end

    SalvarConfiguracaoDelta()
end)

btnEvento.MouseButton1Click:Connect(function()
    Config.EventoPresente = not Config.EventoPresente
    btnEvento.BackgroundColor3 = Config.EventoPresente and Color3.fromRGB(190, 45, 60) or Color3.fromRGB(45, 48, 58)
    btnEvento.Text = Config.EventoPresente and "Evento: ON" or "Evento: OFF"
    SalvarConfiguracaoDelta()
end)

btnAbrirCheio.MouseButton1Click:Connect(function()
    Config.AbrirSeCheio = not Config.AbrirSeCheio
    btnAbrirCheio.BackgroundColor3 = Config.AbrirSeCheio and Color3.fromRGB(160, 110, 30) or Color3.fromRGB(45, 48, 58)
    btnAbrirCheio.Text = Config.AbrirSeCheio and "Cheio: Abrir" or "Cheio: Parar"
    SalvarConfiguracaoDelta()
end)

if Config.OtimizarJogo then
    AplicarOtimizacao()
end

-- =========================================================
-- ALERTA / ANALISE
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
tituloAlerta.Text = "ALERTA / ANALISE"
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
    if setclipboard then
        setclipboard(boxErro.Text)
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
    EsconderMouses()
end

lp.CharacterAdded:Connect(function(newChar)
    reconectandoAgora = false
    ResetarEstadoParaNovoVida()
    if getgenv().AutoNatalAtivo then
        statusLbl.Text = "Status: Renascendo..."
        local hrp = newChar:WaitForChild("HumanoidRootPart", 8)
        local hum = newChar:WaitForChild("Humanoid", 8)
        if hrp and hum then
            task.wait(0.8)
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

-- =========================================================
-- DIÁLOGO
-- =========================================================
local function TextoOpcao(n)
    local pg = lp:FindFirstChild("PlayerGui")
    local dlg = pg and pg:FindFirstChild("DialogueGui")
    if not dlg then return nil end
    local textos = {}
    for _, obj in ipairs(dlg:GetDescendants()) do
        if obj:IsA("TextLabel") and obj.Name == "fill" and obj.Text ~= "" then
            local anc, nivel = obj, 0
            while anc and nivel < 8 do
                if string.find(string.lower(anc.Name), "option" .. n) then
                    table.insert(textos, {x = obj.AbsolutePosition.X, t = obj.Text})
                    break
                end
                anc = anc.Parent
                nivel = nivel + 1
            end
        end
    end
    table.sort(textos, function(a, b) return a.x < b.x end)
    local out = ""
    for _, t in ipairs(textos) do out = out .. t.t end
    return (string.gsub(out, "%s+", ""))
end

local function BotaoOpcao(n)
    local pg = lp:FindFirstChild("PlayerGui")
    local dlg = pg and pg:FindFirstChild("DialogueGui")
    if not dlg then return nil end
    for _, obj in ipairs(dlg:GetDescendants()) do
        if obj:IsA("GuiButton") and obj.Visible then
            local anc, nivel = obj, 0
            while anc and nivel < 8 do
                if string.find(string.lower(anc.Name), "option" .. n) then
                    return obj
                end
                anc = anc.Parent
                nivel = nivel + 1
            end
        end
    end
    return nil
end

local function FecharDialogo()
    pcall(function()
        for n = 1, 8 do
            local t = TextoOpcao(n)
            if t and string.find(string.lower(t), "nevermind") then
                local op = BotaoOpcao(n)
                if op then
                    local p = op.AbsolutePosition
                    ClicarEm(p.X + op.AbsoluteSize.X / 2, p.Y + op.AbsoluteSize.Y / 2)
                end
                return
            end
        end
    end)
end

local function AcharOpcaoPorPalavras(lista)
    for n = 1, 10 do
        local txt = TextoOpcao(n)
        if txt then
            local baixo = string.lower(txt)
            for _, p in ipairs(lista) do
                if string.find(baixo, p) then
                    return n
                end
            end
        end
    end
    return nil
end

-- =========================================================
-- IDENTIFICAÇÃO (ItemId aprendido + EffectReferences)
-- =========================================================
local function GiftEquipadoPorAlguem(o)
    local pai = o.Parent
    if not pai then return true end
    if pai:IsA("Model") and pai:FindFirstChildOfClass("Humanoid") then return true end
    if pai.Name == "Backpack" then return true end
    return false
end

local function GiftTemEfeito(o)
    if not o then return false end
    local ok, v = pcall(function() return o:GetAttribute("EffectReferences") end)
    if ok and type(v) == "string" and v ~= "" then return true end
    for _, d in ipairs(o:GetDescendants()) do
        if d:IsA("Highlight") then return true end
    end
    return false
end

local function AprenderItemId(o)
    if not o then return end
    local okId, id = pcall(function() return o:GetAttribute("ItemId") end)
    if not okId or type(id) ~= "number" then return end
    for _, r in ipairs(RARIDADES) do
        if string.find(o.Name, r) then
            local chave = tostring(id)
            if Config.MapaItemId[chave] ~= r then
                Config.MapaItemId[chave] = r
                SalvarConfiguracaoDelta()
            end
            return
        end
    end
end

local function RaridadeDoGift(o)
    local nome = type(o) == "string" and o or (o and o.Name or "")
    for _, r in ipairs(RARIDADES) do
        if string.find(nome, r) then
            if type(o) ~= "string" then AprenderItemId(o) end
            return r
        end
    end
    if type(o) ~= "string" and o then
        local ok, id = pcall(function() return o:GetAttribute("ItemId") end)
        if ok and id and Config.MapaItemId[tostring(id)] then
            return Config.MapaItemId[tostring(id)]
        end
    end
    return "Outro"
end

local function GiftEhMeu(o)
    if not o then return false end
    local ok, attrs = pcall(function() return o:GetAttributes() end)
    if ok and attrs then
        for _, v in pairs(attrs) do
            if type(v) == "number" and v == lp.UserId then return true end
            if type(v) == "string" and v == tostring(lp.UserId) then return true end
        end
    end
    return GiftTemEfeito(o)
end

local function PresenteNaMao()
    local char = lp.Character
    if not char then return nil end
    for _, o in ipairs(char:GetChildren()) do
        if EhGiftTool(o) then
            return o
        end
    end
    return nil
end

local function GiftNoBackpack()
    local bp = lp:FindFirstChild("Backpack")
    if not bp then return nil end
    for _, o in ipairs(bp:GetChildren()) do
        if EhGiftTool(o) then
            return o
        end
    end
    return nil
end

local function FrutaNaMao(antes)
    local char = lp.Character
    if not char then return nil end
    for _, o in ipairs(char:GetChildren()) do
        if o:IsA("Tool") and not EhGiftTool(o) and (not antes or not antes[o]) then
            if o.ToolTip == "Blox Fruit" or o.ToolTip == "Fruit" then return o end
        end
    end
    return nil
end

local function JaTenhoFruta(nome, atual)
    local bp = lp:FindFirstChild("Backpack")
    local function procurar(pai)
        if not pai then return false end
        for _, o in ipairs(pai:GetChildren()) do
            if o ~= atual and o:IsA("Tool") and o.Name == nome then return true end
        end
        return false
    end
    if procurar(bp) then return true end
    return procurar(lp.Character)
end

-- =========================================================
-- INVENTÁRIO
-- =========================================================
local function SlotEhGift(slot)
    local texto = string.lower(slot.Name)

    local okId, idProprio = pcall(function() return slot:GetAttribute("ItemId") end)
    if okId and idProprio and Config.MapaItemId[tostring(idProprio)] then
        return true, Config.MapaItemId[tostring(idProprio)]
    end

    for _, d in ipairs(slot:GetDescendants()) do
        if d:IsA("TextLabel") and d.Text ~= "" then
            texto = texto .. " " .. string.lower(d.Text)
        end
        local okD, id = pcall(function() return d:GetAttribute("ItemId") end)
        if okD and id and Config.MapaItemId[tostring(id)] then
            return true, Config.MapaItemId[tostring(id)]
        end
        if d:IsA("ImageLabel") then
            local nome = string.lower(d.Name)
            if string.find(nome, "gift") then return true end
        end
    end

    if string.find(texto, "holiday gift") then
        return true, RaridadeDoGift(texto)
    end
    return false
end

local function SlotsGiftNaUI()
    local achados = {}
    local pg = lp:FindFirstChild("PlayerGui")
    if not pg then return achados end

    local main = pg:FindFirstChild("Main")
    local raiz = main or pg

    for _, obj in ipairs(raiz:GetDescendants()) do
        if obj:IsA("GuiButton") and obj.Visible and obj.AbsoluteSize.X > 10 and obj.AbsoluteSize.Y > 10 then
            local dentroSkills = false
            local anc = obj
            while anc and anc ~= raiz do
                if anc.Name == "Skills" then
                    dentroSkills = true
                    break
                end
                anc = anc.Parent
            end
            if not dentroSkills then
                local ehGift, raridade = SlotEhGift(obj)
                if ehGift then
                    table.insert(achados, {slot = obj, raridade = raridade})
                end
            end
        end
    end
    return achados
end

local function AcharSlotGiftNaUI()
    local lista = SlotsGiftNaUI()
    return lista[1] and lista[1].slot, lista[1] and lista[1].raridade
end

local function AbrirInventario()
    local pg = lp:FindFirstChild("PlayerGui")
    local main = pg and pg:FindFirstChild("Main")
    if main then
        for _, n in ipairs({"Backpack", "Inventory", "Itens", "Items", "Bag"}) do
            local b = main:FindFirstChild(n, true)
            if b and b:IsA("GuiButton") and b.Visible then
                local p = b.AbsolutePosition
                ClicarEm(p.X + b.AbsoluteSize.X / 2, p.Y + b.AbsoluteSize.Y / 2)
                task.wait(0.45)
                return true
            end
        end
    end
    pcall(function()
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Backquote, false, game)
        task.wait(0.06)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Backquote, false, game)
    end)
    task.wait(0.45)
    return true
end

local function FecharInventario()
    pcall(function()
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Backquote, false, game)
        task.wait(0.06)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Backquote, false, game)
    end)
    task.wait(0.2)
end

local function ContarGiftsNoInventario()
    local contagem = {}
    for _, r in ipairs(RARIDADES) do contagem[r] = 0 end
    for _, item in ipairs(SlotsGiftNaUI()) do
        local r = item.raridade or RaridadeDoGift(item.slot.Name)
        if contagem[r] then
            contagem[r] = contagem[r] + 1
        end
    end
    return contagem
end

local function SincronizarContagens(fecharDepois)
    local ok = pcall(function()
        AbrirInventario()
        task.wait(0.6)
        local c = ContarGiftsNoInventario()
        local total = 0
        for _, r in ipairs(RARIDADES) do
            Config.GiftsPorRaridade[r] = c[r]
            total = total + c[r]
        end
        Config.GiftsGuardados = total
        atualizarContadorUI()
        SalvarConfiguracaoDelta()
    end)
    if fecharDepois then
        FecharInventario()
    end
    return ok
end

local function EquiparPresente()
    local tool = PresenteNaMao()
    if tool then return tool end

    local char = lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    local doBackpack = GiftNoBackpack()
    if doBackpack then
        if hum then
            pcall(function() hum:EquipTool(doBackpack) end)
            task.wait(0.4)
            tool = PresenteNaMao()
            if tool then return tool end
        end

        pcall(function()
            local commF = CommF()
            if commF then commF:InvokeServer("EquipFruit", doBackpack.Name) end
        end)
        task.wait(0.5)
        tool = PresenteNaMao()
        if tool then return tool end
    end

    local slot = AcharSlotGiftNaUI()
    if not slot then
        AbrirInventario()
        slot = AcharSlotGiftNaUI()
    end
    if slot then
        local p = slot.AbsolutePosition
        local ax = p.X + slot.AbsoluteSize.X / 2
        local ay = p.Y + slot.AbsoluteSize.Y / 2
        MoverMouseGuardar(ax, ay)
        PulsarMouseGuardar()
        task.wait(0.12)
        ClicarEm(ax, ay)
        task.wait(0.5)
        tool = PresenteNaMao()
        if tool then return tool end
    end

    return PresenteNaMao()
end

-- =========================================================
-- ANALISADOR
-- =========================================================
local function DescreverObjeto(o, nivel)
    local linhas = {}
    local pad = string.rep("  ", nivel)
    table.insert(linhas, pad .. "- " .. o.Name .. " [" .. o.ClassName .. "]")
    if o:IsA("BasePart") then
        table.insert(linhas, pad .. "  size=" .. tostring(o.Size) .. " pos=" .. tostring(o.Position))
    end
    pcall(function()
        for k, v in pairs(o:GetAttributes()) do
            table.insert(linhas, pad .. "  attr " .. k .. " = " .. tostring(v))
        end
    end)
    if nivel < 2 then
        for _, f in ipairs(o:GetChildren()) do
            local sub = DescreverObjeto(f, nivel + 1)
            for _, l in ipairs(sub) do table.insert(linhas, l) end
        end
    end
    return linhas
end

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

local function AnalisarTudo()
    local linhas = {}
    table.insert(linhas, "== ANALISE " .. os.date("%Y-%m-%d %H:%M:%S") .. " ==")
    table.insert(linhas, "Jogador: " .. lp.Name .. " (" .. tostring(lp.UserId) .. ")")

    table.insert(linhas, "")
    table.insert(linhas, "--- MAPA ItemId APRENDIDO ---")
    for id, r in pairs(Config.MapaItemId) do
        table.insert(linhas, id .. " = " .. r)
    end

    local tool = PresenteNaMao()
    table.insert(linhas, "")
    table.insert(linhas, "--- NA MAO ---")
    if tool then
        table.insert(linhas, "efeito/arco-iris: " .. tostring(GiftTemEfeito(tool)))
        table.insert(linhas, "raridade detectada: " .. RaridadeDoGift(tool))
        for _, l in ipairs(DescreverObjeto(tool, 0)) do table.insert(linhas, l) end
    else
        table.insert(linhas, "(nada)")
    end

    table.insert(linhas, "")
    table.insert(linhas, "--- GIFTS NO CHAO ---")
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    local lista = {}
    local function procurar(pai, nivel)
        if nivel > 5 or not pai then return end
        for _, o in ipairs(pai:GetChildren()) do
            if EhGiftTool(o) and not GiftEquipadoPorAlguem(o) then
                local base = o:FindFirstChild("Handle") or o:FindFirstChildWhichIsA("BasePart")
                if base and hrp then
                    table.insert(lista, {obj = o, dist = (base.Position - hrp.Position).Magnitude})
                end
            end
            if o:IsA("Model") or o:IsA("Folder") or o:IsA("Tool") then
                procurar(o, nivel + 1)
            end
        end
    end
    procurar(Workspace, 1)
    table.sort(lista, function(a, b) return a.dist < b.dist end)
    if #lista == 0 then table.insert(linhas, "(nenhum)") end
    for i, item in ipairs(lista) do
        table.insert(linhas, "")
        table.insert(linhas, "### #" .. i .. " dist=" .. math.floor(item.dist)
            .. " efeito=" .. tostring(GiftTemEfeito(item.obj))
            .. " meu=" .. tostring(GiftEhMeu(item.obj)))
        for _, l in ipairs(DescreverObjeto(item.obj, 0)) do table.insert(linhas, l) end
    end

    table.insert(linhas, "")
    table.insert(linhas, "--- SLOTS DE GIFT NA UI ---")
    local slots = SlotsGiftNaUI()
    table.insert(linhas, #slots .. " slot(s)")
    for _, s in ipairs(slots) do
        table.insert(linhas, "- " .. s.slot:GetFullName() .. "  raridade=" .. tostring(s.raridade))
    end

    local texto = table.concat(linhas, "\n")
    pcall(function()
        if makefolder and isfolder and not isfolder(PASTA_DELTA) then makefolder(PASTA_DELTA) end
        if writefile then writefile(ARQUIVO_ANALISE, texto) end
    end)
    print(texto)
    boxErro.Text = texto
    alertaFrame.Visible = true
    diagLbl.Text = "Analise salva em " .. ARQUIVO_ANALISE
end

btnAnalisar.MouseButton1Click:Connect(function()
    AnalisarTudo()
end)

btnSync.MouseButton1Click:Connect(function()
    btnSync.Text = "..."
    SincronizarContagens(true)
    btnSync.Text = "SYNC ESTOQUE"
end)

-- =========================================================
-- PEGAR
-- =========================================================
local function TentarConsume(gift)
    local consume = gift and gift:FindFirstChild("ConsumeEvent")
    if consume and consume:IsA("RemoteFunction") then
        pcall(function() consume:InvokeServer() end)
        task.wait(0.3)
        return PresenteNaMao() ~= nil
    end
    return false
end

local function PegarSegurando(gift)
    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local cam = Workspace.CurrentCamera
    local alvoPart = gift and (gift:FindFirstChild("Handle") or gift:FindFirstChildWhichIsA("BasePart"))
    if not cam or not alvoPart or not hrp then return false end

    local sp = cam:WorldToViewportPoint(alvoPart.Position)
    MoverMousePegar(sp.X, sp.Y)
    PulsarMousePegar()
    pcall(function() VirtualInputManager:SendMouseMoveEvent(sp.X, sp.Y, game) end)
    task.wait(0.03)

    pcall(function() VirtualInputManager:SendMouseButtonEvent(sp.X, sp.Y, 0, true, game, 1) end)
    pcall(function() if mouse1press then mouse1press() end end)

    local inicio = tick()
    local pegou = false
    while (tick() - inicio) < TEMPO_SEGURAR do
        if PresenteNaMao() then
            pegou = true
            break
        end
        if not alvoPart.Parent then break end

        local s2 = cam:WorldToViewportPoint(alvoPart.Position)
        if s2 and s2.Z > 0 then
            pcall(function() VirtualInputManager:SendMouseMoveEvent(s2.X, s2.Y, game) end)
            MoverMousePegar(s2.X, s2.Y)
        end
        if firetouchinterest then
            pcall(function() firetouchinterest(hrp, alvoPart, 0) end)
        end
        task.wait(0.03)
    end

    pcall(function() VirtualInputManager:SendMouseButtonEvent(sp.X, sp.Y, 0, false, game, 1) end)
    pcall(function() if mouse1release then mouse1release() end end)

    if pegou then return true end
    return TentarConsume(gift)
end

-- =========================================================
-- GUARDAR / ABRIR
-- =========================================================
local pontoGuardarCache = nil
local horaCacheGuardar = 0

local function AcharPontoGuardar()
    if pontoGuardarCache and pontoGuardarCache.part and pontoGuardarCache.part.Parent then
        if (tick() - horaCacheGuardar) < 15 then
            return pontoGuardarCache
        end
    end

    local pad = AcharPorNome("PresentPad")
    local basePad = pad and pad.Position

    local achado = nil
    local function procurar(pai, nivel)
        if achado or nivel > 5 or not pai then return end
        for _, o in ipairs(pai:GetChildren()) do
            if o:IsA("Model") or o:IsA("Part") then
                local n = string.lower(o.Name)
                if n:find("gift") or n:find("santa") or n:find("stor") or n:find("deposit") or n:find("present") then
                    local base = o:FindFirstChild("HumanoidRootPart") or o:FindFirstChildWhichIsA("BasePart")
                    local temPrompt = false
                    for _, d in ipairs(o:GetDescendants()) do
                        if d:IsA("ProximityPrompt") then
                            temPrompt = true
                            break
                        end
                    end
                    if base and temPrompt and (not basePad or (base.Position - basePad).Magnitude <= 400) then
                        achado = {model = o, part = base}
                        return
                    end
                end
            end
            procurar(o, nivel + 1)
            if achado then return end
        end
    end
    procurar(Workspace, 1)

    pontoGuardarCache = achado
    horaCacheGuardar = tick()
    return achado
end

local function AbrirPromptGuardar()
    local alvo = AcharPontoGuardar()
    if not alvo then return false end
    for _, d in ipairs(alvo.model:GetDescendants()) do
        if d:IsA("ProximityPrompt") then
            pcall(function() fireproximityprompt(d) end)
            task.wait(0.35)
        end
    end
    return true
end

local PALAVRAS_GUARDAR = {"store", "guardar", "depositar", "deposit", "deliver", "entregar", "keep"}
local PALAVRAS_ABRIR = {"open", "abrir"}

local function ContabilizarGuardado(raridade)
    Config.GiftsGuardados = Config.GiftsGuardados + 1
    Config.PresentesNoServerAtual = Config.PresentesNoServerAtual + 1
    Config.TotalPresentesGeral = Config.TotalPresentesGeral + 1
    if raridade and Config.GiftsPorRaridade[raridade] then
        Config.GiftsPorRaridade[raridade] = math.min(Config.GiftsPorRaridade[raridade] + 1, CAPACIDADE_POR_RARIDADE)
    end
    atualizarContadorUI()
    SalvarConfiguracaoDelta()
end

local function ClicarSlotEGuardar(slot, raridade)
    if not slot then return false end
    local p = slot.AbsolutePosition
    local ax = p.X + slot.AbsoluteSize.X / 2
    local ay = p.Y + slot.AbsoluteSize.Y / 2
    MoverMouseGuardar(ax, ay)
    PulsarMouseGuardar()
    task.wait(0.12)
    ClicarEm(ax, ay)

    local idx = nil
    local fim = tick() + 2.5
    while tick() < fim do
        idx = AcharOpcaoPorPalavras(PALAVRAS_GUARDAR)
        if idx then break end
        task.wait(0.12)
    end
    if not idx then return false end

    local btnOp = BotaoOpcao(idx)
    if not btnOp then return false end
    local p2 = btnOp.AbsolutePosition
    local bx = p2.X + btnOp.AbsoluteSize.X / 2
    local by = p2.Y + btnOp.AbsoluteSize.Y / 2
    MoverMouseGuardar(bx, by)
    PulsarMouseGuardar()
    task.wait(0.12)
    ClicarEm(bx, by)
    task.wait(0.6)

    if not PresenteNaMao() then
        ContabilizarGuardado(raridade)
        FecharDialogo()
        return true
    end
    return false
end

local function GuardarPresente(etapa, raridade)
    local tool = EquiparPresente()
    if not tool then return false end

    if etapa == 1 then
        pcall(function()
            local commF = CommF()
            if commF then commF:InvokeServer("StoreFruit", tool.Name) end
        end)
        task.wait(0.5)
        if not PresenteNaMao() then
            ContabilizarGuardado(raridade)
            return true
        end
        return false
    end

    if etapa == 2 then
        local slot = AcharSlotGiftNaUI()
        if not slot then
            AbrirInventario()
            slot = AcharSlotGiftNaUI()
        end
        return ClicarSlotEGuardar(slot, raridade)
    end

    AbrirPromptGuardar()
    local idx = nil
    local fim = tick() + 3
    while tick() < fim do
        idx = AcharOpcaoPorPalavras(PALAVRAS_GUARDAR)
        if idx then break end
        task.wait(0.12)
    end
    if not idx then
        FecharDialogo()
        return false
    end
    local btnOp = BotaoOpcao(idx)
    if not btnOp then return false end
    local p = btnOp.AbsolutePosition
    local ax = p.X + btnOp.AbsoluteSize.X / 2
    local ay = p.Y + btnOp.AbsoluteSize.Y / 2
    MoverMouseGuardar(ax, ay)
    PulsarMouseGuardar()
    task.wait(0.12)
    ClicarEm(ax, ay)
    task.wait(0.6)
    if not PresenteNaMao() then
        ContabilizarGuardado(raridade)
        FecharDialogo()
        return true
    end
    return false
end

local function AbrirPresente(raridade)
    local gift = EquiparPresente()
    if not gift then return nil end

    local char = lp.Character
    local bp = lp:FindFirstChild("Backpack")
    local antes = {}
    if char then
        for _, o in ipairs(char:GetChildren()) do
            if o:IsA("Tool") then antes[o] = true end
        end
    end
    if bp then
        for _, o in ipairs(bp:GetChildren()) do
            if o:IsA("Tool") then antes[o] = true end
        end
    end

    local slot = AcharSlotGiftNaUI()
    if not slot then
        AbrirInventario()
        slot = AcharSlotGiftNaUI()
    end

    local abriu = false
    if slot then
        local p = slot.AbsolutePosition
        local ax = p.X + slot.AbsoluteSize.X / 2
        local ay = p.Y + slot.AbsoluteSize.Y / 2
        MoverMouseGuardar(ax, ay)
        PulsarMouseGuardar()
        task.wait(0.12)
        ClicarEm(ax, ay)

        local idx = nil
        local fim = tick() + 2.5
        while tick() < fim do
            idx = AcharOpcaoPorPalavras(PALAVRAS_ABRIR)
            if idx then break end
            task.wait(0.12)
        end

        if idx then
            local btnOp = BotaoOpcao(idx)
            if btnOp then
                local p2 = btnOp.AbsolutePosition
                local bx = p2.X + btnOp.AbsoluteSize.X / 2
                local by = p2.Y + btnOp.AbsoluteSize.Y / 2
                MoverMouseGuardar(bx, by)
                PulsarMouseGuardar()
                task.wait(0.12)
                ClicarEm(bx, by)
                abriu = true
            end
        end
    end

    if not abriu then
        pcall(function()
            local commF = CommF()
            if commF then commF:InvokeServer("OpenGift", gift.Name) end
        end)
    end
    task.wait(0.9)

    local fruta = nil
    local fimEspera = tick() + 3.5
    while tick() < fimEspera do
        fruta = FrutaNaMao(antes)
        if fruta then break end
        if bp then
            for _, o in ipairs(bp:GetChildren()) do
                if o:IsA("Tool") and not antes[o] and not EhGiftTool(o) and (o.ToolTip == "Blox Fruit" or o.ToolTip == "Fruit") then
                    fruta = o
                    break
                end
            end
        end
        if fruta then break end
        task.wait(0.1)
    end

    return fruta, raridade
end

local function GuardarFruta(fruta)
    if not fruta then return false end
    local nome = fruta.Name

    for tentativa = 1, 2 do
        pcall(function()
            local commF = CommF()
            if commF then commF:InvokeServer("StoreFruit", nome) end
        end)
        task.wait(0.6)
        if not fruta.Parent then
            Config.FrutasGuardadas = Config.FrutasGuardadas + 1
            atualizarContadorUI()
            SalvarConfiguracaoDelta()
            return true, "guardada"
        end
        if JaTenhoFruta(nome, fruta) then break end
    end

    if JaTenhoFruta(nome, fruta) then
        pcall(function()
            local commF = CommF()
            if commF then commF:InvokeServer("DropFruit", nome) end
        end)
        task.wait(0.4)
        return not fruta.Parent, "repetida"
    end

    return false, "nao coube"
end

-- =========================================================
-- NPCs DA CAIXA
-- =========================================================
local function ApagarRegistroNPC(npc, contarAbate)
    if not npc then return end
    if npcsDaMinhaCaixa[npc] then
        npcsDaMinhaCaixa[npc] = nil
        if contarAbate then
            Config.TotalNPCsGeral = Config.TotalNPCsGeral + 1
            SalvarConfiguracaoDelta()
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

    local modules = ReplicatedStorage:FindFirstChild("Modules")
    local net = modules and modules:FindFirstChild("Net")
    local regAttack = net and net:FindFirstChild("RE/RegisterAttack")
    local regHit = net and net:FindFirstChild("RE/RegisterHit")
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
-- BRING MOB + FREEZE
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

    pcall(function()
        if sethiddenproperty then
            sethiddenproperty(lp, "SimulationRadius", math.huge)
        end
    end)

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
    if not getgenv().AutoNatalAtivo then return end
    if getgenv().ModoEvento then return end
    if getgenv().ModoChamine then return end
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
        for _, desc in ipairs(obj:GetDescendants()) do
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

local function AtualizarLocaisEEsp()
    local ok, err = pcall(function()
        local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")

        for obj, bb in pairs(espMap) do
            if not PresenteAindaFechado(obj) then
                ApagarPresenteAberto(obj)
            end
        end

        local npcsVivos = ObterApenasNPCsDaMinhaCaixa()

        if not getgenv().AutoNatalAtivo then return end

        local lista = ColetarTodosPresentes()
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

        if ultimoErroCompleto == "" then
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
        AtualizarLocaisEEsp()
    end
end)

-- =========================================================
-- FLUTUAÇÃO
-- =========================================================
RunService.Heartbeat:Connect(function()
    local ok, err = pcall(function()
        local char = lp.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")

        if getgenv().AutoNatalAtivo and hrp and hum and hum.Health > 0 then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            hrp.Velocity = Vector3.zero
            hrp.RotVelocity = Vector3.zero
            hum.PlatformStand = true

            if not hrp:FindFirstChild("NatalFlutuarBV") then
                local bv = Instance.new("BodyVelocity")
                bv.Name = "NatalFlutuarBV"
                bv.MaxForce = Vector3.new(100000, 100000, 100000)
                bv.Velocity = Vector3.zero
                bv.Parent = hrp
            end

            if cframeFlutuarTrava then
                hrp.CFrame = cframeFlutuarTrava
            end

            for _, v in ipairs(char:GetDescendants()) do
                if v:IsA("BasePart") then
                    v.CanCollide = false
                end
            end
        else
            cframeFlutuarTrava = nil
            if hum and hum.PlatformStand then
                hum.PlatformStand = false
            end
            if hrp and hrp:FindFirstChild("NatalFlutuarBV") then
                hrp.NatalFlutuarBV:Destroy()
            end
        end
    end)
    if not ok then
        DisparaAlertaErro("FlutuarHeartbeat", err)
    end
end)

-- =========================================================
-- VOO (215)
-- =========================================================
local function VoarComTween(targetPos, olharPos)
    local ok, err = pcall(function()
        local char = lp.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum or hum.Health <= 0 then return end

        local targetCF = olharPos and CFrame.lookAt(targetPos, olharPos) or CFrame.new(targetPos)
        local dist = (targetPos - hrp.Position).Magnitude

        if dist <= 4 then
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

        if tweenAtual and tweenAtual.PlaybackState == Enum.PlaybackState.Playing and destinoAtual and (destinoAtual - targetPos).Magnitude < 4 then
            return
        end

        if tweenAtual then tweenAtual:Cancel() end
        destinoAtual = targetPos
        local tempo = math.max(dist / VELOCIDADE_TWEEN, 0.05)
        local info = TweenInfo.new(tempo, Enum.EasingStyle.Linear)
        tweenAtual = TweenService:Create(hrp, info, {CFrame = targetCF})
        tweenAtual:Play()
    end)
    if not ok then
        DisparaAlertaErro("VoarComTween", err)
    end
end

-- =========================================================
-- HAKI + ARMA
-- =========================================================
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
        MoverMousePegar(mx, my)
        PulsarMousePegar()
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
    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local tool = char and char:FindFirstChildOfClass("Tool")

    if not hrp or not hum or hum.Health <= 0 or not tool or tool.ToolTip ~= getgenv().ArmaNatal or #listaNPCs == 0 then
        alvoMouseCFrame = nil
        alvoMousePart = nil
        return
    end

    local refHrp = listaNPCs[1]:FindFirstChild("HumanoidRootPart")
    if not refHrp then return end

    local centro = cframeGrupoTravado or refHrp.CFrame

    local listaSkills = {
        {letra = "Z", code = Enum.KeyCode.Z},
        {letra = "X", code = Enum.KeyCode.X},
        {letra = "C", code = Enum.KeyCode.C}
    }

    for _, sk in ipairs(listaSkills) do
        if not getgenv().AutoNatalAtivo or hum.Health <= 0 then break end

        local vivosAgora = ObterApenasNPCsDaMinhaCaixa()
        if #vivosAgora == 0 then break end

        local tAtual = char:FindFirstChildOfClass("Tool")
        if not tAtual or tAtual.ToolTip ~= getgenv().ArmaNatal then break end

        local baseAlvo = cframeGrupoTravado or centro
        alvoMouseCFrame = baseAlvo
        alvoMousePart = refHrp
        cframeFlutuarTrava = CFrame.lookAt(hrp.Position, baseAlvo.Position)
        hrp.CFrame = cframeFlutuarTrava

        AcionarSkillCompleta(sk.letra, sk.code, baseAlvo.Position)
        DispararHitEmTodos()
        task.wait(0.15)
    end

    alvoMouseCFrame = nil
    alvoMousePart = nil
end

task.spawn(function()
    while true do
        if getgenv().AutoNatalAtivo and Config.SkillsInteligentes and not getgenv().ModoEvento and not getgenv().ModoChamine then
            local ok, err = pcall(function()
                local char = lp.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local npcsPerto = ObterApenasNPCsDaMinhaCaixa()

                if #npcsPerto > 0 and hrp and hum and hum.Health > 0 then
                    local alvoHrp = npcsPerto[1]:FindFirstChild("HumanoidRootPart")
                    if alvoHrp and (hrp.Position - alvoHrp.Position).Magnitude <= 25 then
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
            task.wait(0.2)
        else
            alvoMouseCFrame = nil
            alvoMousePart = nil
            task.wait(0.1)
        end
    end
end)

-- =========================================================
-- FAST CLICK
-- =========================================================
task.spawn(function()
    local ciclo = 0
    while true do
        if getgenv().AutoNatalAtivo and not getgenv().ModoEvento and not getgenv().ModoChamine then
            ciclo = ciclo + 1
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

                for _ = 1, HITS_POR_FRAME do
                    DispararHitEmTodos()
                end

                if boxAlvoAtual and partAlvoAtual and (ciclo % 3 == 0) then
                    local modules = ReplicatedStorage:FindFirstChild("Modules")
                    local net = modules and modules:FindFirstChild("Net")
                    local regAttack = net and net:FindFirstChild("RE/RegisterAttack")
                    local regHit = net and net:FindFirstChild("RE/RegisterHit")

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

                    if fireclickdetector then
                        for _, cd in ipairs(boxAlvoAtual:GetDescendants()) do
                            if cd:IsA("ClickDetector") then fireclickdetector(cd) end
                        end
                    end
                    if fireproximityprompt then
                        for _, pp in ipairs(boxAlvoAtual:GetDescendants()) do
                            if pp:IsA("ProximityPrompt") then fireproximityprompt(pp) end
                        end
                    end
                    if firetouchinterest then
                        for _, ti in ipairs(boxAlvoAtual:GetDescendants()) do
                            if ti:IsA("TouchTransmitter") and ti.Parent then
                                firetouchinterest(hrp, ti.Parent, 0)
                                firetouchinterest(hrp, ti.Parent, 1)
                            end
                        end
                    end
                end
            end)
            if not ok then
                DisparaAlertaErro("FastClick", err)
            end
            task.wait()
        else
            task.wait(0.05)
        end
    end
end)

-- =========================================================
-- PRESENTE MAIS PRÓXIMO
-- =========================================================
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
-- EVENTO
-- =========================================================
local estadoEvento = "ocioso"
local horaEstado = 0
local horaInicioColeta = 0
local horaSaidaCiclo = 0
local instintoUsado = false
local tentativasGuardar = 0
local tentativasPegar = 0
local tentativasAbrir = 0
local posQueda = nil
local contagemAntes = {}
local marcadosDestaque = {}
local analisouUma = false
local giftAlvoAtual = nil
local textoContadorCache = nil
local horaCacheContador = 0
local cicloConcluido = false
local frutaPendente = nil
local raridadeAtual = nil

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
    local ok, cf = pcall(function() return ilha:GetBoundingBox() end)
    if ok and cf then return cf.Position end
    local base = ilha.PrimaryPart or ilha:FindFirstChildWhichIsA("BasePart")
    return base and base.Position or nil
end

local function InfoContador()
    if textoContadorCache and (tick() - horaCacheContador) < 0.5 then
        return textoContadorCache
    end

    local achadoTexto, achadoPos = nil, nil
    local function procurar(pai, nivel)
        if achadoTexto or nivel > 5 or not pai then return end
        for _, o in ipairs(pai:GetChildren()) do
            if o:IsA("BillboardGui") or o:IsA("SurfaceGui") or o:IsA("ScreenGui") then
                for _, d in ipairs(o:GetDescendants()) do
                    if d:IsA("TextLabel") and string.find(string.upper(d.Text), "PRESENT") then
                        achadoTexto = d.Text
                        pcall(function()
                            local anc = o.Adornee or o.Parent
                            if anc and anc:IsA("BasePart") then
                                achadoPos = anc.Position
                            elseif anc and anc:IsA("Attachment") and anc.Parent and anc.Parent:IsA("BasePart") then
                                achadoPos = anc.Parent.Position
                            end
                        end)
                        return
                    end
                end
            end
            procurar(o, nivel + 1)
            if achadoTexto then return end
        end
    end
    procurar(Workspace, 1)

    textoContadorCache = achadoTexto
    horaCacheContador = tick()
    return achadoTexto, achadoPos
end

local function SegundosDoTexto(txt)
    if not txt then return nil end
    if string.find(string.upper(txt), "READY") then return 0 end
    local grupos = {}
    for g in string.gmatch(txt, "%d+") do
        table.insert(grupos, tonumber(g))
    end
    if #grupos == 0 then return nil end
    if #grupos >= 3 then
        return grupos[1] * 3600 + grupos[2] * 60 + grupos[3]
    end
    if #grupos == 2 then
        return grupos[1] * 60 + grupos[2]
    end
    local v = grupos[1]
    if v <= 60 then return v end
    return v * 60
end

local function PontoDoEvento()
    local pad = AcharPorNome("PresentPad")
    if pad and pad:IsA("BasePart") then return pad.Position end

    local ancora = AcharPorNome("PileAnchor")
    if ancora and ancora:IsA("BasePart") then return ancora.Position end

    local pilha = AcharPorNome("SantasGiftPile")
    if pilha then
        local ok, cf = pcall(function() return pilha:GetBoundingBox() end)
        if ok and cf then return cf.Position end
    end

    local _, posContador = InfoContador()
    if posContador then return posContador end

    return CentroDaIlha(AcharIlhaNatal())
end

local function ChaoAbaixo(pos)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { lp.Character }
    local ok, hit = pcall(function()
        return Workspace:Raycast(pos + Vector3.new(0, 5, 0), Vector3.new(0, -400, 0), params)
    end)
    if ok and hit then return hit.Position end
    return pos
end

local function GiftsNaArea(centro, hrp)
    local achados = {}
    local function procurar(pai, nivel)
        if nivel > 5 or not pai then return end
        for _, o in ipairs(pai:GetChildren()) do
            if EhGiftTool(o) and not GiftEquipadoPorAlguem(o) then
                local base = o:FindFirstChild("Handle") or o:FindFirstChildWhichIsA("BasePart")
                if base and base.Parent then
                    local dCentro = centro and (base.Position - centro).Magnitude or 0
                    if dCentro <= RAIO_EVENTO then
                        local meu = GiftEhMeu(o)
                        table.insert(achados, {
                            obj = o,
                            part = base,
                            meu = meu,
                            efeito = GiftTemEfeito(o),
                            brilho = (marcadosDestaque[o] == true) or (marcadosDestaque[base] == true),
                            distQueda = posQueda and (base.Position - posQueda).Magnitude or 9999,
                            distEu = hrp and (base.Position - hrp.Position).Magnitude or 9999
                        })
                    end
                end
            end
            if o:IsA("Model") or o:IsA("Folder") or o:IsA("Tool") then
                procurar(o, nivel + 1)
            end
        end
    end
    procurar(Workspace, 1)

    table.sort(achados, function(a, b)
        if a.meu ~= b.meu then return a.meu end
        if a.efeito ~= b.efeito then return a.efeito end
        if a.brilho ~= b.brilho then return a.brilho end
        if math.abs(a.distQueda - b.distQueda) > 3 then return a.distQueda < b.distQueda end
        return a.distEu < b.distEu
    end)

    return achados
end

local function JanelaPeloRelogio()
    local t = os.date("*t")
    return t.min >= MINUTO_EVENTO or t.min <= MINUTO_EVENTO_FIM
end

local function EntrarEvento()
    getgenv().ModoEvento = true
    estadoEvento = "espera"
    horaEstado = tick()
    instintoUsado = false
    tentativasGuardar = 0
    tentativasPegar = 0
    tentativasAbrir = 0
    marcadosDestaque = {}
    contagemAntes = {}
    giftAlvoAtual = nil
    frutaPendente = nil
    raridadeAtual = nil
    pontoGuardarCache = nil
    if tweenAtual then
        tweenAtual:Cancel()
        tweenAtual = nil
    end
    task.spawn(function()
        SincronizarContagens(true)
    end)
end

local function SairEvento(motivo)
    getgenv().ModoEvento = false
    estadoEvento = "ocioso"
    horaEstado = tick()
    horaSaidaCiclo = tick()
    cicloConcluido = true
    instintoUsado = false
    tentativasGuardar = 0
    tentativasPegar = 0
    tentativasAbrir = 0
    marcadosDestaque = {}
    contagemAntes = {}
    giftAlvoAtual = nil
    frutaPendente = nil
    raridadeAtual = nil
    EsconderMouses()
    statusLbl.Text = motivo or "Status: Evento encerrado - voltando ao farm"
end

local function PressionarInstinto()
    pcall(function()
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
        task.wait(0.05)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
    end)
end

task.spawn(function()
    while true do
        local pausa = (estadoEvento == "coleta" or estadoEvento == "irGuardar" or estadoEvento == "guarda" or estadoEvento == "abrir") and 0.05 or 0.2
        task.wait(pausa)

        if not (Config.EventoPresente and getgenv().AutoNatalAtivo) then
            if estadoEvento ~= "ocioso" then
                SairEvento("Status: Evento desligado")
            end
            task.wait(1)
            continue
        end

        local ok, err = pcall(function()
            local char = lp.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if not hrp or not hum or hum.Health <= 0 then return end

            if getgenv().ModoChamine then return end

            local texto = InfoContador()
            local restante = SegundosDoTexto(texto)

            if restante == nil then
                if not JanelaPeloRelogio() then
                    if estadoEvento ~= "ocioso" then
                        SairEvento("Status: Fora da janela - farm")
                    end
                    return
                end
                restante = 0
            end

            if restante > ANTECEDENCIA_EVENTO then
                cicloConcluido = false
                if estadoEvento == "ocioso" then
                    statusLbl.Text = "Status: Farmando - proximo presente em " .. math.floor(restante / 60) .. "min"
                    return
                end
                if estadoEvento ~= "coleta" and estadoEvento ~= "guarda" and estadoEvento ~= "irGuardar" and estadoEvento ~= "abrir" then
                    SairEvento("Status: Ciclo concluido - farm ate o proximo")
                    return
                end
            end

            if estadoEvento == "ocioso" then
                if cicloConcluido and (tick() - horaSaidaCiclo) < PAUSA_ENTRE_CICLOS and restante > 30 then
                    statusLbl.Text = "Status: Ciclo feito - farmando (" .. math.floor(restante / 60) .. "min pro proximo)"
                    return
                end
                EntrarEvento()
            end

            local centro = PontoDoEvento()
            if not centro then
                pcall(function()
                    local commF = CommF()
                    if commF then commF:InvokeServer("NorthPole") end
                end)
                statusLbl.Text = "Status: Indo pra ilha do Papai Noel..."
                task.wait(2)
                return
            end

            if estadoEvento == "espera" or estadoEvento == "queda" or estadoEvento == "fim" then
                local chao = ChaoAbaixo(centro)
                local parado = CFrame.new(chao + Vector3.new(0, 3, 0))
                cframeFlutuarTrava = parado
                hrp.CFrame = parado
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
            end

            if estadoEvento == "espera" then
                statusLbl.Text = "Status: No circulo esperando (" .. (texto or "?") .. ")"
                if restante <= 3 then
                    estadoEvento = "queda"
                    horaEstado = tick()
                    if not instintoUsado then
                        PressionarInstinto()
                        instintoUsado = true
                    end
                end
                return
            end

            if estadoEvento == "queda" then
                if not instintoUsado then
                    PressionarInstinto()
                    instintoUsado = true
                end
                local gifts = GiftsNaArea(centro, hrp)
                if #gifts > 0 then
                    posQueda = hrp.Position
                    contagemAntes = {}
                    for _, g in ipairs(gifts) do
                        contagemAntes[g.obj] = #g.obj:GetDescendants()
                    end
                    estadoEvento = "coleta"
                    horaInicioColeta = tick()
                    tentativasPegar = 0
                    statusLbl.Text = "Status: " .. #gifts .. " presentes - indo no MEU"
                else
                    statusLbl.Text = "Status: Presente grande caindo, aguardando abrir..."
                    if (tick() - horaEstado) > 45 then
                        estadoEvento = "fim"
                        horaEstado = tick()
                    end
                end
                return
            end

            if estadoEvento == "coleta" then
                if PresenteNaMao() or GiftNoBackpack() then
                    estadoEvento = "guarda"
                    horaEstado = tick()
                    tentativasGuardar = 0
                    if not analisouUma then
                        analisouUma = true
                        task.spawn(AnalisarTudo)
                    end
                    return
                end

                if (tick() - horaInicioColeta) > TEMPO_MAX_COLETA then
                    estadoEvento = "fim"
                    horaEstado = tick()
                    statusLbl.Text = "Status: Janela de 15s fechou"
                    return
                end

                local gifts = GiftsNaArea(centro, hrp)
                if #gifts == 0 then
                    statusLbl.Text = "Status: Sem presente no chao - aguardando"
                    return
                end

                for _, g in ipairs(gifts) do
                    if contagemAntes[g.obj] == nil then
                        contagemAntes[g.obj] = #g.obj:GetDescendants()
                    elseif #g.obj:GetDescendants() > contagemAntes[g.obj] then
                        marcadosDestaque[g.obj] = true
                    end
                end

                if tentativasPegar >= MAX_TENTATIVAS_PEGAR then
                    estadoEvento = "fim"
                    horaEstado = tick()
                    statusLbl.Text = "Status: Nao consegui pegar (1 gift por evento)"
                    return
                end

                local alvo = gifts[1]
                if not alvo.part.Parent then return end
                giftAlvoAtual = alvo.obj

                local distAlvo = (hrp.Position - alvo.part.Position).Magnitude
                if distAlvo > DIST_APROXIMAR then
                    local destino = alvo.part.Position + Vector3.new(0, 1.5, 0)
                    statusLbl.Text = "Status: Voando 215 ate o presente (" .. math.floor(distAlvo) .. "m)"
                    VoarComTween(destino, alvo.part.Position)
                    return
                end

                if tweenAtual then
                    tweenAtual:Cancel()
                    tweenAtual = nil
                end
                local paradoGift = CFrame.lookAt(alvo.part.Position + Vector3.new(0, 1.5, 0), alvo.part.Position)
                cframeFlutuarTrava = paradoGift
                hrp.CFrame = paradoGift
                hrp.AssemblyLinearVelocity = Vector3.zero

                if alvo.meu and alvo.efeito then
                    statusLbl.Text = "Status: MEU (efeito) - segurando"
                elseif alvo.meu then
                    statusLbl.Text = "Status: MEU (dono) - segurando"
                elseif alvo.brilho then
                    statusLbl.Text = "Status: MEU (brilho) - segurando"
                else
                    statusLbl.Text = "Status: Tentando (" .. (tentativasPegar + 1) .. "/" .. MAX_TENTATIVAS_PEGAR .. ")"
                end

                tentativasPegar = tentativasPegar + 1
                if PegarSegurando(alvo.obj) then
                    estadoEvento = "guarda"
                    horaEstado = tick()
                    tentativasGuardar = 0
                    if not analisouUma then
                        analisouUma = true
                        task.spawn(AnalisarTudo)
                    end
                else
                    task.wait(0.15)
                end
                return
            end

            if estadoEvento == "guarda" then
                local gift = PresenteNaMao() or GiftNoBackpack()
                if not gift then
                    estadoEvento = "fim"
                    horaEstado = tick()
                    statusLbl.Text = "Status: Presente guardado!"
                    return
                end

                AprenderItemId(gift)
                raridadeAtual = RaridadeDoGift(gift)

                if Config.AbrirSeCheio and (Config.GiftsPorRaridade[raridadeAtual] or 0) >= CAPACIDADE_POR_RARIDADE then
                    estadoEvento = "abrir"
                    horaEstado = tick()
                    tentativasAbrir = 0
                    statusLbl.Text = "Status: " .. raridadeAtual .. " cheio - abrindo"
                    return
                end

                tentativasGuardar = tentativasGuardar + 1
                local etapa = 1
                if tentativasGuardar > 2 then etapa = 2 end
                if tentativasGuardar > 4 then etapa = 3 end

                statusLbl.Text = "Status: Guardando " .. raridadeAtual .. " (" .. tentativasGuardar .. "/" .. MAX_TENTATIVAS_GUARDAR .. ")"

                if GuardarPresente(etapa, raridadeAtual) then
                    estadoEvento = "fim"
                    horaEstado = tick()
                    statusLbl.Text = "Status: Guardado! (" .. Config.GiftsGuardados .. ")"
                elseif tentativasGuardar >= MAX_TENTATIVAS_GUARDAR then
                    FecharDialogo()
                    if Config.AbrirSeCheio then
                        estadoEvento = "abrir"
                        horaEstado = tick()
                        tentativasAbrir = 0
                        statusLbl.Text = "Status: Nao coube - abrindo"
                    else
                        estadoEvento = "fim"
                        horaEstado = tick()
                        statusLbl.Text = "Status: Nao consegui guardar - ficou na mochila"
                    end
                elseif etapa == 2 and tentativasGuardar > 2 then
                    estadoEvento = "irGuardar"
                    horaEstado = tick()
                else
                    task.wait(0.4)
                end
                return
            end

            if estadoEvento == "irGuardar" then
                if not PresenteNaMao() and not GiftNoBackpack() then
                    estadoEvento = "fim"
                    horaEstado = tick()
                    return
                end

                local alvoGuardar = AcharPontoGuardar()
                if not alvoGuardar then
                    estadoEvento = "guarda"
                    horaEstado = tick()
                    return
                end

                local distG = (hrp.Position - alvoGuardar.part.Position).Magnitude
                if distG > DIST_STORAGE then
                    local destino = alvoGuardar.part.Position + Vector3.new(0, 2.5, 0)
                    statusLbl.Text = "Status: Levando pra guardar (" .. math.floor(distG) .. "m)"
                    VoarComTween(destino, alvoGuardar.part.Position)
                    return
                end

                if tweenAtual then
                    tweenAtual:Cancel()
                    tweenAtual = nil
                end
                local paradoG = CFrame.lookAt(hrp.Position, alvoGuardar.part.Position)
                cframeFlutuarTrava = paradoG
                hrp.CFrame = paradoG
                estadoEvento = "guarda"
                horaEstado = tick()
                return
            end

            if estadoEvento == "abrir" then
                tentativasAbrir = tentativasAbrir + 1
                statusLbl.Text = "Status: Abrindo (" .. tentativasAbrir .. "/" .. MAX_TENTATIVAS_ABRIR .. ")"

                local fruta = AbrirPresente(raridadeAtual)
                if fruta then
                    frutaPendente = fruta
                    estadoEvento = "guardarFruta"
                    horaEstado = tick()
                    statusLbl.Text = "Status: Saiu " .. fruta.Name
                elseif tentativasAbrir >= MAX_TENTATIVAS_ABRIR then
                    estadoEvento = "fim"
                    horaEstado = tick()
                    statusLbl.Text = "Status: Nao abriu - ficou na mochila"
                else
                    task.wait(0.5)
                end
                return
            end

            if estadoEvento == "guardarFruta" then
                if not frutaPendente or not frutaPendente.Parent then
                    estadoEvento = "fim"
                    horaEstado = tick()
                    return
                end

                local okFruta, motivo = GuardarFruta(frutaPendente)
                if okFruta then
                    if motivo == "guardada" then
                        statusLbl.Text = "Status: Fruta guardada! (" .. Config.FrutasGuardadas .. ")"
                    else
                        statusLbl.Text = "Status: Fruta repetida - dropada"
                    end
                else
                    statusLbl.Text = "Status: Fruta nao coube - ficou na mochila"
                end
                frutaPendente = nil
                estadoEvento = "fim"
                horaEstado = tick()
                return
            end

            if estadoEvento == "fim" then
                statusLbl.Text = "Status: Ciclo concluido - voltando ao farm"
                if (tick() - horaEstado) > 2 then
                    task.spawn(function()
                        SincronizarContagens(true)
                    end)
                    SairEvento("Status: Voltando ao farm")
                end
                return
            end
        end)

        if not ok then
            DisparaAlertaErro("EventoPresente", err)
        end
    end
end)

-- =========================================================
-- MODO INTELIGENTE — CONTADOR DE MEIAS
-- =========================================================
local smartHoraFimRodada = tick()
local smartForcado = false
local meiasCache = 0
local horaMeiasCache = 0

local function ContarMeias()
    if (tick() - horaMeiasCache) < 0.7 then
        return meiasCache
    end

    local maior = Config.MeiasManual or 0

    local function contarEm(pai)
        local n = 0
        if not pai then return n end
        for _, o in ipairs(pai:GetChildren()) do
            if o:IsA("Tool") then
                local nome = string.lower(o.Name)
                if string.find(nome, "stocking") or string.find(nome, "meia") then
                    n = n + 1
                end
            end
        end
        return n
    end

    local nTools = contarEm(lp.Character) + contarEm(lp:FindFirstChild("Backpack"))
    if nTools > maior then maior = nTools end

    local pg = lp:FindFirstChild("PlayerGui")
    local main = pg and pg:FindFirstChild("Main")
    if main then
        local total = 0
        for _, obj in ipairs(main:GetDescendants()) do
            if obj:IsA("GuiButton") and obj.Visible then
                local txt = string.lower(obj.Name)
                for _, d in ipairs(obj:GetDescendants()) do
                    if d:IsA("TextLabel") and d.Text ~= "" then
                        txt = txt .. " " .. string.lower(d.Text)
                    end
                end
                if string.find(txt, "stocking") or string.find(txt, "meia") then
                    local num = string.match(txt, "(%d+)%s*x?%s*$")
                    total = total + (tonumber(num) or 1)
                end
            end
        end
        if total > maior then maior = total end
    end

    local dlg = pg and pg:FindFirstChild("DialogueGui")
    if dlg then
        local txt = ""
        for _, d in ipairs(dlg:GetDescendants()) do
            if d:IsA("TextLabel") and d.Text ~= "" then
                txt = txt .. " " .. string.lower(d.Text)
            end
        end
        local num = string.match(txt, "(%d+)%s*/%s*10") or string.match(txt, "(%d+)%s*stocking")
        local n = tonumber(num)
        if n and n > maior then maior = n end
    end

    meiasCache = maior
    horaMeiasCache = tick()
    return maior
end

local function AtualizarLabelMeias()
    local n = ContarMeias()
    lblMeias.Text = "MEIAS: " .. n .. "/" .. (Config.MetaMeias or 10)
    if n >= (Config.MetaMeias or 10) then
        lblMeias.TextColor3 = Color3.fromRGB(120, 255, 160)
    else
        lblMeias.TextColor3 = Color3.fromRGB(255, 240, 170)
    end
end

btnMeiasMais.MouseButton1Click:Connect(function()
    Config.MeiasManual = math.min((Config.MeiasManual or 0) + 1, 99)
    horaMeiasCache = 0
    AtualizarLabelMeias()
    SalvarConfiguracaoDelta()
end)

btnMeiasMenos.MouseButton1Click:Connect(function()
    Config.MeiasManual = math.max((Config.MeiasManual or 0) - 1, 0)
    horaMeiasCache = 0
    AtualizarLabelMeias()
    SalvarConfiguracaoDelta()
end)

-- =========================================================
-- AUTO CHAMINÉ — ENTREGAS DO SANTA
-- =========================================================
local PADROES_CHAMINE = {"chimney", "chamin", "fireplace", "lareira"}
local PADROES_SAIDA = {"all done", "done here", "fireplace", "lareira", "chamin", "climb", "go up", "up", "sair", "voltar", "exit", "leave"}
local PADROES_ANEL = {"ring", "circle", "delivery", "spot", "zone", "anel", "interact"}
local PADROES_ALVO = {"target", "mark", "marked", "glass", "globe", "snowglobe", "x"}
local PADROES_CANHAO = {"cannon", "canhao", "canhão"}
local PADROES_TROCA = {"stocking", "meia", "trade", "trocar", "exchange"}
local PADROES_DIALOGO = {"special delivery", "entrega especial", "present", "presente", "deliver", "entregar", "give", "dar", "take", "pegar", "yes", "sim", "ok", "sure", "here", "aqui"}

local chamineEstado = "ocioso"
local chamineHoraEstado = 0
local chamineHoraInicioCasa = 0
local chamineHoraUltimaAcao = 0
local chamineHoraUltimoPrompt = 0
local chamineHoraUltimoDesvio = 0
local chamineTentativasSanta = 0
local chamineTentativasEntrar = 0
local chamineTrocasFalhas = 0
local chamineCooldown = 0
local chamineAlvo = nil
local chaminePontoEntrada = nil
local chamineTrocas = 0
local chamineChaminesUsadas = {}
local chamineListaChamines = nil
local chamineHoraLista = 0
local chamineSantaCache = nil
local chamineHoraSanta = 0

local function ContemPadrao(txt, lista)
    if not txt or txt == "" then return false end
    local b = string.lower(txt)
    for _, p in ipairs(lista) do
        if string.find(b, p, 1, true) then return true end
    end
    return false
end

local function BaseDe(obj)
    if not obj then return nil end
    if obj:IsA("BasePart") then return obj end
    if obj:IsA("Attachment") and obj.Parent and obj.Parent:IsA("BasePart") then return obj.Parent end
    if obj:IsA("ProximityPrompt") then
        local pai = obj.Parent
        if pai and pai:IsA("BasePart") then return pai end
        if pai then return pai:FindFirstChildWhichIsA("BasePart") end
        return nil
    end
    return ObterBasePartReal(obj)
end

local function ColetarChamines()
    if chamineListaChamines and (tick() - chamineHoraLista) < 30 then
        return chamineListaChamines
    end
    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return {} end

    local lista = {}
    local function procurar(pai, nivel)
        if nivel > 6 or not pai then return end
        for _, o in ipairs(pai:GetChildren()) do
            if o:IsA("BasePart") or o:IsA("Model") then
                local n = string.lower(o.Name)
                if string.find(n, "chim", 1, true) or string.find(n, "chamin", 1, true) then
                    local base = BaseDe(o)
                    if base and base:IsA("BasePart") then
                        table.insert(lista, {obj = o, part = base, dist = (base.Position - hrp.Position).Magnitude})
                    end
                end
            end
            if o:IsA("Model") or o:IsA("Folder") then procurar(o, nivel + 1) end
        end
    end
    procurar(Workspace, 1)

    table.sort(lista, function(a, b) return a.dist < b.dist end)
    chamineListaChamines = lista
    chamineHoraLista = tick()
    return lista
end

local function AcharSanta()
    if chamineSantaCache and chamineSantaCache.Parent and (tick() - chamineHoraSanta) < 30 then
        return chamineSantaCache
    end
    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end

    local melhor, melhorDist = nil, math.huge
    local function procurar(pai, nivel)
        if nivel > 6 or not pai then return end
        for _, o in ipairs(pai:GetChildren()) do
            if o:IsA("Model") or o:IsA("BasePart") then
                local n = string.lower(o.Name)
                if string.find(n, "santa", 1, true) and not string.find(n, "claws", 1, true) then
                    local base = BaseDe(o)
                    local temPrompt = false
                    for _, d in ipairs(o:GetDescendants()) do
                        if d:IsA("ProximityPrompt") then
                            temPrompt = true
                            break
                        end
                    end
                    if base and base:IsA("BasePart") and temPrompt then
                        local d = (base.Position - hrp.Position).Magnitude
                        if d < melhorDist then
                            melhorDist = d
                            melhor = base
                        end
                    end
                end
            end
            if o:IsA("Model") or o:IsA("Folder") then procurar(o, nivel + 1) end
        end
    end
    procurar(Workspace, 1)

    chamineSantaCache = melhor
    chamineHoraSanta = tick()
    return melhor
end

local function TextoNaTela()
    local pg = lp:FindFirstChild("PlayerGui")
    if not pg then return "" end
    local t = ""
    for _, obj in ipairs(pg:GetDescendants()) do
        if obj:IsA("TextLabel") and obj.Visible and obj.Text ~= "" then
            t = t .. " " .. obj.Text
            if #t > 900 then break end
        end
    end
    return t
end

local function TemSaco()
    local char = lp.Character
    if not char then return false end
    for _, o in ipairs(char:GetChildren()) do
        if o:IsA("Tool") then
            local n = string.lower(o.Name)
            if string.find(n, "sack", 1, true) or string.find(n, "bag", 1, true)
                or string.find(n, "saco", 1, true) or string.find(n, "present", 1, true) then
                return true
            end
        end
    end
    local bp = lp:FindFirstChild("Backpack")
    if bp then
        for _, o in ipairs(bp:GetChildren()) do
            if o:IsA("Tool") then
                local n = string.lower(o.Name)
                if string.find(n, "sack", 1, true) or string.find(n, "bag", 1, true) or string.find(n, "saco", 1, true) then
                    return true
                end
            end
        end
    end
    return false
end

local function PromptsPerto(centro, raio)
    local achados = {}
    local function procurar(pai, nivel)
        if nivel > 6 or not pai then return end
        for _, o in ipairs(pai:GetChildren()) do
            if o:IsA("ProximityPrompt") and o.Enabled then
                local base = BaseDe(o)
                if base and (base.Position - centro).Magnitude <= raio then
                    table.insert(achados, {prompt = o, part = base})
                end
            end
            if o:IsA("Model") or o:IsA("Folder") then procurar(o, nivel + 1) end
        end
    end
    procurar(Workspace, 1)
    return achados
end

local function AcharPartePorPadroes(lista, raio, centro)
    local melhor, melhorDist = nil, math.huge
    local function procurar(pai, nivel)
        if nivel > 6 or not pai then return end
        for _, o in ipairs(pai:GetChildren()) do
            if o:IsA("BasePart") or o:IsA("Model") then
                local n = string.lower(o.Name)
                local bate = false
                for _, p in ipairs(lista) do
                    if string.find(n, p, 1, true) then
                        bate = true
                        break
                    end
                end
                if bate then
                    local base = BaseDe(o)
                    if base and base:IsA("BasePart") then
                        local d = (base.Position - centro).Magnitude
                        if d <= raio and d < melhorDist then
                            melhorDist = d
                            melhor = base
                        end
                    end
                end
            end
            if o:IsA("Model") or o:IsA("Folder") then procurar(o, nivel + 1) end
        end
    end
    procurar(Workspace, 1)
    return melhor
end

local function MatarPerto(centro, raio)
    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return 0 end

    local raiz = Workspace:FindFirstChild("Enemies") or Workspace
    local lista = {}
    for _, o in ipairs(raiz:GetChildren()) do
        if o ~= char and o:IsA("Model") then
            local h = o:FindFirstChildOfClass("Humanoid")
            local nHrp = o:FindFirstChild("HumanoidRootPart")
            if h and h.Health > 0 and nHrp and (nHrp.Position - centro).Magnitude <= raio then
                table.insert(lista, {o, nHrp})
            end
        end
    end
    if #lista == 0 then return 0 end

    local modules = ReplicatedStorage:FindFirstChild("Modules")
    local net = modules and modules:FindFirstChild("Net")
    local regAttack = net and net:FindFirstChild("RE/RegisterAttack")
    local regHit = net and net:FindFirstChild("RE/RegisterHit")
    if regAttack and regHit then
        local extras = {}
        for i = 2, #lista do extras[#extras + 1] = lista[i] end
        local sessao = ObterSessaoID()
        regAttack:FireServer(0.5)
        if sessao then
            regHit:FireServer(lista[1][2], extras, nil, sessao)
        else
            regHit:FireServer(lista[1][2], extras)
        end
    end

    local tool = char:FindFirstChildOfClass("Tool")
    local remote = tool and tool:FindFirstChild("LeftClickRemote")
    if remote and remote:IsA("RemoteEvent") then
        pcall(function() remote:FireServer((lista[1][2].Position - hrp.Position).Unit, 1) end)
    end
    return #lista
end

local function ClicarBotao(botao)
    if not botao or not botao.Parent then return false end
    local p = botao.AbsolutePosition
    local s = botao.AbsoluteSize
    if p.X <= 0 or p.Y <= 0 then return false end
    ClicarEm(p.X + s.X / 2, p.Y + s.Y / 2)
    return true
end

local function EscolherOpcaoPorPalavras(lista)
    local pg = lp:FindFirstChild("PlayerGui")
    local dlg = pg and pg:FindFirstChild("DialogueGui")
    if not dlg then return false end
    for _, obj in ipairs(dlg:GetDescendants()) do
        if obj:IsA("GuiButton") and obj.Visible then
            local txt = ""
            for _, d in ipairs(obj:GetDescendants()) do
                if d:IsA("TextLabel") and d.Text ~= "" then txt = txt .. " " .. d.Text end
            end
            if ContemPadrao(txt, lista) then
                return ClicarBotao(obj)
            end
        end
    end
    return false
end

local function ResponderDialogo()
    local pg = lp:FindFirstChild("PlayerGui")
    local dlg = pg and pg:FindFirstChild("DialogueGui")
    if not dlg then return false end

    local opcoes = {}
    for _, obj in ipairs(dlg:GetDescendants()) do
        if obj:IsA("GuiButton") and obj.Visible then table.insert(opcoes, obj) end
    end
    if #opcoes == 0 then return false end

    local escolhido = nil
    for _, op in ipairs(opcoes) do
        local txt = ""
        for _, d in ipairs(op:GetDescendants()) do
            if d:IsA("TextLabel") and d.Text ~= "" then txt = txt .. " " .. d.Text end
        end
        if ContemPadrao(txt, PADROES_DIALOGO) then
            escolhido = op
            break
        end
    end
    escolhido = escolhido or opcoes[1]
    return ClicarBotao(escolhido)
end

local function ClicarBotoesTela()
    local pg = lp:FindFirstChild("PlayerGui")
    if not pg then return 0 end
    local clicou = 0
    for _, sg in ipairs(pg:GetChildren()) do
        if sg:IsA("ScreenGui") and sg.Enabled and sg.Name ~= "Main" and sg.Name ~= "DialogueGui" and sg ~= gui and sg ~= guiMouse then
            for _, obj in ipairs(sg:GetDescendants()) do
                if clicou >= 5 then break end
                if obj:IsA("GuiButton") and obj.Visible and obj.AbsoluteSize.X > 8 then
                    if ClicarBotao(obj) then clicou = clicou + 1 end
                end
            end
        end
    end
    return clicou
end

local function DiagnosticarChamine()
    local linhas = {"== DIAG CHAMINE " .. os.date("%H:%M:%S") .. " =="}
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    local total = 0
    local function procurar(pai, nivel)
        if nivel > 6 or not pai or total >= 40 then return end
        for _, o in ipairs(pai:GetChildren()) do
            local n = string.lower(o.Name)
            if (string.find(n, "chim", 1, true) or string.find(n, "chamin", 1, true) or string.find(n, "santa", 1, true))
                and (o:IsA("BasePart") or o:IsA("Model") or o:IsA("ProximityPrompt")) then
                total = total + 1
                local base = BaseDe(o)
                local d = (base and hrp) and math.floor((base.Position - hrp.Position).Magnitude) or -1
                table.insert(linhas, o.ClassName .. " " .. o:GetFullName() .. " dist=" .. tostring(d))
            end
            procurar(o, nivel + 1)
        end
    end
    procurar(Workspace, 1)
    if total == 0 then table.insert(linhas, "(nada encontrado)") end
    boxErro.Text = table.concat(linhas, "\n")
    alertaFrame.Visible = true
end
getgenv().DiagChamine = DiagnosticarChamine

local function ResetarChaminesUsadas()
    chamineChaminesUsadas = {}
    chamineListaChamines = nil
    chamineHoraLista = 0
end

local function PegarChamineLivre()
    local lista = ColetarChamines()
    for _, c in ipairs(lista) do
        if not chamineChaminesUsadas[c.obj] then
            return c
        end
    end
    ResetarChaminesUsadas()
    lista = ColetarChamines()
    return lista[1]
end

local function SairChamine(motivo, semCooldown)
    getgenv().ModoChamine = false
    chamineEstado = "ocioso"
    chamineHoraEstado = tick()
    chamineAlvo = nil
    chaminePontoEntrada = nil
    chamineTentativasEntrar = 0
    if not semCooldown then
        chamineCooldown = tick() + 8
    else
        chamineCooldown = 0
    end
    if tweenAtual then
        pcall(function() tweenAtual:Cancel() end)
        tweenAtual = nil
    end
    EsconderMouses()
    if motivo then statusLbl.Text = motivo end
end

local function FinalizarRodadaChamine(motivo)
    smartHoraFimRodada = tick()
    smartForcado = false
    if Config.AutoInteligente then
        Config.AutoChamine = false
        btnChamine.Text = "ENTREGAS CHAMINE: OFF"
        btnChamine.BackgroundColor3 = Color3.fromRGB(45, 48, 58)
        Config.EventoPresente = true
        btnEvento.Text = "Evento: ON"
        btnEvento.BackgroundColor3 = Color3.fromRGB(190, 45, 60)
        SalvarConfiguracaoDelta()
    end
    SairChamine(motivo, true)
end

local function EntrarModoChamine()
    getgenv().ModoChamine = true
    chamineEstado = "santa"
    chamineHoraEstado = tick()
    chamineHoraInicioCasa = tick()
    chamineHoraUltimaAcao = tick()
    chamineTentativasSanta = 0
    chamineTentativasEntrar = 0
    chamineTrocasFalhas = 0
    ResetarChaminesUsadas()
    statusLbl.Text = "Status: Indo buscar os presentes no Santa"
end

btnChamine.MouseButton1Click:Connect(function()
    Config.AutoChamine = not Config.AutoChamine
    btnChamine.BackgroundColor3 = Config.AutoChamine and Color3.fromRGB(150, 60, 190) or Color3.fromRGB(45, 48, 58)
    btnChamine.Text = Config.AutoChamine and "ENTREGAS CHAMINE: ON" or "ENTREGAS CHAMINE: OFF"
    if not Config.AutoChamine then
        chamineCooldown = 0
        SairChamine("Status: Entregas desligadas", true)
    end
    SalvarConfiguracaoDelta()
end)

btnSmart.MouseButton1Click:Connect(function()
    Config.AutoInteligente = not Config.AutoInteligente
    btnSmart.BackgroundColor3 = Config.AutoInteligente and Color3.fromRGB(200, 140, 30) or Color3.fromRGB(45, 48, 58)
    btnSmart.Text = Config.AutoInteligente and "INTELIGENTE: ON (meias<->chamine)" or "INTELIGENTE: OFF"
    smartHoraFimRodada = tick()
    smartForcado = false
    if not Config.AutoInteligente then
        Config.AutoChamine = false
        btnChamine.Text = "ENTREGAS CHAMINE: OFF"
        btnChamine.BackgroundColor3 = Color3.fromRGB(45, 48, 58)
        SairChamine("Status: Inteligente desligado", true)
        Config.EventoPresente = true
        btnEvento.Text = "Evento: ON"
        btnEvento.BackgroundColor3 = Color3.fromRGB(190, 45, 60)
    end
    horaMeiasCache = 0
    AtualizarLabelMeias()
    SalvarConfiguracaoDelta()
end)

task.spawn(function()
    while true do
        task.wait(0.1)

        if not (Config.AutoChamine and getgenv().AutoNatalAtivo) then
            if chamineEstado ~= "ocioso" then
                SairChamine("Status: Entregas desligadas", true)
            end
            task.wait(0.6)
            continue
        end

        local ok, err = pcall(function()
            local char = lp.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if not hrp or not hum or hum.Health <= 0 then return end

            if chamineEstado == "ocioso" then
                if tick() < chamineCooldown then return end
                if getgenv().ModoEvento then return end
                EntrarModoChamine()
            end

            -- 1) PEGAR PRESENTES NO SANTA (OU TROCAR MEIAS)
            if chamineEstado == "santa" then
                local santa = AcharSanta()
                if not santa then
                    statusLbl.Text = "Status: Procurando o Santa..."
                    local pad = AcharPorNome("PresentPad")
                    if pad and pad:IsA("BasePart") then
                        VoarComTween(pad.Position + Vector3.new(0, 6, 0), pad.Position)
                    end
                    if (tick() - chamineHoraEstado) > 30 then
                        DiagnosticarChamine()
                        SairChamine("Status: Santa nao encontrado")
                    end
                    return
                end

                local dist = (hrp.Position - santa.Position).Magnitude
                if dist > 9 then
                    VoarComTween(santa.Position + Vector3.new(0, 3, 0), santa.Position)
                    statusLbl.Text = "Status: Voando ate o Santa (" .. math.floor(dist) .. "m)"
                    return
                end

                if tweenAtual then
                    tweenAtual:Cancel()
                    tweenAtual = nil
                end
                cframeFlutuarTrava = CFrame.lookAt(hrp.Position, santa.Position)
                hrp.CFrame = cframeFlutuarTrava

                if TemSaco() then
                    chamineEstado = "procurar"
                    chamineHoraEstado = tick()
                    chamineTentativasSanta = 0
                    chamineTrocasFalhas = 0
                    statusLbl.Text = "Status: Presentes na mochila - procurando chaminé"
                    return
                end

                if (tick() - chamineHoraUltimoPrompt) > 1.2 then
                    chamineHoraUltimoPrompt = tick()
                    if santa.Parent then
                        for _, d in ipairs(santa.Parent:GetDescendants()) do
                            if d:IsA("ProximityPrompt") and fireproximityprompt then
                                pcall(function() fireproximityprompt(d) end)
                            end
                        end
                    end
                    ResponderDialogo()
                    chamineTentativasSanta = chamineTentativasSanta + 1
                end

                statusLbl.Text = "Status: Pedindo presentes (" .. chamineTentativasSanta .. ")"

                if chamineTentativasSanta > 10 then
                    chamineTentativasSanta = 0
                    chamineHoraEstado = tick()

                    local meias = ContarMeias()
                    local podeTrocar = Config.UsarMeiasParaTroca and not smartForcado
                        and meias >= ((Config.MetaMeias or 10) + (Config.ReservaMeias or 0))

                    if podeTrocar then
                        if santa.Parent then
                            for _, d in ipairs(santa.Parent:GetDescendants()) do
                                if d:IsA("ProximityPrompt") and fireproximityprompt then
                                    pcall(function() fireproximityprompt(d) end)
                                end
                            end
                        end
                        task.wait(0.7)
                        if EscolherOpcaoPorPalavras(PADROES_TROCA) then
                            chamineTrocasFalhas = 0
                            horaMeiasCache = 0
                            statusLbl.Text = "Status: Trocando meias por 8 entregas"
                            task.wait(1.8)
                        else
                            chamineTrocasFalhas = chamineTrocasFalhas + 1
                            statusLbl.Text = "Status: Troca nao apareceu (" .. chamineTrocasFalhas .. "/3)"
                            if chamineTrocasFalhas >= 3 then
                                FinalizarRodadaChamine("Status: Troca indisponivel - voltando as meias")
                            end
                        end
                        return
                    end

                    if Config.AutoInteligente then
                        FinalizarRodadaChamine("Status: Lote vazio - voltando a farmar meias")
                        return
                    end

                    statusLbl.Text = "Status: Rodada cheia - aguardando o proximo lote"
                    task.wait(20)
                end
                return
            end

            -- 2) PROCURAR CHAMINÉ LIVRE
            if chamineEstado == "procurar" then
                local alvo = PegarChamineLivre()
                if not alvo then
                    statusLbl.Text = "Status: Nenhuma chaminé - indo pro centro"
                    local pad = AcharPorNome("PresentPad")
                    if pad and pad:IsA("BasePart") then
                        VoarComTween(pad.Position + Vector3.new(0, 8, 0), pad.Position)
                    end
                    if (tick() - chamineHoraEstado) > 12 then
                        chamineListaChamines = nil
                        chamineHoraEstado = tick()
                        DiagnosticarChamine()
                    end
                    return
                end
                chamineAlvo = alvo
                chamineEstado = "ir"
                chamineHoraEstado = tick()
                statusLbl.Text = "Status: Chaminé " .. (chamineTrocas + 1) .. "/8 - indo"
                return
            end

            -- 3) VOAR ATÉ A CHAMINÉ
            if chamineEstado == "ir" then
                local part = chamineAlvo and chamineAlvo.part
                if not part or not part.Parent then
                    chamineAlvo = nil
                    chamineEstado = "procurar"
                    return
                end
                chaminePontoEntrada = part.Position
                local dist = (hrp.Position - part.Position).Magnitude
                if dist > 6 then
                    VoarComTween(part.Position + Vector3.new(0, 3, 0), part.Position)
                    statusLbl.Text = "Status: Voando ate a chaminé (" .. math.floor(dist) .. "m)"
                else
                    if tweenAtual then
                        tweenAtual:Cancel()
                        tweenAtual = nil
                    end
                    cframeFlutuarTrava = CFrame.new(part.Position + Vector3.new(0, 2, 0))
                    hrp.CFrame = cframeFlutuarTrava
                    chamineEstado = "descer"
                    chamineHoraEstado = tick()
                    chamineTentativasEntrar = 0
                end
                return
            end

            -- 4) DESCER PELA CHAMINÉ
            if chamineEstado == "descer" then
                if chaminePontoEntrada and ((hrp.Position - chaminePontoEntrada).Magnitude > 35 or hrp.Position.Y < (chaminePontoEntrada.Y - 15)) then
                    chamineChaminesUsadas[chamineAlvo and chamineAlvo.obj] = true
                    chamineEstado = "dentro"
                    chamineHoraInicioCasa = tick()
                    chamineHoraUltimaAcao = tick()
                    statusLbl.Text = "Status: Dentro da casa - executando"
                    return
                end

                if (tick() - chamineHoraEstado) > 2.5 then
                    chamineTentativasEntrar = chamineTentativasEntrar + 1
                    chamineHoraEstado = tick()
                    if chamineTentativasEntrar > 4 then
                        chamineChaminesUsadas[chamineAlvo and chamineAlvo.obj] = true
                        chamineAlvo = nil
                        chamineEstado = "procurar"
                        return
                    end
                end

                local part = chamineAlvo and chamineAlvo.part
                if part and part.Parent then
                    local alvoPos = part.Position + Vector3.new(0, -6, 0)
                    cframeFlutuarTrava = nil
                    hrp.CFrame = CFrame.new(alvoPos)
                    if firetouchinterest then
                        pcall(function() firetouchinterest(hrp, part, 0) end)
                        pcall(function() firetouchinterest(hrp, part, 1) end)
                    end
                    for _, d in ipairs(part.Parent:GetDescendants()) do
                        if d:IsA("ProximityPrompt") and fireproximityprompt then pcall(function() fireproximityprompt(d) end) end
                        if d:IsA("ClickDetector") and fireclickdetector then pcall(function() fireclickdetector(d) end) end
                    end
                end
                statusLbl.Text = "Status: Descendo pela chaminé (" .. chamineTentativasEntrar .. "/4)"
                task.wait(0.35)
                return
            end

            -- 5) DENTRO DA CASA: FAZER A TAREFA
            if chamineEstado == "dentro" then
                local texto = TextoNaTela()
                local baixo = string.lower(texto)

                if string.find(baixo, "all done") or string.find(baixo, "done here") or string.find(baixo, "tudo pronto") then
                    chamineEstado = "subir"
                    chamineHoraEstado = tick()
                    chamineTrocas = chamineTrocas + 1
                    entregasFeitas = chamineTrocas
                    atualizarContadorUI()
                    statusLbl.Text = "Status: Entrega " .. entregasFeitas .. " concluida - subindo"
                    return
                end

                if (tick() - chamineHoraInicioCasa) > (Config.TempoMaxCasa or 50) then
                    chamineEstado = "subir"
                    chamineHoraEstado = tick()
                    statusLbl.Text = "Status: Tempo da casa esgotado - subindo"
                    return
                end

                if ResponderDialogo() then
                    chamineHoraUltimaAcao = tick()
                    statusLbl.Text = "Status: Respondendo NPC"
                    task.wait(0.35)
                    return
                end

                local anel = AcharPartePorPadroes(PADROES_ANEL, 40, hrp.Position)
                if anel then
                    local d = (hrp.Position - anel.Position).Magnitude
                    if d > 3 then
                        VoarComTween(anel.Position + Vector3.new(0, 2.5, 0), anel.Position)
                        statusLbl.Text = "Status: Indo ao anel de entrega (" .. math.floor(d) .. "m)"
                        return
                    else
                        cframeFlutuarTrava = CFrame.lookAt(anel.Position + Vector3.new(0, 2.5, 0), anel.Position)
                        hrp.CFrame = cframeFlutuarTrava
                    end
                end

                if (tick() - chamineHoraUltimoPrompt) > 0.35 then
                    chamineHoraUltimoPrompt = tick()
                    for _, p in ipairs(PromptsPerto(hrp.Position, 14)) do
                        if fireproximityprompt then pcall(function() fireproximityprompt(p.prompt) end) end
                    end
                    chamineHoraUltimaAcao = tick()
                end

                local mobs = MatarPerto(hrp.Position, 45)
                if mobs > 0 then
                    chamineHoraUltimaAcao = tick()
                    statusLbl.Text = "Status: Lutando (" .. mobs .. ")"
                end

                local canhao = AcharPartePorPadroes(PADROES_CANHAO, 45, hrp.Position)
                if canhao then
                    local alvoX = AcharPartePorPadroes(PADROES_ALVO, 120, hrp.Position)
                    if alvoX then
                        local char2 = lp.Character
                        local tool = char2 and char2:FindFirstChildOfClass("Tool")
                        local remote = tool and tool:FindFirstChild("LeftClickRemote")
                        if remote then
                            pcall(function() remote:FireServer((alvoX.Position - hrp.Position).Unit, 1) end)
                        end
                        if firetouchinterest then
                            pcall(function() firetouchinterest(hrp, alvoX, 0) end)
                            pcall(function() firetouchinterest(hrp, alvoX, 1) end)
                        end
                        for _, d in ipairs(canhao:GetDescendants()) do
                            if d:IsA("ClickDetector") and fireclickdetector then pcall(function() fireclickdetector(d) end) end
                        end
                        statusLbl.Text = "Status: Atirando no alvo com o canhão"
                        chamineHoraUltimaAcao = tick()
                    end
                end

                if (tick() - chamineHoraUltimoDesvio) > 0.9 then
                    chamineHoraUltimoDesvio = tick()
                    local base = anel and anel.Position or hrp.Position
                    local ang = math.random() * math.pi * 2
                    local destino = base + Vector3.new(math.cos(ang) * 6, 3, math.sin(ang) * 6)
                    cframeFlutuarTrava = nil
                    local t = TweenService:Create(hrp, TweenInfo.new(0.5, Enum.EasingStyle.Linear), {CFrame = CFrame.new(destino)})
                    t:Play()
                    tweenAtual = t
                end

                local cliques = ClicarBotoesTela()
                if cliques > 0 then
                    chamineHoraUltimaAcao = tick()
                    statusLbl.Text = "Status: Minigame da casa (" .. cliques .. ")"
                end

                if (tick() - chamineHoraUltimaAcao) > 14 then
                    chamineEstado = "subir"
                    chamineHoraEstado = tick()
                    statusLbl.Text = "Status: Sem progresso - subindo"
                end
                return
            end

            -- 6) SUBIR PELA LAREIRA
            if chamineEstado == "subir" then
                local fogo = AcharPartePorPadroes(PADROES_SAIDA, 60, hrp.Position)

                if (tick() - chamineHoraEstado) > 7 then
                    chamineAlvo = nil
                    if entregasFeitas >= 8 then
                        entregasFeitas = 0
                        atualizarContadorUI()
                        chamineEstado = "santa"
                        chamineHoraEstado = tick()
                        chamineTentativasSanta = 0
                        statusLbl.Text = "Status: 8 entregas feitas - voltando ao Santa"
                    else
                        chamineEstado = "procurar"
                        chamineHoraEstado = tick()
                        statusLbl.Text = "Status: Procurando outra chaminé"
                    end
                    return
                end

                if fogo then
                    local d = (hrp.Position - fogo.Position).Magnitude
                    if d > 6 then
                        VoarComTween(fogo.Position + Vector3.new(0, 2, 0), fogo.Position)
                        statusLbl.Text = "Status: Indo na lareira (" .. math.floor(d) .. "m)"
                        return
                    end
                    cframeFlutuarTrava = CFrame.new(fogo.Position + Vector3.new(0, 2, 0))
                    hrp.CFrame = cframeFlutuarTrava
                    if firetouchinterest then
                        pcall(function() firetouchinterest(hrp, fogo, 0) end)
                        pcall(function() firetouchinterest(hrp, fogo, 1) end)
                    end
                    for _, p in ipairs(PromptsPerto(hrp.Position, 14)) do
                        if fireproximityprompt then pcall(function() fireproximityprompt(p.prompt) end) end
                    end
                    statusLbl.Text = "Status: Subindo pela lareira"
                else
                    if chaminePontoEntrada then
                        VoarComTween(chaminePontoEntrada + Vector3.new(0, 5, 0), chaminePontoEntrada)
                    end
                    statusLbl.Text = "Status: Subindo (sem lareira)"
                end
                task.wait(0.5)
                return
            end
        end)

        if not ok then
            DisparaAlertaErro("AutoChamine", err)
        end
    end
end)

-- =========================================================
-- GERENTE DO MODO INTELIGENTE
-- =========================================================
task.spawn(function()
    while true do
        task.wait(1)
        AtualizarLabelMeias()

        if not (Config.AutoInteligente and getgenv().AutoNatalAtivo) then
            if getgenv().ModoChamine and not Config.AutoChamine then
                SairChamine("Status: Inteligente desligado", true)
            end
            continue
        end

        if getgenv().ModoChamine then continue end

        local meias = ContarMeias()
        local querChamine = false

        if meias >= (Config.MetaMeias or 10) then
            querChamine = true
            smartForcado = false
        elseif (tick() - smartHoraFimRodada) >= (Config.EsperaSemMeias or 480) then
            querChamine = true
            smartForcado = true
        end

        if querChamine then
            if not Config.AutoChamine then
                Config.AutoChamine = true
                btnChamine.Text = "ENTREGAS CHAMINE: ON"
                btnChamine.BackgroundColor3 = Color3.fromRGB(150, 60, 190)
                Config.EventoPresente = false
                btnEvento.Text = "Evento: OFF"
                btnEvento.BackgroundColor3 = Color3.fromRGB(45, 48, 58)
                SalvarConfiguracaoDelta()
            end
        else
            if Config.AutoChamine then
                Config.AutoChamine = false
                btnChamine.Text = "ENTREGAS CHAMINE: OFF"
                btnChamine.BackgroundColor3 = Color3.fromRGB(45, 48, 58)
                SalvarConfiguracaoDelta()
            end
            if not Config.EventoPresente then
                Config.EventoPresente = true
                btnEvento.Text = "Evento: ON"
                btnEvento.BackgroundColor3 = Color3.fromRGB(190, 45, 60)
                SalvarConfiguracaoDelta()
            end
        end
    end
end)

-- =========================================================
-- LOOP PRINCIPAL
-- =========================================================
task.spawn(function()
    local esperandoSpawnNPC = false
    local tempoInicioPresente = 0
    local posUltimoPresente = nil

    if getgenv().AutoNatalAtivo then
        task.wait(1.5)
        AtualizarLocaisEEsp()
    end

    while task.wait(0.05) do
        if not getgenv().AutoNatalAtivo then
            continue
        end

        local ok, err = pcall(function()
            local char = lp.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")

            if not hrp or not hum or hum.Health <= 0 then
                ResetarEstadoParaNovoVida()
                esperandoSpawnNPC = false
                tempoInicioPresente = 0
                statusLbl.Text = "Status: Morreu - Aguardando Respawn"
                return
            end

            AutoHakiEArma()

            if getgenv().ModoChamine then
                return
            end

            if getgenv().ModoEvento then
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
                if tweenAtual then
                    tweenAtual:Cancel()
                    tweenAtual = nil
                end

                AplicarBringMobEStunReal(listaNPCs)

                local basePos = cframeGrupoTravado and cframeGrupoTravado.Position or listaNPCs[1].HumanoidRootPart.Position
                local posFlutuarNPC = basePos + Vector3.new(0, ALTURA_EM_CIMA_NPC, 0)
                VoarComTween(posFlutuarNPC, basePos)

                local distNPC = (hrp.Position - posFlutuarNPC).Magnitude
                if distNPC <= 14 then
                    statusLbl.Text = "Status: Batendo em " .. #listaNPCs .. " NPCs (rajada)"
                else
                    statusLbl.Text = "Status: Indo aos NPCs (" .. math.floor(distNPC) .. "m)"
                end
                return
            end

            if esperandoSpawnNPC then
                if tweenAtual then
                    tweenAtual:Cancel()
                    tweenAtual = nil
                end
                cframeFlutuarTrava = hrp.CFrame
                local inicioEspera = tick()
                while (tick() - inicioEspera) < 1.5 and getgenv().AutoNatalAtivo do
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
                VoarComTween(posFlutuarPresente, partAlvoAtual.Position)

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
                        SalvarConfiguracaoDelta()

                        esperandoSpawnNPC = true
                        AtualizarLocaisEEsp()
                        return
                    end

                    cframeFlutuarTrava = CFrame.lookAt(posFlutuarPresente, partAlvoAtual.Position)
                    hrp.CFrame = cframeFlutuarTrava
                    statusLbl.Text = "Status: Quebrando (" .. string.format("%.1f", tick() - tempoInicioPresente) .. "s / 2.2s)"
                else
                    esperandoCaixaQuebrar = false
                    statusLbl.Text = "Status: Voando 215 (" .. math.floor(dist) .. "m)"
                end
            else
                esperandoCaixaQuebrar = false
                cframeFlutuarTrava = hrp.CFrame
                statusLbl.Text = "Status: Nenhum presente fechado!"
                AtualizarLocaisEEsp()
            end
        end)

        if not ok then
            DisparaAlertaErro("LoopPrincipal", err)
        end
    end
end)

btn.MouseButton1Click:Connect(function()
    getgenv().AutoNatalAtivo = not getgenv().AutoNatalAtivo
    Config.AutoNatalAtivo = getgenv().AutoNatalAtivo
    SalvarConfiguracaoDelta()

    if getgenv().AutoNatalAtivo then
        ultimoErroCompleto = ""
        npcsDaMinhaCaixa = {}
        indiceRotacaoHit = 1
        SessaoID = nil
        ObterSessaoID()
        ResetarEstadoParaNovoVida()
        stroke.Color = Color3.fromRGB(55, 65, 85)
        diagLbl.TextColor3 = Color3.fromRGB(255, 190, 110)
        btn.Text = "DESLIGAR FARM"
        btn.BackgroundColor3 = Color3.fromRGB(35, 165, 85)
        statusLbl.Text = "Status: Iniciando..."
        smartHoraFimRodada = tick()
        AtualizarLocaisEEsp()
    else
        ResetarEstadoParaNovoVida()
        npcsDaMinhaCaixa = {}
        SairEvento("Status: Parado")
        SairChamine("Status: Parado", true)
        btn.Text = "LIGAR FARM"
        btn.BackgroundColor3 = Color3.fromRGB(185, 45, 55)
        statusLbl.Text = "Status: Parado (Salvo no Delta)"
        for obj, bb in pairs(espMap) do
            if bb then bb:Destroy() end
        end
        espMap = {}
    end
end)

AtualizarLabelMeias()

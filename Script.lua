-- Auto Natal 2026 Ultimate (reconhecimento do presente PRÓPRIO + analisador)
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
local ARQUIVO_CHAVES = PASTA_DELTA .. "/presente_chaves.txt"

local ConfigPadrao = {
    AutoNatalAtivo = false,
    ArmaNatal = "Melee",
    SkillsInteligentes = true,
    OtimizarJogo = true,
    EventoPresente = true,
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
local TEMPO_SEGURAR = 0.7
local MAX_TAMANHO_GIFT = 14
local MAX_TENTATIVAS_GUARDAR = 3
local TEMPO_MAX_COLETA = 30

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

local chavesAprendidas = nil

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
-- OTIMIZAÇÃO ATIVA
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
frame.Size = UDim2.new(0, 240, 0, 248)
frame.Position = UDim2.new(0.04, 0, 0.18, 0)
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
titulo.Text = "NATAL + PRESENTE PROPRIO"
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
    frame.Size = minimizado and UDim2.new(0, 240, 0, 25) or UDim2.new(0, 240, 0, 248)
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
btnEvento.Size = UDim2.new(0.90, 0, 0, 22)
btnEvento.Position = UDim2.new(0.05, 0, 0, 145)
btnEvento.BackgroundColor3 = Config.EventoPresente and Color3.fromRGB(190, 45, 60) or Color3.fromRGB(45, 48, 58)
btnEvento.TextColor3 = Color3.fromRGB(255, 255, 255)
btnEvento.Font = Enum.Font.GothamBold
btnEvento.TextSize = 9
btnEvento.Text = Config.EventoPresente and "Evento de presente: ON" or "Evento de presente: OFF"
btnEvento.Parent = frame

local cEv = Instance.new("UICorner")
cEv.CornerRadius = UDim.new(0, 6)
cEv.Parent = btnEvento

local btnAnalisar = Instance.new("TextButton")
btnAnalisar.Size = UDim2.new(0.90, 0, 0, 20)
btnAnalisar.Position = UDim2.new(0.05, 0, 0, 171)
btnAnalisar.BackgroundColor3 = Color3.fromRGB(120, 90, 20)
btnAnalisar.TextColor3 = Color3.fromRGB(255, 240, 200)
btnAnalisar.Font = Enum.Font.GothamBold
btnAnalisar.TextSize = 8
btnAnalisar.Text = "ANALISAR presente na mao (gera arquivo)"
btnAnalisar.Parent = frame

local cAn = Instance.new("UICorner")
cAn.CornerRadius = UDim.new(0, 6)
cAn.Parent = btnAnalisar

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
diagLbl.TextSize = 9
diagLbl.Text = "Arma: -- | Alvos: --"
diagLbl.Parent = frame

local contLbl = Instance.new("TextLabel")
contLbl.Size = UDim2.new(0.92, 0, 0, 16)
contLbl.Position = UDim2.new(0.04, 0, 0, 229)
contLbl.BackgroundTransparency = 1
contLbl.TextColor3 = Color3.fromRGB(190, 195, 210)
contLbl.Font = Enum.Font.Gotham
contLbl.TextSize = 9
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
    btnEvento.Text = Config.EventoPresente and "Evento de presente: ON" or "Evento de presente: OFF"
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

local function OpcaoComTexto(procurado, timeout)
    local fim = tick() + (timeout or 4)
    while tick() < fim do
        for n = 1, 6 do
            local t = TextoOpcao(n)
            if t and string.find(t, procurado) then return n end
        end
        task.wait(0.12)
    end
    return nil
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

local function ClicarOpcao(n, esperado, timeout)
    local fim = tick() + (timeout or 3)
    while tick() < fim do
        local txt = TextoOpcao(n)
        if txt and string.find(txt, esperado) then
            task.wait(0.4)
            for _, dy in ipairs({0, -20, -35}) do
                local btnOp = BotaoOpcao(n)
                if btnOp then
                    local p = btnOp.AbsolutePosition
                    ClicarEm(p.X + btnOp.AbsoluteSize.X / 2, p.Y + btnOp.AbsoluteSize.Y / 2 + dy)
                    task.wait(0.3)
                    local agora = TextoOpcao(n)
                    if agora ~= txt then return true end
                end
            end
            return false
        end
        task.wait(0.12)
    end
    return false
end

local function FecharDialogo()
    pcall(function()
        local idx = OpcaoComTexto("Nevermind", 0.4)
        if idx then
            local op = BotaoOpcao(idx)
            if op then
                local p = op.AbsolutePosition
                ClicarEm(p.X + op.AbsoluteSize.X / 2, p.Y + op.AbsoluteSize.Y / 2)
            end
        end
    end)
end

-- =========================================================
-- PRESENTE NA MÃO / GUARDAR
-- =========================================================
local function EhPresente(obj)
    if not obj then return false end
    local n = string.lower(obj.Name)
    return (string.find(n, "gift") or string.find(n, "present") or string.find(n, "holiday")) and true or false
end

local function PresenteNaMao()
    local char = lp.Character
    if not char then return nil end
    for _, o in ipairs(char:GetChildren()) do
        if o:IsA("Tool") and EhPresente(o) then
            return o
        end
    end
    return nil
end

local function EquiparPresente()
    local tool = PresenteNaMao()
    if tool then return tool end

    local char = lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return nil end

    local bp = lp:FindFirstChild("Backpack")
    if bp then
        for _, o in ipairs(bp:GetChildren()) do
            if o:IsA("Tool") and EhPresente(o) then
                pcall(function() hum:EquipTool(o) end)
                task.wait(0.35)
                return PresenteNaMao()
            end
        end
    end
    return nil
end

-- =========================================================
-- APRENDIZADO: quais atributos marcam o MEU presente
-- =========================================================
local function ChavesAprendidas()
    if chavesAprendidas then return chavesAprendidas end
    chavesAprendidas = {}
    pcall(function()
        if readfile and isfile and isfile(ARQUIVO_CHAVES) then
            for linha in string.gmatch(readfile(ARQUIVO_CHAVES), "[^\r\n]+") do
                if #linha > 0 then chavesAprendidas[linha] = true end
            end
        end
    end)
    return chavesAprendidas
end

local function SalvarChave(chave)
    local c = ChavesAprendidas()
    if c[chave] then return end
    c[chave] = true
    pcall(function()
        if makefolder and isfolder and not isfolder(PASTA_DELTA) then makefolder(PASTA_DELTA) end
        if writefile then
            local txt = ""
            for k in pairs(c) do txt = txt .. k .. "\n" end
            writefile(ARQUIVO_CHAVES, txt)
        end
    end)
end

local function ValorCombina(valor)
    if valor == nil then return false end
    local s = tostring(valor)
    if s == tostring(lp.UserId) or s == lp.Name then return true end
    if string.find(s, tostring(lp.UserId), 1, true) or string.find(s, lp.Name, 1, true) then return true end
    return false
end

-- 1) atributo aprendido  2) varredura de atributos  3) nome / billboard
local function EhMeuGift(obj)
    if not obj then return false end

    for chave in pairs(ChavesAprendidas()) do
        local ok, v = pcall(function() return obj:GetAttribute(chave) end)
        if ok and ValorCombina(v) then return true end
    end

    local okA, attrs = pcall(function() return obj:GetAttributes() end)
    if okA and type(attrs) == "table" then
        for k, v in pairs(attrs) do
            if ValorCombina(v) then
                SalvarChave(k)
                return true
            end
        end
    end

    if ValorCombina(obj.Name) then return true end
    for _, d in ipairs(obj:GetDescendants()) do
        if d:IsA("TextLabel") and ValorCombina(d.Text) then return true end
    end
    return false
end

-- =========================================================
-- ANALISADOR (nome real / atributos / filhos)
-- =========================================================
local function DescreverObjeto(o, nivel)
    local linhas = {}
    local pad = string.rep("  ", nivel)
    table.insert(linhas, pad .. "- " .. o.Name .. " [" .. o.ClassName .. "]")
    if o:IsA("BasePart") then
        table.insert(linhas, pad .. "  size=" .. tostring(o.Size) .. " pos=" .. tostring(o.Position))
        table.insert(linhas, pad .. "  color=" .. tostring(o.Color) .. " mat=" .. tostring(o.Material) .. " transp=" .. tostring(o.Transparency))
    end
    if o:IsA("Tool") then
        table.insert(linhas, pad .. "  tooltip=" .. tostring(o.ToolTip))
    end
    pcall(function()
        for k, v in pairs(o:GetAttributes()) do
            table.insert(linhas, pad .. "  attr " .. k .. " = " .. tostring(v) .. " (" .. tostring(typeof(v)) .. ")")
        end
    end)
    if nivel < 3 then
        for _, f in ipairs(o:GetChildren()) do
            local sub = DescreverObjeto(f, nivel + 1)
            for _, l in ipairs(sub) do table.insert(linhas, l) end
        end
    end
    return linhas
end

local function AnalisarTudo()
    local linhas = {}
    table.insert(linhas, "== ANALISE " .. os.date("%Y-%m-%d %H:%M:%S") .. " ==")
    table.insert(linhas, "Jogador: " .. lp.Name .. " (" .. tostring(lp.UserId) .. ")")

    local tool = PresenteNaMao()
    table.insert(linhas, "")
    table.insert(linhas, "--- NA MAO ---")
    if tool then
        for _, l in ipairs(DescreverObjeto(tool, 0)) do table.insert(linhas, l) end
    else
        table.insert(linhas, "(nada de presente na mao)")
    end

    table.insert(linhas, "")
    table.insert(linhas, "--- PRESENTES NO CHAO (ate 400 studs) ---")
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    local gifts = {}
    local function procurar(pai, nivel)
        if nivel > 4 or not pai then return end
        for _, o in ipairs(pai:GetChildren()) do
            if EhPresente(o) and o.Name ~= "ChristmasGiftBox" then
                local base
                if o:IsA("BasePart") then
                    base = o
                elseif o:IsA("Model") then
                    base = o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart")
                end
                if base and hrp and (base.Position - hrp.Position).Magnitude <= 400 then
                    table.insert(gifts, {
                        obj = o,
                        dist = (base.Position - hrp.Position).Magnitude,
                        meu = EhMeuGift(o)
                    })
                end
            end
            if o:IsA("Model") or o:IsA("Folder") or o:IsA("BasePart") then
                procurar(o, nivel + 1)
            end
        end
    end
    procurar(Workspace, 1)
    table.sort(gifts, function(a, b) return a.dist < b.dist end)

    if #gifts == 0 then
        table.insert(linhas, "(nenhum presente no chao)")
    end
    for i, g in ipairs(gifts) do
        table.insert(linhas, "")
        table.insert(linhas, "### #" .. i .. (g.meu and "  <== MARCADO COMO MEU" or "") .. "  dist=" .. math.floor(g.dist))
        for _, l in ipairs(DescreverObjeto(g.obj, 0)) do table.insert(linhas, l) end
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

-- =========================================================
-- PEGAR SEGURANDO / GUARDAR
-- =========================================================
local function PegarSegurando(alvoPart)
    local cam = Workspace.CurrentCamera
    if not cam or not alvoPart or not alvoPart.Parent then return false end

    local sp = cam:WorldToViewportPoint(alvoPart.Position)
    if not sp then return false end

    MoverMousePegar(sp.X, sp.Y)
    PulsarMousePegar()
    pcall(function() VirtualInputManager:SendMouseMoveEvent(sp.X, sp.Y, game) end)
    task.wait(0.04)

    pcall(function() VirtualInputManager:SendMouseButtonEvent(sp.X, sp.Y, 0, true, game, 1) end)
    pcall(function()
        if mouse1press then mouse1press() end
    end)

    local inicio = tick()
    local pegou = false
    while (tick() - inicio) < TEMPO_SEGURAR do
        if alvoPart.Parent then
            local s2 = cam:WorldToViewportPoint(alvoPart.Position)
            if s2 then
                pcall(function() VirtualInputManager:SendMouseMoveEvent(s2.X, s2.Y, game) end)
            end
        end
        if PresenteNaMao() then
            pegou = true
            break
        end
        task.wait(0.04)
    end

    pcall(function() VirtualInputManager:SendMouseButtonEvent(sp.X, sp.Y, 0, false, game, 1) end)
    pcall(function()
        if mouse1release then mouse1release() end
    end)

    if not pegou then
        pegou = PresenteNaMao() ~= nil
    end
    return pegou
end

local function GuardarPresente()
    local tool = EquiparPresente()
    if not tool then return false end

    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize
    local x = (vp and vp.X / 2) or 400
    local y = (vp and vp.Y / 2) or 300

    MoverMouseGuardar(x, y)
    PulsarMouseGuardar()
    task.wait(0.08)
    ClicarEm(x, y)

    local idx = OpcaoComTexto("Store", 3) or OpcaoComTexto("Guardar", 1.5)
    if not idx then
        pcall(function()
            local commF = CommF()
            if commF then
                commF:InvokeServer("StoreFruit", tool.Name)
            end
        end)
        return false
    end

    ClicarOpcao(idx, TextoOpcao(idx) or "", 2)
    task.wait(0.45)

    if not PresenteNaMao() then
        Config.PresentesNoServerAtual = Config.PresentesNoServerAtual + 1
        Config.TotalPresentesGeral = Config.TotalPresentesGeral + 1
        atualizarContadorUI()
        SalvarConfiguracaoDelta()
        return true
    end
    return false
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
-- VOO
-- =========================================================
local function VoarComTween(targetPos, olharPos)
    local ok, err = pcall(function()
        local char = lp.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum or hum.Health <= 0 then return end

        local targetCF = olharPos and CFrame.lookAt(targetPos, olharPos) or CFrame.new(targetPos)
        local dist = (targetPos - hrp.Position).Magnitude

        if dist <= 6 then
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
        if getgenv().AutoNatalAtivo and Config.SkillsInteligentes and not getgenv().ModoEvento then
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
        if getgenv().AutoNatalAtivo and not getgenv().ModoEvento then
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
local instintoUsado = false
local tentativasGuardar = 0
local posQueda = nil
local contagemAntes = {}
local marcadosDestaque = {}
local analisouUma = false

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

local function InfoContador()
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

local function ChaoAbaixo(pos)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { lp.Character }
    local ok, hit = pcall(function()
        return Workspace:Raycast(pos + Vector3.new(0, 5, 0), Vector3.new(0, -400, 0), params)
    end)
    if ok and hit then
        return hit.Position
    end
    return pos
end

-- pontua: 1) atributo meu  2) brilho do instinto  3) perto de onde eu estava na queda  4) perto de mim
local function GiftsNaArea(centro, hrp)
    local achados = {}
    local function procurar(pai, nivel)
        if nivel > 4 or not pai then return end
        for _, o in ipairs(pai:GetChildren()) do
            if EhPresente(o) and o.Name ~= "ChristmasGiftBox" then
                local base
                if o:IsA("BasePart") then
                    base = o
                elseif o:IsA("Model") then
                    base = o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart")
                end
                if base and base.Parent then
                    local tam = math.max(base.Size.X, base.Size.Y, base.Size.Z)
                    local dCentro = centro and (base.Position - centro).Magnitude or 0
                    if tam <= MAX_TAMANHO_GIFT and dCentro <= RAIO_EVENTO then
                        local meu = EhMeuGift(o) or EhMeuGift(base)
                        local brilho = marcadosDestaque[base] == true
                        local distQueda = posQueda and (base.Position - posQueda).Magnitude or 9999
                        local distEu = hrp and (base.Position - hrp.Position).Magnitude or 9999
                        table.insert(achados, {
                            part = base,
                            meu = meu,
                            brilho = brilho,
                            distQueda = distQueda,
                            distEu = distEu
                        })
                    end
                end
            end
            if o:IsA("Model") or o:IsA("Folder") or o:IsA("BasePart") then
                procurar(o, nivel + 1)
            end
        end
    end
    procurar(Workspace, 1)

    table.sort(achados, function(a, b)
        if a.meu ~= b.meu then return a.meu end
        if a.brilho ~= b.brilho then return a.brilho end
        if math.abs(a.distQueda - b.distQueda) > 2 then return a.distQueda < b.distQueda end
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
    marcadosDestaque = {}
    contagemAntes = {}
    if tweenAtual then
        tweenAtual:Cancel()
        tweenAtual = nil
    end
end

local function SairEvento(motivo)
    getgenv().ModoEvento = false
    estadoEvento = "ocioso"
    horaEstado = tick()
    instintoUsado = false
    tentativasGuardar = 0
    marcadosDestaque = {}
    contagemAntes = {}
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
        task.wait(0.25)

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

            local texto, posContador = InfoContador()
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

            if restante > ANTECEDENCIA_EVENTO and estadoEvento == "ocioso" then
                statusLbl.Text = "Status: Faltam " .. math.floor(restante / 60) .. "min pro presente"
                return
            end

            if restante > ANTECEDENCIA_EVENTO and estadoEvento == "fim" then
                SairEvento("Status: Ciclo concluido - farm ate a proxima hora")
                return
            end

            if estadoEvento == "ocioso" then
                EntrarEvento()
            end

            local centro = posContador or CentroDaIlha(AcharIlhaNatal())
            if not centro then
                pcall(function()
                    local commF = CommF()
                    if commF then
                        commF:InvokeServer("NorthPole")
                    end
                end)
                statusLbl.Text = "Status: Indo pra ilha do Papai Noel..."
                task.wait(2)
                return
            end

            local chao = ChaoAbaixo(centro)
            local parado = CFrame.new(chao + Vector3.new(0, 3, 0))
            if estadoEvento ~= "guarda" then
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
                    posQueda = hrp.Position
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
                    contagemAntes = {}
                    for _, g in ipairs(gifts) do
                        contagemAntes[g.part] = #g.part:GetDescendants()
                    end
                    estadoEvento = "coleta"
                    horaInicioColeta = tick()
                    statusLbl.Text = "Status: Presentes no chao (" .. #gifts .. ") - marcando o meu"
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
                if PresenteNaMao() then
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
                    statusLbl.Text = "Status: Tempo de coleta esgotado"
                    return
                end

                -- primeira passada: espera o brilho do instinto aparecer e marca quem brilhou
                if next(marcadosDestaque) == nil and (tick() - horaInicioColeta) < 1.6 then
                    for part, antesC in pairs(contagemAntes) do
                        if part.Parent and #part:GetDescendants() > antesC then
                            marcadosDestaque[part] = true
                        end
                    end
                end

                local gifts = GiftsNaArea(centro, hrp)
                if #gifts == 0 then
                    statusLbl.Text = "Status: Sem presente no chao - aguardando"
                    task.wait(0.15)
                    return
                end

                local alvo = gifts[1]
                if not alvo.part.Parent then return end

                local alvoCF = CFrame.new(alvo.part.Position + Vector3.new(0, 1.5, 0))
                cframeFlutuarTrava = alvoCF
                hrp.CFrame = alvoCF
                hrp.AssemblyLinearVelocity = Vector3.zero

                if firetouchinterest then
                    pcall(function()
                        firetouchinterest(hrp, alvo.part, 0)
                        firetouchinterest(hrp, alvo.part, 1)
                    end)
                end

                if alvo.meu then
                    statusLbl.Text = "Status: Pegando MEU presente (atributo)"
                elseif alvo.brilho then
                    statusLbl.Text = "Status: Pegando MEU presente (brilho do Instinct)"
                else
                    statusLbl.Text = "Status: Pegando o mais provavel"
                end

                if PegarSegurando(alvo.part) then
                    estadoEvento = "guarda"
                    horaEstado = tick()
                    tentativasGuardar = 0
                    if not analisouUma then
                        analisouUma = true
                        task.spawn(AnalisarTudo)
                    end
                end
                return
            end

            if estadoEvento == "guarda" then
                local tool = PresenteNaMao()
                if not tool then
                    estadoEvento = "fim"
                    horaEstado = tick()
                    statusLbl.Text = "Status: Presente guardado!"
                    return
                end

                tentativasGuardar = tentativasGuardar + 1
                statusLbl.Text = "Status: Guardando (" .. tentativasGuardar .. "/" .. MAX_TENTATIVAS_GUARDAR .. ")"

                if GuardarPresente() then
                    estadoEvento = "fim"
                    horaEstado = tick()
                    statusLbl.Text = "Status: Presente guardado! Voltando ao farm"
                elseif tentativasGuardar >= MAX_TENTATIVAS_GUARDAR then
                    FecharDialogo()
                    estadoEvento = "fim"
                    horaEstado = tick()
                    statusLbl.Text = "Status: Nao consegui guardar - presente na mochila"
                else
                    task.wait(0.4)
                end
                return
            end

            if estadoEvento == "fim" then
                statusLbl.Text = "Status: Evento concluido - aguardando proximo ciclo"
                if not texto or restante > ANTECEDENCIA_EVENTO then
                    SairEvento("Status: Ciclo concluido - voltando ao farm")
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
        AtualizarLocaisEEsp()
    else
        ResetarEstadoParaNovoVida()
        npcsDaMinhaCaixa = {}
        SairEvento("Status: Parado")
        btn.Text = "LIGAR FARM"
        btn.BackgroundColor3 = Color3.fromRGB(185, 45, 55)
        statusLbl.Text = "Status: Parado (Salvo no Delta)"
        for obj, bb in pairs(espMap) do
            if bb then bb:Destroy() end
        end
        espMap = {}
    end
end)

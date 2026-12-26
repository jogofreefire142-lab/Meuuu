-- Auto Natal 2026 Ultimate (skills por tipo de arma + cooldown)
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

local function CliqueMotor(cf)
    return pcall(function()
        VirtualUser:ClickButton1(cf)
    end)
end

local PASTA_GUI = PastaGui()

-- =========================================================
-- INSTÂNCIA ÚNICA
-- =========================================================
if getgenv().AutoNatalInstancia then
    for _, nome in ipairs({"AutoNatalUltimateSave", "AutoNatalMouses"}) do
        local velho = PASTA_GUI:FindFirstChild(nome)
        if velho then
            pcall(function() velho:Destroy() end)
        end
    end
end
getgenv().AutoNatalInstancia = true

-- =========================================================
-- CONFIG
-- =========================================================
local PASTA_DELTA = "AutoNatal2026_Config"
local ARQUIVO_CONFIG = PASTA_DELTA .. "/config.json"

local CAMPOS_SALVAR = {"ArmaNatal", "SkillsInteligentes", "SkillModo", "OtimizarJogo", "FaceClick", "FaceClickRaio", "FaceClickPlayers", "AutoEvento1H"}

local ConfigPadrao = {
    AutoNatalAtivo = false,
    ArmaNatal = "Melee",
    SkillsInteligentes = true,
    SkillModo = "NORMAL",
    OtimizarJogo = true,
    FaceClick = false,
    FaceClickRaio = 150,
    FaceClickPlayers = true,
    AutoEvento1H = true,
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
Config.SkillsInteligentes = (Config.SkillModo or "NORMAL") ~= "OFF"

getgenv().AutoNatalAtivo = false
getgenv().ArmaNatal = Config.ArmaNatal
getgenv().ModoViagem = false
getgenv().ModoEvento = false
getgenv().Presente1HUnico = false

local VELOCIDADE_TWEEN = 215
local ALTURA_EM_CIMA_PRESENTE = 5.5
local ALTURA_EM_CIMA_NPC = 15
local RAIO_SPAWN_CAIXA = 35
local TEMPO_MAX_PRESENTE = 2.2
local LIMITE_ESP_OTIMIZADO = 45
local HITS_POR_FRAME = 3
local MINUTO_EVENTO = 55
local MINUTO_EVENTO_FIM = 2
local RAIO_EVENTO = 800
local TEMPO_SEGURAR = 0.8
local MAX_TENTATIVAS_GUARDAR = 3
local TEMPO_MAX_COLETA = 35
local DIST_APROXIMAR = 7
local DIST_CHEGADA_NATAL = 8
local SIM_RADIUS = 800
local DIST_MAX_CLIQUE = 400
local CLIQUES_MOTOR_POR_CICLO = 3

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
-- MOUSE VIRTUAL (só skills e presente)
-- =========================================================
local guiMouse = Instance.new("ScreenGui")
guiMouse.Name = "AutoNatalMouses"
guiMouse.ResetOnSpawn = false
guiMouse.IgnoreGuiInset = true
guiMouse.DisplayOrder = 5000
guiMouse.Parent = PASTA_GUI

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
-- ANTI-BAN
-- =========================================================
task.spawn(function()
    while task.wait(5) do
        if getgenv().AutoNatalAtivo then
            DefinirRadius(SIM_RADIUS)
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(math.random(240, 420))
        if getgenv().AutoNatalAtivo and not getgenv().ModoEvento and not getgenv().ModoViagem then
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
        if getgenv().AutoNatalAtivo then
            local char = lp.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 then
                if hrp.AssemblyLinearVelocity.Magnitude > 600 then
                    hrp.AssemblyLinearVelocity = Vector3.zero
                end
                if hum.WalkSpeed ~= 16 and not getgenv().ModoEvento then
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
gui.Parent = PASTA_GUI

local LARGURA = EH_MOBILE and 268 or 240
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
local ORDEM_SKILL = {"OFF", "LENTO", "NORMAL", "RAPIDO"}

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
btnFaceClick.Text = Config.FaceClick and "FACE CLICK: ON" or "FACE CLICK: OFF"
btnFaceClick.Parent = frame

local cFC = Instance.new("UICorner")
cFC.CornerRadius = UDim.new(0, 6)
cFC.Parent = btnFaceClick

local btnAlcance = Instance.new("TextButton")
btnAlcance.Size = UDim2.new(0.90, 0, 0, 18)
btnAlcance.Position = UDim2.new(0.05, 0, 0, 172)
btnAlcance.BackgroundColor3 = Color3.fromRGB(60, 55, 40)
btnAlcance.TextColor3 = Color3.fromRGB(255, 220, 160)
btnAlcance.Font = Enum.Font.GothamBold
btnAlcance.TextSize = 9
btnAlcance.Text = "ALCANCE: " .. Config.FaceClickRaio .. "m"
btnAlcance.Parent = frame

local cAl = Instance.new("UICorner")
cAl.CornerRadius = UDim.new(0, 6)
cAl.Parent = btnAlcance

local btnPlayers = Instance.new("TextButton")
btnPlayers.Size = UDim2.new(0.90, 0, 0, 18)
btnPlayers.Position = UDim2.new(0.05, 0, 0, 194)
btnPlayers.BackgroundColor3 = Config.FaceClickPlayers and Color3.fromRGB(70, 90, 140) or Color3.fromRGB(45, 48, 58)
btnPlayers.TextColor3 = Color3.fromRGB(255, 255, 255)
btnPlayers.Font = Enum.Font.GothamBold
btnPlayers.TextSize = 9
btnPlayers.Text = Config.FaceClickPlayers and "BATER EM PLAYERS: ON" or "BATER EM PLAYERS: OFF"
btnPlayers.Parent = frame

local cPl = Instance.new("UICorner")
cPl.CornerRadius = UDim.new(0, 6)
cPl.Parent = btnPlayers

local btnAuto1H = Instance.new("TextButton")
btnAuto1H.Size = UDim2.new(0.90, 0, 0, 18)
btnAuto1H.Position = UDim2.new(0.05, 0, 0, 216)
btnAuto1H.BackgroundColor3 = Config.AutoEvento1H and Color3.fromRGB(165, 55, 155) or Color3.fromRGB(45, 48, 58)
btnAuto1H.TextColor3 = Color3.fromRGB(255, 255, 255)
btnAuto1H.Font = Enum.Font.GothamBold
btnAuto1H.TextSize = 9
btnAuto1H.Text = Config.AutoEvento1H and "AUTO 1H (55min): ON" or "AUTO 1H (55min): OFF"
btnAuto1H.Parent = frame

local cA1 = Instance.new("UICorner")
cA1.CornerRadius = UDim.new(0, 6)
cA1.Parent = btnAuto1H

local btnIrNatal = Instance.new("TextButton")
btnIrNatal.Size = UDim2.new(0.90, 0, 0, 18)
btnIrNatal.Position = UDim2.new(0.05, 0, 0, 238)
btnIrNatal.BackgroundColor3 = Color3.fromRGB(35, 130, 165)
btnIrNatal.TextColor3 = Color3.fromRGB(255, 255, 255)
btnIrNatal.Font = Enum.Font.GothamBold
btnIrNatal.TextSize = 9
btnIrNatal.Text = "IR ATÉ NATAL (voo 215)"
btnIrNatal.Parent = frame

local cIr = Instance.new("UICorner")
cIr.CornerRadius = UDim.new(0, 6)
cIr.Parent = btnIrNatal

local btnPresente1H = Instance.new("TextButton")
btnPresente1H.Size = UDim2.new(0.90, 0, 0, 18)
btnPresente1H.Position = UDim2.new(0.05, 0, 0, 260)
btnPresente1H.BackgroundColor3 = Color3.fromRGB(120, 45, 120)
btnPresente1H.TextColor3 = Color3.fromRGB(255, 255, 255)
btnPresente1H.Font = Enum.Font.GothamBold
btnPresente1H.TextSize = 9
btnPresente1H.Text = "PEGAR PRESENTE 1H AGORA"
btnPresente1H.Parent = frame

local cP1 = Instance.new("UICorner")
cP1.CornerRadius = UDim.new(0, 6)
cP1.Parent = btnPresente1H

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(0.92, 0, 0, 16)
statusLbl.Position = UDim2.new(0.04, 0, 0, 283)
statusLbl.BackgroundTransparency = 1
statusLbl.TextColor3 = Color3.fromRGB(130, 235, 255)
statusLbl.Font = Enum.Font.GothamSemibold
statusLbl.TextSize = 9
statusLbl.Text = "Status: Parado (config salva)"
statusLbl.Parent = frame

local diagLbl = Instance.new("TextLabel")
diagLbl.Size = UDim2.new(0.92, 0, 0, 14)
diagLbl.Position = UDim2.new(0.04, 0, 0, 301)
diagLbl.BackgroundTransparency = 1
diagLbl.TextColor3 = Color3.fromRGB(255, 190, 110)
diagLbl.Font = Enum.Font.Gotham
diagLbl.TextSize = 8
diagLbl.Text = "Arma: -- | Alvos: --"
diagLbl.Parent = frame

local contLbl = Instance.new("TextLabel")
contLbl.Size = UDim2.new(0.92, 0, 0, 14)
contLbl.Position = UDim2.new(0.04, 0, 0, 317)
contLbl.BackgroundTransparency = 1
contLbl.TextColor3 = Color3.fromRGB(190, 195, 210)
contLbl.Font = Enum.Font.Gotham
contLbl.TextSize = 8
contLbl.Text = ""
contLbl.Parent = frame

local function atualizarContadorUI()
    contLbl.Text = "Presentes: " .. Config.PresentesNoServerAtual .. " | Total: " .. Config.TotalPresentesGeral
end
atualizarContadorUI()

btnSkills.MouseButton1Click:Connect(function()
    local atual = Config.SkillModo or "NORMAL"
    local proximo = "OFF"
    for i, v in ipairs(ORDEM_SKILL) do
        if atual == v then
            proximo = ORDEM_SKILL[(i % #ORDEM_SKILL) + 1]
            break
        end
    end
    Config.SkillModo = proximo
    Config.SkillsInteligentes = proximo ~= "OFF"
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

btnFaceClick.MouseButton1Click:Connect(function()
    Config.FaceClick = not Config.FaceClick
    btnFaceClick.BackgroundColor3 = Config.FaceClick and Color3.fromRGB(225, 130, 35) or Color3.fromRGB(45, 48, 58)
    btnFaceClick.Text = Config.FaceClick and "FACE CLICK: ON" or "FACE CLICK: OFF"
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
    SalvarConfiguracaoDelta()
end)

btnPlayers.MouseButton1Click:Connect(function()
    Config.FaceClickPlayers = not Config.FaceClickPlayers
    btnPlayers.BackgroundColor3 = Config.FaceClickPlayers and Color3.fromRGB(70, 90, 140) or Color3.fromRGB(45, 48, 58)
    btnPlayers.Text = Config.FaceClickPlayers and "BATER EM PLAYERS: ON" or "BATER EM PLAYERS: OFF"
    SalvarConfiguracaoDelta()
end)

btnAuto1H.MouseButton1Click:Connect(function()
    Config.AutoEvento1H = not Config.AutoEvento1H
    btnAuto1H.BackgroundColor3 = Config.AutoEvento1H and Color3.fromRGB(165, 55, 155) or Color3.fromRGB(45, 48, 58)
    btnAuto1H.Text = Config.AutoEvento1H and "AUTO 1H (55min): ON" or "AUTO 1H (55min): OFF"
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
-- PRESENTE 1H
-- =========================================================
local function EhGiftTool(o)
    if not o or not o:IsA("Tool") then return false end
    local tipo = o:GetAttribute("ToolType")
    if tipo == "HolidayGift" then return true end
    return string.find(string.lower(o.Name), "holiday gift") ~= nil
end

local function GiftEquipadoPorAlguem(o)
    local pai = o.Parent
    if not pai then return true end
    if pai:IsA("Model") and pai:FindFirstChildOfClass("Humanoid") then return true end
    if pai.Name == "Backpack" then return true end
    return false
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

local function EquiparPresente()
    local tool = PresenteNaMao()
    if tool then return tool end

    local char = lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return nil end

    local bp = lp:FindFirstChild("Backpack")
    if bp then
        for _, o in ipairs(bp:GetChildren()) do
            if EhGiftTool(o) then
                pcall(function() hum:EquipTool(o) end)
                task.wait(0.35)
                return PresenteNaMao()
            end
        end
    end
    return nil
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

local function PegarSegurando(gift)
    local cam = Workspace.CurrentCamera
    local alvoPart = gift:FindFirstChild("Handle") or gift:FindFirstChildWhichIsA("BasePart")
    if not cam or not alvoPart or not gift.Parent then return false end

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
        local consume = gift:FindFirstChild("ConsumeEvent")
        if consume and consume:IsA("RemoteFunction") then
            pcall(function() consume:InvokeServer() end)
            task.wait(0.25)
        end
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
-- VOO 215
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
-- FACE CLICK (protocolo puro, sem cursor)
-- =========================================================
local function ColetarAlvosFaceClick(hrp)
    local alvos = {}
    local raio = Config.FaceClickRaio or 150

    local raiz = Workspace:FindFirstChild("Enemies")
    if raiz then
        for _, o in ipairs(raiz:GetChildren()) do
            if o:IsA("Model") and o ~= lp.Character then
                local h = o:FindFirstChildOfClass("Humanoid")
                local h2 = o:FindFirstChild("HumanoidRootPart")
                if h and h.Health > 0 and h2 and (h2.Position - hrp.Position).Magnitude <= raio then
                    table.insert(alvos, {o, h2})
                end
            end
        end
    end

    if Config.FaceClickPlayers then
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl ~= lp then
                local c = pl.Character
                local h = c and c:FindFirstChildOfClass("Humanoid")
                local h2 = c and c:FindFirstChild("HumanoidRootPart")
                if h and h.Health > 0 and h2 and (h2.Position - hrp.Position).Magnitude <= raio then
                    table.insert(alvos, {c, h2})
                end
            end
        end
    end

    return alvos
end

local function PrepararAlvos(alvos)
    for _, alvo in ipairs(alvos) do
        for _, d in ipairs(alvo[1]:GetDescendants()) do
            if d:IsA("ClickDetector") then
                pcall(function()
                    d.MaxActivationDistance = DIST_MAX_CLIQUE
                end)
            elseif d:IsA("ProximityPrompt") then
                pcall(function()
                    d.MaxActivationDistance = DIST_MAX_CLIQUE
                    d.RequiresLineOfSight = false
                    d.Exclusivity = Enum.ProximityPromptExclusivity.AlwaysShow
                end)
            end
        end
    end
end

local function FaceClickBater()
    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return 0 end

    local alvos = ColetarAlvosFaceClick(hrp)
    if #alvos == 0 then
        alvoMouseCFrame = nil
        alvoMousePart = nil
        return 0
    end

    PrepararAlvos(alvos)

    local modules = ReplicatedStorage:FindFirstChild("Modules")
    local net = modules and modules:FindFirstChild("Net")
    local regAttack = net and net:FindFirstChild("RE/RegisterAttack")
    local regHit = net and net:FindFirstChild("RE/RegisterHit")

    local primeiro = alvos[1]
    alvoMouseCFrame = CFrame.lookAt(hrp.Position, primeiro[2].Position)
    alvoMousePart = primeiro[2]

    if regAttack and regHit then
        local sessao = ObterSessaoID()
        regAttack:FireServer(0.5)

        local extras = {}
        for i = 2, #alvos do
            extras[#extras + 1] = {alvos[i][1], alvos[i][2]}
        end

        if sessao then
            regHit:FireServer(primeiro[2], extras, nil, sessao)
        else
            regHit:FireServer(primeiro[2], extras)
        end
    end

    local tool = char:FindFirstChildOfClass("Tool")
    if tool then
        local remote = tool:FindFirstChild("LeftClickRemote")
        if remote and remote:IsA("RemoteEvent") then
            for _, alvo in ipairs(alvos) do
                pcall(function()
                    remote:FireServer((alvo[2].Position - hrp.Position).Unit, 1)
                end)
            end
        end

        pcall(function() tool:Activate() end)
    end

    for i = 1, math.min(#alvos, CLIQUES_MOTOR_POR_CICLO) do
        CliqueMotor(alvos[i][2].CFrame)
    end

    for _, alvo in ipairs(alvos) do
        for _, d in ipairs(alvo[1]:GetDescendants()) do
            if d:IsA("ClickDetector") then
                FireClick(d)
            elseif d:IsA("ProximityPrompt") and d.Enabled then
                FirePrompt(d)
            elseif d:IsA("TouchTransmitter") and d.Parent then
                FireTouch(d.Parent, hrp)
            end
        end
    end

    return #alvos
end

task.spawn(function()
    while true do
        if getgenv().AutoNatalAtivo and Config.FaceClick and not getgenv().ModoEvento then
            local ok, err = pcall(function()
                local char = lp.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not hrp or not hum or hum.Health <= 0 then return end

                AutoHakiEArma()

                local n = FaceClickBater()
                if n > 0 then
                    statusLbl.Text = "Status: FACE CLICK em " .. n .. " alvos"
                else
                    statusLbl.Text = "Status: FACE CLICK sem alvos no alcance"
                end
            end)
            if not ok then
                DisparaAlertaErro("FaceClick", err)
            end
            task.wait(0.05 + math.random() * 0.04)
        else
            task.wait(0.1)
        end
    end
end)

-- =========================================================
-- SKILLS (por tipo de arma + cooldown + energia)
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
        if not getgenv().AutoNatalAtivo or hum.Health <= 0 then break end

        local vivosAgora = ObterApenasNPCsDaMinhaCaixa()
        if #vivosAgora == 0 then break end

        local tAtual = char:FindFirstChildOfClass("Tool")
        if not tAtual then break end
        if tAtual.ToolTip ~= tipo then break end

        if EnergiaBaixa(char) then break end

        local baseAlvo = cframeGrupoTravado or centro
        alvoMouseCFrame = baseAlvo
        alvoMousePart = refHrp
        cframeFlutuarTrava = CFrame.lookAt(hrp.Position, baseAlvo.Position)
        hrp.CFrame = cframeFlutuarTrava

        AcionarSkillCompleta(letra, KEYCODE_SKILL[letra], baseAlvo.Position)
        DispararHitEmTodos()

        task.wait(cfgModo.delay)
    end

    horaUltimaRotacaoSkill = tick()
    alvoMouseCFrame = nil
    alvoMousePart = nil
end

task.spawn(function()
    while true do
        if getgenv().AutoNatalAtivo
            and (Config.SkillModo or "NORMAL") ~= "OFF"
            and not getgenv().ModoEvento
            and not getgenv().ModoViagem then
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
-- FAST CLICK (protocolo, sem cursor)
-- =========================================================
task.spawn(function()
    local ciclo = 0
    while true do
        if getgenv().AutoNatalAtivo and not getgenv().ModoEvento and not getgenv().ModoViagem then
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
                DisparaAlertaErro("FastClick", err)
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
-- EVENTO 1H
-- =========================================================
local estadoEvento = "ocioso"
local horaEstado = 0
local horaInicioColeta = 0
local instintoUsado = false
local tentativasGuardar = 0
local posQueda = nil
local contagemAntes = {}
local marcadosDestaque = {}
local giftAlvoAtual = nil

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
    if ok and hit then
        return hit.Position
    end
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
                        table.insert(achados, {
                            obj = o,
                            part = base,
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
    estadoEvento = "ir"
    horaEstado = tick()
    instintoUsado = false
    tentativasGuardar = 0
    marcadosDestaque = {}
    contagemAntes = {}
    giftAlvoAtual = nil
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
    giftAlvoAtual = nil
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
        task.wait(0.2)

        local autoAtivo = Config.AutoEvento1H or getgenv().Presente1HUnico
        if not (autoAtivo and getgenv().AutoNatalAtivo) then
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

            if not JanelaPeloRelogio() and not getgenv().Presente1HUnico then
                if estadoEvento ~= "ocioso" then
                    SairEvento("Status: Fora do horario - farm")
                end
                return
            end

            if estadoEvento == "ocioso" then
                EntrarEvento()
            end

            local centro = PontoDoEvento()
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

            local texto = InfoContador()
            local restante = SegundosDoTexto(texto)

            if estadoEvento == "ir" then
                local dist = (hrp.Position - centro).Magnitude
                if dist <= DIST_CHEGADA_NATAL then
                    estadoEvento = "espera"
                    horaEstado = tick()
                else
                    statusLbl.Text = "Status: Voando 215 pro presente 1h (" .. math.floor(dist) .. "m)"
                    VoarComTween(centro + Vector3.new(0, 3, 0), centro)
                    return
                end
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
                statusLbl.Text = "Status: Esperando o presente 1h (" .. (texto or "aguardando") .. ")"
                local giftsPerto = GiftsNaArea(centro, hrp)
                if (restante and restante <= 3) or #giftsPerto > 0 then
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
                        contagemAntes[g.obj] = #g.obj:GetDescendants()
                    end
                    estadoEvento = "coleta"
                    horaInicioColeta = tick()
                    statusLbl.Text = "Status: " .. #gifts .. " presentes - marcando o meu"
                else
                    statusLbl.Text = "Status: Presente grande caindo, aguardando abrir..."
                    if (tick() - horaEstado) > 60 then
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
                    return
                end

                if (tick() - horaInicioColeta) > TEMPO_MAX_COLETA then
                    estadoEvento = "fim"
                    horaEstado = tick()
                    statusLbl.Text = "Status: Tempo de coleta esgotado"
                    return
                end

                if next(marcadosDestaque) == nil and (tick() - horaInicioColeta) < 1.6 then
                    for obj, antesC in pairs(contagemAntes) do
                        if obj.Parent and #obj:GetDescendants() > antesC then
                            marcadosDestaque[obj] = true
                        end
                    end
                end

                local gifts = GiftsNaArea(centro, hrp)
                if #gifts == 0 then
                    statusLbl.Text = "Status: Sem presente no chao - aguardando"
                    task.wait(0.12)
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

                FireTouch(alvo.part, hrp)

                statusLbl.Text = alvo.brilho and "Status: MEU presente - segurando" or "Status: Presente mais perto - segurando"

                if PegarSegurando(alvo.obj) then
                    estadoEvento = "guarda"
                    horaEstado = tick()
                    tentativasGuardar = 0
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
                    statusLbl.Text = "Status: Guardado! Voltando ao farm"
                elseif tentativasGuardar >= MAX_TENTATIVAS_GUARDAR then
                    FecharDialogo()
                    estadoEvento = "fim"
                    horaEstado = tick()
                    statusLbl.Text = "Status: Nao consegui guardar - na mochila"
                else
                    task.wait(0.4)
                end
                return
            end

            if estadoEvento == "fim" then
                statusLbl.Text = "Status: Concluido - aguardando janela fechar"
                if not JanelaPeloRelogio() and not getgenv().Presente1HUnico then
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
-- BOTÕES DE VIAGEM
-- =========================================================
local function GarantirFarmLigado()
    if getgenv().AutoNatalAtivo then return end
    getgenv().AutoNatalAtivo = true
    Config.AutoNatalAtivo = true
    SessaoID = nil
    ObterSessaoID()
    btn.Text = "DESLIGAR FARM"
    btn.BackgroundColor3 = Color3.fromRGB(35, 165, 85)
end

btnIrNatal.MouseButton1Click:Connect(function()
    GarantirFarmLigado()
    getgenv().ModoViagem = true
    Config.EventoPresente = false
    btnIrNatal.Text = "INDO ATÉ NATAL..."
    btnIrNatal.BackgroundColor3 = Color3.fromRGB(20, 95, 125)

    task.spawn(function()
        local tentativasIlha = 0
        while getgenv().ModoViagem and getgenv().AutoNatalAtivo do
            local ok, err = pcall(function()
                local char = lp.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not hrp or not hum or hum.Health <= 0 then return end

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
                    if tweenAtual then
                        tweenAtual:Cancel()
                        tweenAtual = nil
                    end
                    cframeFlutuarTrava = CFrame.new(hrp.Position)
                    statusLbl.Text = "Status: Chegou no evento de Natal"
                    getgenv().ModoViagem = false
                else
                    statusLbl.Text = "Status: Voando 215 ate o Natal (" .. math.floor(dist) .. "m)"
                    VoarComTween(destino + Vector3.new(0, 3, 0), destino)
                end
            end)
            if not ok then
                DisparaAlertaErro("IrAteNatal", err)
            end
            task.wait(0.12)
        end

        btnIrNatal.Text = "IR ATÉ NATAL (voo 215)"
        btnIrNatal.BackgroundColor3 = Color3.fromRGB(35, 130, 165)
    end)
end)

btnPresente1H.MouseButton1Click:Connect(function()
    if getgenv().Presente1HUnico then
        getgenv().Presente1HUnico = false
        SairEvento("Status: Presente 1h cancelado")
        btnPresente1H.Text = "PEGAR PRESENTE 1H AGORA"
        return
    end

    GarantirFarmLigado()
    getgenv().ModoViagem = false
    getgenv().Presente1HUnico = true
    btnPresente1H.Text = "PEGANDO 1H... (clique p/ parar)"
    EntrarEvento()

    task.spawn(function()
        local limite = tick() + 1800
        while getgenv().Presente1HUnico and tick() < limite do
            task.wait(0.5)
            if estadoEvento == "fim" then
                task.wait(3)
                break
            end
            if not getgenv().AutoNatalAtivo then break end
        end
        getgenv().Presente1HUnico = false
        SairEvento("Status: Presente 1h finalizado")
        btnPresente1H.Text = "PEGAR PRESENTE 1H AGORA"
    end)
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

            if getgenv().ModoEvento or getgenv().ModoViagem then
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
                    statusLbl.Text = "Status: Batendo em " .. #listaNPCs .. " NPCs"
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

    if getgenv().AutoNatalAtivo then
        ultimoErroCompleto = ""
        npcsDaMinhaCaixa = {}
        indiceRotacaoHit = 1
        SessaoID = nil
        ObterSessaoID()
        horaUltimaRotacaoSkill = 0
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
        getgenv().ModoViagem = false
        getgenv().Presente1HUnico = false
        SairEvento("Status: Parado")
        btnPresente1H.Text = "PEGAR PRESENTE 1H AGORA"
        btnIrNatal.Text = "IR ATÉ NATAL (voo 215)"
        btn.Text = "LIGAR FARM"
        btn.BackgroundColor3 = Color3.fromRGB(185, 45, 55)
        statusLbl.Text = "Status: Parado (config salva)"
        for obj, bb in pairs(espMap) do
            if bb then bb:Destroy() end
        end
        espMap = {}
    end
end)

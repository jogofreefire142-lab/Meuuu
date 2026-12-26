-- Auto Natal 2026 Ultimate (contador PRESENTS IN + gacha de candy + armazenamento melhor)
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
    GuardarFrutas = true,
    AutoGacha = true,
    GachaCandy = true,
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
local CUSTO_CANDY = 250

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
local frutasFalhas = {}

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
-- MINI MOUSE
-- =========================================================
local guiMouse = Instance.new("ScreenGui")
guiMouse.Name = "AutoNatalMiniMouse"
guiMouse.ResetOnSpawn = false
guiMouse.IgnoreGuiInset = true
guiMouse.DisplayOrder = 5000
guiMouse.Parent = gethui and gethui() or lp:WaitForChild("PlayerGui")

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
sAnel.Thickness = 1.5
sAnel.Transparency = 0.4
sAnel.Parent = anelMouse

local function MoverMiniMouse(x, y)
    miniMouse.Visible = true
    local tween = TweenService:Create(miniMouse, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position = UDim2.new(0, math.floor(x) - 8, 0, math.floor(y) - 8)
    })
    tween:Play()
end

local function PulsarMiniMouse()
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
frame.Size = UDim2.new(0, 240, 0, 285)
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
titulo.Text = "NATAL + PRESENTS IN"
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
    frame.Size = minimizado and UDim2.new(0, 240, 0, 25) or UDim2.new(0, 240, 0, 285)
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

local btnGuardar = Instance.new("TextButton")
btnGuardar.Size = UDim2.new(0.90, 0, 0, 22)
btnGuardar.Position = UDim2.new(0.05, 0, 0, 145)
btnGuardar.BackgroundColor3 = Config.GuardarFrutas and Color3.fromRGB(150, 105, 30) or Color3.fromRGB(45, 48, 58)
btnGuardar.TextColor3 = Color3.fromRGB(255, 255, 255)
btnGuardar.Font = Enum.Font.GothamBold
btnGuardar.TextSize = 9
btnGuardar.Text = Config.GuardarFrutas and "Guardar fruta nova: ON" or "Guardar fruta nova: OFF"
btnGuardar.Parent = frame

local cGd = Instance.new("UICorner")
cGd.CornerRadius = UDim.new(0, 6)
cGd.Parent = btnGuardar

local btnGacha = Instance.new("TextButton")
btnGacha.Size = UDim2.new(0.90, 0, 0, 22)
btnGacha.Position = UDim2.new(0.05, 0, 0, 172)
btnGacha.BackgroundColor3 = Config.AutoGacha and Color3.fromRGB(170, 60, 150) or Color3.fromRGB(45, 48, 58)
btnGacha.TextColor3 = Color3.fromRGB(255, 255, 255)
btnGacha.Font = Enum.Font.GothamBold
btnGacha.TextSize = 9
btnGacha.Text = Config.AutoGacha and "Gacha: ON" or "Gacha: OFF"
btnGacha.Parent = frame

local cGc = Instance.new("UICorner")
cGc.CornerRadius = UDim.new(0, 6)
cGc.Parent = btnGacha

local btnModoGacha = Instance.new("TextButton")
btnModoGacha.Size = UDim2.new(0.90, 0, 0, 20)
btnModoGacha.Position = UDim2.new(0.05, 0, 0, 196)
btnModoGacha.BackgroundColor3 = Config.GachaCandy and Color3.fromRGB(210, 110, 40) or Color3.fromRGB(70, 60, 45)
btnModoGacha.TextColor3 = Color3.fromRGB(255, 255, 255)
btnModoGacha.Font = Enum.Font.GothamBold
btnModoGacha.TextSize = 8
btnModoGacha.Text = Config.GachaCandy and "Modo: FESTIVE (candy 250)" or "Modo: FRUTA (Beli)"
btnModoGacha.Parent = frame

local cMg = Instance.new("UICorner")
cMg.CornerRadius = UDim.new(0, 6)
cMg.Parent = btnModoGacha

local btnEvento = Instance.new("TextButton")
btnEvento.Size = UDim2.new(0.90, 0, 0, 22)
btnEvento.Position = UDim2.new(0.05, 0, 0, 220)
btnEvento.BackgroundColor3 = Config.EventoPresente and Color3.fromRGB(190, 45, 60) or Color3.fromRGB(45, 48, 58)
btnEvento.TextColor3 = Color3.fromRGB(255, 255, 255)
btnEvento.Font = Enum.Font.GothamBold
btnEvento.TextSize = 9
btnEvento.Text = Config.EventoPresente and "Evento de presente: ON" or "Evento de presente: OFF"
btnEvento.Parent = frame

local cEv = Instance.new("UICorner")
cEv.CornerRadius = UDim.new(0, 6)
cEv.Parent = btnEvento

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(0.92, 0, 0, 18)
statusLbl.Position = UDim2.new(0.04, 0, 0, 246)
statusLbl.BackgroundTransparency = 1
statusLbl.TextColor3 = Color3.fromRGB(130, 235, 255)
statusLbl.Font = Enum.Font.GothamSemibold
statusLbl.TextSize = 10
statusLbl.Text = Config.AutoNatalAtivo and "Status: Auto-Resume Ativo!" or "Status: Parado (Save Delta ON)"
statusLbl.Parent = frame

local diagLbl = Instance.new("TextLabel")
diagLbl.Size = UDim2.new(0.92, 0, 0, 16)
diagLbl.Position = UDim2.new(0.04, 0, 0, 264)
diagLbl.BackgroundTransparency = 1
diagLbl.TextColor3 = Color3.fromRGB(255, 190, 110)
diagLbl.Font = Enum.Font.Gotham
diagLbl.TextSize = 9
diagLbl.Text = "Arma: -- | Alvos: --"
diagLbl.Parent = frame

local contLbl = Instance.new("TextLabel")
contLbl.Size = UDim2.new(0.92, 0, 0, 16)
contLbl.Position = UDim2.new(0.04, 0, 0, 280)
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

btnGuardar.MouseButton1Click:Connect(function()
    Config.GuardarFrutas = not Config.GuardarFrutas
    btnGuardar.BackgroundColor3 = Config.GuardarFrutas and Color3.fromRGB(150, 105, 30) or Color3.fromRGB(45, 48, 58)
    btnGuardar.Text = Config.GuardarFrutas and "Guardar fruta nova: ON" or "Guardar fruta nova: OFF"
    SalvarConfiguracaoDelta()
end)

btnGacha.MouseButton1Click:Connect(function()
    Config.AutoGacha = not Config.AutoGacha
    btnGacha.BackgroundColor3 = Config.AutoGacha and Color3.fromRGB(170, 60, 150) or Color3.fromRGB(45, 48, 58)
    btnGacha.Text = Config.AutoGacha and "Gacha: ON" or "Gacha: OFF"
    SalvarConfiguracaoDelta()
end)

btnModoGacha.MouseButton1Click:Connect(function()
    Config.GachaCandy = not Config.GachaCandy
    btnModoGacha.BackgroundColor3 = Config.GachaCandy and Color3.fromRGB(210, 110, 40) or Color3.fromRGB(70, 60, 45)
    btnModoGacha.Text = Config.GachaCandy and "Modo: FESTIVE (candy 250)" or "Modo: FRUTA (Beli)"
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
cCop.CornerRadius = UDim.new(0, 6)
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
        btnCopiarErro.Text = "COPIAR ERRO"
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
-- FRUTAS
-- =========================================================
local function NomeFruta(tool)
    if not tool then return nil end
    local n = tool:GetAttribute("OriginalName") or tool.Name
    if type(n) == "string" and n:find("Fruit") then
        return n
    end
    return nil
end

local function ChaveFruta(nome)
    return (string.gsub(tostring(nome), "%s*Fruit$", ""))
end

local function FrutasNaMochila()
    local lista = {}
    local bp = lp:FindFirstChild("Backpack")
    if bp then
        for _, item in ipairs(bp:GetChildren()) do
            if item:IsA("Tool") then
                local n = NomeFruta(item)
                if n then lista[n] = item end
            end
        end
    end
    return lista
end

local function ContarCandy()
    local n = 0
    pcall(function()
        if getInventory then
            local inv = getInventory()
            if type(inv) == "table" then
                n = tonumber(inv["Christmas Candy"]) or 0
            end
        end
    end)
    if n == 0 then
        pcall(function()
            local commF = CommF()
            if commF then
                local inv = commF:InvokeServer("getInventory")
                if type(inv) == "table" then
                    n = tonumber(inv["Christmas Candy"]) or 0
                end
            end
        end)
    end
    return n
end

local function FrutasGuardadas()
    local set = {}
    pcall(function()
        if getInventoryFruits then
            for nome, qtd in pairs(getInventoryFruits() or {}) do
                if (tonumber(qtd) or 0) > 0 then set[ChaveFruta(nome)] = true end
            end
        end
    end)
    if next(set) == nil then
        pcall(function()
            if getInventory then
                for nome, qtd in pairs(getInventory() or {}) do
                    if type(nome) == "string" and nome:find("Fruit") and (tonumber(qtd) or 0) > 0 then
                        set[ChaveFruta(nome)] = true
                    end
                end
            end
        end)
    end
    return set
end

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
        task.wait(0.15)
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
    local fim = tick() + (timeout or 4)
    while tick() < fim do
        local txt = TextoOpcao(n)
        if txt and string.find(txt, esperado) then
            task.wait(0.5)
            for _, dy in ipairs({0, -20, -35}) do
                local btnOp = BotaoOpcao(n)
                if btnOp then
                    local p = btnOp.AbsolutePosition
                    ClicarEm(p.X + btnOp.AbsoluteSize.X / 2, p.Y + btnOp.AbsoluteSize.Y / 2 + dy)
                    task.wait(0.35)
                    local agora = TextoOpcao(n)
                    if agora ~= txt then return true end
                end
            end
            return false
        end
        task.wait(0.15)
    end
    return false
end

local function FecharDialogos()
    pcall(function()
        local pg = lp:FindFirstChild("PlayerGui")
        local dlg = pg and pg:FindFirstChild("DialogueGui")
        if dlg then
            local idx = OpcaoComTexto("Nevermind", 0.4)
            if idx then
                local op = BotaoOpcao(idx)
                if op then
                    local p = op.AbsolutePosition
                    ClicarEm(p.X + op.AbsoluteSize.X / 2, p.Y + op.AbsoluteSize.Y / 2)
                    task.wait(0.4)
                end
            end
        end
        for _, nomeJanela in ipairs({ "SpinnerWindow", "ZiolesGacha_Window", "FestiveGacha_Window" }) do
            local win = pg and pg:FindFirstChild(nomeJanela)
            if win then
                local alvo = win:FindFirstChild("CloseButton", true) or win:FindFirstChild("Close", true)
                if alvo and alvo:IsA("GuiObject") then
                    local p = alvo.AbsolutePosition
                    ClicarEm(p.X + 15, p.Y + 15)
                    task.wait(0.4)
                end
            end
        end
    end)
end

local function GuardarUmaFruta(nome)
    local chave = ChaveFruta(nome)

    for tentativa = 1, 2 do
        pcall(function()
            local commF = CommF()
            if commF then
                commF:InvokeServer("StoreFruit", nome)
            end
        end)
        task.wait(1.1)
        if not FrutasNaMochila()[nome] then
            frutasFalhas[chave] = nil
            return true
        end

        local char = lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum then return false end

        local teclas = {
            Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five,
            Enum.KeyCode.Six, Enum.KeyCode.Seven, Enum.KeyCode.Eight, Enum.KeyCode.Nine
        }

        for _, tecla in ipairs(teclas) do
            pcall(function()
                VirtualInputManager:SendKeyEvent(true, tecla, false, game)
                task.wait(0.06)
                VirtualInputManager:SendKeyEvent(false, tecla, false, game)
            end)
            task.wait(0.13)
            local equipada = char:FindFirstChildOfClass("Tool")
            if equipada and NomeFruta(equipada) == nome then
                local cam = Workspace.CurrentCamera
                local vp = cam and cam.ViewportSize
                ClicarEm((vp and vp.X / 2) or 400, (vp and vp.Y / 2) or 300)
                local idx = OpcaoComTexto("Store", 3)
                if idx and ClicarOpcao(idx, "Store", 2) then
                    task.wait(0.8)
                    if not FrutasNaMochila()[nome] then
                        frutasFalhas[chave] = nil
                        return true
                    end
                end
                break
            end
        end
    end

    frutasFalhas[chave] = (frutasFalhas[chave] or 0) + 1
    return false
end

task.spawn(function()
    while true do
        task.wait(8)
        if Config.GuardarFrutas and getgenv().AutoNatalAtivo and not getgenv().GirandoGacha then
            local ok, err = pcall(function()
                local guardadas = FrutasGuardadas()
                for nome in pairs(FrutasNaMochila()) do
                    local chave = ChaveFruta(nome)
                    if not guardadas[chave] and (frutasFalhas[chave] or 0) < 3 then
                        statusLbl.Text = "Status: Guardando " .. nome
                        GuardarUmaFruta(nome)
                        task.wait(0.6)
                    end
                end
            end)
            if not ok then
                DisparaAlertaErro("GuardarFruta", err)
            end
        end
    end
end)

-- =========================================================
-- GACHA (Festive / candy ou Random Fruit)
-- =========================================================
local function ObterNpcGacha()
    local npcs = Workspace:FindFirstChild("NPCs")
    if not npcs then return nil end
    for _, o in ipairs(npcs:GetChildren()) do
        if o.Name == "Blox Fruit Gacha" then return o end
    end
    for _, o in ipairs(npcs:GetChildren()) do
        if string.find(string.lower(o.Name), "gacha") then return o end
    end
    return nil
end

local function GirarGacha()
    if getgenv().GirandoGacha then return end

    local npc = ObterNpcGacha()
    if not npc then return end

    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local base = npc:FindFirstChild("HumanoidRootPart") or npc:FindFirstChild("Head") or npc.PrimaryPart
    if not base then return end

    getgenv().GirandoGacha = true

    task.spawn(function()
        local ok, err = pcall(function()
            FecharDialogos()

            if tweenAtual then
                tweenAtual:Cancel()
                tweenAtual = nil
            end

            local direcao = (hrp.Position - base.Position).Unit
            local parada = CFrame.lookAt(base.Position + direcao * 9, base.Position)
            cframeFlutuarTrava = parada
            hrp.CFrame = parada
            task.wait(0.6)

            local cam = Workspace.CurrentCamera
            for _ = 1, 3 do
                local sp = cam:WorldToViewportPoint(base.Position)
                if sp then
                    ClicarEm(sp.X, sp.Y)
                end
                task.wait(1.1)
                if TextoOpcao(1) then break end
            end

            local candyAntes = ContarCandy()
            local antes = FrutasNaMochila()

            local usarCandy = Config.GachaCandy and candyAntes >= CUSTO_CANDY
            local idx = nil

            if usarCandy then
                idx = OpcaoComTexto("Festive", 4)
            end
            if not idx then
                idx = OpcaoComTexto("RandomFruit", 3)
                usarCandy = false
            end

            if not idx then
                FecharDialogos()
                return
            end

            statusLbl.Text = usarCandy and "Status: Girando gacha de candy..." or "Status: Girando gacha (Beli)..."

            if not ClicarOpcao(idx, TextoOpcao(idx) or "", 3) then
                FecharDialogos()
                return
            end

            task.wait(0.8)

            local pg = lp:FindFirstChild("PlayerGui")
            local fimJanela = tick() + 5
            local win = nil
            while tick() < fimJanela do
                win = pg and (pg:FindFirstChild("FestiveGacha_Window") or pg:FindFirstChild("ZiolesGacha_Window"))
                if win then break end
                task.wait(0.15)
            end

            if not win then
                FecharDialogos()
                return
            end

            -- botão de compra: candy (250) quando no modo festive
            local botaoCompra = nil
            for _, obj in ipairs(win:GetDescendants()) do
                if obj:IsA("GuiButton") and obj.Visible then
                    local t = string.lower(obj.Text or "")
                    if (usarCandy and (t:find("candy") or t:find("250"))) or t:find("purchase") then
                        botaoCompra = obj
                        break
                    end
                end
            end
            if not botaoCompra then
                botaoCompra = win:FindFirstChild("PurchaseButton", true)
            end

            if botaoCompra and botaoCompra:IsA("GuiObject") then
                local p = botaoCompra.AbsolutePosition
                ClicarEm(p.X + botaoCompra.AbsoluteSize.X / 2, p.Y + botaoCompra.AbsoluteSize.Y / 2)
            end

            -- prova: candy caiu ou fruta nova
            local nova = nil
            local fimEspera = tick() + 8
            while tick() < fimEspera do
                for nome in pairs(FrutasNaMochila()) do
                    if not antes[nome] then
                        nova = nome
                        break
                    end
                end
                if nova then break end
                if usarCandy and ContarCandy() < candyAntes then break end
                task.wait(0.25)
            end

            FecharDialogos()

            if nova then
                statusLbl.Text = "Status: Gacha deu " .. nova
                local guardadas = FrutasGuardadas()
                if Config.GuardarFrutas and not guardadas[ChaveFruta(nova)] then
                    GuardarUmaFruta(nova)
                end
            elseif usarCandy then
                statusLbl.Text = "Status: Gacha girou (candy)"
            end
        end)

        getgenv().GirandoGacha = false
        if not ok then
            DisparaAlertaErro("Gacha", err)
        end
    end)
end

task.spawn(function()
    while true do
        task.wait(50)
        if Config.AutoGacha and getgenv().AutoNatalAtivo and not getgenv().GirandoGacha and not getgenv().ModoEvento then
            pcall(GirarGacha)
        end
    end
end)

-- =========================================================
-- EVENTO DE PRESENTE
-- =========================================================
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

-- lê o placar "PRESENTS IN"
local function TextoContador()
    local achado = nil
    local function procurar(pai, nivel)
        if achado or nivel > 4 or not pai then return end
        for _, o in ipairs(pai:GetChildren()) do
            if o:IsA("BillboardGui") or o:IsA("SurfaceGui") or o:IsA("ScreenGui") then
                for _, d in ipairs(o:GetDescendants()) do
                    if d:IsA("TextLabel") and string.find(string.upper(d.Text), "PRESENT") then
                        achado = d.Text
                        return
                    end
                end
            end
            procurar(o, nivel + 1)
            if achado then return end
        end
    end
    procurar(Workspace, 1)
    return achado
end

local function SegundosDoTexto(txt)
    if not txt then return nil end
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

local function SegundosRestantes()
    local txt = TextoContador()
    local seg = SegundosDoTexto(txt)
    return seg, txt
end

local function PresentesDoEvento(centro)
    local achados = {}
    local function procurar(pai, nivel)
        if nivel > 4 or not pai then return end
        for _, o in ipairs(pai:GetChildren()) do
            local n = string.lower(o.Name)
            if (n:find("present") or n:find("gift") or n:find("holiday")) and o.Name ~= "ChristmasGiftBox" then
                local base
                if o:IsA("BasePart") then
                    base = o
                elseif o:IsA("Model") then
                    base = o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart")
                end
                if base and (not centro or (base.Position - centro).Magnitude <= RAIO_EVENTO) then
                    table.insert(achados, base)
                end
            end
            if o:IsA("Model") or o:IsA("Folder") or o:IsA("BasePart") then
                procurar(o, nivel + 1)
            end
        end
    end
    procurar(Workspace, 1)
    return achados
end

local function JanelaPeloRelogio()
    local t = os.date("*t")
    return t.min >= MINUTO_EVENTO or t.min <= MINUTO_EVENTO_FIM
end

task.spawn(function()
    while true do
        task.wait(1)

        if not (Config.EventoPresente and getgenv().AutoNatalAtivo) then
            getgenv().ModoEvento = false
            task.wait(2)
            continue
        end

        local ok, err = pcall(function()
            local char = lp.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if not hrp or not hum or hum.Health <= 0 then return end

            -- 1) contador do jogo
            local restante, texto = SegundosRestantes()

            -- 2) sem contador, cai no relógio
            if restante == nil then
                if not JanelaPeloRelogio() then
                    if getgenv().ModoEvento then
                        getgenv().ModoEvento = false
                        statusLbl.Text = "Status: Fora da janela - farm"
                    end
                    return
                end
                restante = 0
            end

            local dentroDaJanela = restante <= ANTECEDENCIA_EVENTO or (texto ~= nil and restante <= 5)
            if not dentroDaJanela then
                if getgenv().ModoEvento then
                    getgenv().ModoEvento = false
                    statusLbl.Text = "Status: Faltam " .. math.floor(restante / 60) .. "min pro presente"
                end
                return
            end

            if not getgenv().ModoEvento then
                getgenv().ModoEvento = true
                if tweenAtual then
                    tweenAtual:Cancel()
                    tweenAtual = nil
                end
            end

            local ilha = AcharIlhaNatal()
            local centro = CentroDaIlha(ilha)

            if not centro then
                pcall(function()
                    local commF = CommF()
                    if commF then
                        commF:InvokeServer("NorthPole")
                    end
                end)
                task.wait(2.5)
                ilha = AcharIlhaNatal()
                centro = CentroDaIlha(ilha)
            end

            if not centro then
                statusLbl.Text = "Status: Procurando ilha do Papai Noel..."
                return
            end

            local parado = CFrame.new(centro + Vector3.new(0, 12, 0))
            cframeFlutuarTrava = parado
            hrp.CFrame = parado
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero

            local presentes = PresentesDoEvento(centro)
            if #presentes > 0 then
                -- mais próximo primeiro
                local melhor, menor = nil, math.huge
                for _, p in ipairs(presentes) do
                    local d = (hrp.Position - p.Position).Magnitude
                    if d < menor then
                        menor = d
                        melhor = p
                    end
                end
                if melhor then
                    statusLbl.Text = "Status: Pegando presente (" .. #presentes .. " na area)"
                    local alvo = CFrame.new(melhor.Position + Vector3.new(0, 2, 0))
                    cframeFlutuarTrava = alvo
                    hrp.CFrame = alvo
                    if firetouchinterest then
                        pcall(function()
                            firetouchinterest(hrp, melhor, 0)
                            firetouchinterest(hrp, melhor, 1)
                        end)
                    end
                    if fireproximityprompt then
                        for _, pp in ipairs(melhor:GetDescendants()) do
                            if pp:IsA("ProximityPrompt") then fireproximityprompt(pp) end
                        end
                    end
                    task.wait(0.15)
                end
            else
                statusLbl.Text = "Status: No centro esperando (" .. (texto or "?") .. ")"
                task.wait(0.4)
            end
        end)
        if not ok then
            DisparaAlertaErro("EventoPresente", err)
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
-- PRESENTES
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
        if getgenv().AutoNatalAtivo and Config.SkillsInteligentes and not getgenv().GirandoGacha and not getgenv().ModoEvento then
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
        if getgenv().AutoNatalAtivo and not getgenv().GirandoGacha and not getgenv().ModoEvento then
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

            if getgenv().ModoEvento or getgenv().GirandoGacha then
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

                Config.PresentesNoServerAtual = Config.PresentesNoServerAtual + 1
                Config.TotalPresentesGeral = Config.TotalPresentesGeral + 1
                atualizarContadorUI()
                SalvarConfiguracaoDelta()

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
        frutasFalhas = {}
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
        miniMouse.Visible = false
        getgenv().ModoEvento = false
        btn.Text = "LIGAR FARM"
        btn.BackgroundColor3 = Color3.fromRGB(185, 45, 55)
        statusLbl.Text = "Status: Parado (Salvo no Delta)"
        for obj, bb in pairs(espMap) do
            if bb then bb:Destroy() end
        end
        espMap = {}
    end
end)

-- Auto Natal 2026 Ultimate (farm meias <-> entregas de chaminé)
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
    AutoCaixas = false,
    AutoChamine = false,
    CicloAuto = true,
    MetaMeias = 10,
    MeiasManual = 0,
    ReservaMeias = 0,
    UsarMeiasParaTroca = true,
    EsperaSemMeias = 480,
    TempoMaxCasa = 50,
    ChamineMaxDist = 170,
    ChamineMinDist = 6,
    CaixasQuebradas = 0,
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
getgenv().ModoChamine = false

-- Configurações calibradas
local VELOCIDADE_TWEEN = 215
local ALTURA_EM_CIMA_PRESENTE = 5.5
local ALTURA_EM_CIMA_NPC = 15
local RAIO_SPAWN_CAIXA = 35
local TEMPO_MAX_PRESENTE = 2.2
local LIMITE_ESP_OTIMIZADO = 45
local HITS_POR_FRAME = 3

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

-- controle de ciclo
local meiasBase = 0
local horaInicioFarm = tick()
local cicloEstado = "FARM" -- FARM | CHAMINE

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
-- MOUSE VIRTUAL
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

local function MoverMousePegar(x, y)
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
frame.Size = UDim2.new(0, 240, 0, 258)
frame.Position = UDim2.new(0.04, 0, 0.12, 0)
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

btnMin.MouseButton1Click:Connect(function()
    minimizado = not minimizado
    frame.Size = minimizado and UDim2.new(0, 240, 0, 25) or UDim2.new(0, 240, 0, 258)
    btnMin.Text = minimizado and "+" or "-"
end)

local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0.90, 0, 0, 30)
btn.Position = UDim2.new(0.05, 0, 0, 25)
btn.BackgroundColor3 = Config.AutoNatalAtivo and Color3.fromRGB(35, 165, 85) or Color3.fromRGB(185, 45, 55)
btn.TextColor3 = Color3.fromRGB(255, 255, 255)
btn.Font = Enum.Font.GothamBold
btn.TextSize = 12
btn.Text = Config.AutoNatalAtivo and "DESLIGAR AUTO FARM" or "LIGAR AUTO FARM"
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

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(0.92, 0, 0, 18)
statusLbl.Position = UDim2.new(0.04, 0, 0, 144)
statusLbl.BackgroundTransparency = 1
statusLbl.TextColor3 = Color3.fromRGB(130, 235, 255)
statusLbl.Font = Enum.Font.GothamSemibold
statusLbl.TextSize = 10
statusLbl.Text = Config.AutoNatalAtivo and "Status: Auto-Resume Ativo!" or "Status: Parado (Save Delta ON)"
statusLbl.Parent = frame

local diagLbl = Instance.new("TextLabel")
diagLbl.Size = UDim2.new(0.92, 0, 0, 16)
diagLbl.Position = UDim2.new(0.04, 0, 0, 166)
diagLbl.BackgroundTransparency = 1
diagLbl.TextColor3 = Color3.fromRGB(255, 190, 110)
diagLbl.Font = Enum.Font.Gotham
diagLbl.TextSize = 8
diagLbl.Text = "Arma: -- | Alvos: --"
diagLbl.Parent = frame

local contLbl = Instance.new("TextLabel")
contLbl.Size = UDim2.new(0.92, 0, 0, 16)
contLbl.Position = UDim2.new(0.04, 0, 0, 186)
contLbl.BackgroundTransparency = 1
contLbl.TextColor3 = Color3.fromRGB(190, 195, 210)
contLbl.Font = Enum.Font.Gotham
contLbl.TextSize = 8
contLbl.Text = ""
contLbl.Parent = frame

local btnChamine = Instance.new("TextButton")
btnChamine.Size = UDim2.new(0.90, 0, 0, 22)
btnChamine.Position = UDim2.new(0.05, 0, 0, 206)
btnChamine.BackgroundColor3 = Config.AutoChamine and Color3.fromRGB(150, 60, 190) or Color3.fromRGB(45, 48, 58)
btnChamine.TextColor3 = Color3.fromRGB(255, 255, 255)
btnChamine.Font = Enum.Font.GothamBold
btnChamine.TextSize = 9
btnChamine.Text = Config.AutoChamine and "FARMAR CHAMINES: ON" or "FARMAR CHAMINES: OFF"
btnChamine.Parent = frame

local cChm = Instance.new("UICorner")
cChm.CornerRadius = UDim.new(0, 6)
cChm.Parent = btnChamine

local btnTroca = Instance.new("TextButton")
btnTroca.Size = UDim2.new(0.90, 0, 0, 20)
btnTroca.Position = UDim2.new(0.05, 0, 0, 231)
btnTroca.BackgroundColor3 = Config.CicloAuto and Color3.fromRGB(200, 140, 30) or Color3.fromRGB(45, 48, 58)
btnTroca.TextColor3 = Color3.fromRGB(255, 255, 255)
btnTroca.Font = Enum.Font.GothamBold
btnTroca.TextSize = 9
btnTroca.Text = Config.CicloAuto and "CICLO AUTO: ON" or "CICLO AUTO: OFF"
btnTroca.Parent = frame

local cTr = Instance.new("UICorner")
cTr.CornerRadius = UDim.new(0, 6)
cTr.Parent = btnTroca

local entregasFeitas = 0

local function atualizarContadorUI()
    contLbl.Text = "Caixas: " .. Config.CaixasQuebradas .. " | NPCs: " .. Config.TotalNPCsGeral .. " | Entregas: " .. entregasFeitas .. "/8"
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
-- UTILIDADES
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
    if getgenv().ModoChamine then return end
    local lista = ObterApenasNPCsDaMinhaCaixa()
    if #lista > 0 then
        AplicarBringMobEStunReal(lista)
    else
        cframeGrupoTravado = nil
    end
end)

-- =========================================================
-- CAIXAS DO MAPA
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
            diagLbl.Text = "Mapa: " .. #lista .. " Caixas | Alvos: " .. #npcsVivos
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
                lbl.Text = "CAIXA"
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
        if getgenv().AutoNatalAtivo and Config.SkillsInteligentes and not getgenv().ModoChamine then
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
        if getgenv().AutoNatalAtivo and not getgenv().ModoChamine then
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
-- CAIXA MAIS PRÓXIMA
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
-- CONTADOR DE MEIAS
-- =========================================================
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
    meiasCache = 0
    horaMeiasCache = 0
end

-- =========================================================
-- CHAMINÉ
-- =========================================================
local PADROES_CHAMINE = {"chimney", "chamin", "fireplace", "lareira"}
local PADROES_ENTRADA = {"enter", "drop", "down", "descer", "climb", "jump", "slide", "go"}
local PADROES_SAIDA = {"all done", "done here", "tudo pronto", "fireplace", "lareira", "chamin", "climb", "go up", "up", "sair", "voltar", "exit", "leave"}
local PADROES_ANEL = {"ring", "circle", "delivery", "spot", "zone", "anel", "interact", "deliver", "marker"}
local PADROES_ALVO = {"target", "mark", "marked", "glass", "globe", "snowglobe", "x"}
local PADROES_CANHAO = {"cannon", "canhao", "canhão"}
local PADROES_TROCA = {"stocking", "meia", "trade", "trocar", "exchange"}
local PADROES_DIALOGO = {"special delivery", "entrega especial", "one present", "um presente", "present", "presente", "deliver", "entregar", "give", "dar", "take", "pegar", "yes", "sim", "ok", "sure", "here", "aqui"}
local PADROES_CONCLUIDO = {"all done", "done here", "tudo pronto", "delivered", "entregue", "complete", "conclu", "return to", "go back", "volte"}

local CASA_MATAR = {"bandit", "snowman", "boneco", "tyrant", "tirano", "goon", "elfo", "elf"}
local CASA_CANHAO = {"cannon", "canhao", "boat", "barco", "globe", "globo"}
local CASA_DESVIAR = {"stone", "chain", "corrente", "mygame", "hazard", "red"}
local CASA_ENTREGAR = {"inspector", "fiscal", "dealer", "zer0", "zero", "spinner", "jingle", "stall", "banca"}

local PASTAS_EVENTO = {"natal", "christmas", "event", "evento", "xmas", "chamine", "chimney", "gift"}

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
local chamineEntradaY = nil
local chamineTrocas = 0
local chamineTipoCasa = nil
local chamineRegistro = {}
local chamineCiclo = {}
local chamineListaChamines = nil
local chamineHoraLista = 0
local chamineSantaCache = nil
local chamineHoraSanta = 0
local chamineOrigem = nil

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

local function EhChamineEspecial(obj, part)
    for _, d in ipairs(obj:GetDescendants()) do
        if d:IsA("ProximityPrompt") or d:IsA("ClickDetector") then
            return true
        end
    end
    local p = obj.Parent
    local nivel = 0
    while p and p ~= Workspace and nivel < 6 do
        local n = string.lower(p.Name)
        for _, k in ipairs(PASTAS_EVENTO) do
            if string.find(n, k, 1, true) then return true end
        end
        p = p.Parent
        nivel = nivel + 1
    end
    return false
end

local function ColetarChamines()
    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return {} end

    local origem = chamineOrigem or hrp.Position
    local lista = {}
    local vistos = {}

    local function adicionar(obj, part, prompt)
        if not obj or not part or vistos[obj] then return end
        vistos[obj] = true
        if not EhChamineEspecial(obj, part) then return end

        local d = (part.Position - origem).Magnitude
        if d < (Config.ChamineMinDist or 6) or d > (Config.ChamineMaxDist or 170) then return end

        local reg = chamineRegistro[obj]
        if not reg then
            reg = {part = part, ultima = 0, falhas = 0}
            chamineRegistro[obj] = reg
        end
        reg.part = part

        if reg.falhas >= 3 and (tick() - reg.ultima) < 25 then return end

        table.insert(lista, {obj = obj, part = part, prompt = prompt, dist = d, reg = reg})
    end

    local function procurar(pai, nivel)
        if nivel > 7 or not pai then return end
        for _, o in ipairs(pai:GetChildren()) do
            if o:IsA("BasePart") or o:IsA("Model") then
                local n = string.lower(o.Name)
                if string.find(n, "chim", 1, true) or string.find(n, "chamin", 1, true) or string.find(n, "fireplace", 1, true) then
                    local base = BaseDe(o)
                    local prompt = nil
                    for _, d in ipairs(o:GetDescendants()) do
                        if d:IsA("ProximityPrompt") then
                            prompt = d
                            break
                        end
                    end
                    if base then adicionar(o, base, prompt) end
                end
            end
            if o:IsA("Model") or o:IsA("Folder") then procurar(o, nivel + 1) end
        end
    end
    procurar(Workspace, 1)

    local function procurarPrompt(pai, nivel)
        if nivel > 7 or not pai then return end
        for _, o in ipairs(pai:GetChildren()) do
            if o:IsA("ProximityPrompt") and o.Enabled then
                local txt = (o.ActionText or "") .. " " .. (o.ObjectText or "")
                if ContemPadrao(txt, PADROES_CHAMINE) or ContemPadrao(txt, PADROES_ENTRADA) then
                    local base = BaseDe(o)
                    if base then adicionar(base, base, o) end
                end
            end
            if o:IsA("Model") or o:IsA("Folder") then procurarPrompt(o, nivel + 1) end
        end
    end
    procurarPrompt(Workspace, 1)

    -- limpa registro morto
    for obj in pairs(chamineRegistro) do
        if not obj.Parent then chamineRegistro[obj] = nil end
    end

    table.sort(lista, function(a, b) return a.dist < b.dist end)
    chamineListaChamines = lista
    chamineHoraLista = tick()
    return lista
end

local function AcharSanta()
    if chamineSantaCache and chamineSantaCache.Parent and (tick() - chamineHoraSanta) < 20 then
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
            if #t > 1200 then break end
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

local function ClassificarCasa(hrp)
    local nomes = {}
    local function procurar(pai, nivel)
        if nivel > 5 or not pai then return end
        for _, o in ipairs(pai:GetChildren()) do
            if (o:IsA("Model") or o:IsA("BasePart")) then
                local base = BaseDe(o)
                if base and (base.Position - hrp.Position).Magnitude <= 130 then
                    table.insert(nomes, string.lower(o.Name))
                end
            end
            if o:IsA("Model") or o:IsA("Folder") then procurar(o, nivel + 1) end
        end
    end
    procurar(Workspace, 1)

    local texto = table.concat(nomes, " ")

    if ContemPadrao(texto, CASA_CANHAO) then return "canhao" end
    if ContemPadrao(texto, CASA_MATAR) then return "matar" end
    if ContemPadrao(texto, CASA_DESVIAR) then return "desviar" end
    if ContemPadrao(texto, CASA_ENTREGAR) then return "entregar" end
    return "entregar"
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

local function AtirarCanhao(hrp)
    local canhao = AcharPartePorPadroes(PADROES_CANHAO, 50, hrp.Position)
    local alvoX = AcharPartePorPadroes(PADROES_ALVO, 150, hrp.Position)

    if canhao then
        local d = (hrp.Position - canhao.Position).Magnitude
        if d > 8 then
            VoarComTween(canhao.Position + Vector3.new(0, 3, 0), canhao.Position)
            return false
        end
        for _, pr in ipairs(PromptsPerto(hrp.Position, 10)) do
            if fireproximityprompt then pcall(function() fireproximityprompt(pr.prompt) end) end
        end
        for _, cd in ipairs(canhao:GetDescendants()) do
            if cd:IsA("ClickDetector") and fireclickdetector then pcall(function() fireclickdetector(cd) end) end
        end
    end

    if alvoX then
        local char = lp.Character
        local tool = char and char:FindFirstChildOfClass("Tool")
        local remote = tool and tool:FindFirstChild("LeftClickRemote")
        if remote then
            pcall(function() remote:FireServer((alvoX.Position - hrp.Position).Unit, 1) end)
        end
        if firetouchinterest then
            pcall(function() firetouchinterest(hrp, alvoX, 0) end)
            pcall(function() firetouchinterest(hrp, alvoX, 1) end)
        end
        for _, cd in ipairs(alvoX:GetDescendants()) do
            if cd:IsA("ClickDetector") and fireclickdetector then pcall(function() fireclickdetector(cd) end) end
        end
    end
    return true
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
                if clicou >= 4 then break end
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
        if nivel > 7 or not pai or total >= 60 then return end
        for _, o in ipairs(pai:GetChildren()) do
            local n = string.lower(o.Name)
            if (string.find(n, "chim", 1, true) or string.find(n, "chamin", 1, true) or string.find(n, "fireplace", 1, true))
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
    chamineCiclo = {}
    chamineListaChamines = nil
    chamineHoraLista = 0
    for obj, reg in pairs(chamineRegistro) do
        if not obj.Parent then
            chamineRegistro[obj] = nil
        else
            reg.falhas = 0
        end
    end
end

local function PegarChamineLivre()
    if not chamineListaChamines or (tick() - chamineHoraLista) > 4 then
        chamineListaChamines = nil
        ColetarChamines()
    end
    for _, c in ipairs(chamineListaChamines) do
        if not chamineCiclo[c.obj] then
            return c
        end
    end
    return nil
end

local function SairChamine(motivo, semCooldown)
    getgenv().ModoChamine = false
    chamineEstado = "ocioso"
    chamineHoraEstado = tick()
    if chamineAlvo and chamineAlvo.part then
        pcall(function() chamineAlvo.part.CanCollide = true end)
    end
    chamineAlvo = nil
    chaminePontoEntrada = nil
    chamineEntradaY = nil
    chamineTipoCasa = nil
    chamineTentativasEntrar = 0
    chamineCooldown = semCooldown and 0 or (tick() + 6)
    if tweenAtual then
        pcall(function() tweenAtual:Cancel() end)
        tweenAtual = nil
    end
    EsconderMouses()
    if motivo then statusLbl.Text = motivo end
end

local function LigarChamines(v)
    Config.AutoChamine = v
    btnChamine.Text = v and "FARMAR CHAMINES: ON" or "FARMAR CHAMINES: OFF"
    btnChamine.BackgroundColor3 = v and Color3.fromRGB(150, 60, 190) or Color3.fromRGB(45, 48, 58)
    SalvarConfiguracaoDelta()
end

local function LigarCaixas(v)
    Config.AutoCaixas = v
    SalvarConfiguracaoDelta()
end

-- fim de rodada: volta pro farm de meias
local function FinalizarRodadaChamine(motivo)
    SairChamine(motivo or "Status: Chaminés concluídas - voltando ao farm", true)
    LigarChamines(false)
    cicloEstado = "FARM"
    meiasBase = ContarMeias()
    horaInicioFarm = tick()
    LigarCaixas(true)
    ResetarChaminesUsadas()
end

local function EntrarModoChamine()
    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    chamineOrigem = hrp and hrp.Position or nil

    getgenv().ModoChamine = true
    chamineHoraEstado = tick()
    chamineHoraInicioCasa = tick()
    chamineHoraUltimaAcao = tick()
    chamineTentativasSanta = 0
    chamineTentativasEntrar = 0
    chamineTrocasFalhas = 0
    chamineTipoCasa = nil
    chamineCiclo = {}
    chamineListaChamines = nil
    chamineEstado = TemSaco() and "procurar" or "santa"
    statusLbl.Text = chamineEstado == "procurar" and "Status: Procurando chaminé" or "Status: Buscando saco no Santa"
end

btnChamine.MouseButton1Click:Connect(function()
    if Config.AutoChamine then
        SairChamine("Status: Chaminés desligadas", true)
        LigarChamines(false)
        if getgenv().AutoNatalAtivo then
            LigarCaixas(true)
            cicloEstado = "FARM"
            meiasBase = ContarMeias()
            horaInicioFarm = tick()
        end
    else
        LigarChamines(true)
        LigarCaixas(false)
        cicloEstado = "CHAMINE"
        chamineCooldown = 0
        ResetarChaminesUsadas()
    end
end)

btnTroca.MouseButton1Click:Connect(function()
    Config.CicloAuto = not Config.CicloAuto
    btnTroca.Text = Config.CicloAuto and "CICLO AUTO: ON" or "CICLO AUTO: OFF"
    btnTroca.BackgroundColor3 = Config.CicloAuto and Color3.fromRGB(200, 140, 30) or Color3.fromRGB(45, 48, 58)
    SalvarConfiguracaoDelta()
end)

-- loop das chaminés
task.spawn(function()
    while true do
        task.wait(0.1)

        if not (Config.AutoChamine and getgenv().AutoNatalAtivo) then
            if chamineEstado ~= "ocioso" then
                SairChamine("Status: Chaminés desligadas", true)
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
                EntrarModoChamine()
                return
            end

            -- 1) SANTA
            if chamineEstado == "santa" then
                local santa = AcharSanta()

                if santa then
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
                        chamineListaChamines = nil
                        statusLbl.Text = "Status: Saco na mochila - indo na chaminé"
                        return
                    end

                    if (tick() - chamineHoraUltimoPrompt) > 1.0 then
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

                    if chamineTentativasSanta > 8 then
                        chamineTentativasSanta = 0
                        chamineHoraEstado = tick()

                        local meias = ContarMeias()
                        local podeTrocar = Config.UsarMeiasParaTroca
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
                                statusLbl.Text = "Status: Trocando meias por entregas"
                                task.wait(1.6)
                                chamineEstado = "procurar"
                                chamineListaChamines = nil
                                return
                            end
                            chamineTrocasFalhas = chamineTrocasFalhas + 1
                            if chamineTrocasFalhas >= 2 then
                                FinalizarRodadaChamine("Status: Sem troca - voltando as meias")
                                return
                            end
                        end

                        chamineEstado = "procurar"
                        chamineListaChamines = nil
                        statusLbl.Text = "Status: Sem saco - indo na chaminé mesmo assim"
                        return
                    end
                    return
                end

                local pad = AcharPorNome("PresentPad")
                if pad and pad:IsA("BasePart") and (hrp.Position - pad.Position).Magnitude > 30 then
                    VoarComTween(pad.Position + Vector3.new(0, 6, 0), pad.Position)
                    statusLbl.Text = "Status: Procurando o Santa..."
                end

                if (tick() - chamineHoraEstado) > 12 then
                    chamineEstado = "procurar"
                    chamineHoraEstado = tick()
                    chamineListaChamines = nil
                    statusLbl.Text = "Status: Santa nao achado - indo direto na chaminé"
                end
                return
            end

            -- 2) ESCOLHER
            if chamineEstado == "procurar" then
                if not chamineOrigem then
                    chamineOrigem = hrp.Position
                end

                local alvo = PegarChamineLivre()
                if not alvo then
                    -- lista acabou -> rodada concluída
                    if (tick() - chamineHoraEstado) > 2.5 then
                        FinalizarRodadaChamine("Status: Todas as chaminés feitas - auto farm ligado")
                    end
                    statusLbl.Text = "Status: Conferindo chaminés restantes..."
                    return
                end

                chamineAlvo = alvo
                chamineCiclo[alvo.obj] = true
                alvo.reg.ultima = tick()
                chamineEstado = "ir"
                chamineHoraEstado = tick()
                chamineTentativasEntrar = 0
                statusLbl.Text = "Status: Chaminé " .. (chamineTrocas + 1) .. " - voando"
                return
            end

            -- 3) VOAR ATÉ O TOPO
            if chamineEstado == "ir" then
                local part = chamineAlvo and chamineAlvo.part
                if not part or not part.Parent then
                    chamineAlvo = nil
                    chamineEstado = "procurar"
                    chamineListaChamines = nil
                    return
                end

                chaminePontoEntrada = part.Position
                local dist = (hrp.Position - part.Position).Magnitude
                if dist > 5 then
                    VoarComTween(part.Position + Vector3.new(0, 6, 0), part.Position)
                    statusLbl.Text = "Status: Voando ate a chaminé (" .. math.floor(dist) .. "m)"
                else
                    if tweenAtual then
                        tweenAtual:Cancel()
                        tweenAtual = nil
                    end
                    cframeFlutuarTrava = CFrame.new(part.Position + Vector3.new(0, 3, 0))
                    hrp.CFrame = cframeFlutuarTrava
                    chamineEntradaY = part.Position.Y
                    chamineEstado = "descer"
                    chamineHoraEstado = tick()
                    chamineTentativasEntrar = 0
                end
                return
            end

            -- 4) DESCER PELO CANO
            if chamineEstado == "descer" then
                local part = chamineAlvo and chamineAlvo.part

                if chamineEntradaY and hrp.Position.Y < (chamineEntradaY - 12) then
                    chamineEstado = "dentro"
                    chamineHoraInicioCasa = tick()
                    chamineHoraUltimaAcao = tick()
                    chamineHoraUltimoPrompt = 0
                    chamineHoraUltimoDesvio = 0
                    chamineTipoCasa = nil
                    statusLbl.Text = "Status: Dentro da casa - executando missão"
                    return
                end

                if part and part.Parent then
                    part.CanCollide = false
                    cframeFlutuarTrava = nil
                    hrp.CFrame = CFrame.new(part.Position - Vector3.new(0, 4, 0))
                    if firetouchinterest then
                        pcall(function() firetouchinterest(hrp, part, 0) end)
                        pcall(function() firetouchinterest(hrp, part, 1) end)
                    end
                    for _, d in ipairs(part.Parent:GetDescendants()) do
                        if d:IsA("ProximityPrompt") and fireproximityprompt then pcall(function() fireproximityprompt(d) end) end
                        if d:IsA("ClickDetector") and fireclickdetector then pcall(function() fireclickdetector(d) end) end
                    end
                    if chamineAlvo.prompt and chamineAlvo.prompt.Parent and fireproximityprompt then
                        pcall(function() fireproximityprompt(chamineAlvo.prompt) end)
                    end
                end

                if (tick() - chamineHoraEstado) > 2.5 then
                    chamineTentativasEntrar = chamineTentativasEntrar + 1
                    chamineHoraEstado = tick()
                    if chamineTentativasEntrar > 4 then
                        if chamineAlvo then chamineAlvo.reg.falhas = chamineAlvo.reg.falhas + 1 end
                        chamineAlvo = nil
                        chamineEstado = "procurar"
                        chamineListaChamines = nil
                        statusLbl.Text = "Status: Chaminé nao abriu - trocando"
                        return
                    end
                end

                statusLbl.Text = "Status: Descendo (" .. (chamineTentativasEntrar + 1) .. "/5)"
                task.wait(0.3)
                return
            end

            -- 5) MISSÃO
            if chamineEstado == "dentro" then
                local baixo = string.lower(TextoNaTela())

                if ContemPadrao(baixo, PADROES_CONCLUIDO) then
                    chamineEstado = "sair"
                    chamineHoraEstado = tick()
                    chamineTrocas = chamineTrocas + 1
                    entregasFeitas = chamineTrocas
                    atualizarContadorUI()
                    statusLbl.Text = "Status: Entrega " .. entregasFeitas .. " concluida - saindo"
                    return
                end

                if not chamineTipoCasa and (tick() - chamineHoraInicioCasa) > 0.6 then
                    chamineTipoCasa = ClassificarCasa(hrp)
                    statusLbl.Text = "Status: Missão: " .. chamineTipoCasa
                end

                if (tick() - chamineHoraInicioCasa) > (Config.TempoMaxCasa or 50) then
                    if chamineAlvo then chamineAlvo.reg.falhas = chamineAlvo.reg.falhas + 1 end
                    chamineEstado = "sair"
                    chamineHoraEstado = tick()
                    statusLbl.Text = "Status: Tempo esgotado - saindo"
                    return
                end

                if ResponderDialogo() then
                    chamineHoraUltimaAcao = tick()
                    statusLbl.Text = "Status: Entregando o presente"
                    task.wait(0.3)
                    return
                end

                local anel = AcharPartePorPadroes(PADROES_ANEL, 50, hrp.Position)
                if anel then
                    local d = (hrp.Position - anel.Position).Magnitude
                    if d > 3 then
                        VoarComTween(anel.Position + Vector3.new(0, 2.5, 0), anel.Position)
                        statusLbl.Text = "Status: Indo ao anel de entrega (" .. math.floor(d) .. "m)"
                        return
                    end
                    cframeFlutuarTrava = CFrame.lookAt(anel.Position + Vector3.new(0, 2.5, 0), anel.Position)
                    hrp.CFrame = cframeFlutuarTrava
                    if firetouchinterest then
                        pcall(function() firetouchinterest(hrp, anel, 0) end)
                        pcall(function() firetouchinterest(hrp, anel, 1) end)
                    end
                end

                if (tick() - chamineHoraUltimoPrompt) > 0.3 then
                    chamineHoraUltimoPrompt = tick()
                    for _, p in ipairs(PromptsPerto(hrp.Position, 20)) do
                        if fireproximityprompt then pcall(function() fireproximityprompt(p.prompt) end) end
                    end
                    chamineHoraUltimaAcao = tick()
                end

                if chamineTipoCasa == "matar" then
                    local mobs = MatarPerto(hrp.Position, 60)
                    if mobs > 0 then
                        chamineHoraUltimaAcao = tick()
                        statusLbl.Text = "Status: Matando " .. mobs
                    end
                elseif chamineTipoCasa == "canhao" then
                    if AtirarCanhao(hrp) then
                        chamineHoraUltimaAcao = tick()
                        statusLbl.Text = "Status: Atirando no alvo"
                    end
                end

                if chamineTipoCasa == "desviar" or chamineTipoCasa == "matar" then
                    if (tick() - chamineHoraUltimoDesvio) > 0.7 then
                        chamineHoraUltimoDesvio = tick()
                        local base = anel and anel.Position or hrp.Position
                        local ang = math.random() * math.pi * 2
                        local destino = base + Vector3.new(math.cos(ang) * 7, 3, math.sin(ang) * 7)
                        cframeFlutuarTrava = nil
                        local t = TweenService:Create(hrp, TweenInfo.new(0.45, Enum.EasingStyle.Linear), {CFrame = CFrame.new(destino)})
                        t:Play()
                        tweenAtual = t
                    end
                end

                local cliques = ClicarBotoesTela()
                if cliques > 0 then
                    chamineHoraUltimaAcao = tick()
                    statusLbl.Text = "Status: Minigame (" .. cliques .. ")"
                end

                if (tick() - chamineHoraUltimaAcao) > 20 then
                    if chamineAlvo then chamineAlvo.reg.falhas = chamineAlvo.reg.falhas + 1 end
                    chamineEstado = "sair"
                    chamineHoraEstado = tick()
                    statusLbl.Text = "Status: Sem progresso - saindo"
                end
                return
            end

            -- 6) SAIR
            if chamineEstado == "sair" then
                local fogo = AcharPartePorPadroes(PADROES_SAIDA, 70, hrp.Position)

                if chamineAlvo and chamineAlvo.part then
                    chamineAlvo.part.CanCollide = true
                end

                if (tick() - chamineHoraEstado) > 7 then
                    if chaminePontoEntrada then
                        tp: -- placeholder (não usado)
                    end
                    if chaminePontoEntrada then
                        cframeFlutuarTrava = CFrame.new(chaminePontoEntrada + Vector3.new(0, 9, 0))
                        hrp.CFrame = cframeFlutuarTrava
                    end
                    chamineAlvo = nil
                    chamineTipoCasa = nil
                    chamineListaChamines = nil
                    if entregasFeitas >= 8 or not TemSaco() then
                        entregasFeitas = 0
                        atualizarContadorUI()
                        chamineEstado = "santa"
                        chamineHoraEstado = tick()
                        chamineTentativasSanta = 0
                        statusLbl.Text = "Status: Voltando ao Santa"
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
                    for _, p in ipairs(PromptsPerto(hrp.Position, 20)) do
                        if fireproximityprompt then pcall(function() fireproximityprompt(p.prompt) end) end
                    end
                    statusLbl.Text = "Status: Subindo pela lareira"
                else
                    if chaminePontoEntrada then
                        VoarComTween(chaminePontoEntrada + Vector3.new(0, 9, 0), chaminePontoEntrada)
                    end
                    statusLbl.Text = "Status: Subindo pelo cano"
                end
                task.wait(0.4)
                return
            end
        end)

        if not ok then
            DisparaAlertaErro("AutoChamine", err)
        end
    end
end)

-- =========================================================
-- CICLO: CHAMINÉ <-> MEIAS
-- =========================================================
task.spawn(function()
    while true do
        task.wait(1)
        AtualizarLabelMeias()

        if not getgenv().AutoNatalAtivo then continue end
        if not Config.CicloAuto then continue end
        if getgenv().ModoChamine then continue end

        if cicloEstado == "FARM" then
            if not Config.AutoCaixas then LigarCaixas(true) end
            local meias = ContarMeias()
            local ganhou = meias - meiasBase

            statusLbl.Text = "Status: Farmando meias " .. ganhou .. "/" .. (Config.MetaMeias or 10)

            if ganhou >= (Config.MetaMeias or 10) or (tick() - horaInicioFarm) >= (Config.EsperaSemMeias or 480) then
                LigarCaixas(false)
                LigarChamines(true)
                cicloEstado = "CHAMINE"
                chamineCooldown = 0
                ResetarChaminesUsadas()
                statusLbl.Text = "Status: Meta de meias atingida - indo nas chaminés"
            end
        else
            -- modo chaminé: o próprio loop finaliza a rodada
            if not Config.AutoChamine and chamineEstado == "ocioso" then
                LigarChamines(true)
                chamineCooldown = 0
            end
        end
    end
end)

-- =========================================================
-- LOOP DAS CAIXAS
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

        if not Config.AutoCaixas then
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
                while (tick() - inicioEspera) < 1.5 and getgenv().AutoNatalAtivo and Config.AutoCaixas do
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

                        Config.CaixasQuebradas = Config.CaixasQuebradas + 1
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
                statusLbl.Text = "Status: Nenhuma caixa fechada!"
                AtualizarLocaisEEsp()
            end
        end)

        if not ok then
            DisparaAlertaErro("LoopCaixas", err)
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
        btn.Text = "DESLIGAR AUTO FARM"
        btn.BackgroundColor3 = Color3.fromRGB(35, 165, 85)
        statusLbl.Text = "Status: Iniciando auto farm..."
        LigarCaixas(true)
        LigarChamines(false)
        cicloEstado = "FARM"
        meiasBase = ContarMeias()
        horaInicioFarm = tick()
        ResetarChaminesUsadas()
        AtualizarLocaisEEsp()
    else
        ResetarEstadoParaNovoVida()
        npcsDaMinhaCaixa = {}
        SairChamine("Status: Parado", true)
        LigarCaixas(false)
        LigarChamines(false)
        btn.Text = "LIGAR AUTO FARM"
        btn.BackgroundColor3 = Color3.fromRGB(185, 45, 55)
        statusLbl.Text = "Status: Parado (Salvo no Delta)"
        for obj, bb in pairs(espMap) do
            if bb then bb:Destroy() end
        end
        espMap = {}
    end
end)

AtualizarLabelMeias()

-- Auto Natal 2026 Ultimate (fast click em todos os NPCs + ESP de fruta + ir até a fruta + V4 oculto + registros)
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
    EspFrutas = true,
    V4Ativo = false,
    PresentesNoServerAtual = 0,
    TotalPresentesGeral = 0,
    TotalNPCsGeral = 0,
    TotalDoces = 0,
    Inventario = {}
}

local Config = {}
for k, v in pairs(ConfigPadrao) do
    if type(v) == "table" then
        Config[k] = {}
    else
        Config[k] = v
    end
end

-- estado das opções + registros totais
local CHAVES_SALVAR = {
    "AutoNatalAtivo", "ArmaNatal", "SkillsInteligentes", "OtimizarJogo", "EspFrutas", "V4Ativo",
    "TotalPresentesGeral", "TotalNPCsGeral", "TotalDoces", "Inventario"
}

local function SalvarConfiguracaoDelta()
    pcall(function()
        if makefolder and isfolder and not isfolder(PASTA_DELTA) then
            makefolder(PASTA_DELTA)
        end
        if writefile then
            local dados = {}
            for _, k in ipairs(CHAVES_SALVAR) do
                dados[k] = Config[k]
            end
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
                for _, k in ipairs(CHAVES_SALVAR) do
                    if dados[k] ~= nil then
                        if type(ConfigPadrao[k]) == "table" then
                            if type(dados[k]) == "table" then
                                Config[k] = dados[k]
                            end
                        else
                            Config[k] = dados[k]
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

Config.TotalDoces = tonumber(Config.TotalDoces) or 0
Config.TotalNPCsGeral = tonumber(Config.TotalNPCsGeral) or 0
Config.TotalPresentesGeral = tonumber(Config.TotalPresentesGeral) or 0
if type(Config.Inventario) ~= "table" then
    Config.Inventario = {}
end
local inventario = Config.Inventario

getgenv().AutoNatalAtivo = Config.AutoNatalAtivo
getgenv().ArmaNatal = Config.ArmaNatal
getgenv().IndoParaFruta = false

-- Configurações calibradas
local VELOCIDADE_TWEEN = 214
local ALTURA_EM_CIMA_PRESENTE = 5.5
local ALTURA_EM_CIMA_NPC = 15
local RAIO_SPAWN_CAIXA = 38
local TEMPO_MAX_PRESENTE = 1.0
local LIMITE_ESP_OTIMIZADO = 45
local HITS_POR_FRAME = 10
local INTERVALO_FRUTAS = 0.12
local TEMPO_COOLDOWN_SKILL = 5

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

local indoParaFruta = nil
local frutasConhecidas = {}
local espFrutasAtivo = Config.EspFrutas
local cooldownSkillGeral = 0

local npcsVivosCache = {}
local npcsSujo = true
local cacheRegAttack = nil
local cacheRegHit = nil
local cacheTool = nil
local cacheClickRemote = nil
local contadorFrame = 0

local statsSujo = false
local ultimaMsg = ""
local horaUltimaMsg = 0

local function CommF()
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    return remotes and remotes:FindFirstChild("CommF_")
end

local function ObterRemotesHit()
    if cacheRegAttack and cacheRegAttack.Parent and cacheRegHit and cacheRegHit.Parent then
        return cacheRegAttack, cacheRegHit
    end
    local modules = ReplicatedStorage:FindFirstChild("Modules")
    local net = modules and modules:FindFirstChild("Net")
    cacheRegAttack = net and net:FindFirstChild("RE/RegisterAttack")
    cacheRegHit = net and net:FindFirstChild("RE/RegisterHit")
    return cacheRegAttack, cacheRegHit
end

-- =========================================================
-- MINI MOUSE (indicador visual de clique)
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
sAnel.Thickness = 1.4
sAnel.Transparency = 0.3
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
-- OTIMIZAÇÃO ATIVA (anti-lag reversível + modo farm leve)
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
            FogStart = Lighting.FogStart,
            Brilho = Lighting.Brightness,
            Difusa = Lighting.EnvironmentDiffuseScale,
            Especular = Lighting.EnvironmentSpecularScale,
            DetalheMalha = settings().Rendering.MeshPartDetailLevel,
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
        pcall(function()
            settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level01
        end)
        Lighting.GlobalShadows = false
        Lighting.FogStart = 0
        Lighting.FogEnd = 9e9
        Lighting.Brightness = 1
        Lighting.EnvironmentDiffuseScale = 0
        Lighting.EnvironmentSpecularScale = 0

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
            pcall(function()
                settings().Rendering.MeshPartDetailLevel = luzGuardada.DetalheMalha
            end)
            Lighting.GlobalShadows = luzGuardada.Sombras
            Lighting.FogStart = luzGuardada.FogStart
            Lighting.FogEnd = luzGuardada.FogEnd
            Lighting.Brightness = luzGuardada.Brilho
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
end

local function IntervaloESP()
    return Config.OtimizarJogo and 0.16 or 0.09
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
frame.Position = UDim2.new(0.04, 0, 0.18, 0)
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
titulo.Size = UDim2.new(0.72, 0, 0, 24)
titulo.Position = UDim2.new(0.05, 0, 0, 0)
titulo.BackgroundTransparency = 1
titulo.Text = "NATAL FAST + ESP FRUTA"
titulo.TextColor3 = Color3.fromRGB(120, 255, 160)
titulo.Font = Enum.Font.GothamBold
titulo.TextSize = 9
titulo.TextXAlignment = Enum.TextXAlignment.Left
titulo.Parent = frame

local btnV4 = Instance.new("TextButton")
btnV4.Size = UDim2.new(0, 26, 0, 20)
btnV4.Position = UDim2.new(1, -54, 0, 2)
btnV4.BackgroundTransparency = 1
btnV4.TextTransparency = 1
btnV4.Text = "V4"
btnV4.Font = Enum.Font.GothamBold
btnV4.TextSize = 10
btnV4.Parent = frame

local function AtualizarBotaoV4()
    btnV4.TextTransparency = Config.V4Ativo and 0 or 1
    btnV4.TextColor3 = Config.V4Ativo and Color3.fromRGB(120, 255, 160) or Color3.fromRGB(255, 255, 255)
end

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
    frame.Size = minimizado and UDim2.new(0, 240, 0, 25) or UDim2.new(0, 240, 0, 258)
    btnMin.Text = minimizado and "+" or "-"
end)

btnV4.MouseButton1Click:Connect(function()
    Config.V4Ativo = not Config.V4Ativo
    AtualizarBotaoV4()
    SalvarConfiguracaoDelta()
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
cMelee.CornerRadius = UDim.new(0, 5)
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
cSword.CornerRadius = UDim.new(0, 5)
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
cSk.CornerRadius = UDim.new(0, 5)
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
cOtim.CornerRadius = UDim.new(0, 5)
cOtim.Parent = btnOtimizar

local btnEspFruta = Instance.new("TextButton")
btnEspFruta.Size = UDim2.new(0.90, 0, 0, 22)
btnEspFruta.Position = UDim2.new(0.05, 0, 0, 145)
btnEspFruta.BackgroundColor3 = espFrutasAtivo and Color3.fromRGB(40, 135, 95) or Color3.fromRGB(45, 48, 58)
btnEspFruta.TextColor3 = Color3.fromRGB(255, 255, 255)
btnEspFruta.Font = Enum.Font.GothamBold
btnEspFruta.TextSize = 9
btnEspFruta.Text = espFrutasAtivo and "ESP fruta: ON" or "ESP fruta: OFF"
btnEspFruta.Parent = frame

local cEf = Instance.new("UICorner")
cEf.CornerRadius = UDim.new(0, 5)
cEf.Parent = btnEspFruta

local btnIrFruta = Instance.new("TextButton")
btnIrFruta.Size = UDim2.new(0.90, 0, 0, 22)
btnIrFruta.Position = UDim2.new(0.05, 0, 0, 172)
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
statusLbl.Position = UDim2.new(0.04, 0, 0, 199)
statusLbl.BackgroundTransparency = 1
statusLbl.TextColor3 = Color3.fromRGB(130, 235, 255)
statusLbl.Font = Enum.Font.GothamSemibold
statusLbl.TextSize = 10
statusLbl.Text = Config.AutoNatalAtivo and "Status: Auto-Resume Ativo!" or "Status: Parado (Save Delta ON)"
statusLbl.Parent = frame

local diagLbl = Instance.new("TextLabel")
diagLbl.Size = UDim2.new(0.92, 0, 0, 18)
diagLbl.Position = UDim2.new(0.04, 0, 0, 219)
diagLbl.BackgroundTransparency = 1
diagLbl.TextColor3 = Color3.fromRGB(255, 190, 110)
diagLbl.Font = Enum.Font.Gotham
diagLbl.TextSize = 9
diagLbl.Text = "Arma: -- | Alvos: --"
diagLbl.Parent = frame

local contLbl = Instance.new("TextLabel")
contLbl.Size = UDim2.new(0.92, 0, 0, 18)
contLbl.Position = UDim2.new(0.04, 0, 0, 237)
contLbl.BackgroundTransparency = 1
contLbl.TextColor3 = Color3.fromRGB(190, 195, 210)
contLbl.Font = Enum.Font.Gotham
contLbl.TextSize = 10
contLbl.Text = ""
contLbl.Parent = frame

AtualizarBotaoV4()

-- =========================================================
-- PAINEL DE REGISTROS
-- =========================================================
local painelStats = Instance.new("Frame")
painelStats.Name = "PainelStats"
painelStats.Size = UDim2.new(0, 178, 0, 112)
painelStats.Position = UDim2.new(0.04, 250, 0.18, 0)
painelStats.BackgroundColor3 = Color3.fromRGB(16, 22, 28)
painelStats.BorderSizePixel = 0
painelStats.Active = true
painelStats.Draggable = true
painelStats.Parent = gui

local cStats = Instance.new("UICorner")
cStats.CornerRadius = UDim.new(0, 8)
cStats.Parent = painelStats

local strokeStats = Instance.new("UIStroke")
strokeStats.Color = Color3.fromRGB(50, 70, 90)
strokeStats.Thickness = 1.5
strokeStats.Parent = painelStats

local tituloStats = Instance.new("TextLabel")
tituloStats.Size = UDim2.new(1, 0, 0, 20)
tituloStats.BackgroundTransparency = 1
tituloStats.Text = "REGISTROS (TOTAL)"
tituloStats.TextColor3 = Color3.fromRGB(140, 210, 255)
tituloStats.Font = Enum.Font.GothamBold
tituloStats.TextSize = 9
tituloStats.Parent = painelStats

local lblNpc = Instance.new("TextLabel")
lblNpc.Size = UDim2.new(0.92, 0, 0, 18)
lblNpc.Position = UDim2.new(0.04, 0, 0, 22)
lblNpc.BackgroundTransparency = 1
lblNpc.TextXAlignment = Enum.TextXAlignment.Left
lblNpc.TextColor3 = Color3.fromRGB(255, 180, 120)
lblNpc.Font = Enum.Font.GothamSemibold
lblNpc.TextSize = 10
lblNpc.Text = "NPCs mortos: 0"
lblNpc.Parent = painelStats

local lblPres = Instance.new("TextLabel")
lblPres.Size = UDim2.new(0.92, 0, 0, 18)
lblPres.Position = UDim2.new(0.04, 0, 0, 40)
lblPres.BackgroundTransparency = 1
lblPres.TextXAlignment = Enum.TextXAlignment.Left
lblPres.TextColor3 = Color3.fromRGB(120, 255, 170)
lblPres.Font = Enum.Font.GothamSemibold
lblPres.TextSize = 10
lblPres.Text = "Presentes abertos: 0"
lblPres.Parent = painelStats

local lblDoces = Instance.new("TextLabel")
lblDoces.Size = UDim2.new(0.92, 0, 0, 18)
lblDoces.Position = UDim2.new(0.04, 0, 0, 58)
lblDoces.BackgroundTransparency = 1
lblDoces.TextXAlignment = Enum.TextXAlignment.Left
lblDoces.TextColor3 = Color3.fromRGB(255, 230, 120)
lblDoces.Font = Enum.Font.GothamBold
lblDoces.TextSize = 10
lblDoces.Text = "Doces: 0"
lblDoces.Parent = painelStats

local btnInventario = Instance.new("TextButton")
btnInventario.Size = UDim2.new(0.92, 0, 0, 20)
btnInventario.Position = UDim2.new(0.04, 0, 0, 84)
btnInventario.BackgroundColor3 = Color3.fromRGB(50, 85, 130)
btnInventario.TextColor3 = Color3.fromRGB(255, 255, 255)
btnInventario.Font = Enum.Font.GothamBold
btnInventario.TextSize = 9
btnInventario.Text = "INVENTÁRIO"
btnInventario.Parent = painelStats

local cInv = Instance.new("UICorner")
cInv.CornerRadius = UDim.new(0, 5)
cInv.Parent = btnInventario

-- aba grande do inventário
local painelInv = Instance.new("Frame")
painelInv.Name = "PainelInventario"
painelInv.Size = UDim2.new(0, 250, 0, 330)
painelInv.Position = UDim2.new(0.04, 250, 0.18, 0)
painelInv.BackgroundColor3 = Color3.fromRGB(16, 22, 28)
painelInv.BorderSizePixel = 0
painelInv.Active = true
painelInv.Draggable = true
painelInv.ClipsDescendants = true
painelInv.Visible = false
painelInv.Parent = gui

local cInvP = Instance.new("UICorner")
cInvP.CornerRadius = UDim.new(0, 8)
cInvP.Parent = painelInv

local strokeInv = Instance.new("UIStroke")
strokeInv.Color = Color3.fromRGB(50, 90, 70)
strokeInv.Thickness = 1.5
strokeInv.Parent = painelInv

local tituloInv = Instance.new("TextLabel")
tituloInv.Size = UDim2.new(0.60, 0, 0, 22)
tituloInv.Position = UDim2.new(0.04, 0, 0, 0)
tituloInv.BackgroundTransparency = 1
tituloInv.Text = "INVENTÁRIO"
tituloInv.TextXAlignment = Enum.TextXAlignment.Left
tituloInv.TextColor3 = Color3.fromRGB(150, 255, 190)
tituloInv.Font = Enum.Font.GothamBold
tituloInv.TextSize = 10
tituloInv.Parent = painelInv

local btnZerarInv = Instance.new("TextButton")
btnZerarInv.Size = UDim2.new(0, 48, 0, 18)
btnZerarInv.Position = UDim2.new(1, -100, 0, 2)
btnZerarInv.BackgroundColor3 = Color3.fromRGB(150, 105, 40)
btnZerarInv.TextColor3 = Color3.fromRGB(255, 255, 255)
btnZerarInv.Font = Enum.Font.GothamBold
btnZerarInv.TextSize = 8
btnZerarInv.Text = "ZERAR"
btnZerarInv.Parent = painelInv

local cZr = Instance.new("UICorner")
cZr.CornerRadius = UDim.new(0, 4)
cZr.Parent = btnZerarInv

local btnFecharInv = Instance.new("TextButton")
btnFecharInv.Size = UDim2.new(0, 44, 0, 18)
btnFecharInv.Position = UDim2.new(1, -48, 0, 2)
btnFecharInv.BackgroundColor3 = Color3.fromRGB(120, 50, 55)
btnFecharInv.TextColor3 = Color3.fromRGB(255, 255, 255)
btnFecharInv.Font = Enum.Font.GothamBold
btnFecharInv.TextSize = 8
btnFecharInv.Text = "FECHAR"
btnFecharInv.Parent = painelInv

local cFi = Instance.new("UICorner")
cFi.CornerRadius = UDim.new(0, 4)
cFi.Parent = btnFecharInv

local lblInvDoces = Instance.new("TextLabel")
lblInvDoces.Size = UDim2.new(0.92, 0, 0, 18)
lblInvDoces.Position = UDim2.new(0.04, 0, 0, 24)
lblInvDoces.BackgroundTransparency = 1
lblInvDoces.TextXAlignment = Enum.TextXAlignment.Left
lblInvDoces.TextColor3 = Color3.fromRGB(255, 230, 120)
lblInvDoces.Font = Enum.Font.GothamBold
lblInvDoces.TextSize = 10
lblInvDoces.Text = "Doces: 0"
lblInvDoces.Parent = painelInv

local listaInv = Instance.new("ScrollingFrame")
listaInv.Size = UDim2.new(0.92, 0, 0, 272)
listaInv.Position = UDim2.new(0.04, 0, 0, 46)
listaInv.BackgroundColor3 = Color3.fromRGB(10, 16, 20)
listaInv.BorderSizePixel = 0
listaInv.ScrollBarThickness = 4
listaInv.CanvasSize = UDim2.new(0, 0, 0, 0)
listaInv.AutomaticCanvasSize = Enum.AutomaticSize.Y
listaInv.Parent = painelInv

local cLi = Instance.new("UICorner")
cLi.CornerRadius = UDim.new(0, 5)
cLi.Parent = listaInv

local padInv = Instance.new("UIPadding")
padInv.PaddingTop = UDim.new(0, 4)
padInv.PaddingLeft = UDim.new(0, 4)
padInv.PaddingRight = UDim.new(0, 4)
padInv.PaddingBottom = UDim.new(0, 4)
padInv.Parent = listaInv

local layInv = Instance.new("UIListLayout")
layInv.Padding = UDim.new(0, 2)
layInv.SortOrder = Enum.SortOrder.LayoutOrder
layInv.Parent = listaInv

local function AtualizarStats()
    lblNpc.Text = "NPCs mortos: " .. Config.TotalNPCsGeral
    lblPres.Text = "Presentes abertos: " .. Config.TotalPresentesGeral
    lblDoces.Text = "Doces: " .. Config.TotalDoces
    lblInvDoces.Text = "Doces: " .. Config.TotalDoces
end
AtualizarStats()

local function ReconstruirInventario()
    for _, c in ipairs(listaInv:GetChildren()) do
        if c:IsA("TextLabel") then
            c:Destroy()
        end
    end

    local ordenado = {}
    for nome, qtd in pairs(inventario) do
        ordenado[#ordenado + 1] = {nome = nome, qtd = qtd}
    end
    table.sort(ordenado, function(a, b) return a.qtd > b.qtd end)

    for i, item in ipairs(ordenado) do
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 0, 20)
        lbl.BackgroundColor3 = (i % 2 == 0) and Color3.fromRGB(22, 30, 36) or Color3.fromRGB(18, 24, 29)
        lbl.BackgroundTransparency = 0.25
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextTruncate = Enum.TextTruncate.AtEnd
        lbl.TextColor3 = Color3.fromRGB(210, 235, 220)
        lbl.Font = Enum.Font.GothamSemibold
        lbl.TextSize = 10
        lbl.Text = "  " .. item.nome .. "   x" .. item.qtd
        lbl.Parent = listaInv
    end
end

btnInventario.MouseButton1Click:Connect(function()
    painelInv.Visible = true
    painelStats.Visible = false
    ReconstruirInventario()
end)

btnFecharInv.MouseButton1Click:Connect(function()
    painelInv.Visible = false
    painelStats.Visible = true
end)

btnZerarInv.MouseButton1Click:Connect(function()
    inventario = {}
    Config.Inventario = inventario
    Config.TotalDoces = 0
    AtualizarStats()
    ReconstruirInventario()
    statsSujo = true
end)

-- =========================================================
-- REGISTRO DE MENSAGENS (doces / drops)
-- =========================================================
local function ProcessarMensagem(msg)
    if not msg or msg == "" then return end
    if msg == ultimaMsg and (tick() - horaUltimaMsg) < 1.5 then return end
    ultimaMsg = msg
    horaUltimaMsg = tick()

    local nome, qtd = string.match(msg, "^(.-)%s*x%s*(%d+)%s*$")
    if not nome then
        nome, qtd = string.match(msg, "^(.-)%s*%+(%d+)%s*$")
    end
    if not nome then return end

    qtd = tonumber(qtd) or 0
    nome = nome:gsub("^%s+", ""):gsub("%s+$", "")
    if nome == "" or qtd <= 0 then return end

    inventario[nome] = (inventario[nome] or 0) + qtd

    local n = string.lower(nome)
    if string.find(n, "candy") or string.find(n, "doce") then
        Config.TotalDoces = Config.TotalDoces + qtd
    end

    AtualizarStats()
    statsSujo = true
end

task.spawn(function()
    local notifier = ReplicatedStorage:FindFirstChild("Notifier") or ReplicatedStorage:WaitForChild("Notifier", 25)
    if notifier and notifier:IsA("RemoteEvent") then
        notifier.OnClientEvent:Connect(function(msg)
            if type(msg) == "string" then
                ProcessarMensagem(msg)
            elseif type(msg) == "table" then
                for _, v in pairs(msg) do
                    if type(v) == "string" then
                        ProcessarMensagem(v)
                    end
                end
            end
        end)
    end
end)

pcall(function()
    local tcs = game:GetService("TextChatService")
    if tcs.ChatVersion == Enum.ChatVersion.TextChatService then
        tcs.MessageReceived:Connect(function(m)
            if m.TextSource then
                ProcessarMensagem(m.Text)
            end
        end)
    end
end)

task.spawn(function()
    while true do
        task.wait(5)
        if statsSujo then
            statsSujo = false
            SalvarConfiguracaoDelta()
            if painelInv.Visible then
                ReconstruirInventario()
            end
        end
    end
end)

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
    getgenv().IndoParaFruta = false
    indoParaFruta = nil
    cacheTool = nil
    cacheClickRemote = nil
end

lp.CharacterAdded:Connect(function(newChar)
    reconectandoAgora = false
    ResetarEstadoParaNovoVida()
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

-- =========================================================
-- NPCs DA CAIXA
-- =========================================================
local function ApagarRegistroNPC(npc, contarAbate)
    if not npc then return end
    if npcsDaMinhaCaixa[npc] then
        npcsDaMinhaCaixa[npc] = nil
        npcsSujo = true
        if contarAbate then
            Config.TotalNPCsGeral = Config.TotalNPCsGeral + 1
            AtualizarStats()
            statsSujo = true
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
        npcsSujo = true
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
                TentarCapturarSpawnDaCaixa(child)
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
    if npcsSujo then
        npcsSujo = false
        local vivos = {}
        for npc in pairs(npcsDaMinhaCaixa) do
            local hum = npc:FindFirstChildOfClass("Humanoid")
            local nHrp = npc:FindFirstChild("HumanoidRootPart")
            if npc.Parent and hum and hum.Health > 0 and nHrp then
                vivos[#vivos + 1] = npc
            else
                ApagarRegistroNPC(npc, hum and hum.Health <= 0)
            end
        end
        npcsVivosCache = vivos
        npcsSujo = false
    end
    return npcsVivosCache
end

-- =========================================================
-- SESSÃO DE COMBATE (o servidor só valida com ela)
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

-- =========================================================
-- HIT EM TODOS OS NPCs (um acerto por NPC, estilo clique Buddha)
-- =========================================================
local function BarragemDeHits(lista, hrps, extrasPor)
    local regAttack, regHit = ObterRemotesHit()
    if not regAttack or not regHit then return end
    if #lista == 0 then return end

    local sessao = ObterSessaoID()
    regAttack:FireServer(0.4)

    for i = 1, #lista do
        local alvoHrp = hrps[i]
        if alvoHrp then
            if sessao then
                regHit:FireServer(alvoHrp, extrasPor[i], nil, sessao)
            else
                regHit:FireServer(alvoHrp, extrasPor[i])
            end
        end
    end
end

local function MontarDadosHit(lista)
    local hrps = {}
    for i = 1, #lista do
        hrps[i] = lista[i]:FindFirstChild("HumanoidRootPart")
    end
    local extrasPor = {}
    for i = 1, #lista do
        local ex = {}
        for j = 1, #lista do
            if j ~= i and hrps[j] then
                ex[#ex + 1] = {lista[j], hrps[j]}
            end
        end
        extrasPor[i] = ex
    end
    return hrps, extrasPor
end

local function DispararHitEmTodos(lista)
    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return end

    lista = lista or ObterApenasNPCsDaMinhaCaixa()
    if #lista == 0 then return end

    local hrps, extrasPor = MontarDadosHit(lista)
    BarragemDeHits(lista, hrps, extrasPor)
end

-- =========================================================
-- BRING MOB + FREEZE (pilha no mesmo ponto)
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
    if Config.OtimizarJogo and (contadorFrame % 2 ~= 0) then return end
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

local ultimoScanCompleto = 0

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

    if #encontrados == 0 and (tick() - ultimoScanCompleto) >= 1.0 then
        ultimoScanCompleto = tick()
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
            diagLbl.Text = "Mapa: " .. #lista .. " Pres. | Alvos: " .. #npcsVivosCache
        end

        for _, item in ipairs(itens) do
            local box, part = item.box, item.part
            if not espMap[box] then
                local bb = Instance.new("BillboardGui")
                bb.Name = "PresenteESP"
                bb.Size = UDim2.new(0, 105, 0, 20)
                bb.StudsOffset = Vector3.new(0, 3, 0)
                bb.AlwaysOnTop = true
                bb.MaxDistance = 900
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

local refreshSujo = false
local function MarcarSujo()
    refreshSujo = true
end

task.spawn(function()
    local pasta = Workspace:WaitForChild("ChristmasGiftBoxes", 40)
    if pasta then
        pasta.ChildAdded:Connect(function()
            MarcarSujo()
        end)
    end
end)

Workspace.DescendantAdded:Connect(function(desc)
    if desc.Name == "ChristmasGiftBox" then
        MarcarSujo()
    end
end)

task.spawn(function()
    while true do
        if refreshSujo then
            refreshSujo = false
            AtualizarLocaisEEsp()
            task.wait(0.05)
        else
            task.wait(IntervaloESP())
            AtualizarLocaisEEsp()
        end
    end
end)

-- =========================================================
-- ESP DE FRUTAS (nome, raridade, direção, distância, coordenada)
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
                hrp.CFrame = CFrame.new(alvo)
                hrp.AssemblyLinearVelocity = Vector3.zero
                break
            end

            local passo = math.clamp(300 / math.max(dist, 1) * 0.03, 0.06, 1)
            hrp.CFrame = hrp.CFrame:Lerp(CFrame.new(alvo), passo)
            hrp.AssemblyLinearVelocity = Vector3.zero
            task.wait(0.03)
        end

        while getgenv().IndoParaFruta and indoParaFruta == obj do
            local char = lp.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if not hrp then break end
            if not info.part.Parent then break end
            hrp.CFrame = CFrame.new(info.part.Position + Vector3.new(0, 3.2, 0))
            hrp.AssemblyLinearVelocity = Vector3.zero
            task.wait(0.05)
        end
    end)
end

local function RemoverFruta(obj, motivo)
    local info = frutasConhecidas[obj]
    if not info then return end
    frutasConhecidas[obj] = nil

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
    bb.MaxDistance = 3000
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
    inf.Size = UDim2.new(1, 0, 0, 14)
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
    end

    SalvarConfiguracaoDelta()
end

btnEspFruta.MouseButton1Click:Connect(function()
    DefinirEspFrutas(not espFrutasAtivo)
end)

local contadorScanFruta = 0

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
        if contadorScanFruta % 3 == 0 or #frutasConhecidas == 0 then
            local function avaliar(obj)
                if frutasConhecidas[obj] then return end
                if #frutasConhecidas >= 40 then return end
                if not EhFruta(obj) then return end
                local part = ParteDaFruta(obj)
                if not part then return end

                frutasConhecidas[obj] = {part = part, bb = CriarEspFruta(obj, part)}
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
        task.wait(INTERVALO_FRUTAS)
        AtualizarFrutas()
    end
end)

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

            if cframeFlutuarTrava and not getgenv().IndoParaFruta then
                hrp.CFrame = cframeFlutuarTrava
            end

            if not Config.OtimizarJogo or (contadorFrame % 10 == 0) then
                for _, v in ipairs(char:GetDescendants()) do
                    if v:IsA("BasePart") then
                        v.CanCollide = false
                    end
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

        if dist <= 9 then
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
        local tempo = math.max(dist / VELOCIDADE_TWEEN, 0.04)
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
-- SKILLS: todas de uma vez + cooldown único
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

    task.wait(0.02)

    pcall(function()
        VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
        VirtualInputManager:SendMouseButtonEvent(mx, my, 0, true, game, 1)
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

local function UsarTodasAsSkills(listaNPCs)
    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local tool = char and char:FindFirstChildOfClass("Tool")

    if not hrp or not hum or hum.Health <= 0 or not tool or tool.ToolTip ~= getgenv().ArmaNatal or #listaNPCs == 0 then
        return false
    end

    local refHrp = listaNPCs[1]:FindFirstChild("HumanoidRootPart")
    if not refHrp then return false end

    local baseAlvo = cframeGrupoTravado or refHrp.CFrame
    alvoMouseCFrame = baseAlvo
    alvoMousePart = refHrp
    cframeFlutuarTrava = CFrame.lookAt(hrp.Position, baseAlvo.Position)
    hrp.CFrame = cframeFlutuarTrava

    local listaSkills = {
        {letra = "Z", code = Enum.KeyCode.Z},
        {letra = "X", code = Enum.KeyCode.X},
        {letra = "C", code = Enum.KeyCode.C}
    }
    if Config.V4Ativo then
        listaSkills[#listaSkills + 1] = {letra = "V", code = Enum.KeyCode.V}
    end

    cooldownSkillGeral = tick() + TEMPO_COOLDOWN_SKILL

    for _, sk in ipairs(listaSkills) do
        if not getgenv().AutoNatalAtivo or hum.Health <= 0 then break end
        AcionarSkillCompleta(sk.letra, sk.code, baseAlvo.Position)
        DispararHitEmTodos()
    end

    alvoMouseCFrame = nil
    alvoMousePart = nil
    return true
end

task.spawn(function()
    while true do
        if getgenv().AutoNatalAtivo and Config.SkillsInteligentes and not getgenv().GirandoGacha and not getgenv().IndoParaFruta then
            local ok, err = pcall(function()
                if tick() < cooldownSkillGeral then return end
                local char = lp.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local npcsPerto = ObterApenasNPCsDaMinhaCaixa()

                if #npcsPerto > 0 and hrp and hum and hum.Health > 0 then
                    local alvoHrp = npcsPerto[1]:FindFirstChild("HumanoidRootPart")
                    if alvoHrp and (hrp.Position - alvoHrp.Position).Magnitude <= 25 then
                        UsarTodasAsSkills(npcsPerto)
                    end
                end
            end)
            if not ok then
                DisparaAlertaErro("AutoSkillsMouse", err)
            end
            task.wait(0.08)
        else
            task.wait(0.1)
        end
    end
end)

-- =========================================================
-- FAST CLICK EM RAJADA (10 rajadas por frame, em TODOS os NPCs)
-- =========================================================
task.spawn(function()
    local ciclo = 0
    while true do
        if getgenv().AutoNatalAtivo and not getgenv().GirandoGacha then
            ciclo = ciclo + 1
            local ok, err = pcall(function()
                local char = lp.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local tool = char and char:FindFirstChildOfClass("Tool")
                if not hrp or not hum or hum.Health <= 0 then return end

                if tool then
                    if tool ~= cacheTool then
                        cacheTool = tool
                        cacheClickRemote = tool:FindFirstChild("LeftClickRemote")
                    end
                    if cacheClickRemote and cacheClickRemote:IsA("RemoteEvent") then
                        local alvoPos = partAlvoAtual and partAlvoAtual.Position
                            or (cframeGrupoTravado and cframeGrupoTravado.Position)
                        local dir = alvoPos and (alvoPos - hrp.Position).Unit or Vector3.new(0, -1, 0)
                        cacheClickRemote:FireServer(dir, 1)
                    end
                else
                    cacheTool = nil
                    cacheClickRemote = nil
                end

                local listaAgora = ObterApenasNPCsDaMinhaCaixa()
                if #listaAgora > 0 then
                    local hrps, extrasPor = MontarDadosHit(listaAgora)
                    for _ = 1, HITS_POR_FRAME do
                        BarragemDeHits(listaAgora, hrps, extrasPor)
                    end
                end

                if boxAlvoAtual and partAlvoAtual and (ciclo % 2 == 0) then
                    local regAttack, regHit = ObterRemotesHit()
                    if regAttack and regHit then
                        local todasPecas = {}
                        for _, desc in ipairs(boxAlvoAtual:GetDescendants()) do
                            if desc:IsA("BasePart") and desc ~= partAlvoAtual then
                                table.insert(todasPecas, {boxAlvoAtual, desc})
                            end
                        end
                        local sessao = ObterSessaoID()
                        regAttack:FireServer(0.4)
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

        contadorFrame = contadorFrame + 1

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
                local listaF = ObterApenasNPCsDaMinhaCaixa()
                if #listaF > 0 then
                    AplicarBringMobEStunReal(listaF)
                end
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

                Config.PresentesNoServerAtual = Config.PresentesNoServerAtual + 1
                Config.TotalPresentesGeral = Config.TotalPresentesGeral + 1
                atualizarContadorUI()
                AtualizarStats()
                statsSujo = true

                boxAlvoAtual, partAlvoAtual = PegarPresenteMaisProximo()

                AtualizarLocaisEEsp()
            end

            local listaNPCs = ObterApenasNPCsDaMinhaCaixa()
            if #listaNPCs > 0 then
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
                    statusLbl.Text = "Status: Batendo em " .. #listaNPCs .. " NPCs (todos)"
                else
                    statusLbl.Text = "Status: Indo aos NPCs (" .. math.floor(distNPC) .. "m)"
                end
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
                if dist <= 11 then
                    esperandoCaixaQuebrar = true
                    posCaixaQuebrada = partAlvoAtual.Position
                    horaCaixaQuebrada = tick()

                    if tempoInicioPresente == 0 then
                        tempoInicioPresente = tick()
                    end

                    if (tick() - tempoInicioPresente) >= TEMPO_MAX_PRESENTE then
                        local posRef = partAlvoAtual.Position
                        ApagarPresenteAberto(boxAlvoAtual)
                        boxAlvoAtual = nil
                        partAlvoAtual = nil
                        tempoInicioPresente = 0
                        esperandoCaixaQuebrar = false
                        posCaixaQuebrada = posRef
                        horaCaixaQuebrada = tick()

                        Config.PresentesNoServerAtual = Config.PresentesNoServerAtual + 1
                        Config.TotalPresentesGeral = Config.TotalPresentesGeral + 1
                        atualizarContadorUI()
                        AtualizarStats()
                        statsSujo = true

                        boxAlvoAtual, partAlvoAtual = PegarPresenteMaisProximo()

                        AtualizarLocaisEEsp()
                        return
                    end

                    cframeFlutuarTrava = CFrame.lookAt(posFlutuarPresente, partAlvoAtual.Position)
                    hrp.CFrame = cframeFlutuarTrava
                    statusLbl.Text = "Status: Quebrando (" .. string.format("%.1f", tick() - tempoInicioPresente) .. "s / 1.0s)"
                else
                    esperandoCaixaQuebrar = false
                    statusLbl.Text = "Status: Voando 214 (" .. math.floor(dist) .. "m)"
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
        npcsSujo = true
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
        npcsSujo = true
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

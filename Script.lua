-- Auto Natal 2026 Ultimate (skills sem click + cooldown inteligente)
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
-- PASTA / CONFIG
-- =========================================================
local PASTA_DELTA = "AutoNatal2026_Config"
local ARQUIVO_CONFIG = PASTA_DELTA .. "/config.json"
local ARQUIVO_SCRIPT_SALVO = PASTA_DELTA .. "/script_salvo.lua"

local ConfigPadrao = {
    AutoNatalAtivo = false,
    ArmaNatal = "Melee",
    AutoHop20 = true,
    EntrarMarinha = true,
    SkillsInteligentes = true,
    MinJogadores = 5,
    MaxJogadores = 8,
    PingMax = 180,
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

local function SalvarProprioScript()
    pcall(function()
        if not writefile then return end
        if makefolder and isfolder and not isfolder(PASTA_DELTA) then
            makefolder(PASTA_DELTA)
        end
        local fonte
        if getscriptbytecode then
            local ok, bc = pcall(getscriptbytecode)
            if ok and type(bc) == "string" and #bc > 100 then
                fonte = bc
            end
        end
        if not fonte and debug and debug.getinfo then
            local ok, info = pcall(debug.getinfo, 1, "s")
            if ok and info and type(info.source) == "string" and info.source:sub(1, 1) == "@" then
                local caminho = info.source:sub(2)
                if isfile and isfile(caminho) and readfile then
                    fonte = readfile(caminho)
                end
            end
        end
        if fonte and #fonte > 100 then
            writefile(ARQUIVO_SCRIPT_SALVO, fonte)
        end
    end)
end

-- =========================================================
-- AUTO EXECUTE NO TELEPORTE
-- =========================================================
local CODIGO_QUEUE = [[
repeat task.wait() until game:IsLoaded()
task.wait(2)
local caminho = "AutoNatal2026_Config/script_salvo.lua"
if not (isfile and isfile and isfile(caminho)) then return end
local conteudo = readfile(caminho)
local fn
if loadstring then
    local ok, res = pcall(loadstring, conteudo)
    if ok and type(res) == "function" then fn = res end
end
if not fn and loadfile then
    local ok, res = pcall(loadfile, caminho)
    if ok and type(res) == "function" then fn = res end
end
if fn then pcall(fn) end
]]

local function RegistrarQueue()
    pcall(function()
        if queue_on_teleport then
            queue_on_teleport(CODIGO_QUEUE)
        elseif syn and syn.queue_on_teleport then
            syn.queue_on_teleport(CODIGO_QUEUE)
        end
    end)
end

local function GarantirAutoExecDelta()
    pcall(function()
        if makefolder and isfolder and not isfolder("autoexec") then
            makefolder("autoexec")
        end
        if writefile then
            writefile("autoexec/AutoNatal2026_Loader.lua", CODIGO_QUEUE)
        end
    end)
end

CarregarConfiguracaoDelta()
SalvarProprioScript()
RegistrarQueue()
GarantirAutoExecDelta()

getgenv().AutoNatalAtivo = Config.AutoNatalAtivo
getgenv().ArmaNatal = Config.ArmaNatal

-- Configurações calibradas
local VELOCIDADE_TWEEN = 215
local ALTURA_EM_CIMA_PRESENTE = 5.5
local ALTURA_EM_CIMA_NPC = 15
local RAIO_SPAWN_CAIXA = 35
local TEMPO_MAX_PRESENTE = 2.3
local META_PRESENTES_HOP = 20
local MAX_VARREDURA = 300
local MAX_CANDIDATOS = 60

-- Motor de skills
local TEMPO_ENTRE_SKILLS = 0.25
local TEMPO_VOLTA = 0.5
local ORDEM_SKILLS = {"Z", "X", "C", "F"}
local TECLAS = {
    Z = Enum.KeyCode.Z,
    X = Enum.KeyCode.X,
    C = Enum.KeyCode.C,
    F = Enum.KeyCode.F
}
local PERFIS_ARMA = {
    Melee = {Z = 6.5, X = 9.0, C = 13.0, F = 17.0},
    Sword = {Z = 6.0, X = 9.0},
    Gun = {Z = 3.0, X = 5.5},
    ["Blox Fruit"] = {Z = 5.0, X = 8.0, C = 12.0}
}
local ultimoUsoSkill = {}

local minimizado = false
local ultimoErroCompleto = ""
local trocandoServidorAgora = false
local reconectandoAgora = false
local horaInicioRejoin = 0
local tentativasMarinha = 0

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

-- =========================================================
-- HOP
-- =========================================================
local function BuscarServidorBom()
    local servidores = {}
    local cursor = ""
    local paginas = 0
    local analisados = 0

    while analisados < MAX_VARREDURA and paginas < 3 do
        paginas = paginas + 1
        local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100"
        if cursor ~= "" then
            url = url .. "&cursor=" .. cursor
        end

        local okReq, resposta = pcall(function() return game:HttpGet(url) end)
        if not okReq then break end
        local okJson, data = pcall(function() return HttpService:JSONDecode(resposta) end)
        if not okJson or type(data) ~= "table" or type(data.data) ~= "table" then break end

        for _, srv in ipairs(data.data) do
            analisados = analisados + 1
            if #servidores >= MAX_CANDIDATOS then break end
            local jogadores = tonumber(srv.playing)
            local maximo = tonumber(srv.maxPlayers)
            if srv.id and srv.id ~= game.JobId and jogadores and maximo and jogadores >= 1 and (maximo - jogadores) >= 1 then
                table.insert(servidores, {
                    id = srv.id,
                    jogadores = jogadores,
                    ping = tonumber(srv.ping) or 9999,
                    fps = tonumber(srv.fps) or 0
                })
            end
        end

        cursor = data.nextPageCursor or ""
        if cursor == "" then break end
        task.wait(0.3)
    end

    local filtrados = {}
    for _, s in ipairs(servidores) do
        if s.jogadores >= Config.MinJogadores and s.jogadores <= Config.MaxJogadores
            and s.ping <= Config.PingMax and s.fps >= 25 then
            table.insert(filtrados, s)
        end
    end

    if #filtrados == 0 then
        for _, s in ipairs(servidores) do
            if s.jogadores >= Config.MinJogadores and s.jogadores <= Config.MaxJogadores then
                table.insert(filtrados, s)
            end
        end
    end

    if #filtrados == 0 then
        for _, s in ipairs(servidores) do
            table.insert(filtrados, s)
        end
    end

    if #filtrados == 0 then return nil, analisados end

    table.sort(filtrados, function(a, b)
        return (a.ping - a.fps) < (b.ping - b.fps)
    end)
    local topo = math.min(#filtrados, 5)
    return filtrados[math.random(1, topo)], analisados
end

local function Hop()
    if trocandoServidorAgora then return end
    trocandoServidorAgora = true
    Config.PresentesNoServerAtual = 0
    SalvarConfiguracaoDelta()
    RegistrarQueue()

    task.spawn(function()
        while true do
            pcall(function()
                local escolhido, analisados = BuscarServidorBom()
                if escolhido then
                    diagLbl.Text = "Hop: " .. escolhido.jogadores .. " jog | " .. math.floor(escolhido.ping) .. "ms | " .. analisados .. " servs"
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, escolhido.id, lp)
                else
                    diagLbl.Text = "Hop: sem servidor na faixa (" .. tostring(analisados) .. " analisados)"
                    TeleportService:Teleport(game.PlaceId, lp)
                end
            end)
            task.wait(5)
            pcall(function()
                TeleportService:Teleport(game.PlaceId, lp)
            end)
            task.wait(5)
        end
    end)
end

-- =========================================================
-- MARINHA
-- =========================================================
local function EntrarMarinha()
    if not Config.EntrarMarinha then return end
    if not getgenv().AutoNatalAtivo then return end

    local char = lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not char or not hum or hum.Health <= 0 then return end

    local team = lp.Team
    if team and type(team.Name) == "string" and team.Name:lower():find("marine") then
        tentativasMarinha = 0
        return
    end
    if tentativasMarinha > 20 then return end
    tentativasMarinha = tentativasMarinha + 1

    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local commF = remotes and remotes:FindFirstChild("CommF_")
    if commF then
        pcall(function() commF:InvokeServer("SetTeam", "Marines") end)
        pcall(function() commF:InvokeServer("SetTeam", "Marine") end)
    end

    task.wait(0.4)
    team = lp.Team
    if team and type(team.Name) == "string" and team.Name:lower():find("marine") then
        tentativasMarinha = 0
        return
    end

    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    for _, npc in ipairs(Workspace:GetDescendants()) do
        if npc:IsA("Model") and (npc.Name:lower():find("marine") or npc.Name:lower():find("military")) then
            local nHrp = npc:FindFirstChild("HumanoidRootPart")
            if nHrp and (nHrp.Position - hrp.Position).Magnitude <= 400 then
                for _, pp in ipairs(npc:GetDescendants()) do
                    if pp:IsA("ProximityPrompt") and fireproximityprompt then
                        pcall(fireproximityprompt, pp)
                    end
                end
                for _, cd in ipairs(npc:GetDescendants()) do
                    if cd:IsA("ClickDetector") and fireclickdetector then
                        pcall(fireclickdetector, cd)
                    end
                end
                break
            end
        end
    end
end

task.spawn(function()
    while task.wait(4) do
        pcall(EntrarMarinha)
    end
end)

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
    if reconectandoAgora or trocandoServidorAgora then return end
    reconectandoAgora = true
    horaInicioRejoin = os.clock()
    SalvarConfiguracaoDelta()
    RegistrarQueue()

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
-- HOOK DE MIRA (mouse.Hit / mouse.Target)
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
-- FAST LAG
-- =========================================================
local function OtimizarObjetoAntiLag(v)
    pcall(function()
        if v:IsA("BasePart") or v:IsA("UnionOperation") or v:IsA("MeshPart") then
            v.Material = Enum.Material.SmoothPlastic
            v.Reflectance = 0
            v.CastShadow = false
        elseif v:IsA("Decal") or v:IsA("Texture") then
            v.Transparency = 1
        elseif v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
            v.Enabled = false
        elseif v:IsA("Explosion") then
            v.BlastPressure = 1
            v.BlastRadius = 1
        end
    end)
end

task.spawn(function()
    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        Lighting.Brightness = 1
        for _, eff in ipairs(Lighting:GetChildren()) do
            if eff:IsA("BlurEffect") or eff:IsA("SunRaysEffect") or eff:IsA("ColorCorrectionEffect") or eff:IsA("BloomEffect") or eff:IsA("DepthOfFieldEffect") then
                eff.Enabled = false
            end
        end
        local terrain = Workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            terrain.WaterWaveSize = 0
            terrain.WaterWaveSpeed = 0
            terrain.WaterReflectance = 0
            terrain.WaterTransparency = 0
        end
        for _, obj in ipairs(Workspace:GetDescendants()) do
            OtimizarObjetoAntiLag(obj)
        end
        Workspace.DescendantAdded:Connect(function(desc)
            OtimizarObjetoAntiLag(desc)
        end)
    end)
end)

-- =========================================================
-- INTERFACE
-- =========================================================
local gui = Instance.new("ScreenGui")
gui.Name = "AutoNatalUltimateSave"
gui.ResetOnSpawn = false
gui.Parent = gethui and gethui() or lp:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 240, 0, 228)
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
titulo.Size = UDim2.new(0.62, 0, 0, 24)
titulo.Position = UDim2.new(0.05, 0, 0, 0)
titulo.BackgroundTransparency = 1
titulo.Text = "NATAL 215 + SKILL INTEL"
titulo.TextColor3 = Color3.fromRGB(120, 255, 160)
titulo.Font = Enum.Font.GothamBold
titulo.TextSize = 9
titulo.TextXAlignment = Enum.TextXAlignment.Left
titulo.Parent = frame

local btnSV = Instance.new("TextButton")
btnSV.Size = UDim2.new(0, 24, 0, 20)
btnSV.Position = UDim2.new(1, -84, 0, 2)
btnSV.BackgroundColor3 = Color3.fromRGB(95, 75, 150)
btnSV.TextColor3 = Color3.fromRGB(255, 255, 255)
btnSV.Font = Enum.Font.GothamBold
btnSV.TextSize = 9
btnSV.Text = "SV"
btnSV.Parent = frame

local cSV = Instance.new("UICorner")
cSV.CornerRadius = UDim.new(0, 5)
cSV.Parent = btnSV

btnSV.MouseButton1Click:Connect(function()
    SalvarProprioScript()
    RegistrarQueue()
    btnSV.Text = "OK"
    task.wait(1)
    btnSV.Text = "SV"
end)

local btnRJ = Instance.new("TextButton")
btnRJ.Size = UDim2.new(0, 26, 0, 20)
btnRJ.Position = UDim2.new(1, -55, 0, 2)
btnRJ.BackgroundColor3 = Color3.fromRGB(45, 95, 165)
btnRJ.TextColor3 = Color3.fromRGB(255, 255, 255)
btnRJ.Font = Enum.Font.GothamBold
btnRJ.TextSize = 9
btnRJ.Text = "RJ"
btnRJ.Parent = frame

local cRJ = Instance.new("UICorner")
cRJ.CornerRadius = UDim.new(0, 5)
cRJ.Parent = btnRJ

btnRJ.MouseButton1Click:Connect(function()
    reconectandoAgora = false
    ExecutarRejoinAutomatico()
end)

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
    frame.Size = minimizado and UDim2.new(0, 240, 0, 25) or UDim2.new(0, 240, 0, 228)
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

local btnHop20 = Instance.new("TextButton")
btnHop20.Size = UDim2.new(0.90, 0, 0, 24)
btnHop20.Position = UDim2.new(0.05, 0, 0, 91)
btnHop20.BackgroundColor3 = Config.AutoHop20 and Color3.fromRGB(40, 135, 95) or Color3.fromRGB(45, 48, 58)
btnHop20.TextColor3 = Color3.fromRGB(255, 255, 255)
btnHop20.Font = Enum.Font.GothamBold
btnHop20.TextSize = 10
btnHop20.Text = ""
btnHop20.Parent = frame

local cHop = Instance.new("UICorner")
cHop.CornerRadius = UDim.new(0, 6)
cHop.Parent = btnHop20

local btnMarinha = Instance.new("TextButton")
btnMarinha.Size = UDim2.new(0.43, 0, 0, 22)
btnMarinha.Position = UDim2.new(0.05, 0, 0, 119)
btnMarinha.BackgroundColor3 = Config.EntrarMarinha and Color3.fromRGB(35, 90, 175) or Color3.fromRGB(45, 48, 58)
btnMarinha.TextColor3 = Color3.fromRGB(255, 255, 255)
btnMarinha.Font = Enum.Font.GothamBold
btnMarinha.TextSize = 9
btnMarinha.Text = Config.EntrarMarinha and "Marinha: ON" or "Marinha: OFF"
btnMarinha.Parent = frame

local cMar = Instance.new("UICorner")
cMar.CornerRadius = UDim.new(0, 6)
cMar.Parent = btnMarinha

local btnSkills = Instance.new("TextButton")
btnSkills.Size = UDim2.new(0.43, 0, 0, 22)
btnSkills.Position = UDim2.new(0.52, 0, 0, 119)
btnSkills.BackgroundColor3 = Config.SkillsInteligentes and Color3.fromRGB(40, 135, 95) or Color3.fromRGB(45, 48, 58)
btnSkills.TextColor3 = Color3.fromRGB(255, 255, 255)
btnSkills.Font = Enum.Font.GothamBold
btnSkills.TextSize = 9
btnSkills.Text = Config.SkillsInteligentes and "Skills: ON" or "Skills: OFF"
btnSkills.Parent = frame

local cSk = Instance.new("UICorner")
cSk.CornerRadius = UDim.new(0, 6)
cSk.Parent = btnSkills

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(0.92, 0, 0, 18)
statusLbl.Position = UDim2.new(0.04, 0, 0, 146)
statusLbl.BackgroundTransparency = 1
statusLbl.TextColor3 = Color3.fromRGB(130, 235, 255)
statusLbl.Font = Enum.Font.GothamSemibold
statusLbl.TextSize = 10
statusLbl.Text = Config.AutoNatalAtivo and "Status: Auto-Resume Ativo!" or "Status: Parado (Save Delta ON)"
statusLbl.Parent = frame

local diagLbl = Instance.new("TextLabel")
diagLbl.Size = UDim2.new(0.92, 0, 0, 18)
diagLbl.Position = UDim2.new(0.04, 0, 0, 164)
diagLbl.BackgroundTransparency = 1
diagLbl.TextColor3 = Color3.fromRGB(255, 190, 110)
diagLbl.Font = Enum.Font.Gotham
diagLbl.TextSize = 9
diagLbl.Text = "Arma: -- | Skill: --"
diagLbl.Parent = frame

local contLbl = Instance.new("TextLabel")
contLbl.Size = UDim2.new(0.92, 0, 0, 18)
contLbl.Position = UDim2.new(0.04, 0, 0, 184)
contLbl.BackgroundTransparency = 1
contLbl.TextColor3 = Color3.fromRGB(190, 195, 210)
contLbl.Font = Enum.Font.Gotham
contLbl.TextSize = 10
contLbl.Text = ""
contLbl.Parent = frame

local function atualizarContadorUI()
    contLbl.Text = "Server: " .. Config.PresentesNoServerAtual .. "/20 | Total: " .. Config.TotalPresentesGeral
    if Config.AutoHop20 then
        btnHop20.Text = "Trocar Server (20 Pres.): ON [" .. Config.PresentesNoServerAtual .. "/20]"
    else
        btnHop20.Text = "Trocar Server (20 Pres.): OFF"
    end
end
atualizarContadorUI()

btnHop20.MouseButton1Click:Connect(function()
    Config.AutoHop20 = not Config.AutoHop20
    btnHop20.BackgroundColor3 = Config.AutoHop20 and Color3.fromRGB(40, 135, 95) or Color3.fromRGB(45, 48, 58)
    atualizarContadorUI()
    SalvarConfiguracaoDelta()
end)

btnMarinha.MouseButton1Click:Connect(function()
    Config.EntrarMarinha = not Config.EntrarMarinha
    tentativasMarinha = 0
    btnMarinha.BackgroundColor3 = Config.EntrarMarinha and Color3.fromRGB(35, 90, 175) or Color3.fromRGB(45, 48, 58)
    btnMarinha.Text = Config.EntrarMarinha and "Marinha: ON" or "Marinha: OFF"
    SalvarConfiguracaoDelta()
end)

btnSkills.MouseButton1Click:Connect(function()
    Config.SkillsInteligentes = not Config.SkillsInteligentes
    ultimoUsoSkill = {}
    btnSkills.BackgroundColor3 = Config.SkillsInteligentes and Color3.fromRGB(40, 135, 95) or Color3.fromRGB(45, 48, 58)
    btnSkills.Text = Config.SkillsInteligentes and "Skills: ON" or "Skills: OFF"
    SalvarConfiguracaoDelta()
end)

-- =========================================================
-- ALERTA
-- =========================================================
local alertaFrame = Instance.new("Frame")
alertaFrame.Size = UDim2.new(0, 280, 0, 170)
alertaFrame.Position = UDim2.new(0.5, -140, 0.25, 0)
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
    ultimoUsoSkill = {}
    btnMelee.BackgroundColor3 = Color3.fromRGB(45, 130, 230)
    btnMelee.TextColor3 = Color3.fromRGB(255, 255, 255)
    btnSword.BackgroundColor3 = Color3.fromRGB(35, 38, 48)
    btnSword.TextColor3 = Color3.fromRGB(180, 185, 200)
    SalvarConfiguracaoDelta()
end)

btnSword.MouseButton1Click:Connect(function()
    getgenv().ArmaNatal = "Sword"
    Config.ArmaNatal = "Sword"
    ultimoUsoSkill = {}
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
    ultimoUsoSkill = {}
end

lp.CharacterAdded:Connect(function(newChar)
    reconectandoAgora = false
    tentativasMarinha = 0
    ResetarEstadoParaNovoVida()
    if getgenv().AutoNatalAtivo then
        statusLbl.Text = "Status: Renascendo..."
        local hrp = newChar:WaitForChild("HumanoidRootPart", 8)
        local hum = newChar:WaitForChild("Humanoid", 8)
        if hrp and hum then
            task.wait(0.8)
            pcall(EntrarMarinha)
            if getgenv().AutoNatalAtivo then
                statusLbl.Text = "Status: Retomando farm..."
                pcall(function()
                    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
                    local commF = remotes and remotes:FindFirstChild("CommF_")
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
        if ultimoErroCompleto == "" then
            diagLbl.Text = "Mapa: " .. #lista .. " Pres. | Caixa NPCs: " .. #npcsVivos
        end

        for _, box in ipairs(lista) do
            local part = ObterBasePartReal(box)
            if part and part:IsA("BasePart") then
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
        end
    end)
    if not ok then
        DisparaAlertaErro("AtualizarESP", err)
    end
end

task.spawn(function()
    while task.wait(0.35) do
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
            local remotes = ReplicatedStorage:FindFirstChild("Remotes")
            local commF = remotes and remotes:FindFirstChild("CommF_")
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
-- MOTOR DE SKILLS: DETECTA ARMA, LÊ COOLDOWN REAL, SEM CLICK
-- =========================================================
local function PegarGuiSkills()
    local pg = lp:FindFirstChild("PlayerGui")
    local main = pg and pg:FindFirstChild("Main")
    return main and main:FindFirstChild("Skills")
end

local function PegarFrameSkill(letra)
    local skillsGui = PegarGuiSkills()
    if not skillsGui then return nil end
    for _, obj in ipairs(skillsGui:GetChildren()) do
        if obj:IsA("GuiButton") and string.upper(obj.Name) == letra then
            return obj
        end
    end
    for _, obj in ipairs(skillsGui:GetChildren()) do
        if obj:IsA("GuiButton") and string.upper(obj.Text or "") == letra then
            return obj
        end
    end
    return nil
end

local function DetectarPerfilArma(tool)
    local tip = tool and tool.ToolTip
    if tip and PERFIS_ARMA[tip] then
        return PERFIS_ARMA[tip], tip
    end
    local nome = string.lower(tool and tool.Name or "")
    if nome:find("sword") or nome:find("blade") or nome:find("saber") or nome:find("katana") then
        return PERFIS_ARMA.Sword, "Sword"
    end
    if nome:find("gun") or nome:find("pistol") or nome:find("rifle") or nome:find("bazooka") then
        return PERFIS_ARMA.Gun, "Gun"
    end
    return PERFIS_ARMA.Melee, "Melee"
end

local function SkillEmRecarga(frame)
    if not frame then return true end
    for _, d in ipairs(frame:GetDescendants()) do
        local n = string.lower(d.Name)
        if n == "cooldown" or n == "cd" or n == "cdtext" then
            if d:IsA("GuiObject") and d.Visible then return true end
            if d:IsA("TextLabel") then
                local num = tonumber(d.Text)
                if num and num > 0 then return true end
            end
            if d:IsA("ValueBase") and tonumber(d.Value) and tonumber(d.Value) > 0 then
                return true
            end
        end
    end
    return false
end

local function CooldownReal(frame, base)
    if frame then
        for _, d in ipairs(frame:GetDescendants()) do
            if d:IsA("TextLabel") then
                local num = tonumber(d.Text)
                if num and num > 0 then
                    return num + 0.35
                end
            end
        end
    end
    return base + math.random() * 0.5
end

local function DispararSkill(letra)
    local frame = PegarFrameSkill(letra)
    local code = TECLAS[letra]

    if code then
        pcall(function()
            VirtualInputManager:SendKeyEvent(true, code, false, game)
        end)
    end

    if frame and firesignal then
        pcall(function()
            firesignal(frame.MouseButton1Down)
            firesignal(frame.MouseButton1Up)
        end)
    end

    task.delay(0.06, function()
        if code then
            pcall(function()
                VirtualInputManager:SendKeyEvent(false, code, false, game)
            end)
        end
        if frame and firesignal then
            pcall(function()
                firesignal(frame.MouseButton1Click)
            end)
        end
    end)
end

local function RotacaoSkills(listaNPCs)
    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local tool = char and char:FindFirstChildOfClass("Tool")

    if not hrp or not hum or hum.Health <= 0 or #listaNPCs == 0 then
        alvoMouseCFrame = nil
        alvoMousePart = nil
        return
    end
    if not tool or tool.ToolTip ~= getgenv().ArmaNatal then
        alvoMouseCFrame = nil
        alvoMousePart = nil
        return
    end

    local alvoHrp = listaNPCs[1]:FindFirstChild("HumanoidRootPart")
    if not alvoHrp then return end

    local perfil, tipoArma = DetectarPerfilArma(tool)

    alvoMouseCFrame = cframeGrupoTravado or alvoHrp.CFrame
    alvoMousePart = alvoHrp
    cframeFlutuarTrava = CFrame.lookAt(hrp.Position, alvoMouseCFrame.Position)
    hrp.CFrame = cframeFlutuarTrava

    if ultimoErroCompleto == "" then
        diagLbl.Text = "Arma: " .. tipoArma .. " | Skill: pronta"
    end

    for _, letra in ipairs(ORDEM_SKILLS) do
        local base = perfil[letra]
        if base then
            if not getgenv().AutoNatalAtivo then break end
            if #ObterApenasNPCsDaMinhaCaixa() == 0 then break end

            local frame = PegarFrameSkill(letra)
            local chave = tipoArma .. "_" .. letra

            if frame and os.clock() >= (ultimoUsoSkill[chave] or 0) and not SkillEmRecarga(frame) then
                ultimoUsoSkill[chave] = os.clock() + CooldownReal(frame, base)
                DispararSkill(letra)
                task.wait(TEMPO_ENTRE_SKILLS)
            end
        end
    end

    task.wait(TEMPO_VOLTA)
    alvoMouseCFrame = nil
    alvoMousePart = nil
end

task.spawn(function()
    while true do
        if getgenv().AutoNatalAtivo and Config.SkillsInteligentes then
            local ok, err = pcall(function()
                local char = lp.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local npcsPerto = ObterApenasNPCsDaMinhaCaixa()

                if #npcsPerto > 0 and hrp and hum and hum.Health > 0 then
                    local alvoHrp = npcsPerto[1]:FindFirstChild("HumanoidRootPart")
                    if alvoHrp and (hrp.Position - alvoHrp.Position).Magnitude <= 25 then
                        RotacaoSkills(npcsPerto)
                    end
                else
                    alvoMouseCFrame = nil
                    alvoMousePart = nil
                end
            end)
            if not ok then
                DisparaAlertaErro("RotacaoSkills", err)
            end
            task.wait(0.1)
        else
            alvoMouseCFrame = nil
            alvoMousePart = nil
            task.wait(0.2)
        end
    end
end)

-- =========================================================
-- FAST ATTACK
-- =========================================================
task.spawn(function()
    while true do
        if getgenv().AutoNatalAtivo then
            local ok, err = pcall(function()
                local char = lp.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local tool = char and char:FindFirstChildOfClass("Tool")
                if not hrp or not hum or hum.Health <= 0 then return end

                local modules = ReplicatedStorage:FindFirstChild("Modules")
                local net = modules and modules:FindFirstChild("Net")
                local regAttack = net and net:FindFirstChild("RE/RegisterAttack")
                local regHit = net and net:FindFirstChild("RE/RegisterHit")

                if tool then
                    local remote = tool:FindFirstChild("LeftClickRemote")
                    if remote and remote:IsA("RemoteEvent") then
                        local dir = (partAlvoAtual and (partAlvoAtual.Position - hrp.Position).Unit) or Vector3.new(0, -1, 0)
                        remote:FireServer(dir, 1)
                    end
                end

                local npcsDaCaixa = ObterApenasNPCsDaMinhaCaixa()
                if #npcsDaCaixa > 0 and regAttack and regHit then
                    local alvo1 = npcsDaCaixa[1]:FindFirstChild("HumanoidRootPart")
                    local outros = {}
                    for i = 2, #npcsDaCaixa do
                        local p = npcsDaCaixa[i]:FindFirstChild("HumanoidRootPart")
                        if p then table.insert(outros, {npcsDaCaixa[i], p}) end
                    end
                    regAttack:FireServer(0)
                    if alvo1 then
                        regHit:FireServer(alvo1, outros)
                    end
                end

                if boxAlvoAtual and partAlvoAtual then
                    if regAttack and regHit then
                        local todasPecas = {}
                        for _, desc in ipairs(boxAlvoAtual:GetDescendants()) do
                            if desc:IsA("BasePart") and desc ~= partAlvoAtual then
                                table.insert(todasPecas, {boxAlvoAtual, desc})
                            end
                        end
                        regAttack:FireServer(0)
                        regHit:FireServer(partAlvoAtual, todasPecas)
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
                DisparaAlertaErro("SilentFastAttack", err)
            end
            task.wait(0.015)
        else
            task.wait(0.08)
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
        if not getgenv().AutoNatalAtivo or trocandoServidorAgora then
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
                    statusLbl.Text = "Status: " .. #listaNPCs .. " NPCs Parados (Batendo)"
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

                if Config.AutoHop20 and Config.PresentesNoServerAtual >= META_PRESENTES_HOP then
                    statusLbl.Text = "Status: 20 Presentes! Trocando Server..."
                    task.wait(0.6)
                    Hop()
                    return
                end
                return
            end

            if Config.AutoHop20 and Config.PresentesNoServerAtual >= META_PRESENTES_HOP then
                statusLbl.Text = "Status: 20 Presentes! Trocando Server..."
                task.wait(0.6)
                Hop()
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
                    statusLbl.Text = "Status: Quebrando (" .. string.format("%.1f", tick() - tempoInicioPresente) .. "s / 2.3s)"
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
        tentativasMarinha = 0
        ultimoUsoSkill = {}
        ResetarEstadoParaNovoVida()
        stroke.Color = Color3.fromRGB(55, 65, 85)
        diagLbl.TextColor3 = Color3.fromRGB(255, 190, 110)
        btn.Text = "DESLIGAR FARM"
        btn.BackgroundColor3 = Color3.fromRGB(35, 165, 85)
        statusLbl.Text = "Status: Iniciando..."
        AtualizarLocaisEEsp()
        task.spawn(EntrarMarinha)
    else
        ResetarEstadoParaNovoVida()
        npcsDaMinhaCaixa = {}
        btn.Text = "LIGAR FARM"
        btn.BackgroundColor3 = Color3.fromRGB(185, 45, 55)
        statusLbl.Text = "Status: Parado (Salvo no Delta)"
        for obj, bb in pairs(espMap) do
            if bb then bb:Destroy() end
        end
        espMap = {}
    end
end)

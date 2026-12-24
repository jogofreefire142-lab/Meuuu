-- ============================================================================
-- FROST CORE V1 - BLOX FRUITS - DELTA EDITION (MOBILE)
-- Base construida para Android/Delta: arraste por toque, botoes grandes,
-- tudo em pcall, sem depender de teclado.
--
-- Modulos: Anti-AFK | Auto-Time | Auto-Haki | Motor de voo seguro |
--          Combate (RegisterHit) | Auto-Missao com entrega | Auto-Bau |
--          Fruit Finder | Radar | HUD (Lv/Beli/Frag/Ping/FPS) | Server Hop
-- ============================================================================

local G = (getgenv and getgenv()) or _G
local function Notificar(titulo, texto, dur)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = tostring(titulo), Text = tostring(texto), Duration = dur or 3
        })
    end)
end

if G.FrostCore_Ativo then
    if type(G.FrostCoreReload) == "function" then
        pcall(G.FrostCoreReload); Notificar("Frost Core", "Interface recarregada.", 2); return
    end
    Notificar("Frost Core", "Ja esta ativo. Use o X para fechar.", 3)
    return
end
G.FrostCore_Ativo = true

if not game:IsLoaded() then game.Loaded:Wait() end

-- 0. CAPACIDADES DO EXECUTOR ------------------------------------------------
local Cap = {
    fs = (type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"),
    hui = (type(gethui) == "function"),
    fflag = (type(setfflag) == "function"),
    prompt = (type(fireproximityprompt) == "function"),
    touch = (type(firetouchinterest) == "function"),
    executor = (type(identifyexecutor) == "function") and select(1, pcall(identifyexecutor)) or "desconhecido"
}

-- 1. SERVICOS ---------------------------------------------------------------
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local VirtualUser = game:GetService("VirtualUser")
local VIM = game:GetService("VirtualInputManager")
local UIS = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local Stats = game:GetService("Stats")
local LocalPlayer = Players.LocalPlayer

local Remotes = ReplicatedStorage:WaitForChild("Remotes", 20)
local CommF = Remotes and Remotes:WaitForChild("CommF_", 20)

-- 2. CONFIG ----------------------------------------------------------------
local Pasta, Arquivo = "FrostCore", "FrostCore/config.json"

local Padrao = {
    AutoMissao = false,
    AutoBau = false,
    FruitFinder = false,
    AutoHaki = true,
    AutoTime = true,
    ModoFastAtk = "OFF",
    ModoSeguro = true,
    VelAtiva = false,
    Velocidade = 60,
    Pulo = 70,
    TweenVel = 260,
    Altitude = 14,
    RaioBusca = 260,
    AutoEntrega = true,
    OcultarJogadores = false,
    VisaoCurta = true,
    HudAtivo = true,
    Aba = "Farm"
}
local Config = {}
for k, v in pairs(Padrao) do Config[k] = v end

local function Salvar()
    if not Cap.fs then return end
    pcall(function()
        if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(Pasta) then
            makefolder(Pasta)
        end
        writefile(Arquivo, HttpService:JSONEncode(Config))
    end)
end

pcall(function()
    if Cap.fs and isfile(Arquivo) then
        local d = HttpService:JSONDecode(readfile(Arquivo))
        if type(d) == "table" then
            for k, v in pairs(d) do
                if Padrao[k] ~= nil and type(v) == type(Padrao[k]) then Config[k] = v end
            end
        end
    end
end)

-- 3. ANTI-AFK / TIME / HAKI -------------------------------------------------
LocalPlayer.Idled:Connect(function()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
        local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if h then h.Jump = true end
    end)
end)

task.spawn(function()
    while task.wait(4) do
        if Config.AutoTime and CommF then
            pcall(function() CommF:InvokeServer("SetTeam", "Pirates") end)
        end
    end
end)

local function Haki()
    if not Config.AutoHaki or not CommF then return end
    local c = LocalPlayer.Character
    if c and not c:FindFirstChild("HasBuso") then
        pcall(function() CommF:InvokeServer("Buso") end)
    end
end

-- 4. PERFORMANCE (LEVE PARA MOBILE) -----------------------------------------
local function Otimizar()
    if Cap.fflag then
        local fl = {
            ["DFIntDebugFRMQualityLevelOverride"] = "1",
            ["FIntDebugForceMSAASamples"] = "0",
            ["DFIntTextureQualityOverride"] = "0",
            ["DFFlagTextureQualityOverrideEnabled"] = "True",
            ["FIntFRMMaxGrassDistance"] = "0",
            ["FIntFRMMinGrassDistance"] = "0"
        }
        for k, v in pairs(fl) do pcall(setfflag, k, v) end
    end
    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level01
        settings().Physics.AllowSleep = true
    end)
    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.Technology = Enum.Technology.Voxel
        Lighting.FogEnd = Config.VisaoCurta and 1200 or 100000
        Lighting.FogStart = Config.VisaoCurta and 900 or 100000
    end)
    for _, v in ipairs(Lighting:GetChildren()) do
        if v:IsA("PostEffect") or v:IsA("Atmosphere") or v:IsA("Clouds") then
            pcall(function() v:Destroy() end)
        end
    end
    local terr = workspace:FindFirstChildOfClass("Terrain")
    if terr then pcall(function() terr.Decoration = false terr.WaterWaveSize = 0 end) end
end
Otimizar()

local function OtimizarObjeto(o)
    pcall(function()
        if o:IsA("BasePart") then
            o.Material = Enum.Material.SmoothPlastic
            o.CastShadow = false
            o.Reflectance = 0
        elseif o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Smoke") or o:IsA("Fire") then
            if o.Name ~= "FrostBeam" then o.Enabled = false end
        elseif o:IsA("PointLight") or o:IsA("SpotLight") or o:IsA("SurfaceLight") then
            o.Enabled = false
        elseif o:IsA("BillboardGui") then
            local n = o.Name:lower()
            if n:find("damage") or n:find("hit") then o.Enabled = false end
        end
    end)
end

task.spawn(function()
    local lista = workspace:GetDescendants()
    for i = 1, #lista do
        OtimizarObjeto(lista[i])
        if i % 400 == 0 then task.wait() end
    end
end)

local Fila = {}
workspace.DescendantAdded:Connect(function(o) Fila[#Fila + 1] = o end)
task.spawn(function()
    while task.wait(0.3) do
        if #Fila > 0 then
            local lote = Fila; Fila = {}
            for i = 1, #lote do OtimizarObjeto(lote[i]) end
        end
    end
end)

-- 5. PERSONAGEM -------------------------------------------------------------
local function Char() return LocalPlayer.Character end
local function Hum() local c = Char() return c and c:FindFirstChildOfClass("Humanoid") end
local function Root() local c = Char() return c and c:FindFirstChild("HumanoidRootPart") end
local function Vivo() local h = Hum() return h and h.Health > 0 end
local function Nivel()
    local ok, v = pcall(function() return LocalPlayer.Data.Level.Value end)
    return ok and v or 0
end

RunService.Heartbeat:Connect(function()
    if not Config.VelAtiva then return end
    local h = Hum()
    if h then
        h.WalkSpeed = math.clamp(tonumber(Config.Velocidade) or 60, 1, 350)
        h.UseJumpPower = true
        h.JumpPower = math.clamp(tonumber(Config.Pulo) or 70, 1, 300)
    end
end)

-- 6. MOTOR DE VOO -----------------------------------------------------------
local Status = "Aguardando."
local TweenAtual, BodyVel = nil, nil
local ColisaoOrig = {}
local UltimaAcao = tick()

local function RestaurarColisao()
    for p, v in pairs(ColisaoOrig) do
        if p.Parent then pcall(function() p.CanCollide = v end) end
    end
    ColisaoOrig = {}
end

local function Flutuar()
    local c, r = Char(), Root()
    if not r then return end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") then
            if ColisaoOrig[p] == nil then ColisaoOrig[p] = p.CanCollide end
            p.CanCollide = false
        end
    end
    if not BodyVel or not BodyVel.Parent then
        BodyVel = Instance.new("BodyVelocity")
        BodyVel.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        BodyVel.Velocity = Vector3.zero
        BodyVel.Parent = r
    end
end

local function PararVoo()
    if TweenAtual then pcall(function() TweenAtual:Cancel() end) TweenAtual = nil end
    if BodyVel then pcall(function() BodyVel:Destroy() end) BodyVel = nil end
end

local function Pousar() PararVoo() RestaurarColisao() end

local function Voar(cf, vel, limite)
    local r = Root()
    if not r then return false end
    local h = Hum()
    if h and h.Sit then pcall(function() h.Sit = false end) task.wait(0.12) end

    PararVoo()
    local d = (r.Position - cf.Position).Magnitude
    if d < 4 then Flutuar() pcall(function() r.CFrame = cf end) return true end

    Flutuar()
    local v = math.clamp(tonumber(vel) or tonumber(Config.TweenVel) or 260, 100, 400)
    if Config.ModoSeguro then v = math.min(v, 300) end
    local t = math.max(d / v, 0.08)
    local tw = TweenService:Create(r, TweenInfo.new(t, Enum.EasingStyle.Linear), {CFrame = cf})
    TweenAtual = tw
    tw:Play()
    local fim = tick() + (limite or t + 6)
    while TweenAtual == tw and tick() < fim and r.Parent and tw.PlaybackState == Enum.PlaybackState.Playing do
        task.wait(0.05)
    end
    if TweenAtual == tw then TweenAtual = nil end
    UltimaAcao = tick()
    return r.Parent ~= nil
end

task.spawn(function()
    while task.wait(1) do
        local ocupado = Config.AutoMissao or Config.AutoBau or Config.FruitFinder
        if not ocupado and tick() - UltimaAcao > 2.5 and BodyVel then Pousar() end
    end
end)

LocalPlayer.CharacterAdded:Connect(function()
    ColisaoOrig = {}; PararVoo(); task.wait(0.5); Haki()
end)

-- 7. BUSCA ESPACIAL ---------------------------------------------------------
local function Partes(raio)
    local r = Root()
    if not r then return {} end
    local op = OverlapParams.new()
    op.FilterType = Enum.RaycastFilterType.Exclude
    op.FilterDescendantsInstances = {Char()}
    local ok, res = pcall(function() return workspace:GetPartBoundsInRadius(r.Position, raio, op) end)
    return (ok and res) or {}
end

local function AcharNPC(nome, raio)
    local r = Root()
    local melhor, menor = nil, raio or math.huge
    local pasta = workspace:FindFirstChild("Characters")
    if not pasta then return nil end
    for _, npc in ipairs(pasta:GetChildren()) do
        if npc.Name:lower():find(nome:lower(), 1, true) then
            local p = npc:FindFirstChild("HumanoidRootPart") or npc.PrimaryPart
            if p then
                local d = r and (p.Position - r.Position).Magnitude or 0
                if d < menor then menor = d; melhor = npc end
            end
        end
    end
    return melhor
end

local function Inimigos(alcance, max, filtro)
    local r = Root()
    if not r then return {} end
    local pasta = workspace:FindFirstChild("Enemies")
    if not pasta then return {} end
    local lista = {}
    for _, e in ipairs(pasta:GetChildren()) do
        local h = e:FindFirstChildOfClass("Humanoid")
        local er = e:FindFirstChild("HumanoidRootPart")
        if h and h.Health > 0 and er then
            if not filtro or e.Name:lower():find(filtro:lower(), 1, true) then
                local d = (er.Position - r.Position).Magnitude
                if d <= alcance then lista[#lista + 1] = {m = e, p = er, d = d} end
            end
        end
    end
    table.sort(lista, function(a, b) return a.d < b.d end)
    local saida = {}
    for i = 1, math.min(#lista, max) do saida[i] = lista[i] end
    return saida
end

-- 8. INTERACAO --------------------------------------------------------------
local function Interagir(obj)
    if not obj then return end
    local alvos = {obj}
    if type(obj) == "number" then alvos = Partes(obj) end
    for _, p in ipairs(alvos) do
        for _, d in ipairs(p:GetDescendants()) do
            if d:IsA("ProximityPrompt") then
                pcall(function()
                    if Cap.prompt then fireproximityprompt(d)
                    else d:InputHoldBegin() task.wait(0.1) d:InputHoldEnd() end
                end)
            elseif d:IsA("ClickDetector") then
                pcall(function() if fireclickdetector then fireclickdetector(d) end end)
            end
        end
    end
end

local function ClicarTexto(padroes, timeout)
    local fim = tick() + (timeout or 4)
    repeat
        for _, g in ipairs(LocalPlayer.PlayerGui:GetDescendants()) do
            if (g:IsA("TextButton") or g:IsA("ImageButton")) and g.Visible and g.AbsoluteSize.Magnitude > 0 then
                local txt = (g:IsA("TextButton") and g.Text or g.Name):lower()
                for _, p in ipairs(padroes) do
                    if txt:find(p, 1, true) then
                        local pos = g.AbsolutePosition + g.AbsoluteSize / 2
                        local ok = pcall(function()
                            VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0)
                            task.wait(0.05)
                            VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 0)
                        end)
                        if ok then return true end
                    end
                end
            end
        end
        task.wait(0.2)
    until tick() > fim
    return false
end

-- 9. COMBATE ----------------------------------------------------------------
local RegAtk, RegHit
pcall(function()
    local net = ReplicatedStorage:FindFirstChild("Modules")
    net = net and net:FindFirstChild("Net")
    if net then
        RegAtk = net:FindFirstChild("RE/RegisterAttack")
        RegHit = net:FindFirstChild("RE/RegisterHit")
    end
end)

local function Arma()
    local c = LocalPlayer.Character
    local bp = LocalPlayer:FindFirstChild("Backpack")
    if not c or not bp then return nil end
    Haki()
    local eq = c:FindFirstChildOfClass("Tool")
    if eq and (eq.ToolTip == "Melee" or eq.ToolTip == "Sword") then return eq end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and (t.ToolTip == "Melee" or t.ToolTip == "Sword") then
            pcall(function() c.Humanoid:EquipTool(t) end)
            return t
        end
    end
    return eq
end

local function Golpe(modo)
    local c, r = Char(), Root()
    if not c or not r or not RegAtk or not RegHit then return false end
    local alcance = (modo == "V1") and 70 or 34
    local max = (modo == "V1") and 8 or 2
    local lista = Inimigos(alcance, max)
    local t = c:FindFirstChildOfClass("Tool")
    if t then
        pcall(function()
            local cd = t:FindFirstChild("Cooldown")
            if cd then cd.Value = 0 end
            t:Activate()
        end)
    end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:Button1Down(Vector2.new(500, 500))
        VirtualUser:Button1Up(Vector2.new(500, 500))
    end)
    if #lista == 0 then return false end
    local hits = {}
    for i = 1, #lista do hits[i] = {lista[i].m, lista[i].p} end
    pcall(function()
        RegAtk:FireServer(0)
        RegHit:FireServer(lista[1].p, hits)
    end)
    return true
end

local UltimoGolpe = 0
RunService.Heartbeat:Connect(function()
    if Config.ModoFastAtk == "OFF" then return end
    if tick() - UltimoGolpe < 0.08 then return end
    UltimoGolpe = tick()
    Golpe(Config.ModoFastAtk)
end)

-- 10. LEITOR DE MISSAO ------------------------------------------------------
local function LerMissao()
    local ok, dados = pcall(function()
        local main = LocalPlayer.PlayerGui:FindFirstChild("Main")
        local q = main and main:FindFirstChild("Quest")
        if not q or not q.Visible then return nil end
        local cont = q:FindFirstChild("Container")
        if not cont then return nil end
        local tit = cont:FindFirstChild("QuestTitle")
        local desc = cont:FindFirstChild("QuestDescription")
        if not tit then return nil end
        local qtd = tonumber(tit.Text:match("(%d+)"))
        local nome = tit.Text:gsub("^%s*Defeat%s+%d+%s*", "")
        nome = nome:gsub("%s*%[.-%]%s*$", ""):gsub("^%s+", ""):gsub("%s+$", "")
        local npc = desc and desc.Text:match("^[^\n]+") or ""
        npc = npc:gsub("%s*Quest%s*$", ""):gsub("^%s+", ""):gsub("%s+$", "")
        return {nome = nome, qtd = qtd or 0, npc = npc}
    end)
    return ok and dados or nil
end

local Missoes = {
    {lv = 5, npc = "Bandit"}, {lv = 15, npc = "Monkey"}, {lv = 30, npc = "Gorilla"},
    {lv = 40, npc = "Pirate"}, {lv = 55, npc = "Brute"}, {lv = 75, npc = "Desert Bandit"},
    {lv = 90, npc = "Snow Bandit"}, {lv = 105, npc = "Snowman"}, {lv = 120, npc = "Marine"},
    {lv = 145, npc = "Sky Bandit"}, {lv = 165, npc = "Dark Master"}, {lv = 190, npc = "Prisoner"},
    {lv = 210, npc = "Dangerous Prisoner"}, {lv = 235, npc = "Military Soldier"},
    {lv = 260, npc = "Military Spy"}, {lv = 285, npc = "Fishman Warrior"},
    {lv = 310, npc = "Fishman Commando"}
}

local function MissaoDoNivel()
    local nv = Nivel()
    local escolhida
    for _, m in ipairs(Missoes) do
        if nv >= m.lv - 5 then escolhida = m end
    end
    return escolhida
end

-- 11. AUTO-MISSAO -----------------------------------------------------------
local AlvoNome, AlvoQtd, Kills = nil, 0, 0

task.spawn(function()
    while task.wait(0.25) do
        if not Config.AutoMissao or not Vivo() then continue end
        pcall(function()
            local q = LerMissao()
            if q and q.nome and q.nome ~= "" then
                AlvoNome, AlvoQtd = q.nome, q.qtd
                if q.qtd > 0 then Kills = 0 end

                if q.qtd <= 0 and Config.AutoEntrega and q.npc and q.npc ~= "" then
                    Status = "Entregando: " .. q.npc
                    local npc = AcharNPC(q.npc, 4000)
                    if npc then
                        local p = npc:FindFirstChild("HumanoidRootPart") or npc.PrimaryPart
                        if p then
                            Voar(p.CFrame * CFrame.new(0, 2, 4))
                            Pousar()
                            task.wait(0.3)
                            Interagir(npc)
                            ClicarTexto({"reward", "recompensa", "concluir", "complete"}, 3)
                            task.wait(0.9)
                        end
                    end
                    return
                end

                local lista = Inimigos(Config.RaioBusca, 1, q.nome)
                if lista[1] then
                    Status = string.format("Matando %s (%d restantes)", q.nome, q.qtd)
                    Arma()
                    Voar(lista[1].p.CFrame * CFrame.new(0, Config.Altitude, 0))
                    Golpe("V1")
                else
                    Status = "Procurando " .. q.nome
                    local proximo = Inimigos(4000, 1, q.nome)
                    if proximo[1] then
                        Voar(proximo[1].p.CFrame * CFrame.new(0, Config.Altitude, 0), 320)
                    end
                end
            else
                local m = MissaoDoNivel()
                if m then
                    Status = "Pegando missao: " .. m.npc
                    local npc = AcharNPC(m.npc, 4000)
                    if npc then
                        local p = npc:FindFirstChild("HumanoidRootPart") or npc.PrimaryPart
                        if p then
                            Voar(p.CFrame * CFrame.new(0, 2, 4))
                            Pousar()
                            task.wait(0.3)
                            Interagir(npc)
                            ClicarTexto({"quest", "missao", "aceitar", "accept"}, 3)
                            task.wait(0.9)
                        end
                    else
                        Status = "NPC nao encontrado: " .. m.npc
                    end
                else
                    Status = "Nivel baixo demais para a tabela."
                end
            end
        end)
    end
end)

-- 12. AUTO-BAU --------------------------------------------------------------
task.spawn(function()
    while task.wait(0.35) do
        if not Config.AutoBau or not Vivo() then continue end
        pcall(function()
            local alvo
            for _, o in ipairs(Partes(Config.RaioBusca)) do
                local n = o.Name:lower()
                if n:find("chest") or n:find("bau") then alvo = o break end
            end
            if alvo then
                Status = "Abrindo bau"
                Voar(alvo.CFrame)
                if Cap.touch then
                    local r = Root()
                    if r then
                        pcall(function() firetouchinterest(r, alvo, 0) end)
                        task.wait(0.06)
                        pcall(function() firetouchinterest(r, alvo, 1) end)
                    end
                end
                task.wait(0.25)
            end
        end)
    end
end)

-- 13. FRUIT FINDER ----------------------------------------------------------
local FrutasVistas = {}

local function PrecoFruta(nome)
    for _, f in ipairs(workspace:GetDescendants()) do
        if f:IsA("Model") and f.Name:lower():find("fruit") then
            local h = f:FindFirstChildWhichIsA("BasePart")
            if h then return f, h end
        end
    end
    return nil
end

task.spawn(function()
    while task.wait(2) do
        if not Config.FruitFinder or not Vivo() then continue end
        pcall(function()
            local r = Root()
            if not r then return end
            for _, o in ipairs(Partes(Config.RaioBusca)) do
                local n = o.Name:lower()
                if n:find("fruit") and not FrutasVistas[o] then
                    FrutasVistas[o] = tick()
                    Notificar("Fruta encontrada", o.Name .. " (" .. math.floor((o.Position - r.Position).Magnitude) .. " studs)", 5)
                    Voar(o.CFrame)
                    if Cap.touch then
                        pcall(function() firetouchinterest(r, o, 0) end)
                        task.wait(0.05)
                        pcall(function() firetouchinterest(r, o, 1) end)
                    end
                end
            end
            for o, t in pairs(FrutasVistas) do
                if not o.Parent or tick() - t > 90 then FrutasVistas[o] = nil end
            end
        end)
    end
end)

-- 14. SERVER HOP ------------------------------------------------------------
local function Hop()
    Notificar("Server Hop", "Procurando servidor...", 4)
    pcall(function()
        local url = ("https://games.roblox.com/v1/games/%d/servers/Public?limit=100"):format(game.PlaceId)
        local raw = game:HttpGet(url)
        local data = HttpService:JSONDecode(raw)
        local lista = {}
        for _, s in ipairs(data.data or {}) do
            if s.playing < s.maxPlayers and s.id ~= game.JobId then lista[#lista + 1] = s.id end
        end
        if #lista == 0 then Notificar("Server Hop", "Nenhum servidor livre.", 4) return end
        TeleportService:TeleportToPlaceInstance(game.PlaceId, lista[math.random(1, #lista)], LocalPlayer)
    end)
end

-- 15. UI --------------------------------------------------------------------
local ParentUI = (Cap.hui and select(2, pcall(gethui))) or CoreGui
for _, v in ipairs(ParentUI:GetChildren()) do
    if v.Name == "FrostCoreUI" then pcall(function() v:Destroy() end) end
end

local Gui = Instance.new("ScreenGui")
Gui.Name = "FrostCoreUI"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.DisplayOrder = 999
Gui.Parent = ParentUI

local function Arrastavel(frame, alca)
    local arrastando, ini, pos0 = false, nil, nil
    alca.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            arrastando, ini, pos0 = true, i.Position, frame.Position
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if arrastando and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
            local d = i.Position - ini
            frame.Position = UDim2.new(pos0.X.Scale, pos0.X.Offset + d.X, pos0.Y.Scale, pos0.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            arrastando = false
        end
    end)
end

local Pill = Instance.new("TextButton")
Pill.Size = UDim2.new(0, 132, 0, 34)
Pill.Position = UDim2.new(0, 14, 0, 120)
Pill.BackgroundColor3 = Color3.fromRGB(14, 20, 30)
Pill.TextColor3 = Color3.fromRGB(0, 220, 255)
Pill.Font = Enum.Font.GothamBold
Pill.TextSize = 12
Pill.Text = "FROST CORE | 60"
Pill.Parent = Gui
Instance.new("UICorner", Pill).CornerRadius = UDim.new(0, 9)

local Janela = Instance.new("Frame")
Janela.Size = UDim2.new(0, 400, 0, 300)
Janela.Position = UDim2.new(0.5, -200, 0.5, -150)
Janela.BackgroundColor3 = Color3.fromRGB(12, 16, 24)
Janela.Visible = false
Janela.Parent = Gui
Instance.new("UICorner", Janela).CornerRadius = UDim.new(0, 12)

local Cab = Instance.new("Frame")
Cab.Size = UDim2.new(1, 0, 0, 38)
Cab.BackgroundColor3 = Color3.fromRGB(18, 25, 37)
Cab.Parent = Janela
Instance.new("UICorner", Cab).CornerRadius = UDim.new(0, 12)

local Titulo = Instance.new("TextLabel")
Titulo.Size = UDim2.new(1, -50, 1, 0)
Titulo.Position = UDim2.new(0, 12, 0, 0)
Titulo.BackgroundTransparency = 1
Titulo.TextXAlignment = Enum.TextXAlignment.Left
Titulo.TextColor3 = Color3.new(1, 1, 1)
Titulo.Font = Enum.Font.GothamBold
Titulo.TextSize = 13
Titulo.Text = "FROST CORE  •  DELTA"
Titulo.Parent = Cab

local Fechar = Instance.new("TextButton")
Fechar.Size = UDim2.new(0, 30, 0, 30)
Fechar.Position = UDim2.new(1, -36, 0, 4)
Fechar.BackgroundColor3 = Color3.fromRGB(190, 45, 55)
Fechar.TextColor3 = Color3.new(1, 1, 1)
Fechar.Font = Enum.Font.GothamBold
Fechar.TextSize = 14
Fechar.Text = "X"
Fechar.Parent = Cab
Instance.new("UICorner", Fechar).CornerRadius = UDim.new(0, 7)
Fechar.MouseButton1Click:Connect(function() Janela.Visible = false end)

local pillIni
Pill.MouseButton1Down:Connect(function() pillIni = Pill.AbsolutePosition end)
Pill.MouseButton1Click:Connect(function()
    if pillIni and (Pill.AbsolutePosition - pillIni).Magnitude > 6 then return end
    Janela.Visible = not Janela.Visible
end)
Arrastavel(Janela, Cab)

local Menu = Instance.new("Frame")
Menu.Size = UDim2.new(0, 96, 1, -44)
Menu.Position = UDim2.new(0, 6, 0, 42)
Menu.BackgroundColor3 = Color3.fromRGB(16, 22, 33)
Menu.Parent = Janela
Instance.new("UICorner", Menu).CornerRadius = UDim.new(0, 8)

local Corpo = Instance.new("Frame")
Corpo.Size = UDim2.new(1, -114, 1, -44)
Corpo.Position = UDim2.new(0, 108, 0, 42)
Corpo.BackgroundColor3 = Color3.fromRGB(16, 22, 33)
Corpo.Parent = Janela
Instance.new("UICorner", Corpo).CornerRadius = UDim.new(0, 8)

local Paginas, Botoes = {}, {}
local function TrocarAba(nome)
    for n, p in pairs(Paginas) do p.Visible = (n == nome) end
    for n, b in pairs(Botoes) do
        b.BackgroundColor3 = (n == nome) and Color3.fromRGB(0, 140, 235) or Color3.fromRGB(26, 34, 50)
    end
    Config.Aba = nome
end

for i, nome in ipairs({"Farm", "Extra", "Fps"}) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -10, 0, 40)
    b.Position = UDim2.new(0, 5, 0, 6 + (i - 1) * 46)
    b.BackgroundColor3 = Color3.fromRGB(26, 34, 50)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.Text = nome
    b.Parent = Menu
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    Botoes[nome] = b
    b.MouseButton1Click:Connect(function() TrocarAba(nome) end)

    local pg = Instance.new("ScrollingFrame")
    pg.Size = UDim2.new(1, -10, 1, -10)
    pg.Position = UDim2.new(0, 5, 0, 5)
    pg.BackgroundTransparency = 1
    pg.ScrollBarThickness = 3
    pg.CanvasSize = UDim2.new(0, 0, 0, 460)
    pg.Visible = false
    pg.Parent = Corpo
    Paginas[nome] = pg
end

local Refreshers = {}
local function Refresh() for _, f in pairs(Refreshers) do pcall(f) end end

local function Toggle(pai, y, texto, chave, cb)
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, -8, 0, 42)
    row.Position = UDim2.new(0, 4, 0, y)
    row.BackgroundColor3 = Color3.fromRGB(24, 32, 47)
    row.Text = ""
    row.Parent = pai
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -78, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = Color3.fromRGB(235, 240, 250)
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 11
    lbl.TextWrapped = true
    lbl.Text = texto
    lbl.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 62, 0, 28)
    btn.Position = UDim2.new(1, -70, 0, 7)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.Text = ""
    btn.Parent = row
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local function Att()
        btn.BackgroundColor3 = Config[chave] and Color3.fromRGB(0, 185, 110) or Color3.fromRGB(58, 66, 84)
        btn.TextColor3 = Color3.new(1, 1, 1)
        btn.Text = Config[chave] and "ON" or "OFF"
    end
    Refreshers[chave] = Att
    Att()

    btn.MouseButton1Click:Connect(function()
        Config[chave] = not Config[chave]
        Salvar(); Att()
        if cb then pcall(cb, Config[chave]) end
        Refresh()
    end)
end

local function Numero(pai, y, texto, chave, min, max, passo)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 42)
    row.Position = UDim2.new(0, 4, 0, y)
    row.BackgroundColor3 = Color3.fromRGB(24, 32, 47)
    row.Parent = pai
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0, 130, 1, 0)
    lbl.Position = UDim2.new(0, 8, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = Color3.fromRGB(235, 240, 250)
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 11
    lbl.Text = texto
    lbl.Parent = row

    local menos = Instance.new("TextButton")
    menos.Size = UDim2.new(0, 30, 0, 28)
    menos.Position = UDim2.new(1, -132, 0, 7)
    menos.BackgroundColor3 = Color3.fromRGB(48, 56, 74)
    menos.TextColor3 = Color3.new(1, 1, 1)
    menos.Font = Enum.Font.GothamBold
    menos.Text = "-"
    menos.Parent = row
    Instance.new("UICorner", menos).CornerRadius = UDim.new(0, 6)

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0, 56, 0, 28)
    box.Position = UDim2.new(1, -98, 0, 7)
    box.BackgroundColor3 = Color3.fromRGB(14, 19, 28)
    box.TextColor3 = Color3.fromRGB(0, 225, 255)
    box.Font = Enum.Font.GothamBold
    box.TextSize = 12
    box.Text = tostring(Config[chave])
    box.Parent = row
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)

    local mais = Instance.new("TextButton")
    mais.Size = UDim2.new(0, 30, 0, 28)
    mais.Position = UDim2.new(1, -36, 0, 7)
    mais.BackgroundColor3 = Color3.fromRGB(0, 140, 235)
    mais.TextColor3 = Color3.new(1, 1, 1)
    mais.Font = Enum.Font.GothamBold
    mais.Text = "+"
    mais.Parent = row
    Instance.new("UICorner", mais).CornerRadius = UDim.new(0, 6)

    local function Setar(v)
        local n = tonumber(v)
        if not n then box.Text = tostring(Config[chave]) return end
        n = math.clamp(math.floor(n), min, max)
        Config[chave] = n
        box.Text = tostring(n)
        Salvar()
    end
    menos.MouseButton1Click:Connect(function() Setar(Config[chave] - passo) end)
    mais.MouseButton1Click:Connect(function() Setar(Config[chave] + passo) end)
    box.FocusLost:Connect(function() Setar(box.Text) end)
end

local function Botao(pai, y, texto, cor, acao)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -8, 0, 42)
    b.Position = UDim2.new(0, 4, 0, y)
    b.BackgroundColor3 = cor
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.Text = texto
    b.Parent = pai
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    b.MouseButton1Click:Connect(function() pcall(acao) end)
    return b
end

-- HUD
local Hud = Instance.new("Frame")
Hud.Size = UDim2.new(0, 178, 0, 82)
Hud.Position = UDim2.new(0, 14, 0, 160)
Hud.BackgroundColor3 = Color3.fromRGB(12, 16, 24)
Hud.BackgroundTransparency = 0.15
Hud.Visible = Config.HudAtivo
Hud.Parent = Gui
Instance.new("UICorner", Hud).CornerRadius = UDim.new(0, 9)

local HudTexto = Instance.new("TextLabel")
HudTexto.Size = UDim2.new(1, -12, 1, -8)
HudTexto.Position = UDim2.new(0, 6, 0, 4)
HudTexto.BackgroundTransparency = 1
HudTexto.TextXAlignment = Enum.TextXAlignment.Left
HudTexto.TextYAlignment = Enum.TextYAlignment.Top
HudTexto.TextColor3 = Color3.fromRGB(0, 255, 170)
HudTexto.Font = Enum.Font.Code
HudTexto.TextSize = 11
HudTexto.Text = "carregando..."
HudTexto.Parent = Hud

local function LerBeli()
    local ok, v = pcall(function() return LocalPlayer.Data.Beli.Value end)
    if ok and v then return v end
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    local b = ls and ls:FindFirstChild("Beli")
    return b and b.Value or 0
end

local function LerFrag()
    local ok, v = pcall(function() return LocalPlayer.Data.Fragments.Value end)
    return ok and v or 0
end

local fps = 0
RunService.RenderStepped:Connect(function() fps += 1 end)

task.spawn(function()
    while task.wait(1) do
        Pill.Text = "FROST CORE | " .. fps
        local ping = 0
        pcall(function()
            ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
        end)
        HudTexto.Text = string.format("Lv %d   Beli %s\nFrag %s\nPing %d   FPS %d\n%s",
            Nivel(), tostring(math.floor(LerBeli())), tostring(math.floor(LerFrag())), ping, fps, Status)
        fps = 0
    end
end)

-- PAGINA FARM
local pgFarm = Paginas["Farm"]
Toggle(pgFarm, 4, "Auto-Missao (aceita, mata e entrega)", "AutoMissao", function(v)
    if v then Config.AutoBau = false; Config.ModoFastAtk = "V1" end
end)
Toggle(pgFarm, 50, "Entregar missao automaticamente", "AutoEntrega")
Toggle(pgFarm, 96, "Auto-Bau", "AutoBau", function(v) if v then Config.AutoMissao = false end end)
Toggle(pgFarm, 142, "Auto-Haki (Buso)", "AutoHaki")
Toggle(pgFarm, 188, "Modo Seguro (anti-reset)", "ModoSeguro")
Numero(pgFarm, 234, "Raio de busca:", "RaioBusca", 60, 600, 20)
Numero(pgFarm, 280, "Altitude de farm:", "Altitude", 0, 50, 2)

local btnAtk = Instance.new("TextButton")
btnAtk.Size = UDim2.new(1, -8, 0, 42)
btnAtk.Position = UDim2.new(0, 4, 0, 326)
btnAtk.Font = Enum.Font.GothamBold
btnAtk.TextSize = 11
btnAtk.Parent = pgFarm
Instance.new("UICorner", btnAtk).CornerRadius = UDim.new(0, 7)

local function AttAtk()
    if Config.ModoFastAtk == "OFF" then
        btnAtk.BackgroundColor3 = Color3.fromRGB(58, 66, 84)
        btnAtk.Text = "Fast Attack: OFF"
    elseif Config.ModoFastAtk == "V1" then
        btnAtk.BackgroundColor3 = Color3.fromRGB(0, 185, 110)
        btnAtk.Text = "Fast Attack: V1 (FARM)"
    else
        btnAtk.BackgroundColor3 = Color3.fromRGB(225, 155, 0)
        btnAtk.TextColor3 = Color3.fromRGB(15, 15, 15)
        btnAtk.Text = "Fast Attack: V2 (CURTO)"
    end
    btnAtk.TextColor3 = btnAtk.TextColor3
end
Refreshers["Atk"] = AttAtk
AttAtk()
btnAtk.MouseButton1Click:Connect(function()
    Config.ModoFastAtk = (Config.ModoFastAtk == "OFF") and "V1" or (Config.ModoFastAtk == "V1") and "V2" or "OFF"
    AttAtk(); Salvar()
end)

Botao(pgFarm, 372, "PARAR TUDO E POUSAR", Color3.fromRGB(190, 45, 55), function()
    Config.AutoMissao = false; Config.AutoBau = false; Config.FruitFinder = false
    Config.ModoFastAtk = "OFF"; Pousar(); Status = "Parado."; Refresh()
end)

-- PAGINA EXTRA
local pgExtra = Paginas["Extra"]
Toggle(pgExtra, 4, "Fruit Finder (avisa e busca)", "FruitFinder")
Toggle(pgExtra, 50, "Velocidade e pulo custom", "VelAtiva")
Numero(pgExtra, 96, "Velocidade:", "Velocidade", 16, 350, 10)
Numero(pgExtra, 142, "Pulo:", "Pulo", 50, 300, 10)
Numero(pgExtra, 188, "Velocidade do voo:", "TweenVel", 100, 400, 20)
Botao(pgExtra, 234, "SERVER HOP", Color3.fromRGB(150, 60, 190), Hop)
Botao(pgExtra, 280, "RESETAR PERSONAGEM", Color3.fromRGB(0, 140, 235), function()
    pcall(function() Char():BreakJoints() end)
end)

-- PAGINA FPS
local pgFps = Paginas["Fps"]
Toggle(pgFps, 4, "HUD na tela", "HudAtivo", function(v) Hud.Visible = v end)
Toggle(pgFps, 50, "Ocultar jogadores", "OcultarJogadores")
Toggle(pgFps, 96, "Visao curta", "VisaoCurta", function(v)
    Lighting.FogEnd = v and 1200 or 100000
    Lighting.FogStart = v and 900 or 100000
end)
Botao(pgFps, 142, "LIMPAR RAM", Color3.fromRGB(0, 140, 235), function() collectgarbage("collect") end)
Botao(pgFps, 188, "RESETAR CONFIG", Color3.fromRGB(190, 45, 55), function()
    for k, v in pairs(Padrao) do Config[k] = v end
    Salvar(); Refresh(); Hud.Visible = Config.HudAtivo
end)

task.spawn(function()
    while task.wait(4) do
        if Config.OcultarJogadores then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then
                    pcall(function()
                        for _, o in ipairs(p.Character:GetDescendants()) do
                            if o:IsA("BasePart") then o.Transparency = 1 end
                        end
                    end)
                end
            end
        end
    end
end)

G.FrostCoreReload = function()
    Config.AutoMissao = false; Config.AutoBau = false; Config.FruitFinder = false
    Config.ModoFastAtk = "OFF"
    PararVoo(); RestaurarColisao()
    if Gui then pcall(function() Gui:Destroy() end) end
    G.FrostCore_Ativo = nil
end

TrocarAba(Config.Aba or "Farm")

Notificar("Frost Core V1", "Delta Edition carregado. Toque no botao FROST CORE.", 4)

-- ============================================================================
-- FROST CORE V2 "MAX" - BLOX FRUITS - DELTA EDITION
-- Android/Delta: toque, botoes grandes, tudo em pcall, capacidade detectada.
--
-- Farm | Boss | Frutas | Raid | CDK | Rota de Baus | Fruit Sniper + Hop
-- HUD com estatisticas de sessao | Toasts | Modo Seguro | Panico
-- ============================================================================

local G = (getgenv and getgenv()) or _G

local function Notificar(t, x, d)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = tostring(t), Text = tostring(x), Duration = d or 3
        })
    end)
end

if G.FrostCore_Ativo then
    if type(G.FrostCoreReload) == "function" then
        pcall(G.FrostCoreReload); Notificar("Frost Core", "Recarregado.", 2); return
    end
    Notificar("Frost Core", "Ja ativo.", 3); return
end
G.FrostCore_Ativo = true
if not game:IsLoaded() then game.Loaded:Wait() end

-- 0. CAPACIDADES ------------------------------------------------------------
local Cap = {
    fs = (type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"),
    hui = (type(gethui) == "function"),
    fflag = (type(setfflag) == "function"),
    prompt = (type(fireproximityprompt) == "function"),
    touch = (type(firetouchinterest) == "function")
}

-- 1. SERVICOS ---------------------------------------------------------------
local Players = game:GetService("Players")
local RS = game:GetService("RunService")
local TS = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local VU = game:GetService("VirtualUser")
local VIM = game:GetService("VirtualInputManager")
local UIS = game:GetService("UserInputService")
local RepStorage = game:GetService("ReplicatedStorage")
local Http = game:GetService("HttpService")
local TPS = game:GetService("TeleportService")
local Stats = game:GetService("Stats")
local LP = Players.LocalPlayer

local Remotes = RepStorage:WaitForChild("Remotes", 20)
local CommF = Remotes and Remotes:WaitForChild("CommF_", 20)

-- 2. CONFIG -----------------------------------------------------------------
local Pasta, Arq = "FrostCore", "FrostCore/v2.json"
local Padrao = {
    AutoMissao = false, AutoBau = false, AutoBoss = false, AutoFruta = false,
    AutoRota = false, AutoRaid = false, FruitSniper = false,
    BossAlvo = "", BossHP = 800,
    FrutaMinRar = "Raro", BeliReserva = 200000, FrutaMaxPreco = 3000000,
    HopSemFruta = 0, HopMinutos = 8,
    IlhaAtual = "Sea1", RotaRaio = 400,
    AutoHaki = true, AutoTime = true, ModoFastAtk = "OFF", ModoSeguro = true,
    VelAtiva = false, Velocidade = 60, Pulo = 70, TweenVel = 260,
    Altitude = 14, RaioBusca = 260, AutoEntrega = true,
    OcultarJogadores = false, VisaoCurta = true, HudAtivo = true, Aba = "Farm"
}
local Config = {}
for k, v in pairs(Padrao) do Config[k] = v end

local function Salvar()
    if not Cap.fs then return end
    pcall(function()
        if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(Pasta) then makefolder(Pasta) end
        writefile(Arq, Http:JSONEncode(Config))
    end)
end
pcall(function()
    if Cap.fs and isfile(Arq) then
        local d = Http:JSONDecode(readfile(Arq))
        if type(d) == "table" then
            for k, v in pairs(d) do
                if Padrao[k] ~= nil and type(v) == type(Padrao[k]) then Config[k] = v end
            end
        end
    end
end)

-- 3. SESSAO -----------------------------------------------------------------
local Sessao = { inicio = tick(), kills = 0, baus = 0, frutas = 0, beli0 = 0, resets = 0 }
local Status = "Pronto."

LP.Idled:Connect(function()
    pcall(function()
        VU:CaptureController(); VU:ClickButton2(Vector2.new())
        local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h then h.Jump = true end
    end)
end)

task.spawn(function()
    while task.wait(5) do
        if Config.AutoTime and CommF then pcall(function() CommF:InvokeServer("SetTeam", "Pirates") end) end
    end
end)

local function Haki()
    if not Config.AutoHaki or not CommF then return end
    local c = LP.Character
    if c and not c:FindFirstChild("HasBuso") then pcall(function() CommF:InvokeServer("Buso") end) end
end

-- 4. PERFORMANCE ------------------------------------------------------------
pcall(function()
    if Cap.fflag then
        for k, v in pairs({
            ["DFIntDebugFRMQualityLevelOverride"] = "1",
            ["FIntDebugForceMSAASamples"] = "0",
            ["DFIntTextureQualityOverride"] = "0",
            ["DFFlagTextureQualityOverrideEnabled"] = "True",
            ["FIntFRMMaxGrassDistance"] = "0",
            ["FIntFRMMinGrassDistance"] = "0"
        }) do pcall(setfflag, k, v) end
    end
    settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
    settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level01
    settings().Physics.AllowSleep = true
end)
pcall(function()
    Lighting.GlobalShadows = false
    Lighting.Technology = Enum.Technology.Voxel
    Lighting.FogEnd = Config.VisaoCurta and 1200 or 100000
    Lighting.FogStart = Config.VisaoCurta and 900 or 100000
    for _, v in ipairs(Lighting:GetChildren()) do
        if v:IsA("PostEffect") or v:IsA("Atmosphere") or v:IsA("Clouds") then pcall(function() v:Destroy() end) end
    end
    local t = workspace:FindFirstChildOfClass("Terrain")
    if t then t.Decoration = false t.WaterWaveSize = 0 end
end)

local function Otimizar(o)
    pcall(function()
        if o:IsA("BasePart") then
            o.Material = Enum.Material.SmoothPlastic; o.CastShadow = false; o.Reflectance = 0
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
    local l = workspace:GetDescendants()
    for i = 1, #l do Otimizar(l[i]) if i % 400 == 0 then task.wait() end end
end)
local Fila = {}
workspace.DescendantAdded:Connect(function(o) Fila[#Fila + 1] = o end)
task.spawn(function()
    while task.wait(0.3) do
        if #Fila > 0 then
            local lote = Fila; Fila = {}
            for i = 1, #lote do Otimizar(lote[i]) end
        end
    end
end)

-- 5. PERSONAGEM -------------------------------------------------------------
local function Char() return LP.Character end
local function Hum() local c = Char() return c and c:FindFirstChildOfClass("Humanoid") end
local function Root() local c = Char() return c and c:FindFirstChild("HumanoidRootPart") end
local function Vivo() local h = Hum() return h ~= nil and h.Health > 0 end
local function Nivel() local ok, v = pcall(function() return LP.Data.Level.Value end) return ok and v or 0 end
local function Beli()
    local ok, v = pcall(function() return LP.Data.Beli.Value end)
    if ok and v then return v end
    local ls = LP:FindFirstChild("leaderstats"); local b = ls and ls:FindFirstChild("Beli")
    return b and b.Value or 0
end
local function Frag() local ok, v = pcall(function() return LP.Data.Fragments.Value end) return ok and v or 0 end

RS.Heartbeat:Connect(function()
    if not Config.VelAtiva then return end
    local h = Hum()
    if h then
        h.WalkSpeed = math.clamp(tonumber(Config.Velocidade) or 60, 1, 350)
        h.UseJumpPower = true
        h.JumpPower = math.clamp(tonumber(Config.Pulo) or 70, 1, 300)
    end
end)

-- 6. VOO --------------------------------------------------------------------
local TweenA, BodyV = nil, nil
local Colisao = {}
local UltimaAcao = tick()

local function RestaurarColisao()
    for p, v in pairs(Colisao) do if p.Parent then pcall(function() p.CanCollide = v end) end end
    Colisao = {}
end
local function Flutuar()
    local c, r = Char(), Root()
    if not r then return end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") then
            if Colisao[p] == nil then Colisao[p] = p.CanCollide end
            p.CanCollide = false
        end
    end
    if not BodyV or not BodyV.Parent then
        BodyV = Instance.new("BodyVelocity")
        BodyV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        BodyV.Velocity = Vector3.zero
        BodyV.Parent = r
    end
end
local function PararVoo()
    if TweenA then pcall(function() TweenA:Cancel() end) TweenA = nil end
    if BodyV then pcall(function() BodyV:Destroy() end) BodyV = nil end
end
local function Pousar() PararVoo(); RestaurarColisao() end

local function Voar(cf, vel, limite)
    local r = Root()
    if not r then return false end
    local h = Hum()
    if h and h.Sit then pcall(function() h.Sit = false end) task.wait(0.12) end
    PararVoo()
    local d = (r.Position - cf.Position).Magnitude
    if d < 4 then Flutuar(); pcall(function() r.CFrame = cf end); UltimaAcao = tick(); return true end
    Flutuar()
    local v = math.clamp(tonumber(vel) or tonumber(Config.TweenVel) or 260, 100, 400)
    if Config.ModoSeguro then v = math.min(v, 300) end
    local t = math.max(d / v, 0.08)
    local tw = TS:Create(r, TweenInfo.new(t, Enum.EasingStyle.Linear), {CFrame = cf})
    TweenA = tw; tw:Play()
    local fim = tick() + (limite or t + 6)
    while TweenA == tw and tick() < fim and r.Parent and tw.PlaybackState == Enum.PlaybackState.Playing do task.wait(0.05) end
    if TweenA == tw then TweenA = nil end
    UltimaAcao = tick()
    return r.Parent ~= nil
end

task.spawn(function()
    while task.wait(1) do
        local ocupado = Config.AutoMissao or Config.AutoBau or Config.AutoBoss
            or Config.AutoRota or Config.FruitSniper or Config.AutoRaid
        if not ocupado and tick() - UltimaAcao > 2.5 and BodyV then Pousar() end
    end
end)

LP.CharacterAdded:Connect(function()
    Colisao = {}; PararVoo(); Sessao.resets += 1
    task.wait(0.5); Haki()
end)

-- 7. BUSCA ------------------------------------------------------------------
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
    local r = Root(); local melhor, menor = nil, raio or math.huge
    local pasta = workspace:FindFirstChild("Characters")
    if not pasta then return nil end
    for _, n in ipairs(pasta:GetChildren()) do
        if n.Name:lower():find(nome:lower(), 1, true) then
            local p = n:FindFirstChild("HumanoidRootPart") or n.PrimaryPart
            if p then
                local d = r and (p.Position - r.Position).Magnitude or 0
                if d < menor then menor = d; melhor = n end
            end
        end
    end
    return melhor
end

local function Inimigos(alcance, max, filtro, hpMin)
    local r = Root()
    if not r then return {} end
    local pasta = workspace:FindFirstChild("Enemies")
    if not pasta then return {} end
    local lista = {}
    for _, e in ipairs(pasta:GetChildren()) do
        local h = e:FindFirstChildOfClass("Humanoid")
        local er = e:FindFirstChild("HumanoidRootPart")
        if h and h.Health > 0 and er and (not hpMin or h.MaxHealth >= hpMin) then
            if not filtro or filtro == "" or e.Name:lower():find(filtro:lower(), 1, true) then
                local d = (er.Position - r.Position).Magnitude
                if d <= alcance then lista[#lista + 1] = {m = e, p = er, d = d, hp = h.Health} end
            end
        end
    end
    table.sort(lista, function(a, b) return a.d < b.d end)
    local out = {}
    for i = 1, math.min(#lista, max) do out[i] = lista[i] end
    return out
end

local function CentroIlha(nome)
    local mapa = workspace:FindFirstChild("Map")
    if not mapa then return nil end
    for _, m in ipairs(mapa:GetChildren()) do
        if m:IsA("Model") and m.Name:lower():find(nome:lower(), 1, true) then
            local ok, cf = pcall(function() return m:GetBoundingBox() end)
            if ok and cf then return cf end
        end
    end
    return nil
end

-- 8. INTERACAO --------------------------------------------------------------
local function Interagir(obj)
    if not obj then return end
    local alvos = (type(obj) == "number") and Partes(obj) or {obj}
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
        for _, g in ipairs(LP.PlayerGui:GetDescendants()) do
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

local function Tocar(obj, vezes)
    if not Cap.touch then return end
    local r = Root()
    if not r then return end
    for _ = 1, (vezes or 1) do
        pcall(function() firetouchinterest(r, obj, 0) end)
        task.wait(0.05)
        pcall(function() firetouchinterest(r, obj, 1) end)
        task.wait(0.05)
    end
end

-- 9. COMBATE ----------------------------------------------------------------
local RegAtk, RegHit
pcall(function()
    local net = RepStorage:FindFirstChild("Modules"); net = net and net:FindFirstChild("Net")
    if net then RegAtk = net:FindFirstChild("RE/RegisterAttack"); RegHit = net:FindFirstChild("RE/RegisterHit") end
end)

local function Arma()
    local c, bp = LP.Character, LP:FindFirstChild("Backpack")
    if not c or not bp then return nil end
    Haki()
    local eq = c:FindFirstChildOfClass("Tool")
    if eq and (eq.ToolTip == "Melee" or eq.ToolTip == "Sword") then return eq end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and (t.ToolTip == "Melee" or t.ToolTip == "Sword") then
            pcall(function() c.Humanoid:EquipTool(t) end); return t
        end
    end
    return eq
end

local function Golpe(modo)
    local c, r = Char(), Root()
    if not c or not r or not RegAtk or not RegHit then return false end
    local alc = (modo == "V1") and 70 or 34
    local max = (modo == "V1") and 8 or 2
    local lista = Inimigos(alc, max)
    local t = c:FindFirstChildOfClass("Tool")
    if t then
        pcall(function()
            local cd = t:FindFirstChild("Cooldown"); if cd then cd.Value = 0 end
            t:Activate()
        end)
    end
    pcall(function()
        VU:CaptureController(); VU:Button1Down(Vector2.new(500, 500)); VU:Button1Up(Vector2.new(500, 500))
    end)
    if #lista == 0 then return false end
    local hits = {}
    for i = 1, #lista do hits[i] = {lista[i].m, lista[i].p} end
    pcall(function() RegAtk:FireServer(0); RegHit:FireServer(lista[1].p, hits) end)
    return true
end

local UltimoGolpe = 0
RS.Heartbeat:Connect(function()
    if Config.ModoFastAtk == "OFF" then return end
    if tick() - UltimoGolpe < 0.08 then return end
    UltimoGolpe = tick(); Golpe(Config.ModoFastAtk)
end)

-- 10. MISSAO ----------------------------------------------------------------
local function LerMissao()
    local ok, d = pcall(function()
        local main = LP.PlayerGui:FindFirstChild("Main")
        local q = main and main:FindFirstChild("Quest")
        if not q or not q.Visible then return nil end
        local cont = q:FindFirstChild("Container"); if not cont then return nil end
        local tit = cont:FindFirstChild("QuestTitle"); if not tit then return nil end
        local desc = cont:FindFirstChild("QuestDescription")
        local qtd = tonumber(tit.Text:match("(%d+)"))
        local nome = tit.Text:gsub("^%s*Defeat%s+%d+%s*", ""):gsub("%s*%[.-%]%s*$", ""):gsub("^%s+", ""):gsub("%s+$", "")
        local npc = desc and (desc.Text:match("^[^\n]+") or "") or ""
        npc = npc:gsub("%s*Quest%s*$", ""):gsub("^%s+", ""):gsub("%s+$", "")
        return { nome = nome, qtd = qtd or 0, npc = npc }
    end)
    return ok and d or nil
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
local function MissaoNivel()
    local nv = Nivel(); local e
    for _, m in ipairs(Missoes) do if nv >= m.lv - 5 then e = m end end
    return e
end

-- 11. FRUTAS ----------------------------------------------------------------
local Precos = {
    ["Rocket"] = 5000, ["Spin"] = 7500, ["Blade"] = 30000, ["Spring"] = 60000,
    ["Bomb"] = 85000, ["Smoke"] = 100000, ["Spike"] = 180000, ["Flame"] = 250000,
    ["Falcon"] = 300000, ["Ice"] = 350000, ["Sand"] = 420000, ["Dark"] = 500000,
    ["Diamond"] = 600000, ["Light"] = 650000, ["Rubber"] = 750000, ["Barrier"] = 800000,
    ["Ghost"] = 940000, ["Magma"] = 960000, ["Quake"] = 1000000, ["Buddha"] = 1200000,
    ["Love"] = 1300000, ["Spider"] = 1500000, ["Sound"] = 1700000, ["Phoenix"] = 1800000,
    ["Portal"] = 1900000, ["Rumble"] = 2100000, ["Pain"] = 2300000, ["Blizzard"] = 2400000,
    ["Gravity"] = 2500000, ["Dough"] = 2800000, ["Shadow"] = 2900000, ["Venom"] = 3000000,
    ["Control"] = 3200000, ["Spirit"] = 3400000, ["Dragon"] = 3500000,
    ["Mammoth"] = 2700000, ["T-Rex"] = 2350000, ["Leopard"] = 5000000, ["Kitsune"] = 8000000
}
local Raridade = { "Comum", "Incomum", "Raro", "Epico", "Lendario" }
local function NivelRar(preco)
    if preco <= 100000 then return 1 elseif preco <= 500000 then return 2
    elseif preco <= 1500000 then return 3 elseif preco <= 3000000 then return 4
    else return 5 end
end
local function NomeBase(nome)
    return (nome:gsub("%-Fruit$", ""):gsub("Fruit$", ""):gsub("%s+$", ""):gsub("^%s+", ""))
end
local function PrecoDe(nome)
    return Precos[NomeBase(nome)] or 99999999
end

local FrutasVistas = {}
local function AcharFrutasNoChao(raio)
    local out = {}
    for _, o in ipairs(Partes(raio)) do
        if o.Name:lower():find("fruit") then out[#out + 1] = o end
    end
    return out
end

local function ComprarFruta(nome)
    if not CommF then return false end
    local ok = pcall(function() CommF:InvokeServer("BuyFruit", NomeBase(nome)) end)
    return ok
end

-- 12. AUTO-MISSAO -----------------------------------------------------------
task.spawn(function()
    while task.wait(0.25) do
        if not Config.AutoMissao or not Vivo() then continue end
        pcall(function()
            local q = LerMissao()
            if q and q.nome ~= "" then
                if q.qtd <= 0 and Config.AutoEntrega and q.npc ~= "" then
                    Status = "Entregando: " .. q.npc
                    local npc = AcharNPC(q.npc, 4000)
                    local p = npc and (npc:FindFirstChild("HumanoidRootPart") or npc.PrimaryPart)
                    if p then
                        Voar(p.CFrame * CFrame.new(0, 2, 4)); Pousar(); task.wait(0.3)
                        Interagir(npc); ClicarTexto({"reward", "recompensa", "concluir", "complete"}, 3); task.wait(0.9)
                    end
                    return
                end
                local l = Inimigos(Config.RaioBusca, 1, q.nome)
                if l[1] then
                    Status = string.format("Matando %s (%d restantes)", q.nome, q.qtd)
                    Arma(); Voar(l[1].p.CFrame * CFrame.new(0, Config.Altitude, 0)); Golpe("V1")
                else
                    Status = "Procurando " .. q.nome
                    local longe = Inimigos(4000, 1, q.nome)
                    if longe[1] then Voar(longe[1].p.CFrame * CFrame.new(0, Config.Altitude, 0), 320) end
                end
            else
                local m = MissaoNivel()
                if m then
                    Status = "Pegando missao: " .. m.npc
                    local npc = AcharNPC(m.npc, 4000)
                    local p = npc and (npc:FindFirstChild("HumanoidRootPart") or npc.PrimaryPart)
                    if p then
                        Voar(p.CFrame * CFrame.new(0, 2, 4)); Pousar(); task.wait(0.3)
                        Interagir(npc); ClicarTexto({"quest", "missao", "aceitar", "accept"}, 3); task.wait(0.9)
                    else Status = "NPC nao achado: " .. m.npc end
                end
            end
        end)
    end
end)

-- 13. AUTO-BAU --------------------------------------------------------------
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
                Status = "Abrindo bau"; Voar(alvo.CFrame); Tocar(alvo); Sessao.baus += 1; task.wait(0.25)
            end
        end)
    end
end)

-- 14. BOSS FARM -------------------------------------------------------------
local BossMorto = {}
task.spawn(function()
    while task.wait(0.3) do
        if not Config.AutoBoss or not Vivo() then continue end
        pcall(function()
            local lista = Inimigos(6000, 3, Config.BossAlvo ~= "" and Config.BossAlvo or nil, Config.BossHP)
            local alvo = lista[1]
            if alvo then
                local h = alvo.m:FindFirstChildOfClass("Humanoid")
                Status = string.format("Boss: %s (%d HP)", alvo.m.Name, math.floor(h and h.Health or 0))
                Arma()
                if alvo.d > 16 then Voar(alvo.p.CFrame * CFrame.new(0, 8, 0), 320) else Flutuar() end
                if Golpe("V1") and h and h.Health <= 0 then
                    if not BossMorto[alvo.m] then
                        BossMorto[alvo.m] = true; Sessao.kills += 1
                        Notificar("Boss derrotado", alvo.m.Name, 4)
                    end
                end
            else
                Status = Config.BossAlvo ~= "" and ("Esperando boss: " .. Config.BossAlvo) or "Procurando bosses"
                BossMorto = {}
            end
        end)
    end
end)

-- 15. AUTO-FRUTA ------------------------------------------------------------
local MinhaRar = 3
task.spawn(function()
    while task.wait(1.5) do
        MinhaRar = 3
        for i, n in ipairs(Raridade) do if n == Config.FrutaMinRar then MinhaRar = i end end
        if not Config.AutoFruta or not Vivo() then continue end
        pcall(function()
            for _, o in ipairs(AcharFrutasNoChao(Config.RaioBusca)) do
                local preco = PrecoDe(o.Name)
                if NivelRar(preco) >= MinhaRar and preco <= Config.FrutaMaxPreco then
                    if Beli() >= preco + Config.BeliReserva then
                        Status = "Comprando " .. o.Name
                        Voar(o.CFrame); Tocar(o); ComprarFruta(o.Name)
                        Sessao.frutas += 1; task.wait(0.6)
                        break
                    else
                        Status = "Beli insuficiente p/ " .. o.Name
                    end
                end
            end
        end)
    end
end)

-- 16. FRUIT SNIPER + HOP ----------------------------------------------------
local UltimaFrutaVista = tick()
task.spawn(function()
    while task.wait(2) do
        if not Config.FruitSniper or not Vivo() then continue end
        pcall(function()
            local frutas = AcharFrutasNoChao(Config.RaioBusca)
            if #frutas > 0 then
                UltimaFrutaVista = tick()
                for _, o in ipairs(frutas) do
                    if not FrutasVistas[o] then
                        FrutasVistas[o] = true
                        Notificar("Fruta no chao", o.Name, 5)
                        Voar(o.CFrame); Tocar(o, 2)
                        task.wait(0.3)
                    end
                end
            elseif Config.HopSemFruta > 0 and tick() - UltimaFrutaVista > Config.HopSemFruta * 60 then
                UltimaFrutaVista = tick()
                Notificar("Sniper", "Sem fruta. Trocando de servidor.", 4)
                Hop()
            end
        end)
    end
end)

function Hop()
    pcall(function()
        local url = ("https://games.roblox.com/v1/games/%d/servers/Public?limit=100"):format(game.PlaceId)
        local data = Http:JSONDecode(game:HttpGet(url))
        local l = {}
        for _, s in ipairs(data.data or {}) do
            if s.playing < s.maxPlayers and s.id ~= game.JobId then l[#l + 1] = s.id end
        end
        if #l == 0 then Notificar("Hop", "Nenhum servidor livre.", 4) return end
        TPS:TeleportToPlaceInstance(game.PlaceId, l[math.random(1, #l)], LP)
    end)
end

-- 17. ROTA DE BAUS ----------------------------------------------------------
local Ilhas = {
    Sea1 = { "Jungle", "Pirate Village", "Desert", "Snow Island", "Marine Fortress", "Skylands", "Prison", "Military Base", "Underwater City" },
    Sea2 = { "Kingdom of Rose", "Green Zone", "Graveyard", "Snow Mountain", "Cursed Ship", "Ice Castle", "Forgotten Island", "Port Town" },
    Sea3 = { "Port Town", "Hydra Island", "Great Tree", "Floating Turtle", "Haunted Castle", "Castle on the Sea", "Tiki Outpost" }
}
task.spawn(function()
    local idx = 1
    while task.wait(0.4) do
        if not Config.AutoRota or not Vivo() then continue end
        pcall(function()
            local lista = Ilhas[Config.IlhaAtual] or Ilhas.Sea1
            if idx > #lista then idx = 1 end
            local nome = lista[idx]
            local cf = CentroIlha(nome)
            if cf then
                Status = "Rota: indo para " .. nome
                Voar(cf.Position + Vector3.new(0, 45, 0), 380)
                local achou = 0
                for _, o in ipairs(Partes(Config.RotaRaio)) do
                    local n = o.Name:lower()
                    if n:find("chest") or n:find("bau") then
                        Voar(o.CFrame); Tocar(o); Sessao.baus += 1; achou += 1
                        if achou >= 12 then break end
                    end
                end
                idx += 1
            else
                Status = "Rota: ilha nao encontrada (" .. nome .. ")"
                idx += 1
                task.wait(1)
            end
        end)
    end
end)

-- 18. RAID ------------------------------------------------------------------
task.spawn(function()
    while task.wait(0.5) do
        if not Config.AutoRaid or not Vivo() then continue end
        pcall(function()
            local inimigos = Inimigos(300, 3, nil, 0)
            if inimigos[1] then
                Status = "Raid: limpando onda (" .. inimigos[1].m.Name .. ")"
                Arma(); Voar(inimigos[1].p.CFrame * CFrame.new(0, 12, 0)); Golpe("V1")
                return
            end
            local chefe = Inimigos(6000, 1, nil, 5000)[1]
            if chefe then
                Status = "Raid: chefe " .. chefe.m.Name
                Arma(); Voar(chefe.p.CFrame * CFrame.new(0, 10, 0)); Golpe("V1")
                return
            end
            local cientista = AcharNPC("Scientist", 6000) or AcharNPC("Mysterious", 6000)
            if cientista then
                local p = cientista:FindFirstChild("HumanoidRootPart") or cientista.PrimaryPart
                if p then
                    Status = "Raid: falando com o cientista"
                    Voar(p.CFrame * CFrame.new(0, 2, 4)); Pousar(); task.wait(0.4)
                    Interagir(cientista)
                    ClicarTexto({ "chip", "raid", "start", "comecar", "iniciar", "yes", "sim" }, 3)
                    task.wait(1.2)
                end
            else
                Status = "Raid: procure o Mysterious Scientist (Castle on the Sea)"
            end
        end)
    end
end)

-- 19. CDK (assistente) ------------------------------------------------------
local TochasFeitas = {}
task.spawn(function()
    while task.wait(0.6) do
        if not Config.AutoCDK or not Vivo() then continue end
        pcall(function()
            local tochas = {}
            for _, o in ipairs(Partes(220)) do
                local n = o.Name:lower()
                if n:find("torch") or n:find("tocha") or n:find("brazier") then tochas[#tochas + 1] = o end
            end
            table.sort(tochas, function(a, b) return a.Position.Y > b.Position.Y end)
            local pendente
            for _, t in ipairs(tochas) do if not TochasFeitas[t] then pendente = t break end end
            if pendente then
                Status = "CDK: acendendo tocha"
                Voar(pendente.CFrame * CFrame.new(0, 2, 0)); Pousar(); task.wait(0.25)
                Interagir(pendente); Tocar(pendente)
                TochasFeitas[pendente] = true; task.wait(0.9)
                return
            end
            local cap = Inimigos(6000, 1, "Cursed Captain", 1000)[1]
            if cap then
                Status = "CDK: Cursed Captain"
                Arma(); Voar(cap.p.CFrame * CFrame.new(0, 10, 0)); Golpe("V1")
            else
                Status = "CDK: procurando tochas (Cursed Ship)"
                TochasFeitas = {}
            end
        end)
    end
end)

-- 20. UI --------------------------------------------------------------------
local ParentUI = (Cap.hui and select(2, pcall(gethui))) or CoreGui
for _, v in ipairs(ParentUI:GetChildren()) do if v.Name == "FrostCoreUI" then pcall(function() v:Destroy() end) end end

local Gui = Instance.new("ScreenGui")
Gui.Name = "FrostCoreUI"; Gui.ResetOnSpawn = false; Gui.IgnoreGuiInset = true
Gui.DisplayOrder = 999; Gui.Parent = ParentUI

local function Arrastavel(f, alca)
    local arr, ini, p0 = false, nil, nil
    alca.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            arr, ini, p0 = true, i.Position, f.Position
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if arr and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
            local d = i.Position - ini
            f.Position = UDim2.new(p0.X.Scale, p0.X.Offset + d.X, p0.Y.Scale, p0.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then arr = false end
    end)
end

local ACCENT = Color3.fromRGB(0, 200, 255)
local BG = Color3.fromRGB(11, 15, 23)
local CARD = Color3.fromRGB(22, 30, 44)

local Pill = Instance.new("TextButton")
Pill.Size = UDim2.new(0, 132, 0, 34); Pill.Position = UDim2.new(0, 14, 0, 120)
Pill.BackgroundColor3 = BG; Pill.TextColor3 = ACCENT
Pill.Font = Enum.Font.GothamBold; Pill.TextSize = 12; Pill.Text = "FROST CORE | 60"
Pill.Parent = Gui
Instance.new("UICorner", Pill).CornerRadius = UDim.new(0, 9)
local ps = Instance.new("UIStroke", Pill); ps.Color = Color3.fromRGB(0, 130, 190); ps.Thickness = 1.2

local Janela = Instance.new("Frame")
Janela.Size = UDim2.new(0, 420, 0, 330); Janela.Position = UDim2.new(0.5, -210, 0.5, -165)
Janela.BackgroundColor3 = BG; Janela.Visible = false; Janela.Parent = Gui
Instance.new("UICorner", Janela).CornerRadius = UDim.new(0, 14)
local js = Instance.new("UIStroke", Janela); js.Color = Color3.fromRGB(0, 120, 180); js.Thickness = 1.4

local Cab = Instance.new("Frame")
Cab.Size = UDim2.new(1, 0, 0, 40); Cab.BackgroundColor3 = Color3.fromRGB(17, 23, 34); Cab.Parent = Janela
Instance.new("UICorner", Cab).CornerRadius = UDim.new(0, 14)

local Titulo = Instance.new("TextLabel")
Titulo.Size = UDim2.new(1, -54, 1, 0); Titulo.Position = UDim2.new(0, 14, 0, 0)
Titulo.BackgroundTransparency = 1; Titulo.TextXAlignment = Enum.TextXAlignment.Left
Titulo.TextColor3 = Color3.new(1, 1, 1); Titulo.Font = Enum.Font.GothamBold; Titulo.TextSize = 13
Titulo.Text = "FROST CORE  v2"
Titulo.Parent = Cab

local Fechar = Instance.new("TextButton")
Fechar.Size = UDim2.new(0, 30, 0, 30); Fechar.Position = UDim2.new(1, -38, 0, 5)
Fechar.BackgroundColor3 = Color3.fromRGB(190, 45, 55); Fechar.TextColor3 = Color3.new(1, 1, 1)
Fechar.Font = Enum.Font.GothamBold; Fechar.TextSize = 14; Fechar.Text = "X"; Fechar.Parent = Cab
Instance.new("UICorner", Fechar).CornerRadius = UDim.new(0, 7)
Fechar.MouseButton1Click:Connect(function() Janela.Visible = false end)

local pi
Pill.MouseButton1Down:Connect(function() pi = Pill.AbsolutePosition end)
Pill.MouseButton1Click:Connect(function()
    if pi and (Pill.AbsolutePosition - pi).Magnitude > 6 then return end
    Janela.Visible = not Janela.Visible
end)
Arrastavel(Janela, Cab)

-- TOASTS
local ToastPai = Instance.new("Frame")
ToastPai.Size = UDim2.new(0, 240, 0, 200); ToastPai.Position = UDim2.new(1, -252, 0, 60)
ToastPai.BackgroundTransparency = 1; ToastPai.Parent = Gui

local function Toast(texto, cor)
    local t = Instance.new("Frame")
    t.Size = UDim2.new(1, 0, 0, 30); t.BackgroundColor3 = cor or CARD
    t.BackgroundTransparency = 0.1; t.Parent = ToastPai
    Instance.new("UICorner", t).CornerRadius = UDim.new(0, 7)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -14, 1, 0); l.Position = UDim2.new(0, 7, 0, 0)
    l.BackgroundTransparency = 1; l.TextColor3 = Color3.new(1, 1, 1)
    l.Font = Enum.Font.GothamBold; l.TextSize = 10; l.TextWrapped = true
    l.TextXAlignment = Enum.TextXAlignment.Left; l.Text = texto; l.Parent = t
    t.Position = UDim2.new(0, 260, 0, 0)
    TS:Create(t, TweenInfo.new(0.25), { Position = UDim2.new(0, 0, 0, 0) }):Play()
    task.delay(2.6, function()
        pcall(function()
            TS:Create(t, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
            l.Visible = false
            task.wait(0.32); t:Destroy()
        end)
    end)
end

local Menu = Instance.new("Frame")
Menu.Size = UDim2.new(0, 100, 1, -46); Menu.Position = UDim2.new(0, 6, 0, 44)
Menu.BackgroundColor3 = Color3.fromRGB(15, 20, 30); Menu.Parent = Janela
Instance.new("UICorner", Menu).CornerRadius = UDim.new(0, 9)

local Corpo = Instance.new("Frame")
Corpo.Size = UDim2.new(1, -118, 1, -46); Corpo.Position = UDim2.new(0, 112, 0, 44)
Corpo.BackgroundColor3 = Color3.fromRGB(15, 20, 30); Corpo.Parent = Janela
Instance.new("UICorner", Corpo).CornerRadius = UDim.new(0, 9)

local Paginas, Botoes = {}, {}
local Abas = { "Farm", "Boss", "Fruta", "Extra", "Fps" }
local function TrocarAba(nome)
    for n, p in pairs(Paginas) do p.Visible = (n == nome) end
    for n, b in pairs(Botoes) do
        b.BackgroundColor3 = (n == nome) and Color3.fromRGB(0, 125, 210) or Color3.fromRGB(25, 33, 48)
        b.TextColor3 = (n == nome) and Color3.new(1, 1, 1) or Color3.fromRGB(170, 185, 205)
    end
    Config.Aba = nome
end

for i, nome in ipairs(Abas) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -10, 0, 36); b.Position = UDim2.new(0, 5, 0, 6 + (i - 1) * 42)
    b.BackgroundColor3 = Color3.fromRGB(25, 33, 48); b.TextColor3 = Color3.fromRGB(170, 185, 205)
    b.Font = Enum.Font.GothamBold; b.TextSize = 11; b.Text = nome; b.Parent = Menu
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    Botoes[nome] = b
    b.MouseButton1Click:Connect(function() TrocarAba(nome) end)

    local pg = Instance.new("ScrollingFrame")
    pg.Size = UDim2.new(1, -10, 1, -10); pg.Position = UDim2.new(0, 5, 0, 5)
    pg.BackgroundTransparency = 1; pg.ScrollBarThickness = 3
    pg.CanvasSize = UDim2.new(0, 0, 0, 620); pg.Visible = false; pg.Parent = Corpo
    Paginas[nome] = pg
end

local Refreshers = {}
local function Refresh() for _, f in pairs(Refreshers) do pcall(f) end end

local function Toggle(pai, y, texto, chave, cb)
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, -8, 0, 42); row.Position = UDim2.new(0, 4, 0, y)
    row.BackgroundColor3 = CARD; row.Text = ""; row.Parent = pai
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -78, 1, 0); l.Position = UDim2.new(0, 10, 0, 0)
    l.BackgroundTransparency = 1; l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextColor3 = Color3.fromRGB(232, 238, 248); l.Font = Enum.Font.GothamSemibold
    l.TextSize = 11; l.TextWrapped = true; l.Text = texto; l.Parent = row
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 62, 0, 28); btn.Position = UDim2.new(1, -70, 0, 7)
    btn.Font = Enum.Font.GothamBold; btn.TextSize = 12; btn.Parent = row
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    local function Att()
        btn.BackgroundColor3 = Config[chave] and Color3.fromRGB(0, 180, 110) or Color3.fromRGB(56, 65, 82)
        btn.TextColor3 = Color3.new(1, 1, 1); btn.Text = Config[chave] and "ON" or "OFF"
    end
    Refreshers[chave] = Att; Att()
    btn.MouseButton1Click:Connect(function()
        Config[chave] = not Config[chave]; Salvar(); Att()
        if cb then pcall(cb, Config[chave]) end
        Refresh()
    end)
end

local function Numero(pai, y, texto, chave, min, max, passo)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 42); row.Position = UDim2.new(0, 4, 0, y)
    row.BackgroundColor3 = CARD; row.Parent = pai
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(0, 128, 1, 0); l.Position = UDim2.new(0, 8, 0, 0)
    l.BackgroundTransparency = 1; l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextColor3 = Color3.fromRGB(232, 238, 248); l.Font = Enum.Font.GothamSemibold
    l.TextSize = 11; l.Text = texto; l.Parent = row
    local menos = Instance.new("TextButton")
    menos.Size = UDim2.new(0, 30, 0, 28); menos.Position = UDim2.new(1, -132, 0, 7)
    menos.BackgroundColor3 = Color3.fromRGB(46, 55, 72); menos.TextColor3 = Color3.new(1, 1, 1)
    menos.Font = Enum.Font.GothamBold; menos.Text = "-"; menos.Parent = row
    Instance.new("UICorner", menos).CornerRadius = UDim.new(0, 6)
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0, 56, 0, 28); box.Position = UDim2.new(1, -98, 0, 7)
    box.BackgroundColor3 = Color3.fromRGB(13, 18, 27); box.TextColor3 = ACCENT
    box.Font = Enum.Font.GothamBold; box.TextSize = 12; box.Text = tostring(Config[chave]); box.Parent = row
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
    local mais = Instance.new("TextButton")
    mais.Size = UDim2.new(0, 30, 0, 28); mais.Position = UDim2.new(1, -36, 0, 7)
    mais.BackgroundColor3 = Color3.fromRGB(0, 125, 210); mais.TextColor3 = Color3.new(1, 1, 1)
    mais.Font = Enum.Font.GothamBold; mais.Text = "+"; mais.Parent = row
    Instance.new("UICorner", mais).CornerRadius = UDim.new(0, 6)
    local function Setar(v)
        local n = tonumber(v); if not n then box.Text = tostring(Config[chave]) return end
        n = math.clamp(math.floor(n), min, max); Config[chave] = n; box.Text = tostring(n); Salvar()
    end
    menos.MouseButton1Click:Connect(function() Setar(Config[chave] - passo) end)
    mais.MouseButton1Click:Connect(function() Setar(Config[chave] + passo) end)
    box.FocusLost:Connect(function() Setar(box.Text) end)
end

local function Botao(pai, y, texto, cor, acao)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -8, 0, 42); b.Position = UDim2.new(0, 4, 0, y)
    b.BackgroundColor3 = cor; b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold; b.TextSize = 11; b.Text = texto; b.Parent = pai
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    b.MouseButton1Click:Connect(function() pcall(acao) end)
    return b
end

local function Ciclo(pai, y, texto, chave, opcoes, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -8, 0, 42); b.Position = UDim2.new(0, 4, 0, y)
    b.BackgroundColor3 = CARD; b.TextColor3 = ACCENT
    b.Font = Enum.Font.GothamBold; b.TextSize = 11; b.Parent = pai
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    local function Att() b.Text = texto .. ": " .. tostring(Config[chave]) end
    Refreshers[chave] = Att; Att()
    b.MouseButton1Click:Connect(function()
        local idx = 1
        for i, v in ipairs(opcoes) do if v == Config[chave] then idx = i end end
        Config[chave] = opcoes[(idx % #opcoes) + 1]
        Salvar(); Att(); if cb then pcall(cb) end
    end)
end

-- HUD
local Hud = Instance.new("Frame")
Hud.Size = UDim2.new(0, 190, 0, 96); Hud.Position = UDim2.new(0, 14, 0, 160)
Hud.BackgroundColor3 = BG; Hud.BackgroundTransparency = 0.15; Hud.Visible = Config.HudAtivo; Hud.Parent = Gui
Instance.new("UICorner", Hud).CornerRadius = UDim.new(0, 9)
local HudT = Instance.new("TextLabel")
HudT.Size = UDim2.new(1, -12, 1, -8); HudT.Position = UDim2.new(0, 6, 0, 4)
HudT.BackgroundTransparency = 1; HudT.TextXAlignment = Enum.TextXAlignment.Left
HudT.TextYAlignment = Enum.TextYAlignment.Top; HudT.TextColor3 = Color3.fromRGB(0, 255, 170)
HudT.Font = Enum.Font.Code; HudT.TextSize = 11; HudT.Text = "..."; HudT.Parent = Hud

local fps = 0
RS.RenderStepped:Connect(function() fps += 1 end)

task.spawn(function()
    while task.wait(1) do
        Pill.Text = "FROST CORE | " .. fps
        local ping = 0
        pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
        local min = math.floor((tick() - Sessao.inicio) / 60)
        local ganho = Beli() - Sessao.beli0
        HudT.Text = string.format(
            "Lv %d   Beli %s\nFrag %s   Ping %d\nFPS %d   %dmin\nK:%d B:%d F:%d\n%s",
            Nivel(), tostring(math.floor(Beli())), tostring(math.floor(Frag())), ping, fps, min,
            Sessao.kills, Sessao.baus, Sessao.frutas, Status
        )
        fps = 0
    end
end)

-- ABA FARM
local pF = Paginas["Farm"]
Toggle(pF, 4, "Auto-Missao (aceita, mata, entrega)", "AutoMissao", function(v)
    if v then Config.AutoBau = false; Config.AutoBoss = false; Config.ModoFastAtk = "V1"; Toast("Auto-Missao ligado") end
end)
Toggle(pF, 50, "Entregar automaticamente", "AutoEntrega")
Toggle(pF, 96, "Auto-Bau", "AutoBau", function(v) if v then Config.AutoMissao = false; Config.AutoBoss = false end end)
Toggle(pF, 142, "Auto-Haki (Buso)", "AutoHaki")
Toggle(pF, 188, "Modo Seguro (anti-reset)", "ModoSeguro")
Numero(pF, 234, "Raio de busca:", "RaioBusca", 60, 600, 20)
Numero(pF, 280, "Altitude:", "Altitude", 0, 50, 2)

local bAtk = Instance.new("TextButton")
bAtk.Size = UDim2.new(1, -8, 0, 42); bAtk.Position = UDim2.new(0, 4, 0, 326)
bAtk.Font = Enum.Font.GothamBold; bAtk.TextSize = 11; bAtk.Parent = pF
Instance.new("UICorner", bAtk).CornerRadius = UDim.new(0, 7)
local function AttAtk()
    if Config.ModoFastAtk == "OFF" then
        bAtk.BackgroundColor3 = Color3.fromRGB(56, 65, 82); bAtk.TextColor3 = Color3.new(1, 1, 1); bAtk.Text = "Fast Attack: OFF"
    elseif Config.ModoFastAtk == "V1" then
        bAtk.BackgroundColor3 = Color3.fromRGB(0, 180, 110); bAtk.TextColor3 = Color3.new(1, 1, 1); bAtk.Text = "Fast Attack: V1 (FARM)"
    else
        bAtk.BackgroundColor3 = Color3.fromRGB(225, 155, 0); bAtk.TextColor3 = Color3.fromRGB(15, 15, 15); bAtk.Text = "Fast Attack: V2 (CURTO)"
    end
end
Refreshers["Atk"] = AttAtk; AttAtk()
bAtk.MouseButton1Click:Connect(function()
    Config.ModoFastAtk = (Config.ModoFastAtk == "OFF") and "V1" or (Config.ModoFastAtk == "V1") and "V2" or "OFF"
    AttAtk(); Salvar()
end)

Botao(pF, 372, "PANICO: PARAR TUDO", Color3.fromRGB(190, 45, 55), function()
    for _, k in ipairs({ "AutoMissao", "AutoBau", "AutoBoss", "AutoFruta", "AutoRota", "AutoRaid", "AutoCDK", "FruitSniper" }) do Config[k] = false end
    Config.ModoFastAtk = "OFF"; Pousar(); Status = "Parado."; Toast("Tudo parado", Color3.fromRGB(150, 40, 50)); Refresh()
end)

-- ABA BOSS
local pB = Paginas["Boss"]
Toggle(pB, 4, "Auto-Boss (qualquer chefe)", "AutoBoss", function(v)
    if v then Config.AutoMissao = false; Config.AutoBau = false; Config.ModoFastAtk = "V1"; Toast("Boss farm ligado") end
end)
Numero(pB, 50, "HP minimo p/ ser boss:", "BossHP", 200, 20000, 200)
local filtroRow = Instance.new("Frame")
filtroRow.Size = UDim2.new(1, -8, 0, 42); filtroRow.Position = UDim2.new(0, 4, 0, 96)
filtroRow.BackgroundColor3 = CARD; filtroRow.Parent = pB
Instance.new("UICorner", filtroRow).CornerRadius = UDim.new(0, 7)
local fl = Instance.new("TextLabel")
fl.Size = UDim2.new(0, 96, 1, 0); fl.Position = UDim2.new(0, 8, 0, 0)
fl.BackgroundTransparency = 1; fl.TextXAlignment = Enum.TextXAlignment.Left
fl.TextColor3 = Color3.fromRGB(232, 238, 248); fl.Font = Enum.Font.GothamSemibold; fl.TextSize = 11
fl.Text = "Nome do boss:"; fl.Parent = filtroRow
local fbox = Instance.new("TextBox")
fbox.Size = UDim2.new(0, 140, 0, 28); fbox.Position = UDim2.new(1, -148, 0, 7)
fbox.BackgroundColor3 = Color3.fromRGB(13, 18, 27); fbox.TextColor3 = ACCENT
fbox.Font = Enum.Font.GothamBold; fbox.TextSize = 11; fbox.PlaceholderText = "vazio = qualquer"
fbox.Text = Config.BossAlvo; fbox.Parent = filtroRow
Instance.new("UICorner", fbox).CornerRadius = UDim.new(0, 6)
fbox.FocusLost:Connect(function() Config.BossAlvo = fbox.Text; Salvar() end)

Botao(pB, 142, "BOSS MAIS PROXIMO AGORA", Color3.fromRGB(0, 125, 210), function()
    local l = Inimigos(8000, 1, Config.BossAlvo ~= "" and Config.BossAlvo or nil, Config.BossHP)
    if l[1] then Voar(l[1].p.CFrame * CFrame.new(0, 10, 0)); Toast("Indo: " .. l[1].m.Name)
    else Toast("Nenhum boss na area", Color3.fromRGB(150, 40, 50)) end
end)

Botao(pB, 188, "CDK: ACENDER TOCHAS + CAPITAO", Color3.fromRGB(150, 60, 190), function()
    Config.AutoCDK = true; Config.ModoFastAtk = "V1"; Toast("CDK ligado (Cursed Ship)")
end)

-- ABA FRUTA
local pFr = Paginas["Fruta"]
Toggle(pFr, 4, "Auto-Compra de fruta", "AutoFruta", function(v) if v then Toast("Compra automatica ligada") end end)
Ciclo(pFr, 50, "Raridade minima", "FrutaMinRar", Raridade)
Numero(pFr, 96, "Reserva de Beli:", "BeliReserva", 0, 10000000, 50000)
Numero(pFr, 142, "Preco maximo:", "FrutaMaxPreco", 100000, 9000000, 100000)
Toggle(pFr, 188, "Fruit Sniper (pega do chao)", "FruitSniper", function(v) if v then Toast("Sniper ligado") end end)
Numero(pFr, 234, "Hop sem fruta (min, 0=off):", "HopSemFruta", 0, 30, 1)
Botao(pFr, 280, "SERVER HOP", Color3.fromRGB(0, 125, 210), Hop)

local tabela = Instance.new("TextLabel")
tabela.Size = UDim2.new(1, -8, 0, 150); tabela.Position = UDim2.new(0, 4, 0, 326)
tabela.BackgroundColor3 = CARD; tabela.TextColor3 = Color3.fromRGB(200, 212, 228)
tabela.Font = Enum.Font.Code; tabela.TextSize = 9; tabela.TextWrapped = true
tabela.TextXAlignment = Enum.TextXAlignment.Left; tabela.TextYAlignment = Enum.TextYAlignment.Top
tabela.Text = "Faixas: Comum <=100k | Incomum <=500k | Raro <=1.5M\nEpico <=3M | Lendario >3M\n\nDica: use reserva alta e raridade Epico\npara nao comprar fruta ruim."
tabela.Parent = pFr

-- ABA EXTRA
local pE = Paginas["Extra"]
Toggle(pE, 4, "Rota de baus multi-ilha", "AutoRota", function(v) if v then Toast("Rota ligada") end end)
Ciclo(pE, 50, "Mar da rota", "IlhaAtual", { "Sea1", "Sea2", "Sea3" })
Numero(pE, 96, "Raio por ilha:", "RotaRaio", 100, 900, 50)
Toggle(pE, 142, "Auto-Raid", "AutoRaid", function(v) if v then Toast("Raid ligado") end end)
Toggle(pE, 188, "Velocidade e pulo custom", "VelAtiva")
Numero(pE, 234, "Velocidade:", "Velocidade", 16, 350, 10)
Numero(pE, 280, "Pulo:", "Pulo", 50, 300, 10)
Numero(pE, 326, "Velocidade do voo:", "TweenVel", 100, 400, 20)
Botao(pE, 372, "RESETAR PERSONAGEM", Color3.fromRGB(0, 125, 210), function() pcall(function() Char():BreakJoints() end) end)

-- ABA FPS
local pFps = Paginas["Fps"]
Toggle(pFps, 4, "HUD na tela", "HudAtivo", function(v) Hud.Visible = v end)
Toggle(pFps, 50, "Ocultar jogadores", "OcultarJogadores")
Toggle(pFps, 96, "Visao curta", "VisaoCurta", function(v)
    Lighting.FogEnd = v and 1200 or 100000; Lighting.FogStart = v and 900 or 100000
end)
Botao(pFps, 142, "LIMPAR RAM", Color3.fromRGB(0, 125, 210), function() collectgarbage("collect") end)
Botao(pFps, 188, "RESETAR CONFIG", Color3.fromRGB(190, 45, 55), function()
    for k, v in pairs(Padrao) do Config[k] = v end
    Salvar(); Refresh(); Hud.Visible = Config.HudAtivo
end)

task.spawn(function()
    while task.wait(4) do
        if Config.OcultarJogadores then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and p.Character then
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
    for _, k in ipairs({ "AutoMissao", "AutoBau", "AutoBoss", "AutoFruta", "AutoRota", "AutoRaid", "AutoCDK", "FruitSniper" }) do Config[k] = false end
    Config.ModoFastAtk = "OFF"; PararVoo(); RestaurarColisao()
    if Gui then pcall(function() Gui:Destroy() end) end
    G.FrostCore_Ativo = nil
end

TrocarAba(Config.Aba or "Farm")
Sessao.beli0 = Beli()
Notificar("Frost Core v2", "Completo. Toque em FROST CORE.", 4)

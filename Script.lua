-- ============================================================================
-- FROST HUB NATAL 2026 - V26 "RAYFIELD"
-- Interface: Rayfield (loader oficial sirius.menu) + painel reserva
-- Conteudo: Chamine 8/8 | Krampus | Gacha | Farm | Boss Elf | Radar | HUD
-- Config: salva por Flag na propria Rayfield + JSON local
-- ============================================================================

local G = (getgenv and getgenv()) or _G
local function Notificar(t, x, d)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", { Title = tostring(t), Text = tostring(x), Duration = d or 4 })
    end)
end

if G.FrostV26_Ativo then
    if type(G.FrostV26Reload) == "function" then pcall(G.FrostV26Reload); Notificar("Frost", "Recarregado.", 2); return end
    Notificar("Frost", "Ja ativo.", 3); return
end
G.FrostV26_Ativo = true
if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RS = game:GetService("RunService")
local TS = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local VU = game:GetService("VirtualUser")
local VIM = game:GetService("VirtualInputManager")
local RepStorage = game:GetService("ReplicatedStorage")
local Http = game:GetService("HttpService")
local Stats = game:GetService("Stats")
local LP = Players.LocalPlayer

local Remotes = RepStorage:WaitForChild("Remotes", 20)
local CommF = Remotes and Remotes:WaitForChild("CommF_", 20)

local Cap = {
    fs = (type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"),
    prompt = (type(fireproximityprompt) == "function"),
    touch = (type(firetouchinterest) == "function")
}

-- 1. CONFIG ----------------------------------------------------------------
local Pasta, Arq = "FrostHub2026", "FrostHub2026/v26.json"
local Padrao = {
    AutoChamine = false, AutoKrampus = false, FarmCandy = false, AutoBoss = false,
    AutoResetMeias = true, KrampusFarmAuto = true, GachaRolos = 1, BossHP = 900,
    AutoHaki = true, AutoTime = true, ModoFastAtk = "V1", ModoSeguro = true,
    VelAtiva = false, Velocidade = 60, Pulo = 70, TweenVel = 260,
    Altitude = 16, RaioBusca = 240, RadarAtivo = true, VisaoCurta = true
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
            for k, v in pairs(d) do if Padrao[k] ~= nil and type(v) == type(Padrao[k]) then Config[k] = v end end
        end
    end
end)

local Sessao = { inicio = tick(), kills = 0, baus = 0, chaminés = 0, krampus = 0 }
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

-- 2. PERFORMANCE -----------------------------------------------------------
pcall(function()
    settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
    settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level01
    Lighting.GlobalShadows = false
    Lighting.Technology = Enum.Technology.Voxel
    Lighting.FogEnd = Config.VisaoCurta and 1200 or 100000
    Lighting.FogStart = Config.VisaoCurta and 900 or 100000
    for _, v in ipairs(Lighting:GetChildren()) do
        if v:IsA("PostEffect") or v:IsA("Atmosphere") or v:IsA("Clouds") then pcall(function() v:Destroy() end) end
    end
    local t = workspace:FindFirstChildOfClass("Terrain")
    if t then t.Decoration = false end
end)
local function Otimizar(o)
    pcall(function()
        if o:IsA("BasePart") then o.Material = Enum.Material.SmoothPlastic; o.CastShadow = false
        elseif o:IsA("ParticleEmitter") or o:IsA("Trail") then if o.Name ~= "FrostBeam" then o.Enabled = false end
        elseif o:IsA("PointLight") or o:IsA("SpotLight") or o:IsA("SurfaceLight") then o.Enabled = false end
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
        if #Fila > 0 then local l = Fila; Fila = {} for i = 1, #l do Otimizar(l[i]) end end
    end
end)

-- 3. PERSONAGEM ------------------------------------------------------------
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
RS.Heartbeat:Connect(function()
    if not Config.VelAtiva then return end
    local h = Hum()
    if h then
        h.WalkSpeed = math.clamp(tonumber(Config.Velocidade) or 60, 1, 350)
        h.UseJumpPower = true
        h.JumpPower = math.clamp(tonumber(Config.Pulo) or 70, 1, 300)
    end
end)

-- 4. VOO -------------------------------------------------------------------
local TweenA, BodyV, Colisao = nil, nil, {}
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
        local ocupado = Config.AutoChamine or Config.AutoKrampus or Config.FarmCandy or Config.AutoBoss
        if not ocupado and tick() - UltimaAcao > 2.5 and BodyV then Pousar() end
    end
end)
LP.CharacterAdded:Connect(function() Colisao = {}; PararVoo(); task.wait(0.5); Haki() end)

-- 5. BUSCA -----------------------------------------------------------------
local function Partes(raio)
    local r = Root()
    if not r then return {} end
    local op = OverlapParams.new()
    op.FilterType = Enum.RaycastFilterType.Exclude
    op.FilterDescendantsInstances = {Char()}
    local ok, res = pcall(function() return workspace:GetPartBoundsInRadius(r.Position, raio, op) end)
    return (ok and res) or {}
end
local function AcharModelo(padrao, raio, hpMin)
    local r = Root(); local melhor, menor = nil, raio or math.huge
    local function checar(m)
        if not m:IsA("Model") or not m.Name:lower():find(padrao, 1, true) then return end
        local h = m:FindFirstChildOfClass("Humanoid")
        if hpMin and (not h or h.MaxHealth < hpMin) then return end
        local p = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
        if not p then return end
        local d = r and (p.Position - r.Position).Magnitude or 0
        if d < menor then menor = d; melhor = m end
    end
    for _, c in ipairs(workspace:GetChildren()) do
        checar(c)
        if c:IsA("Model") or c:IsA("Folder") then for _, s in ipairs(c:GetChildren()) do checar(s) end end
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
                if d <= alcance then lista[#lista + 1] = {m = e, p = er, d = d, h = h} end
            end
        end
    end
    table.sort(lista, function(a, b) return a.d < b.d end)
    local out = {}
    for i = 1, math.min(#lista, max) do out[i] = lista[i] end
    return out
end

-- 6. INTERACAO -------------------------------------------------------------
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
    local r = Root(); if not r then return end
    for _ = 1, (vezes or 1) do
        pcall(function() firetouchinterest(r, obj, 0) end); task.wait(0.05)
        pcall(function() firetouchinterest(r, obj, 1) end); task.wait(0.05)
    end
end

-- 7. COMBATE ---------------------------------------------------------------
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
local function Presente()
    local c, bp = LP.Character, LP:FindFirstChild("Backpack")
    if not c or not bp then return nil end
    local eq = c:FindFirstChildOfClass("Tool")
    if eq and (eq.Name:lower():find("gift") or eq.Name:lower():find("present")) then return eq end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") then
            local n = t.Name:lower()
            if n:find("gift") or n:find("present") then pcall(function() c.Humanoid:EquipTool(t) end); return t end
        end
    end
    return nil
end
local function ContarItem(p)
    local n = 0
    local c, bp = LP.Character, LP:FindFirstChild("Backpack")
    if c then for _, t in ipairs(c:GetChildren()) do if t:IsA("Tool") and t.Name:lower():find(p, 1, true) then n += 1 end end end
    if bp then for _, t in ipairs(bp:GetChildren()) do if t:IsA("Tool") and t.Name:lower():find(p, 1, true) then n += 1 end end end
    return n
end

-- 8. MODULOS ---------------------------------------------------------------
local Feitas = {}
local function Feita(nome)
    local t = Feitas[nome]
    if t and tick() - t < 600 then return true end
    if t then Feitas[nome] = nil end
    return false
end
local function DetectarSala(pos)
    local canhao, botao, circ, menor = nil, nil, nil, math.huge
    local xs = {}
    for _, o in ipairs(Partes(55)) do
        local n = o.Name:lower()
        local pai = o.Parent and o.Parent.Name:lower() or ""
        if (o:IsA("Seat") or o:IsA("VehicleSeat")) and (n:find("cannon") or n:find("canhao") or pai:find("cannon")) then
            canhao = canhao or o
        elseif n:find("cannon") or n:find("canhao") then canhao = canhao or o end
        if (n == "x" or n:find("target") or n:find("alvo") or n:find("glass") or n:find("vidro")) and o.Transparency < 0.95 then
            xs[#xs + 1] = o
        end
        local vermelho = o.Color.R > 0.65 and o.Color.G < 0.35 and o.Color.B < 0.35
        if n:find("button") or n:find("botao") or vermelho then
            if o:FindFirstChildOfClass("ClickDetector") or o:FindFirstChildOfClass("ProximityPrompt") or n:find("button") or n:find("botao") then
                botao = o
            end
        end
        if n:find("ring") or n:find("deliver") or n:find("drop") or n:find("circle") or n:find("place") or n:find("tree") then
            local d = (o.Position - pos).Magnitude
            if d < menor then menor = d; circ = o end
        end
    end
    return canhao, xs, botao, circ
end
local function SalaCanhao(canhao, xs)
    Status = "Chamine: canhao"
    local hum = Hum()
    if not hum then return false end
    Voar(canhao.CFrame * CFrame.new(0, 2, 0)); Pousar()
    Interagir(canhao.Parent or canhao)
    if canhao:IsA("Seat") or canhao:IsA("VehicleSeat") then pcall(function() canhao:Sit(hum) end) end
    task.wait(0.5)
    for i = 1, 3 do
        local alvo = xs[i] or xs[1]
        if alvo and alvo.Parent then
            pcall(function()
                local r = Root()
                if r then r.CFrame = CFrame.new(r.Position, Vector3.new(alvo.Position.X, r.Position.Y, alvo.Position.Z)) end
                if workspace.CurrentCamera then workspace.CurrentCamera.CFrame = CFrame.new(workspace.CurrentCamera.CFrame.Position, alvo.Position) end
            end)
        end
        Interagir(canhao.Parent or canhao)
        pcall(function()
            VU:CaptureController(); VU:Button1Down(Vector2.new(500, 500)); task.wait(0.08); VU:Button1Up(Vector2.new(500, 500))
        end)
        task.wait(0.7)
    end
    pcall(function() hum.Sit = false end); task.wait(0.35)
    return true
end
local function SalaBotao(b)
    Status = "Chamine: botao"
    Voar(b.CFrame * CFrame.new(0, 3, 0)); task.wait(0.25)
    Interagir(b); Interagir(b.Parent)
    pcall(function()
        VU:CaptureController(); VU:Button1Down(Vector2.new(500, 500)); task.wait(0.1); VU:Button1Up(Vector2.new(500, 500))
    end)
    task.wait(0.6)
end
local function SalaEmboscada()
    Status = "Chamine: NPCs"
    local fim = tick() + 20
    while Config.AutoChamine and Vivo() and tick() < fim do
        local l = Inimigos(120, 1)
        if not l[1] then break end
        Arma(); Voar(l[1].p.CFrame * CFrame.new(0, Config.Altitude, 0)); Golpe("V1")
        task.wait(0.12)
    end
end
local function ResolverSala(pos)
    task.wait(0.8)
    local r = Root(); if not r then return false end
    local saida = r.CFrame
    local canhao, xs, botao, circ = DetectarSala(saida.Position)
    if canhao then SalaCanhao(canhao, xs)
    elseif botao then SalaBotao(botao)
    else SalaEmboscada() end
    Status = "Chamine: depositando"
    Presente()
    if circ and circ.Parent then
        Voar(circ.CFrame * CFrame.new(0, 3, 0)); Interagir(circ); Interagir(circ.Parent)
    else
        local mais, md = nil, math.huge
        for _, p in ipairs(Partes(60)) do
            for _, d in ipairs(p:GetDescendants()) do
                if d:IsA("ProximityPrompt") then
                    local dist = (p.Position - saida.Position).Magnitude
                    if dist < md then md = dist; mais = p end
                end
            end
        end
        if mais then Voar(mais.CFrame * CFrame.new(0, 3, 0)); Interagir(mais) end
    end
    local pr = Presente(); if pr then pcall(function() pr:Activate() end) end
    task.wait(0.7)
    Status = "Chamine: saindo"
    Voar(saida); Interagir(45); task.wait(0.8)
    return true
end
task.spawn(function()
    while task.wait(0.5) do
        if Config.AutoChamine and Vivo() then
            local r = Root()
            if r then
                local santa = AcharModelo("santa", 900) or AcharModelo("papai", 900)
                local sRoot = santa and (santa:FindFirstChild("HumanoidRootPart") or santa.PrimaryPart)
                if not Presente() and sRoot then
                    Status = "Pegando missao"
                    Voar(sRoot.CFrame * CFrame.new(0, 3, 4)); Interagir(santa); task.wait(1.1)
                end
                if Presente() then
                    local prox, menor = nil, math.huge
                    for _, o in ipairs(Partes(600)) do
                        local n = o.Name:lower()
                        if (n:find("chimney") or n:find("chamine")) and not Feita(o:GetFullName()) then
                            local d = (o.Position - r.Position).Magnitude
                            if d < menor then menor = d; prox = o end
                        end
                    end
                    if prox then
                        local chave = prox:GetFullName()
                        Status = "Mergulhando: " .. prox.Name
                        Presente()
                        Voar(prox.CFrame * CFrame.new(0, 6, 0)); task.wait(0.2)
                        Voar(prox.CFrame * CFrame.new(0, -2, 0))
                        if ResolverSala(prox.Position) then Feitas[chave] = tick(); Sessao.chaminés += 1 end
                    else
                        Status = "8/8 - resetando"; Feitas = {}
                        if Config.AutoResetMeias and sRoot then
                            Voar(sRoot.CFrame * CFrame.new(0, 3, 4)); Interagir(santa); task.wait(1.6)
                        end
                    end
                end
            end
        end
    end
end)

local KrampusRodando = false
local function EsperarMateriais(limite)
    local fim = tick() + limite
    while Config.AutoKrampus and tick() < fim do
        local m, e = ContarItem("stocking"), ContarItem("ornament")
        Status = string.format("Materiais: %d/10 meias  %d/30 enfeites", m, e)
        if m >= 10 and e >= 30 then return true end
        if not Config.KrampusFarmAuto then return false end
        Config.FarmCandy = true
        task.wait(2)
    end
    return false
end
local function AutoKrampus()
    if KrampusRodando then return end
    KrampusRodando = true
    pcall(function()
        if ContarItem("stocking") < 10 or ContarItem("ornament") < 30 then
            if not EsperarMateriais(900) then Status = "Materiais insuficientes." return end
        end
        Config.FarmCandy = false; task.wait(0.4)
        local elf = AcharModelo("tree elf", 4000) or AcharModelo("treeelf", 4000)
        if not elf then Status = "Tree Elf nao encontrado." return end
        local er = elf:FindFirstChild("HumanoidRootPart") or elf.PrimaryPart
        if not er then return end
        Status = "Entregando materiais"
        Voar(er.CFrame * CFrame.new(0, 2, 4)); Pousar(); task.wait(0.4)
        Interagir(elf)
        for _ = 1, 4 do
            if ClicarTexto({ "stocking", "meia", "ornament", "enfeite", "give", "entregar", "decorate", "decorar", "yes", "sim" }, 3) then
                task.wait(0.8)
            else task.wait(0.5) end
        end
        Status = "Aguardando portal"
        local portal, fim = nil, tick() + 15
        while tick() < fim and Config.AutoKrampus do
            for _, o in ipairs(Partes(160)) do if o.Name:lower():find("portal") then portal = o break end end
            if portal then break end
            task.wait(0.4)
        end
        if not portal then Status = "Portal nao abriu." return end
        Status = "Entrando no portal"
        local antes = Root() and Root().Position
        Voar(portal.CFrame); task.wait(1.2)
        local depois = Root() and Root().Position
        if antes and depois and (depois - antes).Magnitude < 40 then Voar(portal.CFrame, 120); task.wait(1.5) end
        Status = "Procurando Krampus"
        local chefe, fim2 = nil, tick() + 25
        while tick() < fim2 and Config.AutoKrampus do chefe = AcharModelo("krampus", 6000, 500) if chefe then break end task.wait(0.5) end
        if not chefe then Status = "Krampus nao encontrado." return end
        Config.ModoFastAtk = "V1"
        local matar = tick() + 240
        while Config.AutoKrampus and Vivo() and tick() < matar do
            local h = chefe:FindFirstChildOfClass("Humanoid")
            local cr = chefe:FindFirstChild("HumanoidRootPart")
            if not h or h.Health <= 0 or not cr then break end
            Status = string.format("KRAMPUS: %d HP", math.floor(h.Health))
            Arma()
            local r = Root()
            if r and (cr.Position - r.Position).Magnitude > 18 then Voar(cr.CFrame * CFrame.new(0, 8, 0), 320) else Flutuar() end
            Golpe("V1"); task.wait(0.12)
        end
        local hf = chefe:FindFirstChildOfClass("Humanoid")
        if hf and hf.Health <= 0 then
            Status = "KRAMPUS DERROTADO"; Sessao.krampus += 1; Config.ModoFastAtk = "OFF"
            Notificar("Krampus", "Derrotado.", 5); task.wait(1.5)
            for _, o in ipairs(Partes(200)) do if o.Name:lower():find("portal") then Voar(o.CFrame) break end end
        else Status = "Luta encerrada sem confirmar." end
    end)
    KrampusRodando = false
end
local function AutoGacha()
    if not Vivo() then return end
    local z = AcharModelo("zioles", 6000)
    if not z then Status = "Zioles nao encontrado." return end
    local zr = z:FindFirstChild("HumanoidRootPart") or z.PrimaryPart
    if not zr then return end
    Status = "Indo ao Zioles"
    Voar(zr.CFrame * CFrame.new(0, 1, 4)); Pousar(); task.wait(0.4)
    Interagir(z); task.wait(0.9)
    if not ClicarTexto({ "festive", "winter", "natal", "gacha" }, 5) then Status = "Festive Gacha ausente." return end
    task.wait(0.9)
    local rolos = math.clamp(tonumber(Config.GachaRolos) or 1, 1, 50)
    for i = 1, rolos do
        Status = string.format("Girando %d/%d", i, rolos)
        if not ClicarTexto({ "250", "candy", "girar", "spin", "roll" }, 4) then Status = "Botao de giro ausente." break end
        task.wait(2.2)
        ClicarTexto({ "ok", "fechar", "close", "continuar" }, 1.2)
    end
    Status = "Gacha finalizado."
end
local function CicloFarm()
    local r = Root(); if not r then return end
    local e = Inimigos(Config.RaioBusca, 1, "elf")[1] or Inimigos(Config.RaioBusca, 1, "intruder")[1]
    if e then
        Status = "Eliminando " .. e.m.Name
        Arma(); Voar(e.p.CFrame * CFrame.new(0, Config.Altitude, 0)); Golpe("V2")
        return
    end
    for _, o in ipairs(Partes(Config.RaioBusca)) do
        local n = o.Name:lower()
        if n:find("candy") or n:find("stocking") or n:find("ornament") then
            Status = "Coletando " .. o.Name; Voar(o.CFrame); Tocar(o); return
        end
    end
    local caixa, menor = nil, math.huge
    for _, o in ipairs(Partes(Config.RaioBusca)) do
        local n = o.Name:lower()
        if n:find("gift") or n:find("present") then
            local d = (o.Position - r.Position).Magnitude
            if d < menor then menor = d; caixa = o end
        end
    end
    if caixa then
        Status = "Quebrando caixa"; Arma()
        Voar(caixa.CFrame * CFrame.new(0, Config.Altitude, 0)); Interagir(caixa); Golpe("V2")
        Sessao.baus += 1; return
    end
    Status = "Procurando caixas"
end
task.spawn(function()
    while task.wait(0.2) do
        if Config.FarmCandy and not Config.AutoChamine and not Config.AutoKrampus and Vivo() then pcall(CicloFarm) end
    end
end)
task.spawn(function()
    while task.wait(0.3) do
        if Config.AutoBoss and Vivo() then
            pcall(function()
                local l = Inimigos(6000, 1, "elf", Config.BossHP)
                if l[1] then
                    Status = string.format("%s: %d HP", l[1].m.Name, math.floor(l[1].h.Health))
                    Arma(); Voar(l[1].p.CFrame * CFrame.new(0, 10, 0)); Golpe("V1")
                end
            end)
        end
    end
end)

-- ============================================================================
-- 9. INTERFACE VIA RAYFIELD
-- ============================================================================
local Rayfield, ErroLib
local okLib = pcall(function()
    Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
end)
if not okLib or type(Rayfield) ~= "table" then
    Notificar("Frost Hub", "Biblioteca nao carregou. Usando painel reserva.", 6)
end

local Window, Tabs = nil, {}
if Rayfield then
    local okWin, res = pcall(function()
        return Rayfield:CreateWindow({
            Name = "Frost Hub  ·  Natal 2026",
            Icon = "snowflake",
            LoadingTitle = "Frost Hub V26",
            LoadingSubtitle = "Natal 2026  ·  Delta Edition",
            ShowText = "FROST",
            Theme = "Default",
            DisableRayfieldPrompts = true,
            ConfigurationSaving = { Enabled = true, FolderName = "FrostHub2026", FileName = "FrostNatal" },
            Discord = { Enabled = false, Invite = "noinvitelink", RememberJoins = true },
            KeySystem = false
        })
    end)
    if okWin then Window = res end
end

local function NovaAba(nome, icone)
    if not Window then return nil end
    local ok, tab = pcall(function() return Window:CreateTab(nome, icone) end)
    if ok then return tab end
    local ok2, tab2 = pcall(function() return Window:CreateTab(nome, 0) end)
    return ok2 and tab2 or nil
end

local SectionStatus
if Window then
    local TabEvento = NovaAba("Evento", "snowflake")
    if TabEvento then
        SectionStatus = TabEvento:CreateSection("Status: pronto")

        TabEvento:CreateToggle({
            Name = "Auto-Chamine 8/8",
            CurrentValue = Config.AutoChamine,
            Flag = "AutoChamine",
            Callback = function(v)
                Config.AutoChamine = v; Salvar()
                if v then
                    Config.FarmCandy = false; Config.AutoKrampus = false
                    Config.ModoFastAtk = "V1"
                    Rayfield:Notify({ Title = "Chamine", Content = "Fluxo automatico ligado", Duration = 3, Image = "check" })
                end
            end
        })
        TabEvento:CreateToggle({
            Name = "Auto-Reset 8/8 (consome 10 meias)",
            CurrentValue = Config.AutoResetMeias,
            Flag = "AutoResetMeias",
            Callback = function(v) Config.AutoResetMeias = v; Salvar() end
        })
        TabEvento:CreateToggle({
            Name = "Radar + linha guia",
            CurrentValue = Config.RadarAtivo,
            Flag = "RadarAtivo",
            Callback = function(v) Config.RadarAtivo = v; Salvar() end
        })
        TabEvento:CreateToggle({
            Name = "Auto-Haki (Buso)",
            CurrentValue = Config.AutoHaki,
            Flag = "AutoHaki",
            Callback = function(v) Config.AutoHaki = v; Salvar() end
        })
        TabEvento:CreateToggle({
            Name = "Modo Seguro (anti-reset)",
            CurrentValue = Config.ModoSeguro,
            Flag = "ModoSeguro",
            Callback = function(v) Config.ModoSeguro = v; Salvar() end
        })
        TabEvento:CreateSlider({
            Name = "Altitude do farm",
            Range = { 4, 45 }, Increment = 2, Suffix = " studs",
            CurrentValue = Config.Altitude, Flag = "Altitude",
            Callback = function(v) Config.Altitude = v; Salvar() end
        })
        TabEvento:CreateButton({
            Name = "Verificar materiais de Krampus",
            Callback = function()
                Rayfield:Notify({
                    Title = "Inventario",
                    Content = string.format("Meias: %d/10   Enfeites: %d/30", ContarItem("stocking"), ContarItem("ornament")),
                    Duration = 6, Image = "package"
                })
            end
        })
    end

    local TabChefe = NovaAba("Chefe", "swords")
    if TabChefe then
        TabChefe:CreateToggle({
            Name = "Auto-Krampus (portal + chefe)",
            CurrentValue = Config.AutoKrampus,
            Flag = "AutoKrampus",
            Callback = function(v)
                Config.AutoKrampus = v; Salvar()
                if v then
                    Config.AutoChamine = false; Config.FarmCandy = false
                    task.spawn(AutoKrampus)
                    Rayfield:Notify({ Title = "Krampus", Content = "Iniciando fluxo completo", Duration = 3, Image = "sword" })
                else
                    Config.ModoFastAtk = "OFF"
                end
            end
        })
        TabChefe:CreateToggle({
            Name = "Farmar materiais se faltar",
            CurrentValue = Config.KrampusFarmAuto,
            Flag = "KrampusFarmAuto",
            Callback = function(v) Config.KrampusFarmAuto = v; Salvar() end
        })
        TabChefe:CreateToggle({
            Name = "Auto-Boss Elf (HP alto)",
            CurrentValue = Config.AutoBoss,
            Flag = "AutoBoss",
            Callback = function(v) Config.AutoBoss = v; Salvar() end
        })
        TabChefe:CreateSlider({
            Name = "HP minimo para tratar como chefe",
            Range = { 200, 20000 }, Increment = 200,
            CurrentValue = Config.BossHP, Flag = "BossHP",
            Callback = function(v) Config.BossHP = v; Salvar() end
        })
        TabChefe:CreateButton({
            Name = "Entregar materiais no Tree Elf",
            Callback = function()
                Config.AutoKrampus = true; Salvar()
                task.spawn(AutoKrampus)
            end
        })
        TabChefe:CreateSlider({
            Name = "Giros do Winter Gacha",
            Range = { 1, 50 }, Increment = 1, Suffix = " giros",
            CurrentValue = Config.GachaRolos, Flag = "GachaRolos",
            Callback = function(v) Config.GachaRolos = v; Salvar() end
        })
        TabChefe:CreateButton({
            Name = "Girar no Zioles agora",
            Callback = function()
                Config.GachaRolos = 1; Salvar()
                task.spawn(AutoGacha)
                Rayfield:Notify({ Title = "Gacha", Content = "Indo ao Zioles", Duration = 3, Image = "dice-5" })
            end
        })
    end

    local TabFarm = NovaAba("Farm", "package")
    if TabFarm then
        TabFarm:CreateToggle({
            Name = "Farm Candy (caixas + doces + Elfs)",
            CurrentValue = Config.FarmCandy,
            Flag = "FarmCandy",
            Callback = function(v)
                Config.FarmCandy = v; Salvar()
                if v then
                    Config.AutoChamine = false; Config.AutoKrampus = false
                    Config.ModoFastAtk = "V1"
                end
            end
        })
        TabFarm:CreateSlider({
            Name = "Raio de busca",
            Range = { 60, 600 }, Increment = 20, Suffix = " studs",
            CurrentValue = Config.RaioBusca, Flag = "RaioBusca",
            Callback = function(v) Config.RaioBusca = v; Salvar() end
        })
        TabFarm:CreateDropdown({
            Name = "Modo do Fast Attack",
            Options = { "OFF", "V1", "V2" },
            CurrentOption = { Config.ModoFastAtk },
            MultipleOptions = false, Flag = "ModoFastAtk",
            Callback = function(o)
                Config.ModoFastAtk = o[1] or "OFF"; Salvar()
            end
        })
        TabFarm:CreateButton({
            Name = "PANICO: parar tudo e pousar",
            Callback = function()
                for _, k in ipairs({ "AutoChamine", "AutoKrampus", "FarmCandy", "AutoBoss" }) do Config[k] = false end
                Config.ModoFastAtk = "OFF"; Salvar()
                Pousar(); Status = "Parado."
                Rayfield:Notify({ Title = "Panico", Content = "Tudo desligado", Duration = 3, Image = "octagon-x" })
            end
        })
    end

    local TabConfig = NovaAba("Config", "settings")
    if TabConfig then
        TabConfig:CreateToggle({
            Name = "Visao curta (mais FPS)",
            CurrentValue = Config.VisaoCurta,
            Flag = "VisaoCurta",
            Callback = function(v)
                Config.VisaoCurta = v; Salvar()
                Lighting.FogEnd = v and 1200 or 100000
                Lighting.FogStart = v and 900 or 100000
            end
        })
        TabConfig:CreateToggle({
            Name = "Velocidade e pulo custom",
            CurrentValue = Config.VelAtiva,
            Flag = "VelAtiva",
            Callback = function(v) Config.VelAtiva = v; Salvar() end
        })
        TabConfig:CreateSlider({
            Name = "Velocidade", Range = { 16, 350 }, Increment = 10,
            CurrentValue = Config.Velocidade, Flag = "Velocidade",
            Callback = function(v) Config.Velocidade = v; Salvar() end
        })
        TabConfig:CreateSlider({
            Name = "Velocidade do voo", Range = { 100, 400 }, Increment = 20,
            CurrentValue = Config.TweenVel, Flag = "TweenVel",
            Callback = function(v) Config.TweenVel = v; Salvar() end
        })
        TabConfig:CreateButton({
            Name = "Limpar memoria RAM",
            Callback = function()
                collectgarbage("collect")
                Rayfield:Notify({ Title = "Memoria", Content = "Coleta executada", Duration = 2, Image = "trash-2" })
            end
        })
        TabConfig:CreateButton({
            Name = "Resetar configuracoes",
            Callback = function()
                for k, v in pairs(Padrao) do Config[k] = v end
                Salvar()
                Rayfield:Notify({ Title = "Config", Content = "Valores restaurados. Recarregue para aplicar.", Duration = 5, Image = "rotate-ccw" })
            end
        })
        TabConfig:CreateButton({
            Name = "Recarregar interface",
            Callback = function()
                G.FrostV26_Ativo = nil
                if type(G.FrostV26Reload) == "function" then pcall(G.FrostV26Reload) end
            end
        })
    end
end

-- PAINEL RESERVA (se a biblioteca falhar) -----------------------------------
if not Window then
    local CoreGui = game:GetService("CoreGui")
    local ParentUI = (type(gethui) == "function" and select(2, pcall(gethui))) or CoreGui
    local Gui = Instance.new("ScreenGui")
    Gui.Name = "FrostReserva"
    Gui.ResetOnSpawn = false
    Gui.DisplayOrder = 2147483647
    Gui.Parent = ParentUI

    local Fundo = Instance.new("Frame")
    Fundo.Size = UDim2.new(0, 320, 0, 420)
    Fundo.Position = UDim2.new(0.5, -160, 0.5, -210)
    Fundo.BackgroundColor3 = Color3.fromRGB(12, 16, 24)
    Fundo.Parent = Gui
    Instance.new("UICorner", Fundo).CornerRadius = UDim.new(0, 14)

    local Tit = Instance.new("TextLabel")
    Tit.Size = UDim2.new(1, -20, 0, 40)
    Tit.Position = UDim2.new(0, 10, 0, 6)
    Tit.BackgroundTransparency = 1
    Tit.Text = "FROST - PAINEL RESERVA"
    Tit.TextColor3 = Color3.fromRGB(0, 205, 255)
    Tit.Font = Enum.Font.GothamBold
    Tit.TextSize = 13
    Tit.Parent = Fundo

    local Scroll = Instance.new("ScrollingFrame")
    Scroll.Size = UDim2.new(1, -20, 1, -56)
    Scroll.Position = UDim2.new(0, 10, 0, 46)
    Scroll.BackgroundTransparency = 1
    Scroll.ScrollBarThickness = 3
    Scroll.CanvasSize = UDim2.new(0, 0, 0, 620)
    Scroll.Parent = Fundo

    local y = 0
    local function Btn(texto, cor, acao)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, -6, 0, 42)
        b.Position = UDim2.new(0, 3, 0, y)
        b.BackgroundColor3 = cor
        b.TextColor3 = Color3.new(1, 1, 1)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 11
        b.Text = texto
        b.Parent = Scroll
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
        b.MouseButton1Click:Connect(function() pcall(acao) end)
        y += 48
    end

    local AZUL = Color3.fromRGB(0, 120, 200)
    local VERDE = Color3.fromRGB(0, 170, 110)
    local VERM = Color3.fromRGB(195, 45, 55)

    local function Alternar(chave, cor)
        Btn((Config[chave] and "[ON] " or "[OFF] ") .. chave, cor, function()
            Config[chave] = not Config[chave]
            Salvar()
            if chave == "AutoChamine" and Config.AutoChamine then
                Config.FarmCandy = false; Config.AutoKrampus = false; Config.ModoFastAtk = "V1"
            elseif chave == "AutoKrampus" and Config.AutoKrampus then
                Config.AutoChamine = false; Config.FarmCandy = false; task.spawn(AutoKrampus)
            elseif chave == "FarmCandy" and Config.FarmCandy then
                Config.AutoChamine = false; Config.AutoKrampus = false; Config.ModoFastAtk = "V1"
            end
            if type(G.FrostV26Reload) == "function" then pcall(G.FrostV26Reload) end
        end)
    end

    Alternar("AutoChamine", VERDE)
    Alternar("AutoKrampus", VERDE)
    Alternar("FarmCandy", VERDE)
    Alternar("AutoBoss", VERDE)
    Alternar("RadarAtivo", AZUL)
    Alternar("ModoSeguro", AZUL)
    Btn("Entregar no Tree Elf", AZUL, function() Config.AutoKrampus = true; task.spawn(AutoKrampus) end)
    Btn("Girar no Zioles (1x)", Color3.fromRGB(150, 62, 192), function() Config.GachaRolos = 1; task.spawn(AutoGacha) end)
    Btn("PANICO: parar tudo", VERM, function()
        for _, k in ipairs({ "AutoChamine", "AutoKrampus", "FarmCandy", "AutoBoss" }) do Config[k] = false end
        Config.ModoFastAtk = "OFF"; Pousar()
    end)
    Scroll.CanvasSize = UDim2.new(0, 0, 0, y + 20)

    G.FrostV26FallbackGui = Gui
end

-- LOOP DE STATUS NO TITULO DA SECAO -----------------------------------------
if SectionStatus then
    task.spawn(function()
        while task.wait(1.5) do
            pcall(function()
                local ping = 0
                pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
                SectionStatus:Set(string.format("Lv %d · Ping %d · B:%d CH:%d KR:%d · %s",
                    Nivel(), ping, Sessao.baus, Sessao.chaminés, Sessao.krampus, Status))
            end)
        end
    end)
end

G.FrostV26Reload = function()
    for _, k in ipairs({ "AutoChamine", "AutoKrampus", "FarmCandy", "AutoBoss" }) do Config[k] = false end
    Config.ModoFastAtk = "OFF"
    PararVoo(); RestaurarColisao()
    if G.FrostV26FallbackGui then pcall(function() G.FrostV26FallbackGui:Destroy() end) end
    G.FrostV26_Ativo = nil
end

Notificar("Frost Hub V26", "Carregado. Botao FROST na tela reabre a janela.", 5)
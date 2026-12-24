-- ============================================================================
-- FROST HUB - NATAL 2026 - "MAX" (V24)
-- Evento: Chamine 8/8 | Krampus | Winter Gacha | Farm de Caixas e Elfs
-- Motor: voo com colisao restaurada, timeout, watchdog, busca espacial
-- Visual: gradiente, brilho pulsante, neve, toasts, HUD de sessao
-- Alvo: Delta / Android (toque real, botoes grandes, tudo em pcall)
-- ============================================================================

local G = (getgenv and getgenv()) or _G
local function Notificar(t, x, d)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", { Title = tostring(t), Text = tostring(x), Duration = d or 3 })
    end)
end

if G.FrostNatal_Ativo then
    if type(G.FrostNatalReload) == "function" then
        pcall(G.FrostNatalReload); Notificar("Frost Hub", "Recarregado.", 2); return
    end
    Notificar("Frost Hub", "Ja ativo. Feche a janela pelo X.", 3); return
end
G.FrostNatal_Ativo = true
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
local Stats = game:GetService("Stats")
local LP = Players.LocalPlayer

local Remotes = RepStorage:WaitForChild("Remotes", 20)
local CommF = Remotes and Remotes:WaitForChild("CommF_", 20)

-- 2. CONFIG -----------------------------------------------------------------
local Pasta, Arq = "FrostHubNatal2026", "FrostHubNatal2026/v24.json"
local Padrao = {
    AutoChamine = false, AutoKrampus = false, AutoGacha = false, FarmCandy = false,
    AutoBoss = false, FruitSniper = false, AutoResetMeias = true, KrampusFarmAuto = true,
    GachaRolos = 1, BossHP = 900,
    AutoHaki = true, AutoTime = true, ModoFastAtk = "OFF", ModoSeguro = true,
    VelAtiva = false, Velocidade = 60, Pulo = 70, TweenVel = 260,
    Altitude = 16, RaioBusca = 240, RadarAtivo = true,
    OcultarJogadores = false, VisaoCurta = true, HudAtivo = true, Aba = "Evento"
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

-- 4. PERFORMANCE ------------------------------------------------------------
pcall(function()
    if Cap.fflag then
        for k, v in pairs({
            ["DFIntDebugFRMQualityLevelOverride"] = "1", ["FIntDebugForceMSAASamples"] = "0",
            ["DFIntTextureQualityOverride"] = "0", ["DFFlagTextureQualityOverrideEnabled"] = "True",
            ["FIntFRMMaxGrassDistance"] = "0", ["FIntFRMMinGrassDistance"] = "0"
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
        local ocupado = Config.AutoChamine or Config.AutoKrampus or Config.FarmCandy or Config.AutoBoss
        if not ocupado and tick() - UltimaAcao > 2.5 and BodyV then Pousar() end
    end
end)
LP.CharacterAdded:Connect(function() Colisao = {}; PararVoo(); task.wait(0.5); Haki() end)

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
    local r = Root(); if not r then return end
    for _ = 1, (vezes or 1) do
        pcall(function() firetouchinterest(r, obj, 0) end); task.wait(0.05)
        pcall(function() firetouchinterest(r, obj, 1) end); task.wait(0.05)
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

-- 10. RADAR ----------------------------------------------------------------
local Feixe, AttA, AttB = nil, nil, nil
local Marcadores = {}

local function LimparRadar()
    for alvo, tag in pairs(Marcadores) do pcall(function() if tag then tag:Destroy() end end) end
    Marcadores = {}
    if Feixe then pcall(function() Feixe:Destroy() end) Feixe = nil end
end

local function Marcar(alvo, texto, cor)
    if not Config.RadarAtivo or not alvo or not alvo.Parent or Marcadores[alvo] then return end
    if alvo:IsA("BasePart") and alvo.Transparency >= 0.95 then return end
    local bg = Instance.new("BillboardGui")
    bg.Name = "FrostTag"; bg.AlwaysOnTop = true
    bg.Size = UDim2.new(0, 150, 0, 28); bg.StudsOffset = Vector3.new(0, 3, 0); bg.Parent = alvo
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 1, 0); l.BackgroundTransparency = 1
    l.TextColor3 = cor; l.TextStrokeTransparency = 0.25
    l.Font = Enum.Font.GothamBold; l.TextSize = 11; l.Text = texto; l.Parent = bg
    Marcadores[alvo] = bg
    task.spawn(function()
        while bg.Parent and Config.RadarAtivo and alvo.Parent do
            local r = Root()
            if r then
                local ok, pos = pcall(function() return alvo:IsA("BasePart") and alvo.Position or alvo:GetPivot().Position end)
                if ok and pos then l.Text = texto .. " [" .. math.floor((pos - r.Position).Magnitude / 3) .. "m]" end
            end
            task.wait(0.4)
        end
        pcall(function() bg:Destroy() end); Marcadores[alvo] = nil
    end)
end

task.spawn(function()
    while task.wait(1.4) do
        pcall(function()
            if not Config.RadarAtivo then LimparRadar() return end
            local r = Root(); if not r then return end
            local perto, menor = nil, math.huge
            for _, o in ipairs(Partes(380)) do
                local n = o.Name:lower()
                if n:find("gift") or n:find("present") or n:find("chest") then
                    Marcar(o, "CAIXA", Color3.fromRGB(0, 255, 140))
                    local d = (o.Position - r.Position).Magnitude
                    if d < menor then menor = d; perto = o end
                elseif n:find("chimney") or n:find("chamine") then Marcar(o, "CHAMINE", Color3.fromRGB(255, 215, 0))
                elseif n:find("stocking") then Marcar(o, "MEIA", Color3.fromRGB(255, 120, 200))
                elseif n:find("ornament") then Marcar(o, "ENFEITE", Color3.fromRGB(130, 205, 255)) end
            end
            local k = AcharModelo("krampus", 3000, 800)
            if k then local p = k:FindFirstChild("HumanoidRootPart") if p then Marcar(p, "KRAMPUS", Color3.fromRGB(255, 70, 70)) end end
            if perto then
                if not Feixe or not Feixe.Parent then
                    AttA = Instance.new("Attachment", r)
                    Feixe = Instance.new("Beam")
                    Feixe.Name = "FrostBeam"; Feixe.Color = ColorSequence.new(Color3.fromRGB(0, 255, 140))
                    Feixe.Width0 = 0.35; Feixe.Width1 = 0.35; Feixe.FaceCamera = true; Feixe.Parent = r
                end
                AttA.Parent = r
                pcall(function()
                    AttB = AttB or Instance.new("Attachment")
                    AttB.Parent = perto
                    Feixe.Attachment0 = AttA; Feixe.Attachment1 = AttB
                end)
            elseif Feixe then pcall(function() Feixe:Destroy() end) Feixe = nil end
        end)
    end
end)

-- 11. CHAMINE ---------------------------------------------------------------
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
        if n:find("button") or n:find("botao") or n:find("switch") or n:find("lever") or vermelho then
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

local function SalaEmboscada(pos)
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
    else SalaEmboscada(saida.Position) end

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
                        if ResolverSala(prox.Position) then
                            Feitas[chave] = tick(); Sessao.chaminés += 1
                        end
                    else
                        Status = "8/8 - resetando"
                        Feitas = {}
                        if Config.AutoResetMeias and sRoot then
                            Voar(sRoot.CFrame * CFrame.new(0, 3, 4)); Interagir(santa); task.wait(1.6)
                        end
                    end
                end
            end
        end
    end
end)

-- 12. KRAMPUS ---------------------------------------------------------------
local KrampusRodando = false
local function EsperarMateriais(limite)
    local fim = tick() + limite
    while Config.AutoKrampus and tick() < fim do
        local m, e = ContarItem("stocking"), ContarItem("ornament")
        Status = string.format("Materiais: meias %d/10 | enfeites %d/30", m, e)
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
        if not elf then Status = "Tree Elf nao encontrado (Polo Norte)." return end
        local er = elf:FindFirstChild("HumanoidRootPart") or elf.PrimaryPart
        if not er then return end

        Status = "Entregando materiais no Tree Elf"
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
            Status = "KRAMPUS DERROTADO"
            Sessao.krampus += 1
            Config.ModoFastAtk = "OFF"
            Notificar("Krampus", "Derrotado. Colete e volte.", 5)
            task.wait(1.5)
            for _, o in ipairs(Partes(200)) do if o.Name:lower():find("portal") then Voar(o.CFrame) break end end
        else
            Status = "Luta encerrada sem confirmar morte."
        end
    end)
    KrampusRodando = false
end

-- 13. GACHA ----------------------------------------------------------------
local function AutoGacha()
    if not Vivo() then return end
    local z = AcharModelo("zioles", 6000)
    if not z then Status = "Zioles nao encontrado." return end
    local zr = z:FindFirstChild("HumanoidRootPart") or z.PrimaryPart
    if not zr then return end
    Status = "Indo ao Zioles"
    Voar(zr.CFrame * CFrame.new(0, 1, 4)); Pousar(); task.wait(0.4)
    Interagir(z); task.wait(0.9)
    if not ClicarTexto({ "festive", "winter", "natal", "gacha" }, 5) then
        Status = "Opcao Festive Gacha nao apareceu."
        return
    end
    task.wait(0.9)
    local rolos = math.clamp(tonumber(Config.GachaRolos) or 1, 1, 50)
    for i = 1, rolos do
        Status = string.format("Girando %d/%d", i, rolos)
        if not ClicarTexto({ "250", "candy", "girar", "spin", "roll" }, 4) then
            Status = "Botao de giro nao encontrado."
            break
        end
        task.wait(2.2)
        ClicarTexto({ "ok", "fechar", "close", "continuar" }, 1.2)
    end
    Status = "Gacha finalizado."
end

-- 14. FARM -----------------------------------------------------------------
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
            Status = "Coletando " .. o.Name
            Voar(o.CFrame); Tocar(o); return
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
        Status = "Quebrando caixa"
        Arma(); Voar(caixa.CFrame * CFrame.new(0, Config.Altitude, 0)); Interagir(caixa); Golpe("V2")
        Sessao.baus += 1
        return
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

-- 15. UI -------------------------------------------------------------------
local ACCENT = Color3.fromRGB(0, 205, 255)
local ACCENT2 = Color3.fromRGB(170, 90, 255)
local BG = Color3.fromRGB(10, 14, 22)
local CARD = Color3.fromRGB(20, 28, 42)
local TXT = Color3.fromRGB(232, 238, 248)
local DIM = Color3.fromRGB(150, 168, 190)

local ParentUI = (Cap.hui and select(2, pcall(gethui))) or CoreGui
for _, v in ipairs(ParentUI:GetChildren()) do if v.Name == "FrostNatalUI" then pcall(function() v:Destroy() end) end end

local Gui = Instance.new("ScreenGui")
Gui.Name = "FrostNatalUI"; Gui.ResetOnSpawn = false; Gui.IgnoreGuiInset = true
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

-- neve decorativa
local Neve = Instance.new("Frame")
Neve.Size = UDim2.new(1, 0, 1, 0); Neve.BackgroundTransparency = 1
Neve.ClipsDescendants = true; Neve.Parent = Gui
for i = 1, 26 do
    local f = Instance.new("Frame")
    local tam = math.random(2, 4)
    f.Size = UDim2.new(0, tam, 0, tam); f.BackgroundColor3 = Color3.new(1, 1, 1)
    f.BackgroundTransparency = math.random(30, 70) / 100
    f.BorderSizePixel = 0; f.Position = UDim2.new(math.random() * 1, 0, -0.02, 0)
    f.Parent = Neve
    Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
    task.spawn(function()
        while f.Parent do
            local dur = math.random(70, 160) / 10
            TS:Create(f, TweenInfo.new(dur, Enum.EasingStyle.Linear), {
                Position = UDim2.new(f.Position.X.Scale, 0, 1.02, 0)
            }):Play()
            task.wait(dur)
            if f.Parent then f.Position = UDim2.new(math.random() * 1, 0, -0.02, 0) end
        end
    end)
end

-- pill
local Pill = Instance.new("TextButton")
Pill.Size = UDim2.new(0, 140, 0, 36); Pill.Position = UDim2.new(0, 14, 0, 118)
Pill.BackgroundColor3 = BG; Pill.TextColor3 = ACCENT
Pill.Font = Enum.Font.GothamBold; Pill.TextSize = 12; Pill.Text = "FROST | NATAL"
Pill.Parent = Gui
Instance.new("UICorner", Pill).CornerRadius = UDim.new(0, 10)
local pGrad = Instance.new("UIGradient")
pGrad.Color = ColorSequence.new(ACCENT, ACCENT2)
pGrad.Rotation = 25; pGrad.Parent = Pill
local pStroke = Instance.new("UIStroke", Pill)
pStroke.Color = ACCENT; pStroke.Thickness = 1.4
task.spawn(function()
    while pStroke.Parent do
        TS:Create(pStroke, TweenInfo.new(1.4), { Transparency = 0.75 }):Play()
        task.wait(1.4)
        TS:Create(pStroke, TweenInfo.new(1.4), { Transparency = 0.15 }):Play()
        task.wait(1.4)
    end
end)

-- janela
local Janela = Instance.new("Frame")
Janela.Size = UDim2.new(0, 430, 0, 340); Janela.Position = UDim2.new(0.5, -215, 0.5, -170)
Janela.BackgroundColor3 = BG; Janela.Visible = false; Janela.Parent = Gui
Instance.new("UICorner", Janela).CornerRadius = UDim.new(0, 16)
local jStroke = Instance.new("UIStroke", Janela)
jStroke.Color = Color3.fromRGB(0, 110, 170); jStroke.Thickness = 1.5

local Cab = Instance.new("Frame")
Cab.Size = UDim2.new(1, 0, 0, 52); Cab.BackgroundColor3 = Color3.fromRGB(17, 23, 34); Cab.Parent = Janela
Instance.new("UICorner", Cab).CornerRadius = UDim.new(0, 16)
local cGrad = Instance.new("UIGradient")
cGrad.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 30, 48)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(34, 24, 56)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 34, 50))
}
cGrad.Parent = Cab

local Titulo = Instance.new("TextLabel")
Titulo.Size = UDim2.new(1, -60, 0, 24); Titulo.Position = UDim2.new(0, 16, 0, 8)
Titulo.BackgroundTransparency = 1; Titulo.TextXAlignment = Enum.TextXAlignment.Left
Titulo.TextColor3 = Color3.new(1, 1, 1); Titulo.Font = Enum.Font.GothamBlack; Titulo.TextSize = 15
Titulo.Text = "FROST HUB"; Titulo.Parent = Cab

local Sub = Instance.new("TextLabel")
Sub.Size = UDim2.new(1, -60, 0, 14); Sub.Position = UDim2.new(0, 16, 0, 30)
Sub.BackgroundTransparency = 1; Sub.TextXAlignment = Enum.TextXAlignment.Left
Sub.TextColor3 = DIM; Sub.Font = Enum.Font.GothamMedium; Sub.TextSize = 10
Sub.Text = "NATAL 2026  ·  EDICAO MAX"; Sub.Parent = Cab

local Fechar = Instance.new("TextButton")
Fechar.Size = UDim2.new(0, 30, 0, 30); Fechar.Position = UDim2.new(1, -40, 0, 11)
Fechar.BackgroundColor3 = Color3.fromRGB(190, 45, 55); Fechar.TextColor3 = Color3.new(1, 1, 1)
Fechar.Font = Enum.Font.GothamBold; Fechar.TextSize = 14; Fechar.Text = "X"; Fechar.Parent = Cab
Instance.new("UICorner", Fechar).CornerRadius = UDim.new(0, 8)
Fechar.MouseButton1Click:Connect(function()
    TS:Create(Janela, TweenInfo.new(0.15), { BackgroundTransparency = 1 }):Play()
    task.wait(0.16); Janela.Visible = false; Janela.BackgroundTransparency = 0
end)

local pillI
Pill.MouseButton1Down:Connect(function() pillI = Pill.AbsolutePosition end)
Pill.MouseButton1Click:Connect(function()
    if pillI and (Pill.AbsolutePosition - pillI).Magnitude > 6 then return end
    if Janela.Visible then Janela.Visible = false return end
    Janela.Visible = true
    Janela.Size = UDim2.new(0, 390, 0, 306)
    TS:Create(Janela, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 430, 0, 340)
    }):Play()
end)
Arrastavel(Janela, Cab)

-- toasts
local ToastPai = Instance.new("Frame")
ToastPai.Size = UDim2.new(0, 235, 0, 210); ToastPai.Position = UDim2.new(1, -247, 0, 58)
ToastPai.BackgroundTransparency = 1; ToastPai.Parent = Gui
local ContagemToast = 0

local function Toast(texto, cor)
    if ContagemToast >= 5 then return end
    ContagemToast += 1
    local t = Instance.new("Frame")
    t.Size = UDim2.new(1, 0, 0, 30); t.BackgroundColor3 = cor or CARD
    t.BackgroundTransparency = 0.08; t.Parent = ToastPai
    Instance.new("UICorner", t).CornerRadius = UDim.new(0, 8)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -14, 1, 0); l.Position = UDim2.new(0, 7, 0, 0)
    l.BackgroundTransparency = 1; l.TextColor3 = Color3.new(1, 1, 1)
    l.Font = Enum.Font.GothamBold; l.TextSize = 10; l.TextWrapped = true
    l.TextXAlignment = Enum.TextXAlignment.Left; l.Text = texto; l.Parent = t
    t.Position = UDim2.new(0, 260, 0, 0)
    TS:Create(t, TweenInfo.new(0.25, Enum.EasingStyle.Quad), { Position = UDim2.new(0, 0, 0, 0) }):Play()
    task.delay(2.6, function()
        pcall(function()
            TS:Create(t, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
            l.Visible = false; task.wait(0.32); t:Destroy(); ContagemToast -= 1
        end)
    end)
end

-- abas
local Menu = Instance.new("Frame")
Menu.Size = UDim2.new(0, 106, 1, -104); Menu.Position = UDim2.new(0, 8, 0, 58)
Menu.BackgroundColor3 = Color3.fromRGB(15, 20, 30); Menu.Parent = Janela
Instance.new("UICorner", Menu).CornerRadius = UDim.new(0, 10)

local Corpo = Instance.new("Frame")
Corpo.Size = UDim2.new(1, -128, 1, -104); Corpo.Position = UDim2.new(0, 120, 0, 58)
Corpo.BackgroundColor3 = Color3.fromRGB(15, 20, 30); Corpo.Parent = Janela
Instance.new("UICorner", Corpo).CornerRadius = UDim.new(0, 10)

local Rodape = Instance.new("Frame")
Rodape.Size = UDim2.new(1, -16, 0, 38); Rodape.Position = UDim2.new(0, 8, 1, -44)
Rodape.BackgroundColor3 = Color3.fromRGB(16, 24, 36); Rodape.Parent = Janela
Instance.new("UICorner", Rodape).CornerRadius = UDim.new(0, 9)
local Dot = Instance.new("Frame")
Dot.Size = UDim2.new(0, 7, 0, 7); Dot.Position = UDim2.new(0, 10, 0.5, -3)
Dot.BackgroundColor3 = Color3.fromRGB(0, 220, 140); Dot.BorderSizePixel = 0; Dot.Parent = Rodape
Instance.new("UICorner", Dot).CornerRadius = UDim.new(1, 0)
local RodTxt = Instance.new("TextLabel")
RodTxt.Size = UDim2.new(1, -30, 1, 0); RodTxt.Position = UDim2.new(0, 22, 0, 0)
RodTxt.BackgroundTransparency = 1; RodTxt.TextXAlignment = Enum.TextXAlignment.Left
RodTxt.TextColor3 = Color3.fromRGB(0, 255, 170); RodTxt.Font = Enum.Font.GothamMedium
RodTxt.TextSize = 10; RodTxt.TextTruncate = Enum.TextTruncate.AtEnd
RodTxt.Text = "Pronto."; RodTxt.Parent = Rodape

local Paginas, Botoes = {}, {}
local Abas = { "Evento", "Chefe", "Farm", "Fps" }
local function TrocarAba(nome)
    for n, p in pairs(Paginas) do
        if n == nome then
            p.Visible = true
            p.Position = UDim2.new(0, 5, 0, 14)
            TS:Create(p, TweenInfo.new(0.18), { Position = UDim2.new(0, 5, 0, 5) }):Play()
        else p.Visible = false end
    end
    for n, b in pairs(Botoes) do
        local ativo = (n == nome)
        b.BackgroundColor3 = ativo and Color3.fromRGB(0, 120, 205) or Color3.fromRGB(24, 32, 47)
        b.TextColor3 = ativo and Color3.new(1, 1, 1) or DIM
        if b:FindFirstChild("Barra") then b.Barra.Visible = ativo end
    end
    Config.Aba = nome
end

for i, nome in ipairs(Abas) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -10, 0, 36); b.Position = UDim2.new(0, 5, 0, 6 + (i - 1) * 42)
    b.BackgroundColor3 = Color3.fromRGB(24, 32, 47); b.TextColor3 = DIM
    b.Font = Enum.Font.GothamBold; b.TextSize = 11; b.Text = nome; b.Parent = Menu
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    local barra = Instance.new("Frame")
    barra.Name = "Barra"; barra.Size = UDim2.new(0, 3, 0, 18); barra.Position = UDim2.new(0, 0, 0.5, -9)
    barra.BackgroundColor3 = ACCENT; barra.BorderSizePixel = 0; barra.Visible = false; barra.Parent = b
    Instance.new("UICorner", barra).CornerRadius = UDim.new(1, 0)
    Botoes[nome] = b
    b.MouseButton1Click:Connect(function() TrocarAba(nome) end)

    local pg = Instance.new("ScrollingFrame")
    pg.Size = UDim2.new(1, -10, 1, -10); pg.Position = UDim2.new(0, 5, 0, 5)
    pg.BackgroundTransparency = 1; pg.ScrollBarThickness = 3
    pg.CanvasSize = UDim2.new(0, 0, 0, 640); pg.Visible = false; pg.Parent = Corpo
    Paginas[nome] = pg
end

local Refreshers = {}
local function Refresh() for _, f in pairs(Refreshers) do pcall(f) end end

local function Toggle(pai, y, texto, chave, cb)
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, -8, 0, 42); row.Position = UDim2.new(0, 4, 0, y)
    row.BackgroundColor3 = CARD; row.Text = ""; row.Parent = pai
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -80, 1, 0); l.Position = UDim2.new(0, 10, 0, 0)
    l.BackgroundTransparency = 1; l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextColor3 = TXT; l.Font = Enum.Font.GothamSemibold; l.TextSize = 11
    l.TextWrapped = true; l.Text = texto; l.Parent = row
    local trilho = Instance.new("Frame")
    trilho.Size = UDim2.new(0, 46, 0, 22); trilho.Position = UDim2.new(1, -54, 0, 10)
    trilho.BackgroundColor3 = Color3.fromRGB(52, 60, 78); trilho.Parent = row
    Instance.new("UICorner", trilho).CornerRadius = UDim.new(1, 0)
    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 18, 0, 18); knob.Position = UDim2.new(0, 2, 0, 2)
    knob.BackgroundColor3 = Color3.new(1, 1, 1); knob.Parent = trilho
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
    local function Att()
        local on = Config[chave]
        TS:Create(trilho, TweenInfo.new(0.16), {
            BackgroundColor3 = on and Color3.fromRGB(0, 180, 110) or Color3.fromRGB(52, 60, 78)
        }):Play()
        TS:Create(knob, TweenInfo.new(0.16), {
            Position = on and UDim2.new(1, -20, 0, 2) or UDim2.new(0, 2, 0, 2)
        }):Play()
    end
    Refreshers[chave] = Att; Att()
    row.MouseButton1Click:Connect(function()
        Config[chave] = not Config[chave]; Salvar(); Att()
        if cb then pcall(cb, Config[chave]) end
        Refresh()
    end)
end

local function Numero(pai, y, texto, chave, min, max, passo)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 42); row.Position = UDim2.new(0, 4, 0, y)
    row.BackgroundColor3 = CARD; row.Parent = pai
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(0, 126, 1, 0); l.Position = UDim2.new(0, 8, 0, 0)
    l.BackgroundTransparency = 1; l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextColor3 = TXT; l.Font = Enum.Font.GothamSemibold; l.TextSize = 11; l.Text = texto; l.Parent = row
    local menos = Instance.new("TextButton")
    menos.Size = UDim2.new(0, 30, 0, 28); menos.Position = UDim2.new(1, -132, 0, 7)
    menos.BackgroundColor3 = Color3.fromRGB(44, 54, 72); menos.TextColor3 = Color3.new(1, 1, 1)
    menos.Font = Enum.Font.GothamBold; menos.Text = "-"; menos.Parent = row
    Instance.new("UICorner", menos).CornerRadius = UDim.new(0, 7)
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0, 56, 0, 28); box.Position = UDim2.new(1, -98, 0, 7)
    box.BackgroundColor3 = Color3.fromRGB(12, 17, 26); box.TextColor3 = ACCENT
    box.Font = Enum.Font.GothamBold; box.TextSize = 12; box.Text = tostring(Config[chave]); box.Parent = row
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 7)
    local mais = Instance.new("TextButton")
    mais.Size = UDim2.new(0, 30, 0, 28); mais.Position = UDim2.new(1, -36, 0, 7)
    mais.BackgroundColor3 = Color3.fromRGB(0, 120, 205); mais.TextColor3 = Color3.new(1, 1, 1)
    mais.Font = Enum.Font.GothamBold; mais.Text = "+"; mais.Parent = row
    Instance.new("UICorner", mais).CornerRadius = UDim.new(0, 7)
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
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    b.MouseButton1Click:Connect(function() pcall(acao) end)
    return b
end

-- HUD
local Hud = Instance.new("Frame")
Hud.Size = UDim2.new(0, 192, 0, 100); Hud.Position = UDim2.new(0, 14, 0, 158)
Hud.BackgroundColor3 = BG; Hud.BackgroundTransparency = 0.12
Hud.Visible = Config.HudAtivo; Hud.Parent = Gui
Instance.new("UICorner", Hud).CornerRadius = UDim.new(0, 10)
local hStroke = Instance.new("UIStroke", Hud)
hStroke.Color = Color3.fromRGB(0, 90, 140); hStroke.Thickness = 1.2
local HudT = Instance.new("TextLabel")
HudT.Size = UDim2.new(1, -12, 1, -8); HudT.Position = UDim2.new(0, 6, 0, 4)
HudT.BackgroundTransparency = 1; HudT.TextXAlignment = Enum.TextXAlignment.Left
HudT.TextYAlignment = Enum.TextYAlignment.Top; HudT.TextColor3 = Color3.fromRGB(0, 255, 170)
HudT.Font = Enum.Font.Code; HudT.TextSize = 11; HudT.Text = "..."; HudT.Parent = Hud

local fps = 0
RS.RenderStepped:Connect(function() fps += 1 end)
task.spawn(function()
    while task.wait(1) do
        Pill.Text = "FROST | NATAL " .. fps
        RodTxt.Text = Status
        local ping = 0
        pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
        local min = math.floor((tick() - Sessao.inicio) / 60)
        HudT.Text = string.format("Lv %d   Beli %s\nPing %d   FPS %d\n%d min   B:%d\nK:%d  CH:%d  KR:%d",
            Nivel(), tostring(math.floor(Beli())), ping, fps, min,
            Sessao.baus, Sessao.kills, Sessao.chaminés, Sessao.krampus)
        fps = 0
    end
end)

-- EVENTO
local pEv = Paginas["Evento"]
local Contador = Instance.new("TextLabel")
Contador.Size = UDim2.new(1, -8, 0, 30); Contador.Position = UDim2.new(0, 4, 0, 2)
Contador.BackgroundColor3 = Color3.fromRGB(46, 30, 22); Contador.TextColor3 = Color3.fromRGB(255, 190, 120)
Contador.Font = Enum.Font.GothamBold; Contador.TextSize = 10
Contador.Text = "Meias 0/10   Enfeites 0/30"; Contador.Parent = pEv
Instance.new("UICorner", Contador).CornerRadius = UDim.new(0, 8)
task.spawn(function()
    while task.wait(1.2) do
        if pEv.Visible then
            Contador.Text = string.format("Meias %d/10   Enfeites %d/30", ContarItem("stocking"), ContarItem("ornament"))
        end
    end
end)

Toggle(pEv, 38, "Auto-Chamine 8/8", "AutoChamine", function(v)
    if v then Config.FarmCandy = false; Config.AutoKrampus = false; Toast("Chamine ligado"); Config.ModoFastAtk = "V1" end
end)
Toggle(pEv, 84, "Auto-Reset 8/8 (usa 10 meias)", "AutoResetMeias")
Toggle(pEv, 130, "Radar + linha guia", "RadarAtivo")
Toggle(pEv, 176, "Auto-Haki (Buso)", "AutoHaki")
Toggle(pEv, 222, "Modo Seguro (anti-reset)", "ModoSeguro")
Numero(pEv, 268, "Altitude do farm:", "Altitude", 0, 50, 2)

-- CHEFE
local pCh = Paginas["Chefe"]
Toggle(pCh, 4, "Auto-Krampus (portal + chefe)", "AutoKrampus", function(v)
    if v then
        Config.AutoChamine = false; Config.FarmCandy = false
        Toast("Krampus ligado", Color3.fromRGB(140, 40, 50))
        task.spawn(AutoKrampus)
    else Config.ModoFastAtk = "OFF" end
end)
Toggle(pCh, 50, "Farmar materiais se faltar", "KrampusFarmAuto")
Numero(pCh, 96, "Giros do Gacha (1-50):", "GachaRolos", 1, 50, 1)
Botao(pCh, 142, "1 GIRO NO ZIOLES AGORA", Color3.fromRGB(150, 60, 190), function()
    Config.GachaRolos = 1; task.spawn(AutoGacha); Toast("Girando no Zioles")
end)
Botao(pCh, 188, "ENTREGAR NO TREE ELF", Color3.fromRGB(0, 120, 205), function()
    Config.AutoKrampus = true; task.spawn(AutoKrampus); Refresh()
end)
Toggle(pCh, 234, "Auto-Boss Elf (HP alto)", "AutoBoss")
Numero(pCh, 280, "HP minimo p/ ser chefe:", "BossHP", 200, 20000, 200)

-- FARM
local pFa = Paginas["Farm"]
Toggle(pFa, 4, "Farm Candy (caixas + doces + Elfs)", "FarmCandy", function(v)
    if v then Config.AutoChamine = false; Config.AutoKrampus = false; Config.ModoFastAtk = "V1"; Toast("Farm ligado") end
end)
Numero(pFa, 50, "Raio de busca:", "RaioBusca", 60, 600, 20)

local bAtk = Instance.new("TextButton")
bAtk.Size = UDim2.new(1, -8, 0, 42); bAtk.Position = UDim2.new(0, 4, 0, 96)
bAtk.Font = Enum.Font.GothamBold; bAtk.TextSize = 11; bAtk.Parent = pFa
Instance.new("UICorner", bAtk).CornerRadius = UDim.new(0, 8)
local function AttAtk()
    if Config.ModoFastAtk == "OFF" then
        bAtk.BackgroundColor3 = Color3.fromRGB(52, 60, 78); bAtk.TextColor3 = Color3.new(1, 1, 1); bAtk.Text = "Fast Attack: OFF"
    elseif Config.ModoFastAtk == "V1" then
        bAtk.BackgroundColor3 = Color3.fromRGB(0, 180, 110); bAtk.TextColor3 = Color3.new(1, 1, 1); bAtk.Text = "Fast Attack: V1 (FARM)"
    else
        bAtk.BackgroundColor3 = Color3.fromRGB(225, 155, 0); bAtk.TextColor3 = Color3.fromRGB(15, 15, 15); bAtk.Text = "Fast Attack: V2 (CAIXAS)"
    end
end
Refreshers["Atk"] = AttAtk; AttAtk()
bAtk.MouseButton1Click:Connect(function()
    Config.ModoFastAtk = (Config.ModoFastAtk == "OFF") and "V1" or (Config.ModoFastAtk == "V1") and "V2" or "OFF"
    AttAtk(); Salvar()
end)

Botao(pFa, 142, "PANICO: PARAR TUDO", Color3.fromRGB(190, 45, 55), function()
    for _, k in ipairs({ "AutoChamine", "AutoKrampus", "FarmCandy", "AutoBoss" }) do Config[k] = false end
    Config.ModoFastAtk = "OFF"; Pousar(); Status = "Parado."
    Toast("Tudo parado", Color3.fromRGB(150, 40, 50)); Refresh()
end)

-- FPS
local pFp = Paginas["Fps"]
Toggle(pFp, 4, "HUD na tela", "HudAtivo", function(v) Hud.Visible = v end)
Toggle(pFp, 50, "Ocultar jogadores", "OcultarJogadores")
Toggle(pFp, 96, "Visao curta", "VisaoCurta", function(v)
    Lighting.FogEnd = v and 1200 or 100000; Lighting.FogStart = v and 900 or 100000
end)
Toggle(pFp, 142, "Velocidade e pulo custom", "VelAtiva")
Numero(pFp, 188, "Velocidade:", "Velocidade", 16, 350, 10)
Botao(pFp, 234, "LIMPAR RAM", Color3.fromRGB(0, 120, 205), function() collectgarbage("collect") end)
Botao(pFp, 280, "RESETAR CONFIG", Color3.fromRGB(190, 45, 55), function()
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

G.FrostNatalReload = function()
    for _, k in ipairs({ "AutoChamine", "AutoKrampus", "FarmCandy", "AutoBoss" }) do Config[k] = false end
    Config.ModoFastAtk = "OFF"; PararVoo(); RestaurarColisao(); LimparRadar()
    if Gui then pcall(function() Gui:Destroy() end) end
    G.FrostNatal_Ativo = nil
end

TrocarAba(Config.Aba or "Evento")
Notificar("Frost Hub Natal", "Edicao MAX carregada.", 4)


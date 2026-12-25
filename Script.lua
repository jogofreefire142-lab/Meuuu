--[[
    ╔═══════════════════════════════════════════════════════════════╗
    ║  Venice | Blox Fruits :: NATAL 2026 — DEFINITIVO (v6)         ║
    ║  Entregas · Caixas · Krampus · Quests · Fruta · Loja · Haki   ║
    ║  Proteção de vida · Snapshots · Modo AFK + reconexão          ║
    ║  Perfil: /VeniceNatal2026 (config, stats, log, inventário)    ║
    ╚═══════════════════════════════════════════════════════════════╝
]]

if getgenv().VeniceXmasLoaded then return end
getgenv().VeniceXmasLoaded = true

local PLACES = { 2753915549, 4442272183, 7449423635 }
if not table.find(PLACES, game.PlaceId) then return warn("[Venice] Rode no Blox Fruits.") end
if not game:IsLoaded() then game.Loaded:Wait() end

local Players      = game:GetService("Players")
local Replicated   = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local VirtualUser  = game:GetService("VirtualUser")
local HttpService  = game:GetService("HttpService")
local Teleport     = game:GetService("TeleportService")
local Workspace    = game:GetService("Workspace")

local LP      = Players.LocalPlayer
local Remotes = Replicated:WaitForChild("Remotes")
local CommF_  = Remotes:WaitForChild("CommF_")
local CommE   = Remotes:WaitForChild("CommE")

--==================== PERFIL / PASTAS ====================
local FOLDER    = "VeniceNatal2026"
local INV_DIR   = FOLDER .. "/inventario"
local SHOT_DIR  = FOLDER .. "/shots"
local CFG_FILE  = FOLDER .. "/config.json"
local LOG_FILE  = FOLDER .. "/log.txt"
local STATS_FILE= FOLDER .. "/stats.json"

pcall(function()
    if makefolder then
        for _, d in ipairs({ FOLDER, INV_DIR, SHOT_DIR }) do
            if not isfolder(d) then makefolder(d) end
        end
    end
end)

local function logLine(txt)
    pcall(function()
        if writefile then
            local old = (isfile and isfile(LOG_FILE) and readfile(LOG_FILE)) or ""
            writefile(LOG_FILE, old .. "[" .. os.date("%H:%M:%S") .. "] " .. txt .. "\n")
        end
    end)
end

--==================== CONFIG ====================
local CONFIG = {
    BoxNames     = { "gift", "present" },
    CandyNames   = { "candy", "doce" },
    ChimNames    = { "chimney", "chamin" },
    SackNames    = { "sack", "gift", "present", "sacola" },
    SantaNames   = { "santa claus", "santa" },
    TreeElfNames = { "tree elf" },
    ZiolesNames  = { "zioles" },
    MagicElf     = { "magic elf" },
    GreedyElf    = { "greedy elf" },
    SantaClaws   = { "santa claws" },
    QuestGiver   = { "candy cane quest" },
    QuestMobs    = { "candy pirate", "snow demon" },
    FruitNames   = { "dragon", "leopard", "spirit", "control", "venom", "shadow", "dough",
                     "buddha", "phoenix", "rumble", "magma", "quake", "ice", "light", "love",
                     "gravity", "dark", "flame", "paw", "string", "bird", "barrier", "sand",
                     "rubber", "diamond", "smoke", "falcon", "revive", "spin", "spring",
                     "bomb", "chop", "spike", "kilo" },

    AttackDelay  = 0.12,
    BoxRadius    = 4000,
    MaxTaskTime  = 22,
    ReserveStock = true,
    Instant      = true,
    BusoInterval = 1.2,
    KenInterval  = 2.5,
    CapGuard     = true,
    AutoSave     = true,
    KillAuraR    = 55,
    LowHP        = 35,     -- % que dispara a proteção
    RecoverHP    = 70,     -- % pra voltar a farmar
    SnapMinutes  = 15,     -- intervalo do snapshot automático
}

local CAP = { candy = 5000, sock = 99 }
local stats = { candy = 0, boxes = 0, kills = 0, deliv = 0, fruits = 0, krampus = 0, fails = 0, escapes = 0 }
local paused = false

local function saveStats() pcall(function() if writefile then writefile(STATS_FILE, HttpService:JSONEncode(stats)) end end) end

local function saveConfig()
    pcall(function()
        if not writefile then return end
        local data = { config = CONFIG, flags = {} }
        for k, v in pairs(getgenv().VeniceFlags or {}) do
            if type(v) == "boolean" or type(v) == "number" or type(v) == "string" then data.flags[k] = v end
        end
        writefile(CFG_FILE, HttpService:JSONEncode(data))
    end)
end

--==================== HELPERS ====================
local function hrp() local c = LP.Character return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = LP.Character return c and c:FindFirstChildOfClass("Humanoid") end
local function alive() local h = hum() return h and h.Health > 0 end
local function hpPct() local h = hum() if not h then return 100 end return h.Health / h.MaxHealth * 100 end

local function attack(t)
    pcall(function()
        if t then CommF_:InvokeServer("Attack", t) else CommF_:InvokeServer("Attack", true) end
    end)
    if math.random() < 0.2 then
        pcall(function() VirtualUser:CaptureController(); VirtualUser:Button1Down(Vector2.new(1,1), Workspace.CurrentCamera.CFrame) end)
    end
end

local function tp(p)
    local r = hrp(); if not r then return end
    if CONFIG.Instant then r.CFrame = CFrame.new(p)
    else
        local t = TweenService:Create(r, TweenInfo.new(0.15, Enum.EasingStyle.Linear), { CFrame = CFrame.new(p) })
        t:Play(); t.Completed:Wait()
    end
end

local function touch(part)
    local r = hrp(); if not r or not part or not part.Parent then return end
    pcall(function() firetouchinterest(r, part, 0); task.wait(0.04); firetouchinterest(r, part, 1) end)
end

local function prompt(p)
    if not p then return end
    if not pcall(function() fireproximityprompt(p) end) then
        pcall(function() p:InputHoldBegin(); task.wait(math.max(p.HoldDuration, 0.1)); p:InputHoldEnd() end)
    end
end

local function matches(n, l)
    n = string.lower(n)
    for _, k in ipairs(l) do if string.find(n, string.lower(k), 1, true) then return true end end
    return false
end

local function isBox(i) return (i:IsA("BasePart") or i:IsA("Model")) and not i:IsDescendantOf(LP.Character) and matches(i.Name, CONFIG.BoxNames) end
local function isCandy(i) return i:IsA("BasePart") and matches(i.Name, CONFIG.CandyNames) end
local function isChim(i) return i:IsA("BasePart") and matches(i.Name, CONFIG.ChimNames) end

local function nearest(filter, radius)
    local r = hrp(); if not r then return end
    local b, bd
    for _, d in ipairs(Workspace:GetDescendants()) do
        if filter(d) and d.Position then
            local x = (d.Position - r.Position).Magnitude
            if x <= radius and (not bd or x < bd) then b, bd = d, x end
        end
    end
    return b
end

local function nearestHostile(radius)
    local r = hrp(); if not r then return end
    local b, bd
    for _, m in ipairs(Workspace:GetDescendants()) do
        if m:IsA("Model") and not Players:GetPlayerFromCharacter(m) then
            local h = m:FindFirstChildOfClass("Humanoid")
            local root = m:FindFirstChild("HumanoidRootPart")
            if h and root and h.Health > 0 then
                local x = (root.Position - r.Position).Magnitude
                if x <= radius and (not bd or x < bd) then b, bd = m, x end
            end
        end
    end
    return b
end

local function findModel(l)
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("Model") and matches(d.Name, l) then return d end
    end
end

local function countInv(l)
    local bag = LP:FindFirstChild("Backpack"); local n = 0
    if not bag then return 0 end
    for _, i in ipairs(bag:GetChildren()) do
        if matches(i.Name, l) then
            local a = i:GetAttribute("Amount") or i:GetAttribute("Count")
            n += (type(a) == "number" and a or 1)
        end
    end
    return n
end
local stockings = function() return countInv({ "stocking", "meia" }) end
local ornaments = function() return countInv({ "ornament", "enfeite" }) end

local function hasSack()
    local bag = LP:FindFirstChild("Backpack")
    if bag then for _, i in ipairs(bag:GetChildren()) do
        if i:IsA("Tool") and matches(i.Name, CONFIG.SackNames) then return true end end end
    local ch = LP.Character
    if ch then for _, i in ipairs(ch:GetChildren()) do
        if i:IsA("Tool") and matches(i.Name, CONFIG.SackNames) then return true end end end
    return false
end

local function kill(mob, timeout)
    local root = mob:FindFirstChild("HumanoidRootPart")
    local h = mob:FindFirstChildOfClass("Humanoid")
    local t = 0
    while mob.Parent and h and h.Health > 0 and t < (timeout or 12) and alive() and not paused do
        if root then tp(root.Position + Vector3.new(0, 3, 0)) end
        attack(mob)
        task.wait(CONFIG.AttackDelay + math.random() * 0.03)
        t += CONFIG.AttackDelay
    end
    if not mob.Parent or (h and h.Health <= 0) then
        stats.kills += 1
        stats.candy = math.min(stats.candy + math.random(4, 12), CAP.candy)
        return true
    end
    return false
end

local function talkTo(m)
    if not m then return false end
    local root = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
    if root then tp(root.Position + Vector3.new(0, 3, 4)) end
    task.wait(0.3)
    local any = false
    for _, d in ipairs(m:GetDescendants()) do
        if d:IsA("ProximityPrompt") then prompt(d); any = true; task.wait(0.4) end
    end
    return any
end

--==================== PROTEÇÃO / FRUTA ====================
local function eatFruit()
    local bag = LP:FindFirstChild("Backpack"); if not bag then return false end
    for _, it in ipairs(bag:GetChildren()) do
        if it:IsA("Tool") and matches(it.Name, CONFIG.FruitNames) then
            local h = hum(); if not h then return end
            pcall(function() h:EquipTool(it) end)
            task.wait(0.4)
            pcall(function() CommF_:InvokeServer("EatFruit") end)
            pcall(function() CommE:FireServer("ActivateAbility") end)
            logLine("comeu fruta: " .. it.Name)
            return true
        end
    end
    return false
end

local function retreat()
    local r = hrp(); if not r then return end
    stats.escapes += 1
    tp(r.Position + Vector3.new(0, 140, 0))
    task.wait(1)
    if Flags.EatFruit then eatFruit() end
end

--==================== SNAPSHOT / RECONEXÃO ====================
local function snapshot()
    pcall(function()
        if not writefile then return end
        local lines = { "snapshot " .. os.date("%Y-%m-%d %H:%M:%S") }
        table.insert(lines, "candy(est): " .. stats.candy)
        table.insert(lines, "meias: " .. stockings() .. " | enfeites: " .. ornaments())
        table.insert(lines, "entregas: " .. stats.deliv .. " | krampus: " .. stats.krampus)
        local bag = LP:FindFirstChild("Backpack")
        if bag then
            for _, i in ipairs(bag:GetChildren()) do
                local a = i:GetAttribute("Amount") or i:GetAttribute("Count")
                table.insert(lines, i.Name .. " x" .. tostring(a or 1))
            end
        end
        writefile(INV_DIR .. "/snap_" .. os.date("%Y%m%d_%H%M%S") .. ".txt", table.concat(lines, "\n"))
    end)
    pcall(function()
        if screenshot and writefile then
            writefile(SHOT_DIR .. "/shot_" .. os.date("%Y%m%d_%H%M%S") .. ".png", screenshot())
        end
    end)
    logLine("snapshot salvo")
end

local function rejoin()
    if not Flags.AutoRejoin then return end
    logLine("RECONECTANDO")
    task.wait(1)
    for _ = 1, 3 do
        pcall(function() Teleport:Teleport(game.PlaceId, LP) end)
        task.wait(7)
    end
end

LP.OnTeleport:Connect(function(state)
    if state == Enum.TeleportState.Failed then
        logLine("teleporte falhou")
        task.wait(5); rejoin()
    end
end)

--==================== UI ====================
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
local Window = Rayfield:CreateWindow({
    Name = "Venice | Natal Completo",
    Icon = 4483362458,
    LoadingTitle = "Evento de Natal 2026",
    LoadingSubtitle = "perfil: " .. FOLDER,
    Theme = "Default",
    DisableRayfieldPrompts = true,
    ConfigurationSaving = { Enabled = true, FolderName = FOLDER, FileName = "ui" },
    KeySystem = false,
})
local Flags = Rayfield.Flags
getgenv().VeniceFlags = Flags
local function notify(t, c) Rayfield:Notify({ Title = t, Content = c, Duration = 4, Image = 4483362458 }) end

local TabI = Window:CreateTab("Início", 4483362458)
local TabE = Window:CreateTab("Entregas", 4483362458)
local TabC = Window:CreateTab("Caixas", 4483362458)
local TabK = Window:CreateTab("Krampus", 4483362458)
local TabQ = Window:CreateTab("Quests", 4483362458)
local TabF = Window:CreateTab("Fruta grátis", 4483362458)
local TabL = Window:CreateTab("Loja", 4483362458)
local TabH = Window:CreateTab("Haki/Combate", 4483362458)
local TabP = Window:CreateTab("Proteção/AFK", 4483362458)
local TabS = Window:CreateTab("Config", 4483362458)

TabI:CreateParagraph({ Title = "Sessão", Content = "Perfil em /" .. FOLDER .. " (config, stats, log, inventário, prints)." })
local LC = TabI:CreateLabel("Candy (estimado): 0 / 5000")
local LD = TabI:CreateLabel("Entregas: 0 / 8   ·   Krampus: 0")
local LM = TabI:CreateLabel("Meias: 0/99 · Enfeites: 0")
local LH = TabI:CreateLabel("Vida: --%")
local LX = TabI:CreateLabel("Caixas: 0 · Mortes: 0 · Frutas: 0 · Recuos: 0 · Falhas: 0")
local LS = TabI:CreateLabel("Status: parado")

local function refresh()
    LC:Set("Candy (estimado): " .. stats.candy .. " / 5000")
    LD:Set("Entregas: " .. stats.deliv .. " / 8   ·   Krampus: " .. stats.krampus)
    LM:Set("Meias: " .. stockings() .. "/99 · Enfeites: " .. ornaments())
    LH:Set("Vida: " .. math.floor(hpPct()) .. "%")
    LX:Set("Caixas: " .. stats.boxes .. " · Mortes: " .. stats.kills .. " · Frutas: " .. stats.fruits
        .. " · Recuos: " .. stats.escapes .. " · Falhas: " .. stats.fails)
end
task.spawn(function() while true do refresh(); task.wait(2) end end)

local function capFull() return CONFIG.CapGuard and stats.candy >= CAP.candy - 120 end

--==================== ENTREGAS ====================
local deliv = false
local failHouses = {}

local function houseTask()
    local t = 0
    while hasSack() and t < CONFIG.MaxTaskTime and deliv and alive() and not paused do
        local r = hrp()
        if r then
            for _, d in ipairs(Workspace:GetDescendants()) do
                if d:IsA("ProximityPrompt") and d.Enabled then
                    local host = d.Parent
                    local p = host and ((host:IsA("BasePart") and host.Position)
                        or (host:FindFirstChild("HumanoidRootPart") and host.HumanoidRootPart.Position))
                    if p and (p - r.Position).Magnitude < 30 then prompt(d); task.wait(0.25) end
                elseif d:IsA("ClickDetector") then
                    local host = d.Parent
                    if host and host:IsA("BasePart") and (host.Position - r.Position).Magnitude < 32 then
                        pcall(function() fireclickdetector(d) end); task.wait(0.2)
                    end
                end
            end
            local m = nearestHostile(40)
            if m then kill(m, 9) end
        end
        task.wait(0.3); t += 0.3
    end
    return not hasSack()
end

local function takeBatch()
    local s = findModel(CONFIG.SantaNames)
    if not s then notify("Santa", "Não achei o Santa."); return false end
    talkTo(s); task.wait(0.4); return true
end

local function delivery()
    if not hasSack() then
        LS:Set("Status: pegando lote no Santa")
        if not takeBatch() then return false end
    end
    local ch = nearest(isChim, 6000)
    if not ch then return false end
    LS:Set("Status: chaminé " .. ch.Name)
    tp(ch.Position + Vector3.new(0, 26, 0)); task.wait(0.1)
    tp(ch.Position + Vector3.new(0, 3, 0)); task.wait(0.7)
    LS:Set("Status: tarefa da casa")
    local done = houseTask()
    tp(ch.Position + Vector3.new(0, 26, 0)); task.wait(0.1)
    if done then
        stats.deliv += 1
        stats.candy = math.min(stats.candy + math.random(12, 60), CAP.candy)
    else
        stats.fails += 1
        failHouses[ch.Name] = (failHouses[ch.Name] or 0) + 1
        logLine("FALHA tarefa: " .. ch:GetFullName())
    end
    return done
end

local function delivLoop()
    while deliv do
        pcall(function()
            if not alive() or paused then task.wait(0.5); return end
            if capFull() then LS:Set("Status: teto de candy"); task.wait(5); return end
            if stats.deliv >= 8 then
                local reserve = CONFIG.ReserveStock and 10 or 0
                if stockings() - reserve >= 10 and not Flags.AfkMode then
                    LS:Set("Status: trocando meias por rodada")
                    takeBatch(); stats.deliv = 0
                else
                    LS:Set("Status: rodada cheia, aguardando 30min")
                    task.wait(15)
                end
                return
            end
            if not delivery() then
                LS:Set("Status: sem chaminé — indo pro North Pole")
                local np = findModel({ "north pole" })
                local p = np and np:FindFirstChildWhichIsA("BasePart")
                if p then tp(p.Position + Vector3.new(0, 25, 0)) end
                task.wait(2)
            end
        end)
        task.wait(0.1)
    end
    LS:Set("Status: parado")
end

TabE:CreateParagraph({ Title = "Como funciona", Content = "Pega lote, desce a chaminé, resolve a tarefa e sai. Só conta quando a sacola sai da mochila." })
TabE:CreateToggle({ Name = "Auto Entregar", CurrentValue = false, Flag = "Deliver",
    Callback = function(v) deliv = v; if v then stats.deliv = 0; task.spawn(delivLoop) end end })
TabE:CreateToggle({ Name = "Guardar 10 meias pro Krampus", CurrentValue = true, Flag = "Reserve",
    Callback = function(v) CONFIG.ReserveStock = v end })
TabE:CreateSlider({ Name = "Tempo máx. por tarefa", Range = { 8, 40 }, Increment = 1, Suffix = "s",
    CurrentValue = CONFIG.MaxTaskTime, Flag = "MaxTask", Callback = function(v) CONFIG.MaxTaskTime = v end })
TabE:CreateButton({ Name = "Pegar lote no Santa", Callback = function() takeBatch() end })
TabE:CreateButton({ Name = "Casas que falharam (console)", Callback = function()
    for k, v in pairs(failHouses) do print("[Falha]", k, v) end end })
TabE:CreateButton({ Name = "Ir pro North Pole", Callback = function()
    local np = findModel({ "north pole", "christmas" })
    local p = np and np:FindFirstChildWhichIsA("BasePart")
    if p then tp(p.Position + Vector3.new(0, 25, 0)) end end })

--==================== CAIXAS ====================
local boxRun = false

local function boxLoop()
    while boxRun do
        pcall(function()
            if not alive() or paused then task.wait(0.5); return end
            if capFull() then LS:Set("Status: teto de candy"); task.wait(5); return end
            local candy = nearest(isCandy, 2500)
            if candy then
                LS:Set("Status: candy no chão")
                tp(candy.Position + Vector3.new(0, 2, 0)); touch(candy)
                stats.candy = math.min(stats.candy + 1, CAP.candy); return
            end
            local box = nearest(isBox, CONFIG.BoxRadius)
            if box then
                local part = box:IsA("BasePart") and box or box:FindFirstChildWhichIsA("BasePart")
                if part then
                    LS:Set("Status: quebrando caixa")
                    tp(part.Position + Vector3.new(0, 3, 0))
                    local t = 0
                    while part.Parent and t < 8 and boxRun and not paused do
                        touch(part); attack(part)
                        task.wait(CONFIG.AttackDelay + math.random() * 0.03); t += CONFIG.AttackDelay
                    end
                    if not part.Parent then
                        stats.boxes += 1
                        stats.candy = math.min(stats.candy + math.random(2, 6), CAP.candy)
                    end
                    local m = nearestHostile(60)
                    if m then LS:Set("Status: matando " .. m.Name); kill(m, 12) end
                end
            else
                LS:Set("Status: sem caixas no raio"); task.wait(1)
            end
        end)
        task.wait(0.05)
    end
end

TabC:CreateParagraph({ Title = "Fonte de meias", Content = "Caixas soltam Runaway Elves e Present Goon: candy, meia e enfeite." })
TabC:CreateToggle({ Name = "Auto Caixas + Candy", CurrentValue = false, Flag = "Box",
    Callback = function(v) boxRun = v; if v then task.spawn(boxLoop) end end })
TabC:CreateSlider({ Name = "Raio de busca", Range = { 100, 8000 }, Increment = 100, Suffix = " studs",
    CurrentValue = CONFIG.BoxRadius, Flag = "BoxR", Callback = function(v) CONFIG.BoxRadius = v end })

--==================== KRAMPUS ====================
local kram = false

local function summon()
    if stockings() < 10 then notify("Krampus", "Meias: " .. stockings() .. "/10"); return false end
    if ornaments() < 30 then notify("Krampus", "Enfeites: " .. ornaments() .. "/30"); return false end
    local e = findModel(CONFIG.TreeElfNames)
    if not e then notify("Krampus", "Tree Elf não encontrado."); return false end
    talkTo(e); notify("Krampus", "Portal solicitado."); return true
end

TabK:CreateParagraph({ Title = "Boss", Content = "10 meias + 30 enfeites no Tree Elf abrem o portal. Krampus dropa candy e item exclusivo." })
TabK:CreateToggle({ Name = "Auto Krampus", CurrentValue = false, Flag = "Kram",
    Callback = function(v)
        kram = v; if not v then return end
        task.spawn(function()
            while kram do
                pcall(function()
                    if not summon() then kram = false; return end
                    task.wait(2)
                    local b, w
                    repeat b = findModel({ "krampus" }); w = (w or 0) + 0.5; task.wait(0.5) until b or w > 20 or not kram
                    if b then
                        LS:Set("Status: Krampus"); kill(b, 60); stats.krampus += 1
                        stats.candy = math.min(stats.candy + 40, CAP.candy)
                        for _, d in ipairs(Workspace:GetDescendants()) do
                            if d:IsA("BasePart") and matches(d.Name, CONFIG.CandyNames) then touch(d) end
                        end
                    else notify("Krampus", "Portal não abriu."); kram = false end
                end)
                task.wait(1)
            end
        end)
    end })
TabK:CreateButton({ Name = "Invocar Krampus", Callback = function() summon() end })
TabK:CreateButton({ Name = "Ir ao Krampus", Callback = function()
    local b = findModel({ "krampus" }); local r = b and b:FindFirstChild("HumanoidRootPart")
    if r then tp(r.Position + Vector3.new(0, 3, 0)) end end })

--==================== QUESTS ====================
local questRun = false

TabQ:CreateParagraph({ Title = "Candy Cane Quest Giver", Content = "Candy Pirate e Snow Demon (nível 2400). Cuidado em personagem baixo." })
TabQ:CreateButton({ Name = "Pegar quest", Callback = function() talkTo(findModel(CONFIG.QuestGiver)) end })
TabQ:CreateToggle({ Name = "Auto Quest", CurrentValue = false, Flag = "Quest",
    Callback = function(v)
        questRun = v; if not v then return end
        task.spawn(function()
            while questRun do
                pcall(function()
                    local g = findModel(CONFIG.QuestGiver)
                    if g then talkTo(g) end
                    for _ = 1, 6 do
                        if not questRun or paused then break end
                        local mob = nearestHostile(500)
                        if mob and matches(mob.Name, CONFIG.QuestMobs) then kill(mob, 25) else task.wait(1) end
                    end
                end)
                task.wait(1)
            end
        end)
    end })

--==================== FRUTA GRÁTIS ====================
local fruitRun = false
local LF = TabF:CreateLabel("Próxima fruta em: --:--")
task.spawn(function()
    while true do
        local left = 3600 - (os.time() % 3600)
        LF:Set(string.format("Próxima fruta em: %02d:%02d", math.floor(left / 60), left % 60))
        task.wait(1)
    end
end)

local function collectFruits(sec)
    local t = 0
    while t < sec and fruitRun do
        local r = hrp()
        if r then
            for _, d in ipairs(Workspace:GetDescendants()) do
                if d:IsA("BasePart") and matches(d.Name, { "gift", "present", "holiday" })
                    and (d.Position - r.Position).Magnitude < 130 then
                    touch(d); stats.fruits += 1
                end
            end
        end
        task.wait(0.3); t += 0.3
    end
end

TabF:CreateParagraph({ Title = "Hora em hora", Content = "Presente gigante no BLOXMAS, 15s pra pegar. Ativo até 27/12 03:00 UTC." })
TabF:CreateToggle({ Name = "Auto esperar e pegar fruta", CurrentValue = false, Flag = "Fruit",
    Callback = function(v)
        fruitRun = v; if not v then return end
        task.spawn(function()
            while fruitRun do
                local left = 3600 - (os.time() % 3600)
                if left <= 25 then
                    local sq = nearest(function(i) return i:IsA("BasePart") and string.find(string.lower(i.Name), "bloxmas") end, 6000)
                    if sq then tp(sq.Position + Vector3.new(0, 6, 0)) end
                    LS:Set("Status: esperando presente")
                    task.wait(left + 2)
                    collectFruits(18)
                end
                task.wait(1)
            end
        end)
    end })
TabF:CreateButton({ Name = "Ir pro BLOXMAS", Callback = function()
    local sq = nearest(function(i) return i:IsA("BasePart") and string.find(string.lower(i.Name), "bloxmas") end, 6000)
    if sq then tp(sq.Position + Vector3.new(0, 6, 0)) end end })

--==================== LOJA ====================
local function clickButton(pattern)
    local pg = LP:FindFirstChild("PlayerGui"); if not pg then return false end
    for _, d in ipairs(pg:GetDescendants()) do
        if (d:IsA("TextButton") or d:IsA("ImageButton")) and d.Visible then
            local txt = d:IsA("TextButton") and string.lower(d.Text) or ""
            if string.find(txt, pattern, 1, true) then
                if pcall(function() firesignal(d.MouseButton1Click) end) then return true end
            end
        end
    end
    return false
end

local function rollOnce()
    local z = findModel(CONFIG.ZiolesNames)
    if not z then notify("Gacha", "Zioles não encontrado."); return false end
    talkTo(z); task.wait(0.8)
    clickButton("festive"); task.wait(0.8)
    clickButton("250"); task.wait(1)
    return true
end

TabL:CreateParagraph({ Title = "Zioles e elfos", Content = "Gacha 250 candy. Magic Elf: 2x EXP/refund/reroll. Greedy Elf: fragments. Santa Claws: chapéus e trenó." })
TabL:CreateButton({ Name = "Girar gacha 1x", Callback = function() rollOnce() end })
TabL:CreateToggle({ Name = "Auto gacha", CurrentValue = false, Flag = "Gacha",
    Callback = function(v)
        if not v then return end
        task.spawn(function()
            while Flags.Gacha do
                if stats.candy < 250 then Flags.Gacha = false; break end
                if not rollOnce() then break end
                stats.candy -= 250; task.wait(1.2)
            end
        end)
    end })
TabL:CreateButton({ Name = "Magic Elf", Callback = function() talkTo(findModel(CONFIG.MagicElf)) end })
TabL:CreateButton({ Name = "Greedy Elf", Callback = function() talkTo(findModel(CONFIG.GreedyElf)) end })
TabL:CreateButton({ Name = "Santa Claws", Callback = function() talkTo(findModel(CONFIG.SantaClaws)) end })

--==================== HAKI / COMBATE ====================
TabH:CreateParagraph({ Title = "Haki", Content = "Buso e Ken em loop com jitter. Ken precisa estar desbloqueado." })
TabH:CreateToggle({ Name = "Auto Armamento (Buso)", CurrentValue = true, Flag = "Buso",
    Callback = function(v)
        if not v then return end
        task.spawn(function()
            while Flags.Buso do
                if alive() then pcall(function() CommF_:InvokeServer("Buso") end) end
                task.wait(CONFIG.BusoInterval + math.random() * 0.4)
            end
        end)
    end })
TabH:CreateToggle({ Name = "Auto Observação (Ken)", CurrentValue = true, Flag = "Ken",
    Callback = function(v)
        if not v then return end
        task.spawn(function()
            while Flags.Ken do
                if alive() then pcall(function() CommF_:InvokeServer("Ken") end) end
                task.wait(CONFIG.KenInterval + math.random() * 0.6)
            end
        end)
    end })
TabH:CreateSlider({ Name = "Intervalo Buso", Range = { 0.5, 5 }, Increment = 0.1, Suffix = "s",
    CurrentValue = CONFIG.BusoInterval, Flag = "BusoI", Callback = function(v) CONFIG.BusoInterval = v end })
TabH:CreateSlider({ Name = "Intervalo Ken", Range = { 1, 10 }, Increment = 0.5, Suffix = "s",
    CurrentValue = CONFIG.KenInterval, Flag = "KenI", Callback = function(v) CONFIG.KenInterval = v end })
TabH:CreateToggle({ Name = "Auto Skill", CurrentValue = false, Flag = "Skill",
    Callback = function(v)
        if not v then return end
        task.spawn(function()
            while Flags.Skill do
                for _, k in ipairs({ "Z", "X", "C", "V" }) do
                    pcall(function() CommE:FireServer("ActivateAbility", k) end); task.wait(0.3)
                end
                task.wait(0.4)
            end
        end)
    end })
TabH:CreateToggle({ Name = "Kill Aura", CurrentValue = false, Flag = "Aura",
    Callback = function(v)
        if not v then return end
        task.spawn(function()
            while Flags.Aura do
                if not paused then
                    local m = nearestHostile(CONFIG.KillAuraR)
                    if m then attack(m) end
                end
                task.wait(0.1)
            end
        end)
    end })
TabH:CreateSlider({ Name = "Raio da aura", Range = { 20, 200 }, Increment = 5, Suffix = " studs",
    CurrentValue = CONFIG.KillAuraR, Flag = "AuraR", Callback = function(v) CONFIG.KillAuraR = v end })

--==================== PROTEÇÃO / AFK ====================
TabP:CreateParagraph({ Title = "Proteção de vida",
    Content = "Ao cair abaixo do limite, ele sobe 140 studs (recuo), come uma fruta se marcado e só volta quando recuperar. Pausa todos os loops durante o recuo." })

TabP:CreateToggle({ Name = "Proteção de vida baixa", CurrentValue = true, Flag = "Protect",
    Callback = function(v) end })
TabP:CreateToggle({ Name = "Comer fruta ao recuar", CurrentValue = true, Flag = "EatFruit",
    Callback = function() end })
TabP:CreateSlider({ Name = "Disparar em (% vida)", Range = { 10, 60 }, Increment = 5, Suffix = "%",
    CurrentValue = CONFIG.LowHP, Flag = "LowHP", Callback = function(v) CONFIG.LowHP = v end })
TabP:CreateSlider({ Name = "Voltar em (% vida)", Range = { 40, 100 }, Increment = 5, Suffix = "%",
    CurrentValue = CONFIG.RecoverHP, Flag = "RecHP", Callback = function(v) CONFIG.RecoverHP = v end })

TabP:CreateParagraph({ Title = "Modo AFK",
    Content = "Só entrega: não gasta meia em rodada extra, espera o lote de 30 min, e se ficar sem progresso por 10 min reconecta." })
TabP:CreateToggle({ Name = "Modo AFK (só entrega)", CurrentValue = false, Flag = "AfkMode",
    Callback = function(v)
        if v then
            Flags.Box, Flags.Aura, Flags.Quest = false, false, false
            boxRun, questRun = false, false
            if not deliv then
                deliv = true; stats.deliv = 0; task.spawn(delivLoop)
            end
            Flags.AutoRejoin = true
        end
    end })
TabP:CreateToggle({ Name = "Reconectar automaticamente", CurrentValue = false, Flag = "AutoRejoin",
    Callback = function() end })

--==================== WATCHDOG ====================
task.spawn(function()
    local lastDeliv, lastT = stats.deliv, os.time()
    while true do
        task.wait(20)
        if Flags.AfkMode and deliv then
            if stats.deliv ~= lastDeliv then
                lastDeliv, lastT = stats.deliv, os.time()
            elseif os.time() - lastT > 600 then
                logLine("watchdog: sem progresso 10min")
                lastT = os.time()
                rejoin()
            end
        else
            lastDeliv, lastT = stats.deliv, os.time()
        end
    end
end)

--==================== MONITOR DE VIDA ====================
task.spawn(function()
    while true do
        pcall(function()
            if Flags.Protect and alive() and not paused and hpPct() <= CONFIG.LowHP then
                paused = true
                LS:Set("Status: VIDA BAIXA — recuando")
                logLine("vida baixa " .. math.floor(hpPct()) .. "%")
                retreat()
                local t = 0
                while alive() and t < 30 do
                    if hpPct() >= CONFIG.RecoverHP then break end
                    task.wait(0.5); t += 0.5
                end
                paused = false
                LS:Set("Status: recuperado")
            end
        end)
        task.wait(0.4)
    end
end)

--==================== SNAPSHOT AUTOMÁTICO ====================
task.spawn(function()
    while true do
        task.wait(CONFIG.SnapMinutes * 60)
        if Flags.AutoSnap then snapshot() end
    end
end)

--==================== CONFIG ====================
TabS:CreateParagraph({ Title = "Perfil", Content = "Tudo em /" .. FOLDER .. ". Autosave a cada 60s." })
TabS:CreateToggle({ Name = "Autosave", CurrentValue = true, Flag = "Autosave", Callback = function(v) CONFIG.AutoSave = v end })
TabS:CreateToggle({ Name = "Travar no teto de 5000", CurrentValue = true, Flag = "CapGuard", Callback = function(v) CONFIG.CapGuard = v end })
TabS:CreateToggle({ Name = "Snapshot automático do inventário", CurrentValue = true, Flag = "AutoSnap", Callback = function() end })
TabS:CreateSlider({ Name = "Intervalo do snapshot", Range = { 5, 60 }, Increment = 5, Suffix = " min",
    CurrentValue = CONFIG.SnapMinutes, Flag = "SnapMin", Callback = function(v) CONFIG.SnapMinutes = v end })

TabS:CreateButton({ Name = "Snapshot agora (texto + print)", Callback = function()
    snapshot(); notify("Perfil", "Salvo em " .. INV_DIR) end })
TabS:CreateButton({ Name = "Salvar config + stats", Callback = function()
    saveConfig(); saveStats(); logLine("save manual") end })
TabS:CreateButton({ Name = "Carregar config", Callback = function()
    pcall(function()
        if isfile and isfile(CFG_FILE) then
            local d = HttpService:JSONDecode(readfile(CFG_FILE))
            for k, v in pairs(d.config or {}) do if CONFIG[k] ~= nil then CONFIG[k] = v end end
            notify("Perfil", "Config carregada.")
        end
    end)
end })
TabS:CreateButton({ Name = "Ver log (console)", Callback = function()
    pcall(function() if isfile and isfile(LOG_FILE) then print(readfile(LOG_FILE)) end end) end })
TabS:CreateButton({ Name = "Listar pasta", Callback = function()
    pcall(function() if listfiles then for _, f in ipairs(listfiles(FOLDER)) do print(f) end end end) end })

TabS:CreateSection("Nomes")
local function inputList(label, ph, get, set)
    TabS:CreateInput({ Name = label, Placeholder = ph, CurrentValue = table.concat(get(), ", "), Callback = function() end })
    TabS:CreateButton({ Name = "Aplicar: " .. label, Callback = function()
        local l = {}
        for n in string.gmatch(Flags[label] or "", "([^,]+)") do table.insert(l, (n:gsub("^%s*(.-)%s*$", "%1"))) end
        if #l > 0 then set(l); notify("Config", "Ok.") end end })
end
inputList("Caixas", "gift, present", function() return CONFIG.BoxNames end, function(l) CONFIG.BoxNames = l end)
inputList("Chaminés", "chimney", function() return CONFIG.ChimNames end, function(l) CONFIG.ChimNames = l end)

TabS:CreateButton({ Name = "Listar caixas/chaminés (F9)", Callback = function()
    local n = 0
    for _, d in ipairs(Workspace:GetDescendants()) do
        if (isBox(d) or isChim(d)) and not d:IsA("Model") then print("[Natal]", d:GetFullName()); n += 1 end
    end
    notify("Console", n .. " objetos.") end })

TabS:CreateToggle({ Name = "ESP caixas", CurrentValue = false, Flag = "EspBox", Callback = function() end })
TabS:CreateToggle({ Name = "ESP chaminés", CurrentValue = false, Flag = "EspChim", Callback = function() end })

local espFolder = Instance.new("Folder"); espFolder.Parent = game:GetService("CoreGui")
local marks = {}
local function clearEsp() for _, h in ipairs(marks) do pcall(function() h:Destroy() end) end; table.clear(marks) end
task.spawn(function()
    while true do
        clearEsp()
        if Flags.EspBox or Flags.EspChim then
            for _, d in ipairs(Workspace:GetDescendants()) do
                local on = (Flags.EspBox and isBox(d) and not d:IsA("Model")) or (Flags.EspChim and isChim(d))
                if on then
                    local h = Instance.new("Highlight")
                    h.FillColor = Flags.EspBox and Color3.fromRGB(255, 210, 60) or Color3.fromRGB(80, 200, 255)
                    h.FillTransparency = 0.55; h.OutlineColor = Color3.new(1, 1, 1)
                    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; h.Adornee = d
                    h.Parent = espFolder; table.insert(marks, h)
                end
            end
        end
        task.wait(1)
    end
end)

TabS:CreateToggle({ Name = "Anti-AFK", CurrentValue = true, Flag = "Afk", Callback = function() end })
LP.Idled:Connect(function()
    if Flags.Afk then VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end
end)

TabS:CreateButton({ Name = "Server hop", Callback = function()
    pcall(function()
        local r = HttpService:JSONDecode(game:HttpGet(
            "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
        for _, s in ipairs(r.data or {}) do
            if s.id ~= game.JobId and s.playing < s.maxPlayers then
                Teleport:TeleportToPlaceInstance(game.PlaceId, s.id, LP); return
            end
        end
        Teleport:Teleport(game.PlaceId, LP)
    end)
end })

TabS:CreateButton({ Name = "Parar tudo", Callback = function()
    deliv, boxRun, kram, fruitRun, questRun, paused = false, false, false, false, false, false
    Flags.Deliver, Flags.Box, Flags.Kram, Flags.Fruit, Flags.Quest, Flags.Gacha, Flags.Aura, Flags.AfkMode =
        false, false, false, false, false, false, false, false
    clearEsp(); notify("Venice", "Parado.") end })

TabS:CreateButton({ Name = "Salvar e fechar", Callback = function()
    saveConfig(); saveStats(); snapshot(); logLine("fechou")
    deliv, boxRun, kram, fruitRun, questRun = false, false, false, false, false
    getgenv().VeniceXmasLoaded = nil
    clearEsp(); Rayfield:Destroy() end })

task.spawn(function()
    while true do
        task.wait(60)
        if CONFIG.AutoSave then saveConfig(); saveStats() end
    end
end)

--==================== BOOT ====================
pcall(function()
    if isfile and isfile(CFG_FILE) then
        local d = HttpService:JSONDecode(readfile(CFG_FILE))
        for k, v in pairs(d.config or {}) do if CONFIG[k] ~= nil then CONFIG[k] = v end end
    end
end)

refresh()
logLine("script iniciado")
notify("Natal v6", "Proteção, snapshots e AFK com reconexão prontos.")

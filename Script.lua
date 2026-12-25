--[[
    ╔═══════════════════════════════════════════════════════════════════════╗
    ║  Venice | Blox Fruits :: NATAL 2026 — v11.1 (Delta) — CORREÇÃO        ║
    ╚═══════════════════════════════════════════════════════════════════════╝

    O QUE FOI CORRIGIDO PARA CARREGAR:
      1  guarda de recarga sempre reseta (não fica presa em VeniceXmasLoaded)
      2  WaitForChild com timeout (CommE não trava mais o script)
      3  Rayfield: 2 URLs + validação + UI mínima de reserva se falhar
      4  notify / LS / CACHE / FA / Flags / Window declarados ANTES do uso
      5  corpo inteiro em xpcall: erro aparece na tela com traceback
      6  marcadores de passo no console (F9) pra saber onde parou
      7  canais do fast attack realmente ligados/desligados
      8  diagnóstico por botão: PlaceId, loadstring, FS, remotes, Rayfield
]]

--!nolint

local VER = "11.1"

--==================== GUARDA QUE NÃO TRAVA ====================
pcall(function()
    if getgenv().VeniceShutdown then getgenv().VeniceShutdown() end
end)
pcall(function() getgenv().VeniceXmasLoaded = nil end)
task.wait(0.25)
getgenv().VeniceXmasLoaded = true
getgenv().VeniceVer = VER

--==================== DIAGNÓSTICO / ERRO NA TELA ====================
local STEP = 0
local function step(txt)
    STEP += 1
    print(string.format("[Venice %s] %02d %s", VER, STEP, txt))
end

local function rawGui(name, h)
    local gui = Instance.new("ScreenGui")
    gui.Name = name
    gui.ResetOnSpawn = false
    local okp = pcall(function() gui.Parent = game:GetService("CoreGui") end)
    if not okp then pcall(function() gui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui") end) end
    local f = Instance.new("Frame")
    f.Size = UDim2.new(0, 300, 0, h)
    f.Position = UDim2.new(0, 14, 0, 14)
    f.BackgroundColor3 = Color3.fromRGB(26, 26, 30)
    f.BorderSizePixel = 0
    f.Parent = gui
    return gui, f
end

local function showError(msg)
    local ok, err = pcall(function()
        local gui, f = rawGui("VeniceErro", 190)
        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, -12, 0, 24)
        title.Position = UDim2.new(0, 6, 0, 6)
        title.BackgroundTransparency = 1
        title.TextColor3 = Color3.fromRGB(255, 90, 90)
        title.Font = Enum.Font.GothamBold
        title.TextSize = 14
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Text = "Venice v" .. VER .. " falhou"
        title.Parent = f
        local body = Instance.new("TextLabel")
        body.Size = UDim2.new(1, -12, 1, -40)
        body.Position = UDim2.new(0, 6, 0, 32)
        body.BackgroundTransparency = 1
        body.TextColor3 = Color3.fromRGB(230, 230, 230)
        body.Font = Enum.Font.Code
        body.TextSize = 11
        body.TextWrapped = true
        body.TextXAlignment = Enum.TextXAlignment.Left
        body.TextYAlignment = Enum.TextYAlignment.Top
        body.Text = string.sub(tostring(msg), 1, 700)
        body.Parent = f
        task.delay(45, function() pcall(function() gui:Destroy() end) end)
    end)
    if not ok then warn("[Venice] " .. tostring(msg)) end
end

step("iniciando")

--==================== CORPO PROTEGIDO ====================
local okBody, errBody = xpcall(function()

local Players      = game:GetService("Players")
local Replicated   = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local VirtualUser  = game:GetService("VirtualUser")
local HttpService  = game:GetService("HttpService")
local Teleport     = game:GetService("TeleportService")
local Workspace    = game:GetService("Workspace")
local RunService   = game:GetService("RunService")
local CoreGui      = game:GetService("CoreGui")

local LP = Players.LocalPlayer

--==================== DECLARAÇÕES ANTECIPADAS ====================
local Flags, LS, notify, Rayfield, Window
local CACHE, FA, WAY
local paused = false
local stats, CONFIG

local function wfc(parent, name, t)
    local ok, v = pcall(function() return parent:WaitForChild(name, t or 15) end)
    if ok and v then return v end
end

step("checando lugar")
local PLACES = { 2753915549, 4442272183, 7449423635 }
if not table.find(PLACES, game.PlaceId) then
    error("Rode no Blox Fruits (PlaceId " .. tostring(game.PlaceId) .. ")")
end
if not game:IsLoaded() then
    local okL = pcall(function() game.Loaded:Wait() end)
    if not okL then task.wait(3) end
end

step("pegando remotes")
local Remotes = wfc(Replicated, "Remotes", 20)
if not Remotes then error("Remotes não apareceu em 20s") end
local CommF_ = wfc(Remotes, "CommF_", 20)
if not CommF_ then error("CommF_ não apareceu em 20s") end
local CommE = wfc(Remotes, "CommE", 6)  -- opcional, com timeout

step("remotes ok (CommE=" .. tostring(CommE ~= nil) .. ")")

--==================== PERFIL ====================
local FOLDER     = "VeniceNatal2026"
local INV_DIR    = FOLDER .. "/inventario"
local SHOT_DIR   = FOLDER .. "/shots"
local CFG_FILE   = FOLDER .. "/config.json"
local LOG_FILE   = FOLDER .. "/log.txt"
local STATS_FILE = FOLDER .. "/stats.json"
local WAY_FILE   = FOLDER .. "/way_" .. tostring(game.PlaceId) .. ".json"
local MAX_LOG    = 180000
local EVENT_END  = 1799038800

local HAS_FS = pcall(function() return writefile ~= nil and readfile ~= nil end)
pcall(function()
    if not makefolder then return end
    for _, d in ipairs({ FOLDER, INV_DIR, SHOT_DIR }) do
        if not isfolder(d) then makefolder(d) end
    end
end)

local function logLine(t)
    if not HAS_FS then return end
    pcall(function()
        local old = (isfile and isfile(LOG_FILE) and readfile(LOG_FILE)) or ""
        if #old > MAX_LOG then old = "--- corte ---\n" .. string.sub(old, -90000) end
        writefile(LOG_FILE, old .. "[" .. os.date("%H:%M:%S") .. "] " .. t .. "\n")
    end)
end

--==================== CONFIG ====================
local MELEE_RANK = { "godhuman", "sanguine art", "sharkman karate", "death step",
                     "superhuman", "dragon breath", "water kung fu", "electric",
                     "dark step", "combat" }
local SWORD_RANK = { "cursed dual katana", "dark blade", "true triple katana",
                     "hallow scythe", "saddi", "yama", "rengoku", "bisento", "shisui",
                     "koko", "pole", "dual katana", "triple katana", "longsword",
                     "katana", "cutlass", "iron mace", "trident", "axe" }

CONFIG = {
    BoxNames     = { "gift", "present", "caixa" },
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
    QuestMobs    = { "candy pirate", "snow demon", "elf" },
    ShopNames    = { "santa claws", "magic elf", "greedy elf", "shop", "merchant" },
    FriendlyNames= { "santa", "elf", "zioles", "quest", "shop", "merchant", "vendor", "blacksmith" },
    FruitNames   = { "dragon", "leopard", "spirit", "control", "venom", "shadow", "dough",
                     "buddha", "phoenix", "rumble", "magma", "quake", "ice", "light", "love",
                     "gravity", "dark", "flame", "paw", "string", "bird", "barrier", "sand",
                     "rubber", "diamond", "smoke", "falcon", "revive", "spin", "spring",
                     "bomb", "chop", "spike", "kilo" },
    KeepSell     = { "fruit", "stocking", "meia", "ornament", "enfeite", "sack", "sacola" },
    BuyQueue     = { { n = "elf hat", p = 250 }, { n = "santa hat", p = 500 },
                     { n = "sleigh", p = 1000 } },

    FACps        = 22,
    FACeiling    = 60,
    FAHitTimeout = 1.2,
    FAAnchor     = true,

    WeaponMode   = "sword",
    ReachMelee   = 13,
    ReachSword   = 17,
    StandHeight  = 2,
    BurstTime    = 0.55,
    Predict      = true,
    LOS          = true,
    UseSkills    = true,
    SkillGap     = 1.4,
    SkillCount   = 3,
    LevelFilter  = true,
    LevelMargin  = 100,
    AggroMax     = 9,
    BringMobs    = true,
    BringEvery   = 3,

    CandyCap     = 5000,
    GachaCost    = 250,
    FruitHours   = 1,
    BoxRadius    = 4000,
    MaxTaskTime  = 22,
    ReserveStock = true,
    Instant      = true,
    BusoInterval = 1.2,
    KenInterval  = 2.5,
    CapGuard     = true,
    SpendAtCap   = true,
    AutoSave     = true,
    LowHP        = 35,
    RecoverHP    = 70,
    GachaByText  = false,
    GachaBanner  = 1,
    GachaRoll    = 1,
    GachaMax     = 40,
    BuyIndex     = 1,
    BuyByText    = true,
    BuyText      = "",
    BuyFloor     = 300,
    BuyMax       = 20,
    BuyCooldown  = 1.6,
    SellIndex    = 1,
    SellByText   = false,
    SellText     = "sell",
    ConfirmText  = "yes",
    DryRun       = true,
    ElfRadius    = 180,
    RotStock     = 12,
    RotDelivMax  = 8,
    DryHopMin    = 6,
}

stats = { candy = 0, real = false, boxes = 0, kills = 0, deaths = 0, elves = 0,
          deliv = 0, fruits = 0, krampus = 0, fails = 0, escapes = 0, hops = 0,
          stuck = 0, swings = 0, hits = 0 }

local function saveStats()
    if not HAS_FS then return end
    pcall(function() writefile(STATS_FILE, HttpService:JSONEncode(stats)) end)
end

local function saveConfig()
    if not HAS_FS then return end
    pcall(function() writefile(CFG_FILE, HttpService:JSONEncode({ config = CONFIG })) end)
end

local function loadConfig()
    if not HAS_FS then return end
    pcall(function()
        if not isfile(CFG_FILE) then return end
        for k, v in pairs((HttpService:JSONDecode(readfile(CFG_FILE)) or {}).config or {}) do
            if CONFIG[k] ~= nil and type(v) == type(CONFIG[k]) then CONFIG[k] = v end
        end
    end)
end

--==================== HELPERS ====================
local function hrp() local c = LP.Character return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = LP.Character return c and c:FindFirstChildOfClass("Humanoid") end
local function alive() local h = hum() return h ~= nil and h.Health > 0 end
local function hpPct() local h = hum() if not h then return 100 end return h.Health / h.MaxHealth * 100 end

local function matches(n, l)
    n = string.lower(tostring(n))
    for _, k in ipairs(l) do if string.find(n, string.lower(k), 1, true) then return true end end
    return false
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
    pcall(function()
        firetouchinterest(r, part, 0); task.wait(0.03); firetouchinterest(r, part, 1)
    end)
end

local function prompt(p)
    if not p then return end
    if not pcall(function() fireproximityprompt(p) end) then
        pcall(function() p:InputHoldBegin(); task.wait(math.max(p.HoldDuration, 0.1)); p:InputHoldEnd() end)
    end
end

local function findModel(l)
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("Model") and matches(d.Name, l) then return d end
    end
end

local function countInv(l)
    local bag = LP:FindFirstChild("Backpack"); if not bag then return 0 end
    local n = 0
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
    for _, i in ipairs((LP.Character and LP.Character:GetChildren()) or {}) do
        if i:IsA("Tool") and matches(i.Name, CONFIG.SackNames) then return true end
    end
    local bag = LP:FindFirstChild("Backpack")
    if bag then
        for _, i in ipairs(bag:GetChildren()) do
            if i:IsA("Tool") and matches(i.Name, CONFIG.SackNames) then return true end
        end
    end
    return false
end

--==================== ARMA ====================
local function equippedTool()
    local c = LP.Character
    return c and c:FindFirstChildWhichIsA("Tool") or nil
end

local function rankOf(name, rank)
    local n = string.lower(name)
    for i, k in ipairs(rank) do if string.find(n, k, 1, true) then return i end end
    return nil
end

local function bestWeapon()
    local bag = LP:FindFirstChild("Backpack"); if not bag then return nil end
    local best, bs
    for _, t in ipairs(bag:GetChildren()) do
        if t:IsA("Tool") then
            local mr, sr = rankOf(t.Name, MELEE_RANK), rankOf(t.Name, SWORD_RANK)
            if mr or sr then
                local class = sr and "sword" or "melee"
                local r = sr or mr
                if CONFIG.WeaponMode == "auto" or CONFIG.WeaponMode == class then
                    local sc = r + (class == "sword" and 0 or 2)
                    if not bs or sc < bs then best, bs = t, sc end
                end
            end
        end
    end
    return best
end

local function equipBest()
    local want = bestWeapon()
    local cur = equippedTool()
    if not want or (cur and cur.Name == want.Name) then return cur end
    local h = hum()
    if h then pcall(function() h:EquipTool(want) end) end
    return want
end

local function currentReach()
    local t = equippedTool()
    if t and rankOf(t.Name, SWORD_RANK) then return CONFIG.ReachSword end
    return CONFIG.ReachMelee
end

--==================== NÍVEL ====================
local function playerLevel()
    local a = LP:GetAttribute("Level")
    if type(a) == "number" then return a end
    local ls = LP:FindFirstChild("leaderstats")
    local l = ls and ls:FindFirstChild("Level")
    if l and l:IsA("ValueBase") and type(l.Value) == "number" then return l.Value end
end

local function mobLevel(m)
    local a = m:GetAttribute("Level")
    if type(a) == "number" then return a end
    return tonumber(string.match(m.Name, "[Ll][Vv]%.?%s*(%d+)") or string.match(m.Name, "%((%d+)%)"))
end

local function canDrop(m)
    if not CONFIG.LevelFilter then return true end
    local pl, ml = playerLevel(), mobLevel(m)
    if not pl or not ml then return true end
    return math.abs(pl - ml) <= CONFIG.LevelMargin
end

--==================== FÍSICA ====================
local RAY = RaycastParams.new()
RAY.FilterType = Enum.RaycastFilterType.Exclude
RAY.IgnoreWater = true

local function rayDown(pos)
    local r = hrp(); if not r then return pos end
    RAY.FilterDescendantsInstances = { LP.Character }
    local hit = Workspace:Raycast(pos + Vector3.new(0, 14, 0), Vector3.new(0, -80, 0), RAY)
    return hit and (hit.Position + Vector3.new(0, 3, 0)) or pos
end

local function hasLOS(from, to, ignore)
    local f = { LP.Character }
    if ignore then f[#f + 1] = ignore end
    RAY.FilterDescendantsInstances = f
    local dir = to - from
    local hit = Workspace:Raycast(from, dir, RAY)
    return hit == nil or hit.Distance >= dir.Magnitude - 3
end

local TRACK = {}
local function predict(root, key)
    local now = os.clock()
    local prev = TRACK[key]
    TRACK[key] = { p = root.Position, t = now }
    if not CONFIG.Predict or not prev then return root.Position end
    local dt = now - prev.t
    if dt > 0.02 and dt < 0.5 then
        local v = (root.Position - prev.p) / dt
        if v.Magnitude < 150 then return root.Position + v * 0.12 end
    end
    return root.Position
end

local function standPoint(aim, reach, height)
    local r = hrp(); if not r then return aim end
    local d = r.Position - aim
    if d.Magnitude < 0.1 then d = Vector3.new(0, 0, 1) end
    return rayDown(aim + d.Unit * reach + Vector3.new(0, height, 0))
end

local function stopMotion()
    local r = hrp(); if not r then return end
    pcall(function() r.AssemblyLinearVelocity = Vector3.zero end)
end

--==================== MOTOR DE ATAQUE ====================
FA = { on = false, cps = 22, target = nil, lastHP = -1, lastHit = 0,
       sent = 0, confirmed = 0, acc = 0, boosted = false,
       chR = true, chA = true, chC = true }

local function chRemote() pcall(function() CommF_:InvokeServer("Attack", true) end) end
local function chActivate()
    local t = equippedTool()
    if t then pcall(function() t:Activate() end) end
end
local function chClick()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:Button1Down(Vector2.new(1, 1), Workspace.CurrentCamera.CFrame)
        VirtualUser:Button1Up()
    end)
end

local function swing()
    stats.swings += 1
    for _ = 1, 3 do
        local ch = FA.sent % 3
        FA.sent += 1
        if ch == 0 and FA.chR then chRemote(); return end
        if ch == 1 and FA.chA then chActivate(); return end
        if ch == 2 and FA.chC then chClick(); return end
    end
    chRemote()
end

RunService.Heartbeat:Connect(function(dt)
    if not FA.on or not FA.target or not FA.target.Parent then return end
    FA.acc += dt
    if FA.acc < 1 / math.max(FA.cps, 1) then return end
    FA.acc = 0

    local h = FA.target:FindFirstChildOfClass("Humanoid")
    if h then
        if FA.lastHP >= 0 and h.Health < FA.lastHP then
            FA.confirmed += 1
            stats.hits += 1
            FA.lastHit = os.clock()
            if FA.boosted then
                FA.cps = math.max(CONFIG.FACps, FA.cps - 4)
                if FA.cps <= CONFIG.FACps then FA.boosted = false end
            end
        end
        FA.lastHP = h.Health
        if h.Health <= 0 then return end
        if os.clock() - FA.lastHit > CONFIG.FAHitTimeout and FA.cps < CONFIG.FACeiling then
            FA.cps = math.min(FA.cps + 6, CONFIG.FACeiling)
            FA.boosted = true
        end
    end
    swing()
end)

local function fastAttack(target, on)
    FA.on = on
    FA.target = target
    if target then
        local h = target:FindFirstChildOfClass("Humanoid")
        FA.lastHP = h and h.Health or -1
        FA.lastHit = os.clock()
    end
    FA.acc = 0
end

--==================== COMBATE ====================
local lastSkill = 0

local function kill(mob, timeout)
    if not mob or not mob.Parent then return false end
    local h = mob:FindFirstChildOfClass("Humanoid")
    local troot = mob:FindFirstChild("HumanoidRootPart")
    if not h or not troot or not canDrop(mob) then return false end
    equipBest()

    local t, lim = 0, (timeout or 14)
    local lastPos, lastMove = (hrp() and hrp().Position) or Vector3.zero, os.clock()
    fastAttack(mob, true)

    while mob.Parent and h.Health > 0 and t < lim and alive() and not paused do
        local aim = predict(troot, mob)
        local r = hrp()
        if r then
            if CONFIG.LOS and not hasLOS(r.Position, aim + Vector3.new(0, 2, 0), mob) then
                tp(aim + Vector3.new(0, 5, 0)); task.wait(0.06)
            end
            tp(standPoint(aim, currentReach(), CONFIG.StandHeight))
            stopMotion()
            if CONFIG.FAAnchor then pcall(function() r.Anchored = true end) end
        end
        if CONFIG.UseSkills and os.clock() - lastSkill > CONFIG.SkillGap and CommE then
            lastSkill = os.clock()
            pcall(function() CommE:FireServer("ActivateAbility", math.random(1, CONFIG.SkillCount)) end)
        end
        task.wait(CONFIG.BurstTime)
        local rr = hrp()
        if rr and CONFIG.FAAnchor then pcall(function() rr.Anchored = false end) end

        local np = rr and rr.Position
        if np and (np - lastPos).Magnitude > 8 then lastPos, lastMove = np, os.clock()
        elseif os.clock() - lastMove > 2 then
            stats.stuck += 1
            local hh = hum(); if hh then pcall(function() hh.Jump = true end) end
            tp(aim + Vector3.new(0, 12, 0))
            lastMove = os.clock()
        end
        t += CONFIG.BurstTime + 0.08
    end

    fastAttack(nil, false)
    local rr = hrp(); if rr then pcall(function() rr.Anchored = false end) end
    if (not mob.Parent) or h.Health <= 0 then stats.kills += 1; return true end
    return false
end

local function breakPart(part, maxT, flagFn)
    if not part or not part.Parent then return false end
    equipBest()
    local t = 0
    while part.Parent and t < maxT and (flagFn == nil or flagFn()) and not paused and alive() do
        swing()
        touch(part)
        task.wait(1 / math.max(CONFIG.FACps, 8))
        t += 1 / math.max(CONFIG.FACps, 8)
    end
    return not part.Parent
end

local function talkTo(m)
    if not m then return false end
    local root = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
    if root then tp(root.Position + Vector3.new(0, 3, 4)) end
    task.wait(0.3)
    for _, d in ipairs(m:GetDescendants()) do
        if d:IsA("ProximityPrompt") and d.Enabled then prompt(d); task.wait(0.4); return true end
    end
    return false
end

--==================== CACHE ====================
CACHE = { chim = {}, boxes = {}, candy = {}, hostiles = {} }

local function refreshWorld()
    local chim, boxes, candy = {}, {}, {}
    local ok = pcall(function()
        for _, d in ipairs(Workspace:GetDescendants()) do
            if d:IsA("BasePart") then
                if matches(d.Name, CONFIG.ChimNames) then chim[#chim + 1] = d
                elseif matches(d.Name, CONFIG.CandyNames) then candy[#candy + 1] = d
                elseif matches(d.Name, CONFIG.BoxNames) and not d:IsDescendantOf(LP.Character) then
                    boxes[#boxes + 1] = d
                end
            elseif d:IsA("Model") and matches(d.Name, CONFIG.BoxNames) then
                local p = d:FindFirstChildWhichIsA("BasePart")
                if p then boxes[#boxes + 1] = p end
            end
        end
    end)
    if ok then CACHE.chim, CACHE.boxes, CACHE.candy = chim, boxes, candy end
end

local function refreshHostiles()
    local list = {}
    local r = hrp()
    if r then
        pcall(function()
            for _, m in ipairs(Workspace:GetDescendants()) do
                if m:IsA("Model") and not Players:GetPlayerFromCharacter(m)
                    and not matches(m.Name, CONFIG.FriendlyNames) then
                    local h = m:FindFirstChildOfClass("Humanoid")
                    local root = m:FindFirstChild("HumanoidRootPart")
                    if h and root and h.Health > 0 then
                        local d = (root.Position - r.Position).Magnitude
                        if d <= 420 then list[#list + 1] = { m = m, d = d } end
                    end
                end
            end
        end)
    end
    table.sort(list, function(a, b) return a.d < b.d end)
    CACHE.hostiles = list
end

local function nearestIn(tbl, radius)
    local r = hrp(); if not r then return end
    local best, bd
    for _, p in ipairs(tbl) do
        if p and p.Parent then
            local d = (p.Position - r.Position).Magnitude
            if d <= radius and (not bd or d < bd) then best, bd = p, d end
        end
    end
    return best
end

local function nearestHostile(radius)
    for _, e in ipairs(CACHE.hostiles) do
        if e.d <= radius and e.m.Parent then return e.m end
    end
end

local function nearestHostileNamed(l, radius)
    for _, e in ipairs(CACHE.hostiles) do
        if e.d <= radius and e.m.Parent and matches(e.m.Name, l) then return e.m end
    end
end

local function crowdCount(radius)
    local n = 0
    for _, e in ipairs(CACHE.hostiles) do if e.d <= radius then n += 1 end end
    return n
end

local function bringMobs(radius)
    local r = hrp(); if not r then return 0 end
    local n = 0
    for _, e in ipairs(CACHE.hostiles) do
        if e.d <= radius and e.d > 4 and canDrop(e.m) then
            local root = e.m:FindFirstChild("HumanoidRootPart")
            local h = e.m:FindFirstChildOfClass("Humanoid")
            if root and h and h.Health > 0 then
                pcall(function()
                    root.CFrame = r.CFrame * CFrame.new(math.random(-9, 9), 0, math.random(-9, 9))
                end)
                n += 1
            end
        end
    end
    return n
end

--==================== CANDY ====================
local parseNum, candyGetter, candySourceName, candyHooked

parseNum = function(s)
    s = string.upper(tostring(s or ""))
    local mult = 1
    if string.find(s, "B", 1, true) then mult = 1e9
    elseif string.find(s, "M", 1, true) then mult = 1e6
    elseif string.find(s, "K", 1, true) then mult = 1e3 end
    local n = tonumber((string.gsub(s, "[^%d%.]", "")))
    if not n then return nil end
    return math.floor(n * mult)
end

local function sourceCandidates()
    local out = {}
    local a = LP:GetAttribute("Candy")
    if type(a) == "number" then
        out[#out + 1] = { name = "atributo", get = function() return LP:GetAttribute("Candy") end }
    end
    local ls = LP:FindFirstChild("leaderstats")
    if ls then
        for _, n in ipairs({ "Candy", "Candies" }) do
            local v = ls:FindFirstChild(n)
            if v and v:IsA("ValueBase") and type(v.Value) == "number" then
                out[#out + 1] = { name = "leaderstats." .. n, get = function() return v.Value end }
            end
        end
    end
    for _, k in ipairs({ "Candy", "GetCandy", "CandyAmount", "GetCandyAmount" }) do
        local ok, v = pcall(function() return CommF_:InvokeServer(k) end)
        if ok and type(v) == "number" then
            out[#out + 1] = { name = "remote:" .. k, get = function()
                local o, x = pcall(function() return CommF_:InvokeServer(k) end)
                if o and type(x) == "number" then return x end
            end }
        end
    end
    local pg = LP:FindFirstChild("PlayerGui")
    if pg then
        for _, d in ipairs(pg:GetDescendants()) do
            if d:IsA("TextLabel") then
                local chain = string.lower(d.Name .. "|" .. d.Parent.Name
                    .. "|" .. tostring(d.Parent.Parent and d.Parent.Parent.Name))
                if (string.find(chain, "candy", 1, true) or string.find(chain, "candies", 1, true))
                    and parseNum(d.Text) then
                    out[#out + 1] = { name = "hud:" .. d.Name, label = d,
                        get = function() return parseNum(d.Text) end }
                end
            end
        end
    end
    return out
end

local function calibrateCandy(quiet)
    candyGetter, candySourceName = nil, nil
    for _, c in ipairs(sourceCandidates()) do
        local x = c.get(); task.wait(0.35); local y = c.get()
        if type(x) == "number" and type(y) == "number" and x >= 0 and y >= 0
            and math.abs(x - y) <= math.max(50, x * 0.25) then
            candyGetter, candySourceName = c.get, c.name
            stats.candy, stats.real = y, true
            if candyHooked then pcall(function() candyHooked:Disconnect() end) end
            if c.label then
                candyHooked = c.label:GetPropertyChangedSignal("Text"):Connect(function()
                    local n = parseNum(c.label.Text); if n then stats.candy = n end
                end)
            end
            if not quiet and notify then notify("Candy", "Fonte: " .. c.name) end
            return true
        end
    end
    stats.real = false
    return false
end

local function syncCandy()
    if not candyGetter and not calibrateCandy(true) then stats.real = false; return false end
    local v = candyGetter()
    if type(v) == "number" and v >= 0 then stats.candy = v; stats.real = true; return true end
    candyGetter = nil; stats.real = false
    return false
end

local function capFull()
    return CONFIG.CapGuard and stats.real and stats.candy >= CONFIG.CandyCap - 120
end

--==================== WAYPOINTS ====================
WAY = { list = {}, idx = 1, bad = {} }

local function loadWays()
    if not HAS_FS then return end
    pcall(function()
        if not isfile(WAY_FILE) then return end
        for _, v in ipairs(HttpService:JSONDecode(readfile(WAY_FILE))) do
            if type(v) == "table" and v[1] and v[2] and v[3] then
                WAY.list[#WAY.list + 1] = Vector3.new(v[1], v[2], v[3])
            end
        end
    end)
end

local function saveWays()
    if not HAS_FS then return end
    pcall(function()
        local o = {}
        for _, p in ipairs(WAY.list) do o[#o + 1] = { p.X, p.Y, p.Z } end
        writefile(WAY_FILE, HttpService:JSONEncode(o))
    end)
end

local function addWay(pos)
    for _, p in ipairs(WAY.list) do if (p - pos).Magnitude < 45 then return false end end
    WAY.list[#WAY.list + 1] = pos; saveWays(); return true
end

local function nextWay()
    if #WAY.list == 0 then return nil, nil end
    local g = 0
    while g < #WAY.list + 2 do
        g += 1
        if WAY.idx > #WAY.list then WAY.idx = 1; WAY.bad = {} end
        local pos = WAY.list[WAY.idx]
        if pos then return pos, WAY.idx end
        WAY.idx += 1
    end
    return nil, nil
end

local function wayFail(i)
    if not i then return end
    WAY.bad[i] = (WAY.bad[i] or 0) + 1
    if WAY.bad[i] >= 2 and WAY.list[i] then
        table.remove(WAY.list, i); WAY.bad = {}
        if WAY.idx > #WAY.list then WAY.idx = 1 end
        saveWays()
    end
end

local ZONE

local function pointInZone()
    if not ZONE then return nil end
    local a, d = math.random() * math.pi * 2, math.random() * CONFIG.ElfRadius
    return rayDown(ZONE + Vector3.new(math.cos(a) * d, 6, math.sin(a) * d))
end

--==================== UI HELPERS ====================
local function visibleButtons()
    local out = {}
    local pg = LP:FindFirstChild("PlayerGui")
    if not pg then return out end
    for _, d in ipairs(pg:GetDescendants()) do
        if (d:IsA("TextButton") or d:IsA("ImageButton")) and d.Visible and d.AbsoluteSize.X > 0 then
            out[#out + 1] = d
        end
    end
    table.sort(out, function(a, b)
        local ay, by = a.AbsolutePosition.Y, b.AbsolutePosition.Y
        if math.abs(ay - by) > 8 then return ay < by end
        return a.AbsolutePosition.X < b.AbsolutePosition.X
    end)
    return out
end

local function clickEl(el)
    if not el then return false end
    local ok = pcall(function() firesignal(el.MouseButton1Click) end)
    if not ok then pcall(function() firesignal(el.MouseButton1Down); task.wait(0.05); firesignal(el.MouseButton1Up) end) end
    return ok
end

local function clickIndex(i)
    local l = visibleButtons()
    if i >= 1 and i <= #l then return clickEl(l[i]) end
    return false
end

local function clickText(p)
    for _, d in ipairs(visibleButtons()) do
        local t = d:IsA("TextButton") and string.lower(d.Text) or ""
        if t ~= "" and string.find(t, string.lower(p), 1, true) then return clickEl(d) end
    end
    return false
end

local function dumpButtons(tag)
    local l = visibleButtons()
    print("===== BOTOES (" .. tag .. ") — " .. #l .. " =====")
    for i, d in ipairs(l) do
        print(string.format("[%02d] %-28s", i, string.sub(d:IsA("TextButton") and d.Text or "(img)", 1, 28)))
    end
    if notify then notify("Calibrar", #l .. " botões no console.") end
end

--==================== GACHA / LOJA ====================
local function rollOnce()
    local z = findModel(CONFIG.ZiolesNames)
    if not z then return false end
    talkTo(z); task.wait(0.9)
    local seen = {}
    for _, b in ipairs(visibleButtons()) do seen[b] = true end
    local okB
    if CONFIG.GachaByText then okB = clickText("festive")
    else
        local n = {}
        for _, b in ipairs(visibleButtons()) do if not seen[b] then n[#n + 1] = b end end
        if n[CONFIG.GachaBanner] then okB = clickEl(n[CONFIG.GachaBanner]) end
        if not okB then okB = clickText("festive") end
    end
    if not okB then return false end
    task.wait(0.9)
    local seen2 = {}
    for _, b in ipairs(visibleButtons()) do seen2[b] = true end
    local okR
    if CONFIG.GachaByText then okR = clickText(tostring(CONFIG.GachaCost))
    else
        local n = {}
        for _, b in ipairs(visibleButtons()) do if not seen2[b] then n[#n + 1] = b end end
        if n[CONFIG.GachaRoll] then okR = clickEl(n[CONFIG.GachaRoll]) end
        if not okR then okR = clickText(tostring(CONFIG.GachaCost)) end
    end
    if not okR then return false end
    task.wait(1); syncCandy()
    return true
end

local function openShop(npcName)
    local npc = findModel(npcName and { npcName } or CONFIG.ShopNames)
    if not npc then return false end
    talkTo(npc); task.wait(0.9)
    return #visibleButtons() > 0
end

local function itemNameOf(b)
    if b:IsA("TextButton") then return b.Text end
    local t = b:FindFirstChildWhichIsA("TextLabel")
    return t and t.Text or ""
end

local function sellable()
    local bag = LP:FindFirstChild("Backpack")
    local out = {}
    if not bag then return out end
    for _, i in ipairs(bag:GetChildren()) do
        if (i:IsA("Tool") or i:IsA("Folder")) and not matches(i.Name, CONFIG.KeepSell) then
            out[#out + 1] = i
        end
    end
    return out
end

--==================== PROTEÇÃO ====================
local function eatFruit()
    local bag = LP:FindFirstChild("Backpack"); if not bag then return false end
    for _, it in ipairs(bag:GetChildren()) do
        if it:IsA("Tool") and matches(it.Name, CONFIG.FruitNames) then
            local h = hum(); if not h then return false end
            pcall(function() h:EquipTool(it) end); task.wait(0.4)
            pcall(function() CommF_:InvokeServer("EatFruit") end)
            return true
        end
    end
    return false
end

local function retreat()
    local r = hrp(); if not r then return end
    stats.escapes += 1
    local base = r.Position
    if Flags and Flags.EatFruit then eatFruit() end
    local t = 0
    while alive() and t < 32 and hpPct() < CONFIG.RecoverHP do
        local rr = hrp()
        if rr then rr.CFrame = CFrame.new(base + Vector3.new(0, 120, 0)) end
        task.wait(0.5); t += 0.5
    end
end

--==================== REJOIN / HOP ====================
local rejoining = false

local function rejoin()
    if rejoining then return end
    rejoining = true
    for _ = 1, 3 do
        if pcall(function() Teleport:Teleport(game.PlaceId, LP) end) then break end
        task.wait(7)
    end
    task.wait(20); rejoining = false
end

local function hop()
    if rejoining then return end
    rejoining = true
    stats.hops += 1
    pcall(function()
        local r = HttpService:JSONDecode(game:HttpGet(
            "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
        for _, s in ipairs(r.data or {}) do
            if s.id ~= game.JobId and s.playing < s.maxPlayers - 1 then
                Teleport:TeleportToPlaceInstance(game.PlaceId, s.id, LP); break
            end
        end
    end)
    task.wait(20); rejoining = false
end

LP.OnTeleport:Connect(function(st)
    if st == Enum.TeleportState.Failed then task.wait(5); rejoin() end
end)

--==================== LOOPS ====================
local elfRun, boxRun, deliv, kram, fruitRun, rotRun, questRun = false, false, false, false, false, false, false
local buyRun, sellRun, gachaRun, wayRun, queueRun = false, false, false, false, false
local lastKillT = os.time()

local function elfLoop()
    lastKillT = os.time()
    local lastBring = 0
    while elfRun do
        pcall(function()
            if not alive() or paused then task.wait(0.5); return end
            if capFull() then
                if CONFIG.SpendAtCap then pcall(rollOnce) else task.wait(4) end
                return
            end
            if CONFIG.BringMobs and os.clock() - lastBring > CONFIG.BringEvery then
                lastBring = os.clock(); bringMobs(CONFIG.ElfRadius)
            end
            if crowdCount(50) > CONFIG.AggroMax then
                local p = pointInZone(); if p then tp(p) end
                task.wait(0.5); return
            end
            local candy = nearestIn(CACHE.candy, 400)
            if candy then tp(candy.Position + Vector3.new(0, 2, 0)); touch(candy); return end
            local elf = nearestHostileNamed({ "elf" }, 400)
            if elf then
                if LS then LS:Set("Status: ELF") end
                if kill(elf, 10) then
                    stats.elves += 1
                    stats.candy = math.min(stats.candy + 4, CONFIG.CandyCap)
                    lastKillT = os.time()
                end
                return
            end
            local mob = nearestHostile(CONFIG.ElfRadius + 120)
            if mob then
                if LS then LS:Set("Status: mob " .. mob.Name) end
                if kill(mob, 12) then lastKillT = os.time() end
                return
            end
            local p = pointInZone()
            if p then tp(p); task.wait(0.4) else task.wait(1) end
        end)
        task.wait(0.1)
    end
end

local function boxLoop()
    while boxRun do
        pcall(function()
            if not alive() or paused then task.wait(0.5); return end
            local candy = nearestIn(CACHE.candy, 2500)
            if candy then tp(candy.Position + Vector3.new(0, 2, 0)); touch(candy); return end
            local part = nearestIn(CACHE.boxes, CONFIG.BoxRadius)
            if part then
                tp(part.Position + Vector3.new(0, 3, 0))
                if breakPart(part, 8, function() return boxRun end) then
                    stats.boxes += 1
                    stats.candy = math.min(stats.candy + math.random(2, 6), CONFIG.CandyCap)
                end
                local m = nearestHostile(60)
                if m then kill(m, 10) end
            else task.wait(1) end
        end)
        task.wait(0.05)
    end
end

local function houseTask()
    if not hasSack() then return false end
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
    if hasSack() then return true end
    local s = findModel(CONFIG.SantaNames)
    if not s then return false end
    talkTo(s)
    local t = 0
    while t < 3 and not hasSack() do task.wait(0.2); t += 0.2 end
    return hasSack()
end

local function delivery()
    if not hasSack() and not takeBatch() then task.wait(2); return false end
    local ch, wi
    if #WAY.list > 0 then
        local pos, idx = nextWay()
        if pos then ch = pos; wi = idx; WAY.idx = idx + 1 end
    end
    if not ch then ch = nearestIn(CACHE.chim, 6000) end
    if not ch then return false end
    tp(ch + Vector3.new(0, 26, 0)); task.wait(0.1)
    tp(ch + Vector3.new(0, 3, 0)); task.wait(0.7)
    local done = houseTask()
    tp(ch + Vector3.new(0, 26, 0)); task.wait(0.1)
    if done then
        stats.deliv += 1
        stats.candy = math.min(stats.candy + math.random(12, 60), CONFIG.CandyCap)
        if wi then WAY.bad[wi] = 0 end
    else
        stats.fails += 1
        if wi then wayFail(wi) end
    end
    return done
end

local function delivLoop()
    while deliv do
        pcall(function()
            if not alive() or paused then task.wait(0.5); return end
            if stats.deliv >= CONFIG.RotDelivMax then stats.deliv = 0; task.wait(3); return end
            if not delivery() then task.wait(2) end
        end)
        task.wait(0.1)
    end
end

local function kramLoop()
    while kram do
        pcall(function()
            if stockings() < 10 or ornaments() < 30 then kram = false; return end
            local e = findModel(CONFIG.TreeElfNames)
            if not e then kram = false; return end
            talkTo(e)
            local b, w = nil, 0
            repeat b = findModel({ "krampus" }); w += 0.5; task.wait(0.5) until b or w > 20
            if b then
                if kill(b, 60) then stats.krampus += 1 end
                stats.candy = math.min(stats.candy + 40, CONFIG.CandyCap)
            else kram = false end
        end)
        task.wait(1)
    end
end

local function questLoop()
    while questRun do
        pcall(function()
            if paused then task.wait(0.5); return end
            local g = findModel(CONFIG.QuestGiver)
            if g then talkTo(g) end
            for _ = 1, 6 do
                if not questRun or paused then break end
                local mob = nearestHostileNamed(CONFIG.QuestMobs, 500)
                if mob then kill(mob, 25) else task.wait(1) end
            end
        end)
        task.wait(1)
    end
end

local function fruitLoop()
    local per = math.max(CONFIG.FruitHours, 1) * 3600
    while fruitRun do
        local left = per - (os.time() % per)
        if left <= 25 then
            local sq = nearestIn(CACHE.boxes, 6000)
            if sq then tp(sq.Position + Vector3.new(0, 6, 0)) end
            task.wait(left + 2)
            local seen, t = {}, 0
            while t < 18 and fruitRun do
                local r = hrp()
                if r then
                    for _, d in ipairs(CACHE.boxes) do
                        if d.Parent and not seen[d] and (d.Position - r.Position).Magnitude < 130 then
                            seen[d] = true; touch(d); stats.fruits += 1
                        end
                    end
                end
                task.wait(0.3); t += 0.3
            end
        end
        task.wait(1)
    end
end

local function gachaLoop()
    local n = 0
    while gachaRun do
        syncCandy()
        if n >= CONFIG.GachaMax or (stats.real and stats.candy < CONFIG.GachaCost) then break end
        if not rollOnce() then break end
        stats.candy = math.max(stats.candy - CONFIG.GachaCost, 0)
        n += 1; task.wait(1.2)
    end
    gachaRun = false
end

local function buyLoop()
    local n = 0
    while buyRun do
        pcall(function()
            if n >= CONFIG.BuyMax then buyRun = false; return end
            syncCandy()
            if stats.real and stats.candy < CONFIG.BuyFloor then buyRun = false; return end
            if not openShop() then buyRun = false; return end
            local ok = (CONFIG.BuyByText and CONFIG.BuyText ~= "") and clickText(CONFIG.BuyText)
                or clickIndex(CONFIG.BuyIndex)
            if ok then n += 1 else buyRun = false end
            task.wait(CONFIG.BuyCooldown)
        end)
        task.wait(0.1)
    end
end

local function sellLoop()
    while sellRun do
        pcall(function()
            local items = sellable()
            if #items == 0 or not openShop() then sellRun = false; return end
            local it = items[1]
            if CONFIG.DryRun then print("[Sell simulado]", it.Name) else
                for _, b in ipairs(visibleButtons()) do
                    if string.find(string.lower(itemNameOf(b)), string.lower(it.Name), 1, true) then
                        clickEl(b); task.wait(0.5)
                        if CONFIG.SellByText then clickText(CONFIG.SellText) else clickIndex(CONFIG.SellIndex) end
                        task.wait(0.4); clickText(CONFIG.ConfirmText)
                        break
                    end
                end
            end
            task.wait(0.6)
        end)
        task.wait(0.1)
    end
end

local function wayRecordLoop()
    while wayRun do
        pcall(function()
            local r = hrp()
            if r then
                for _, ch in ipairs(CACHE.chim) do
                    if ch.Parent and (ch.Position - r.Position).Magnitude < 45 then addWay(ch.Position) end
                end
            end
        end)
        task.wait(0.6)
    end
end

local function rotLoop()
    local phase, t0 = "box", os.time()
    while rotRun do
        pcall(function()
            if not alive() or paused then task.wait(0.5); return end
            local spent = os.time() - t0
            if phase == "box" then
                if stockings() >= CONFIG.RotStock or spent > 600 then phase, t0 = "kram", os.time()
                else
                    local part = nearestIn(CACHE.boxes, CONFIG.BoxRadius)
                    local candy = nearestIn(CACHE.candy, 2500)
                    if candy then tp(candy.Position + Vector3.new(0, 2, 0)); touch(candy)
                    elseif part then
                        tp(part.Position + Vector3.new(0, 3, 0))
                        if breakPart(part, 8, function() return rotRun end) then
                            stats.boxes += 1
                            stats.candy = math.min(stats.candy + math.random(2, 6), CONFIG.CandyCap)
                        end
                    else
                        local p = pointInZone(); if p then tp(p) end
                        task.wait(0.8)
                    end
                end
                return
            end
            if phase == "kram" then
                if stockings() >= 10 and ornaments() >= 30 then
                    local e = findModel(CONFIG.TreeElfNames)
                    if e then
                        talkTo(e)
                        local b, w = nil, 0
                        repeat b = findModel({ "krampus" }); w += 0.5; task.wait(0.5) until b or w > 20
                        if b then
                            if kill(b, 60) then stats.krampus += 1 end
                            stats.candy = math.min(stats.candy + 40, CONFIG.CandyCap)
                        end
                    end
                end
                phase, t0 = "deliv", os.time()
                return
            end
            if stats.deliv >= CONFIG.RotDelivMax or spent > 150 then
                stats.deliv = 0; phase, t0 = "box", os.time()
            else delivery() end
        end)
        task.wait(0.15)
    end
end

--==================== INÍCIO / PARADA ====================
local function toggle(key, v)
    local map = {
        Elf = function() elfRun = true; task.spawn(elfLoop) end,
        Box = function() boxRun = true; task.spawn(boxLoop) end,
        Deliver = function() deliv = true; stats.deliv = 0; task.spawn(delivLoop) end,
        Kram = function() kram = true; task.spawn(kramLoop) end,
        Quest = function() questRun = true; task.spawn(questLoop) end,
        Fruit = function() fruitRun = true; task.spawn(fruitLoop) end,
        Gacha = function() gachaRun = true; task.spawn(gachaLoop) end,
        Buy = function() buyRun = true; task.spawn(buyLoop) end,
        Sell = function() sellRun = true; task.spawn(sellLoop) end,
        WayRec = function() wayRun = true; task.spawn(wayRecordLoop) end,
        Rotate = function() rotRun = true; task.spawn(rotLoop) end,
    }
    local stopMap = {
        Elf = function() elfRun = false end,
        Box = function() boxRun = false end,
        Deliver = function() deliv = false end,
        Kram = function() kram = false end,
        Quest = function() questRun = false end,
        Fruit = function() fruitRun = false end,
        Gacha = function() gachaRun = false end,
        Buy = function() buyRun = false end,
        Sell = function() sellRun = false end,
        WayRec = function() wayRun = false end,
        Rotate = function() rotRun = false end,
    }
    if v and map[key] then map[key]() elseif not v and stopMap[key] then stopMap[key]() end
end

local function stopAll()
    for _, k in ipairs({ "Elf", "Box", "Deliver", "Kram", "Quest", "Fruit", "Gacha",
                         "Buy", "Sell", "WayRec", "Rotate" }) do
        toggle(k, false)
    end
    paused = false
    fastAttack(nil, false)
end

--==================== CARREGAR RAYFIELD ====================
step("carregando Rayfield")
local function loadRayfield()
    if not loadstring then return nil end
    local urls = {
        "https://sirius.menu/rayfield",
        "https://raw.githubusercontent.com/SiriusSoftwareLtd/Rayfield/main/source.lua",
    }
    for _, u in ipairs(urls) do
        local ok, res = pcall(function()
            local src = game:HttpGet(u)
            if type(src) ~= "string" or #src < 500 then return nil end
            return loadstring(src)()
        end)
        if ok and type(res) == "table" and res.CreateWindow then return res end
        print("[Venice] Rayfield falhou em " .. u)
    end
    return nil
end

Rayfield = loadRayfield()

--==================== UI MÍNIMA (RESERVA) ====================
if not Rayfield then
    step("usando UI de reserva")
    local gui, f = rawGui("VeniceMini", 320)
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -12, 0, 22)
    title.Position = UDim2.new(0, 6, 0, 4)
    title.BackgroundTransparency = 1
    title.TextColor3 = Color3.fromRGB(255, 220, 120)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 13
    title.Text = "Venice v" .. VER .. " — Rayfield falhou"
    title.Parent = f

    local y = 30
    local function btn(txt, fn)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, -12, 0, 26)
        b.Position = UDim2.new(0, 6, 0, y)
        b.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
        b.TextColor3 = Color3.fromRGB(235, 235, 235)
        b.Font = Enum.Font.Gotham
        b.TextSize = 12
        b.Text = txt
        b.Parent = f
        b.MouseButton1Click:Connect(fn)
        y += 30
    end

    btn("Ligar grind de Elf", function() toggle("Elf", true) end)
    btn("Parar grind", function() toggle("Elf", false) end)
    btn("Ligar caixas", function() toggle("Box", true) end)
    btn("Parar caixas", function() toggle("Box", false) end)
    btn("Ligar entregas", function() toggle("Deliver", true) end)
    btn("Parar entregas", function() toggle("Deliver", false) end)
    btn("Marcar zona aqui", function()
        local r = hrp(); if r then ZONE = r.Position end
    end)
    btn("PARAR TUDO", function() stopAll() end)
    btn("Fechar", function() pcall(function() gui:Destroy() end) end)

    local info = Instance.new("TextLabel")
    info.Size = UDim2.new(1, -12, 0, 40)
    info.Position = UDim2.new(0, 6, 0, y + 4)
    info.BackgroundTransparency = 1
    info.TextColor3 = Color3.fromRGB(180, 180, 180)
    info.Font = Enum.Font.Code
    info.TextSize = 11
    info.TextWrapped = true
    info.Text = "Sem Rayfield. Para a UI completa, reexecute."
    info.Parent = f
else
    step("Rayfield ok")
    Window = Rayfield:CreateWindow({
        Name = "Venice | Natal v" .. VER,
        Icon = 4483362458,
        LoadingTitle = "Evento de Natal 2026",
        LoadingSubtitle = "perfil: " .. FOLDER,
        Theme = "Default",
        DisableRayfieldPrompts = true,
        ConfigurationSaving = { Enabled = false },
        KeySystem = false,
    })
    Flags = Rayfield.Flags
    getgenv().VeniceFlags = Flags
    notify = function(t, c)
        pcall(function()
            Rayfield:Notify({ Title = t, Content = c, Duration = 4, Image = 4483362458 })
        end)
    end
end

--==================== ABAS ====================
local TabI = Window:CreateTab("Início", 4483362458)
local TabFA = Window:CreateTab("Fast Attack", 4483362458)
local TabA = Window:CreateTab("Arma", 4483362458)
local TabG = Window:CreateTab("Elf grind", 4483362458)
local TabR = Window:CreateTab("Rotação", 4483362458)
local TabQ = Window:CreateTab("Quests", 4483362458)
local TabC = Window:CreateTab("Caixas", 4483362458)
local TabE = Window:CreateTab("Entregas", 4483362458)
local TabK = Window:CreateTab("Krampus", 4483362458)
local TabF = Window:CreateTab("Fruta", 4483362458)
local TabL = Window:CreateTab("Loja", 4483362458)
local TabH = Window:CreateTab("Haki", 4483362458)
local TabP = Window:CreateTab("Proteção", 4483362458)
local TabS = Window:CreateTab("Config", 4483362458)

local LEnd = TabI:CreateLabel("Fim do evento: --")
local LC = TabI:CreateLabel("Candy: 0")
local LRate = TabI:CreateLabel("Candy/hora: --")
local LFA = TabI:CreateLabel("CPS: -- · golpes: 0 · acertos: 0")
local LD = TabI:CreateLabel("Entregas: 0 · Krampus: 0")
local LM = TabI:CreateLabel("Meias: 0 · Enfeites: 0")
local LH = TabI:CreateLabel("Vida: --%")
local LS = TabI:CreateLabel("Status: parado")

local rateStart, rateCandy = os.time(), 0

local function refresh()
    local left = math.max(EVENT_END - os.time(), 0)
    LEnd:Set(string.format("Fim do evento: %dd %02dh", left // 86400, (left % 86400) // 3600))
    LC:Set("Candy: " .. stats.candy .. (stats.real and " (real)" or " (est)"))
    local dt = os.time() - rateStart
    if dt >= 30 then
        LRate:Set("Candy/hora: " .. math.floor((stats.candy - rateCandy) * 3600 / dt))
        rateStart, rateCandy = os.time(), stats.candy
    end
    LFA:Set(string.format("CPS: %d · golpes: %d · acertos: %d", math.floor(FA.cps), stats.swings, stats.hits))
    LD:Set("Entregas: " .. stats.deliv .. " · Krampus: " .. stats.krampus)
    LM:Set("Meias: " .. stockings() .. " · Enfeites: " .. ornaments())
    LH:Set("Vida: " .. math.floor(hpPct()) .. "%")
end

task.spawn(function() while true do pcall(refreshWorld); task.wait(3.5) end end)
task.spawn(function() while true do pcall(refreshHostiles); task.wait(0.35) end end)
task.spawn(function() while true do pcall(refresh); task.wait(2) end end)
task.spawn(function() while true do pcall(syncCandy); task.wait(8) end end)

--==================== FAST ATTACK ====================
TabFA:CreateParagraph({ Title = "Canais",
    Content = "Alterna remote, Activate e clique real. Se o HP não cair, sobe a taxa até o teto." })
TabFA:CreateSlider({ Name = "CPS base", Range = { 5, 40 }, Increment = 1, Suffix = " cps",
    CurrentValue = 22, Flag = "Cps", Callback = function(v) CONFIG.FACps = v; if not FA.boosted then FA.cps = v end end })
TabFA:CreateSlider({ Name = "Teto de escalada", Range = { 20, 80 }, Increment = 5, Suffix = " cps",
    CurrentValue = 60, Flag = "Ceil", Callback = function(v) CONFIG.FACeiling = v end })
TabFA:CreateSlider({ Name = "Sem dano por (s)", Range = { 0.4, 3 }, Increment = 0.2, Suffix = "s",
    CurrentValue = 1.2, Flag = "HitT", Callback = function(v) CONFIG.FAHitTimeout = v end })
TabFA:CreateToggle({ Name = "Ancorar no golpe", CurrentValue = true, Flag = "FAAnchor",
    Callback = function(v) CONFIG.FAAnchor = v end })
TabFA:CreateToggle({ Name = "Canal remote", CurrentValue = true, Flag = "ChR",
    Callback = function(v) FA.chR = v end })
TabFA:CreateToggle({ Name = "Canal Activate", CurrentValue = true, Flag = "ChA",
    Callback = function(v) FA.chA = v end })
TabFA:CreateToggle({ Name = "Canal clique", CurrentValue = true, Flag = "ChC",
    Callback = function(v) FA.chC = v end })
TabFA:CreateButton({ Name = "Testar 3s no alvo mais próximo", Callback = function()
    local m = nearestHostile(60)
    if not m then notify("FA", "Nenhum alvo perto."); return end
    local b = stats.swings
    fastAttack(m, true); task.wait(3); fastAttack(nil, false)
    notify("FA", (stats.swings - b) .. " golpes em 3s.")
end })

--==================== ARMA ====================
TabA:CreateButton({ Name = "Modo: Espada", Callback = function() CONFIG.WeaponMode = "sword"; equipBest() end })
TabA:CreateButton({ Name = "Modo: Estilo de luta", Callback = function() CONFIG.WeaponMode = "melee"; equipBest() end })
TabA:CreateButton({ Name = "Modo: Auto", Callback = function() CONFIG.WeaponMode = "auto"; equipBest() end })
TabA:CreateSlider({ Name = "Alcance espada", Range = { 8, 30 }, Increment = 1, Suffix = " studs",
    CurrentValue = 17, Flag = "ReachS", Callback = function(v) CONFIG.ReachSword = v end })
TabA:CreateSlider({ Name = "Alcance estilo", Range = { 6, 22 }, Increment = 1, Suffix = " studs",
    CurrentValue = 13, Flag = "ReachM", Callback = function(v) CONFIG.ReachMelee = v end })
TabA:CreateSlider({ Name = "Duração do golpe", Range = { 0.25, 1.5 }, Increment = 0.05, Suffix = "s",
    CurrentValue = 0.55, Flag = "Burst", Callback = function(v) CONFIG.BurstTime = v end })
TabA:CreateSlider({ Name = "Altura de mira", Range = { -2, 8 }, Increment = 1, Suffix = " studs",
    CurrentValue = 2, Flag = "StandH", Callback = function(v) CONFIG.StandHeight = v end })
TabA:CreateToggle({ Name = "Prever movimento", CurrentValue = true, Flag = "Predict",
    Callback = function(v) CONFIG.Predict = v end })
TabA:CreateToggle({ Name = "Checar visão", CurrentValue = true, Flag = "LOS",
    Callback = function(v) CONFIG.LOS = v end })
TabA:CreateToggle({ Name = "Skills no combo", CurrentValue = true, Flag = "Skills",
    Callback = function(v) CONFIG.UseSkills = v end })
TabA:CreateToggle({ Name = "Filtrar por nível", CurrentValue = true, Flag = "LvlF",
    Callback = function(v) CONFIG.LevelFilter = v end })
TabA:CreateSlider({ Name = "Margem de nível", Range = { 20, 300 }, Increment = 10,
    CurrentValue = 100, Flag = "LvlM", Callback = function(v) CONFIG.LevelMargin = v end })

--==================== GRIND ====================
TabG:CreateButton({ Name = "Marcar zona aqui", Callback = function()
    local r = hrp(); if r then ZONE = r.Position; notify("Grind", "Zona marcada.") end
end })
TabG:CreateButton({ Name = "Ir pra zona", Callback = function() if ZONE then tp(ZONE) end end })
TabG:CreateToggle({ Name = "Grind de Elf", CurrentValue = false, Flag = "Elf",
    Callback = function(v) toggle("Elf", v) end })
TabG:CreateToggle({ Name = "Bring mobs", CurrentValue = true, Flag = "Bring",
    Callback = function(v) CONFIG.BringMobs = v end })
TabG:CreateSlider({ Name = "Raio da zona", Range = { 60, 500 }, Increment = 10, Suffix = " studs",
    CurrentValue = 180, Flag = "ElfR", Callback = function(v) CONFIG.ElfRadius = v end })
TabG:CreateToggle({ Name = "Hop se secar", CurrentValue = true, Flag = "ElfHop", Callback = function() end })
TabG:CreateSlider({ Name = "Secar por (min)", Range = { 2, 20 }, Increment = 1, Suffix = " min",
    CurrentValue = 6, Flag = "DryMin", Callback = function(v) CONFIG.DryHopMin = v end })

task.spawn(function()
    while true do
        task.wait(30)
        if elfRun and Flags.ElfHop and not rejoining and os.time() - lastKillT > CONFIG.DryHopMin * 60 then
            lastKillT = os.time(); hop()
        end
    end
end)

--==================== QUESTS / CAIXAS ====================
TabQ:CreateButton({ Name = "Pegar quest", Callback = function() talkTo(findModel(CONFIG.QuestGiver)) end })
TabQ:CreateToggle({ Name = "Auto Quest", CurrentValue = false, Flag = "Quest",
    Callback = function(v) toggle("Quest", v) end })

TabC:CreateToggle({ Name = "Auto Caixas", CurrentValue = false, Flag = "Box",
    Callback = function(v) toggle("Box", v) end })
TabC:CreateSlider({ Name = "Raio", Range = { 100, 8000 }, Increment = 100, Suffix = " studs",
    CurrentValue = 4000, Flag = "BoxR", Callback = function(v) CONFIG.BoxRadius = v end })

--==================== ENTREGAS / KRAMPUS ====================
TabE:CreateToggle({ Name = "Auto Entregar", CurrentValue = false, Flag = "Deliver",
    Callback = function(v) toggle("Deliver", v) end })
TabE:CreateToggle({ Name = "Guardar 10 meias", CurrentValue = true, Flag = "Reserve",
    Callback = function(v) CONFIG.ReserveStock = v end })
TabE:CreateToggle({ Name = "Gravar andando", CurrentValue = false, Flag = "WayRec",
    Callback = function(v) toggle("WayRec", v) end })
TabE:CreateButton({ Name = "Limpar waypoints", Callback = function() WAY.list = {}; WAY.idx = 1; saveWays() end })

TabK:CreateToggle({ Name = "Auto Krampus", CurrentValue = false, Flag = "Kram",
    Callback = function(v) toggle("Kram", v) end })

TabR:CreateToggle({ Name = "Rotação ligada", CurrentValue = false, Flag = "Rotate",
    Callback = function(v) toggle("Rotate", v) end })
TabR:CreateSlider({ Name = "Meias antes do Krampus", Range = { 10, 60 }, Increment = 1,
    CurrentValue = 12, Flag = "RotStock", Callback = function(v) CONFIG.RotStock = v end })

--==================== FRUTA / LOJA ====================
local LF = TabF:CreateLabel("Próxima fruta: --:--")
task.spawn(function()
    while true do
        local per = math.max(CONFIG.FruitHours, 1) * 3600
        local left = per - (os.time() % per)
        pcall(function() LF:Set(string.format("Próxima fruta: %02d:%02d", left // 60, left % 60)) end)
        task.wait(1)
    end
end)
TabF:CreateToggle({ Name = "Auto pegar presente", CurrentValue = false, Flag = "Fruit",
    Callback = function(v) toggle("Fruit", v) end })
TabF:CreateSlider({ Name = "Intervalo (h)", Range = { 1, 2 }, Increment = 1,
    CurrentValue = 1, Flag = "FruitH", Callback = function(v) CONFIG.FruitHours = v end })

TabL:CreateButton({ Name = "Girar 1x", Callback = function() rollOnce() end })
TabL:CreateToggle({ Name = "Auto gacha", CurrentValue = false, Flag = "Gacha",
    Callback = function(v) toggle("Gacha", v) end })
TabL:CreateButton({ Name = "Listar botões", Callback = function() dumpButtons("loja") end })
TabL:CreateButton({ Name = "Abrir Santa Claws", Callback = function() openShop("santa claws") end })

--==================== HAKI / PROTEÇÃO ====================
TabH:CreateToggle({ Name = "Auto Buso", CurrentValue = true, Flag = "Buso", Callback = function(v)
    if not v then return end
    task.spawn(function() while Flags.Buso do
        if alive() then pcall(function() CommF_:InvokeServer("Buso") end) end
        task.wait(CONFIG.BusoInterval + math.random() * 0.4)
    end end)
end })
TabH:CreateToggle({ Name = "Auto Ken", CurrentValue = true, Flag = "Ken", Callback = function(v)
    if not v then return end
    task.spawn(function() while Flags.Ken do
        if alive() then pcall(function() CommF_:InvokeServer("Ken") end) end
        task.wait(CONFIG.KenInterval + math.random() * 0.6)
    end end)
end })

TabP:CreateToggle({ Name = "Proteção de vida baixa", CurrentValue = true, Flag = "Protect", Callback = function() end })
TabP:CreateToggle({ Name = "Comer fruta ao recuar", CurrentValue = true, Flag = "EatFruit", Callback = function() end })
TabP:CreateSlider({ Name = "Disparar em (%)", Range = { 10, 60 }, Increment = 5, Suffix = "%",
    CurrentValue = 35, Flag = "LowHP", Callback = function(v) CONFIG.LowHP = v end })
TabP:CreateSlider({ Name = "Voltar em (%)", Range = { 40, 100 }, Increment = 5, Suffix = "%",
    CurrentValue = 70, Flag = "RecHP", Callback = function(v) CONFIG.RecoverHP = v end })

task.spawn(function()
    while true do
        pcall(function()
            if Flags.Protect and alive() and not paused and hpPct() <= CONFIG.LowHP then
                paused = true
                LS:Set("Status: VIDA BAIXA")
                retreat()
                paused = false
            end
        end)
        task.wait(0.4)
    end
end)

--==================== CONFIG ====================
TabS:CreateButton({ Name = "Calibrar candy", Callback = function() calibrateCandy(false) end })
TabS:CreateButton({ Name = "Server hop", Callback = function() hop() end })
TabS:CreateButton({ Name = "Diagnóstico (console)", Callback = function()
    print("=== DIAGNOSTICO ===")
    print("versao", VER)
    print("placeId", game.PlaceId)
    print("loadstring", tostring(loadstring ~= nil))
    print("writefile", tostring(writefile ~= nil))
    print("screenshot", tostring(screenshot ~= nil))
    print("CommE", tostring(CommE ~= nil))
    print("Rayfield", tostring(Rayfield ~= nil))
    print("vida", tostring(hpPct()))
    print("candy real", tostring(stats.real))
    print("===================")
    notify("Diag", "Veja o console.")
end })
TabS:CreateButton({ Name = "PARAR TUDO", Callback = function() stopAll(); notify("Venice", "Parado.") end })
TabS:CreateButton({ Name = "Salvar e fechar", Callback = function()
    stopAll(); saveConfig(); saveStats()
    pcall(function() if Window then Rayfield:Destroy() end end)
    getgenv().VeniceXmasLoaded = nil
end })

--==================== BOOT ====================
loadConfig()
loadWays()
syncCandy()
FA.cps = CONFIG.FACps

if LP.Character then
    local h = LP.Character:FindFirstChildOfClass("Humanoid")
    if h then h.Died:Connect(function() stats.deaths += 1; saveStats() end) end
end
LP.CharacterAdded:Connect(function(ch)
    local h = ch:WaitForChild("Humanoid", 10)
    if h then h.Died:Connect(function() stats.deaths += 1; saveStats() end) end
end)

logLine("v" .. VER .. " iniciado")
step("pronto")
if notify then notify("Natal v" .. VER, "UI carregada.") end

end, debug.traceback)

--==================== TRATAMENTO DE ERRO ====================
if not okBody then
    warn("[Venice] ERRO: " .. tostring(errBody))
    showError(errBody)
    getgenv().VeniceXmasLoaded = nil
end

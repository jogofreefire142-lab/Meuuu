--[[
    ╔═══════════════════════════════════════════════════════════════════════╗
    ║  Venice | Blox Fruits :: NATAL 2026 — v11 (Delta)                     ║
    ║  FAST ATTACK 3 canais · detector de dano · escalada automática        ║
    ║  Bring mobs · Arma · Física · Elf grind · Rotação · Loja · Quests     ║
    ╚═══════════════════════════════════════════════════════════════════════╝

    MOTOR DE ATAQUE (Heartbeat, não task.wait):
      · canal 1: CommF_ "Attack"     · canal 2: Tool:Activate()
      · canal 3: clique VirtualUser real (Down + Up)
      · round-robin entre canais, taxa controlada por CPS
      · detector de dano: lê o HP do alvo a cada tick
      · sem dano por 1,2s -> dobra a taxa até o teto e reposiciona
      · dano confirmado -> alivia a taxa de volta ao normal
      · ancoragem só na janela de golpe
]]

--!nolint

if getgenv().VeniceXmasLoaded then pcall(function() getgenv().VeniceShutdown() end) end
getgenv().VeniceXmasLoaded = true

local PLACES = { 2753915549, 4442272183, 7449423635 }
if not table.find(PLACES, game.PlaceId) then
    getgenv().VeniceXmasLoaded = nil
    return warn("[Venice] Rode no Blox Fruits.")
end
if not game:IsLoaded() then game.Loaded:Wait() end

local Players      = game:GetService("Players")
local Replicated   = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local VirtualUser  = game:GetService("VirtualUser")
local HttpService  = game:GetService("HttpService")
local Teleport     = game:GetService("TeleportService")
local Workspace    = game:GetService("Workspace")
local RunService   = game:GetService("RunService")

local LP      = Players.LocalPlayer
local Remotes = Replicated:WaitForChild("Remotes")
local CommF_  = Remotes:WaitForChild("CommF_")
local CommE   = Remotes:WaitForChild("CommE")

local SESSION = 0
local function bumpSession() SESSION += 1; return SESSION end

--==================== PERFIL ====================
local FOLDER     = "VeniceNatal2026"
local INV_DIR    = FOLDER .. "/inventario"
local SHOT_DIR   = FOLDER .. "/shots"
local CFG_FILE   = FOLDER .. "/config.json"
local LOG_FILE   = FOLDER .. "/log.txt"
local STATS_FILE = FOLDER .. "/stats.json"
local WAY_FILE   = FOLDER .. "/way_" .. tostring(game.PlaceId) .. ".json"
local MAX_LOG    = 180000
local MAX_SHOTS  = 40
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

local CONFIG = {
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

    -- FAST ATTACK
    FAOn         = true,
    FACps        = 22,
    FACeiling    = 60,
    FAFallback   = 9,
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
    AttackDelay  = 0.12,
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
    SnapMinutes  = 15,
    WayAuto      = true,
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

local stats = { candy = 0, real = false, boxes = 0, kills = 0, deaths = 0, elves = 0,
                deliv = 0, fruits = 0, krampus = 0, fails = 0, escapes = 0, hops = 0,
                stuck = 0, swings = 0, hits = 0 }
local paused = false

local function saveStats()
    if not HAS_FS then return end
    pcall(function() writefile(STATS_FILE, HttpService:JSONEncode(stats)) end)
end

local function loadStats()
    if not HAS_FS then return end
    pcall(function()
        if isfile(STATS_FILE) then
            for k, v in pairs(HttpService:JSONDecode(readfile(STATS_FILE))) do
                if stats[k] ~= nil and type(v) == type(stats[k]) then stats[k] = v end
            end
        end
    end)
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
    local bag = LP:FindFirstChild("Backpack")
    if bag then
        for _, i in ipairs(bag:GetChildren()) do
            if i:IsA("Tool") and matches(i.Name, CONFIG.SackNames) then return true end
        end
    end
    local ch = LP.Character
    if ch then
        for _, i in ipairs(ch:GetChildren()) do
            if i:IsA("Tool") and matches(i.Name, CONFIG.SackNames) then return true end
        end
    end
    return false
end

--==================== ARMA ====================
local function equippedTool()
    local ch = LP.Character
    return ch and ch:FindFirstChildWhichIsA("Tool") or nil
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
                    local score = r + (class == "sword" and 0 or 2)
                    if not bs or score < bs then best, bs = t, score end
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
    if not t then return CONFIG.ReachMelee end
    if rankOf(t.Name, SWORD_RANK) then return CONFIG.ReachSword end
    return CONFIG.ReachMelee
end

--==================== NÍVEL ====================
local function playerLevel()
    local a = LP:GetAttribute("Level")
    if type(a) == "number" then return a end
    local ls = LP:FindFirstChild("leaderstats")
    local l = ls and ls:FindFirstChild("Level")
    if l and l:IsA("ValueBase") and type(l.Value) == "number" then return l.Value end
    return nil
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
local FA = { on = false, cps = 22, target = nil, lastHP = -1,
             lastHit = 0, sent = 0, confirmed = 0, acc = 0, boosted = false }

local function chRemote()
    pcall(function() CommF_:InvokeServer("Attack", true) end)
end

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

local function swing(ch)
    stats.swings += 1
    if ch == 0 then chRemote()
    elseif ch == 1 then chActivate()
    else chClick() end
end

RunService.Heartbeat:Connect(function(dt)
    if not FA.on or not FA.target then return end
    local t = FA.target
    if not t.Parent then return end

    FA.acc += dt
    local interval = 1 / math.max(FA.cps, 1)
    if FA.acc < interval then return end
    FA.acc = 0

    local h = t:FindFirstChildOfClass("Humanoid")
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

    swing(FA.sent % 3)
    FA.sent += 1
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

        if CONFIG.UseSkills and os.clock() - lastSkill > CONFIG.SkillGap then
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
        swing(stats.swings % 3)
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

local function bringMobs(radius)
    local r = hrp(); if not r then return 0 end
    local n = 0
    for _, e in ipairs(CACHE.hostiles) do
        if e.d <= radius and e.d > 4 then
            local root = e.m:FindFirstChild("HumanoidRootPart")
            local h = e.m:FindFirstChildOfClass("Humanoid")
            if root and h and h.Health > 0 and canDrop(e.m) then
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
            if not quiet then notify("Candy", "Fonte: " .. c.name) end
            return true
        end
    end
    stats.real = false
    if not quiet then notify("Candy", "Nenhuma fonte.") end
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

--==================== CACHE ====================
local CACHE = { chim = {}, boxes = {}, candy = {}, hostiles = {} }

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

--==================== WAYPOINTS ====================
local WAY = { list = {}, idx = 1, bad = {} }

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

local wayRun = false

local function wayRecordLoop()
    local s = bumpSession()
    while SESSION == s and wayRun do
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

local ZONE = nil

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
        print(string.format("[%02d] %-28s pos=%d,%d", i,
            string.sub(d:IsA("TextButton") and d.Text or "(img)", 1, 28),
            d.AbsolutePosition.X, d.AbsolutePosition.Y))
    end
    notify("Calibrar", #l .. " botões no console.")
end

--==================== GACHA / LOJA ====================
local rollOnce

rollOnce = function()
    local z = findModel(CONFIG.ZiolesNames)
    if not z then notify("Gacha", "Zioles não achado."); return false end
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

local buyRun, sellRun, gachaRun, queueRun = false, false, false, false

local function buyLoop()
    local s = bumpSession()
    local n = 0
    while SESSION == s and buyRun do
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
    local s = bumpSession()
    while SESSION == s and sellRun do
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
    if Flags.EatFruit then eatFruit() end
    local t = 0
    while alive() and t < 32 and hpPct() < CONFIG.RecoverHP do
        local rr = hrp()
        if rr then rr.CFrame = CFrame.new(base + Vector3.new(0, 120, 0)) end
        task.wait(0.5); t += 0.5
    end
end

--==================== SNAPSHOT / REJOIN / HOP ====================
local function snapshot()
    if not HAS_FS then return end
    pcall(function()
        writefile(INV_DIR .. "/snap_" .. os.date("%Y%m%d_%H%M%S") .. ".txt",
            table.concat({ "candy " .. stats.candy, "meias " .. stockings(),
                "enfeites " .. ornaments(), "deliv " .. stats.deliv,
                "krampus " .. stats.krampus, "wp " .. #WAY.list }, "\n"))
    end)
    pcall(function()
        if screenshot and writefile then
            writefile(SHOT_DIR .. "/shot_" .. os.date("%Y%m%d_%H%M%S") .. ".png", screenshot())
        end
    end)
end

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

--==================== UI ====================
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
local Window = Rayfield:CreateWindow({
    Name = "Venice | Natal v11",
    Icon = 4483362458,
    LoadingTitle = "Evento de Natal 2026",
    LoadingSubtitle = "perfil: " .. FOLDER,
    Theme = "Default",
    DisableRayfieldPrompts = true,
    ConfigurationSaving = { Enabled = false },
    KeySystem = false,
})
local Flags = Rayfield.Flags
getgenv().VeniceFlags = Flags
local function notify(t, c) Rayfield:Notify({ Title = t, Content = c, Duration = 4, Image = 4483362458 }) end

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

TabI:CreateParagraph({ Title = "Sessão", Content = "Perfil em /" .. FOLDER })
local LEnd = TabI:CreateLabel("Fim do evento: --")
local LC = TabI:CreateLabel("Candy: 0")
local LRate = TabI:CreateLabel("Candy/hora: --")
local LFA = TabI:CreateLabel("CPS: -- · golpes: 0 · acertos: 0")
local LD = TabI:CreateLabel("Entregas: 0 / 8 · Krampus: 0")
local LM = TabI:CreateLabel("Meias: 0 · Enfeites: 0")
local LH = TabI:CreateLabel("Vida: --%")
local LX = TabI:CreateLabel("Caixas: 0 · Elfes: 0 · Travadas: 0")
local LS = TabI:CreateLabel("Status: parado")

local rateStart, rateCandy = os.time(), 0

local function refresh()
    local left = math.max(EVENT_END - os.time(), 0)
    LEnd:Set(string.format("Fim do evento: %dd %02dh", left // 86400, (left % 86400) // 3600))
    LC:Set("Candy: " .. stats.candy .. " / " .. CONFIG.CandyCap .. (stats.real and " (real)" or " (est)"))
    local dt = os.time() - rateStart
    if dt >= 30 then
        LRate:Set("Candy/hora: " .. math.floor((stats.candy - rateCandy) * 3600 / dt))
        rateStart, rateCandy = os.time(), stats.candy
    end
    LFA:Set(string.format("CPS: %d · golpes: %d · acertos: %d", math.floor(FA.cps), stats.swings, stats.hits))
    LD:Set("Entregas: " .. stats.deliv .. " / 8 · Krampus: " .. stats.krampus)
    LM:Set("Meias: " .. stockings() .. " · Enfeites: " .. ornaments())
    LH:Set("Vida: " .. math.floor(hpPct()) .. "%")
    LX:Set("Caixas: " .. stats.boxes .. " · Elfes: " .. stats.elves .. " · Travadas: " .. stats.stuck)
end

task.spawn(function() local s = SESSION while SESSION == s do pcall(refreshWorld); task.wait(3.5) end end)
task.spawn(function() local s = SESSION while SESSION == s do pcall(refreshHostiles); task.wait(0.35) end end)
task.spawn(function() local s = SESSION while SESSION == s do pcall(refresh); task.wait(2) end end)
task.spawn(function() local s = SESSION while SESSION == s do pcall(syncCandy); task.wait(8) end end)

--==================== FAST ATTACK UI ====================
TabFA:CreateParagraph({ Title = "Como funciona",
    Content = "Alterna 3 canais (remote, Activate, clique real) no Heartbeat. Se o HP do alvo não cair em 1,2s, sobe a taxa até o teto; quando o dano confirma, alivia. Golpes e acertos ficam no topo pra você medir." })
local LRatio = TabFA:CreateLabel("Aproveitamento: --")
task.spawn(function()
    while true do
        local r = stats.swings > 0 and math.floor(stats.hits / stats.swings * 100) or 0
        pcall(function() LRatio:Set("Aproveitamento: " .. r .. "%") end)
        task.wait(2)
    end
end)

TabFA:CreateToggle({ Name = "Fast attack ligado", CurrentValue = true, Flag = "FA",
    Callback = function(v) CONFIG.FAOn = v; if not v then fastAttack(nil, false) end end })
TabFA:CreateSlider({ Name = "CPS base", Range = { 5, 40 }, Increment = 1, Suffix = " cps",
    CurrentValue = 22, Flag = "Cps", Callback = function(v) CONFIG.FACps = v; if not FA.boosted then FA.cps = v end end })
TabFA:CreateSlider({ Name = "Teto de escalada", Range = { 20, 80 }, Increment = 5, Suffix = " cps",
    CurrentValue = 60, Flag = "Ceil", Callback = function(v) CONFIG.FACeiling = v end })
TabFA:CreateSlider({ Name = "Sem dano por (s) para escalar", Range = { 0.4, 3 }, Increment = 0.2, Suffix = "s",
    CurrentValue = 1.2, Flag = "HitT", Callback = function(v) CONFIG.FAHitTimeout = v end })
TabFA:CreateToggle({ Name = "Ancorar no golpe", CurrentValue = true, Flag = "FAAnchor",
    Callback = function(v) CONFIG.FAAnchor = v end })

TabFA:CreateSection("Canais")
local chR, chA, chC = true, true, true
TabFA:CreateToggle({ Name = "Canal remote (Attack)", CurrentValue = true, Flag = "ChR",
    Callback = function(v) chR = v end })
TabFA:CreateToggle({ Name = "Canal Activate (Tool)", CurrentValue = true, Flag = "ChA",
    Callback = function(v) chA = v end })
TabFA:CreateToggle({ Name = "Canal clique real", CurrentValue = true, Flag = "ChC",
    Callback = function(v) chC = v end })
TabFA:CreateButton({ Name = "Testar 3s no alvo mais próximo", Callback = function()
    local m = nearestHostile(60)
    if not m then notify("FA", "Nenhum alvo perto."); return end
    local before = stats.swings
    fastAttack(m, true)
    task.wait(3)
    fastAttack(nil, false)
    notify("FA", (stats.swings - before) .. " golpes em 3s.")
end })

--==================== ARMA UI ====================
TabA:CreateParagraph({ Title = "Arma", Content = "Espada é o padrão: alcance maior e hitbox em cone." })
local LWeap = TabA:CreateLabel("Equipada: —")
task.spawn(function()
    while true do
        local t = equippedTool()
        pcall(function() LWeap:Set("Equipada: " .. (t and t.Name or "nenhuma") .. " · alcance " .. currentReach()) end)
        task.wait(2)
    end
end)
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
TabA:CreateSlider({ Name = "Intervalo entre skills", Range = { 0.6, 4 }, Increment = 0.1, Suffix = "s",
    CurrentValue = 1.4, Flag = "SkillGap", Callback = function(v) CONFIG.SkillGap = v end })
TabA:CreateToggle({ Name = "Filtrar por nível", CurrentValue = true, Flag = "LvlF",
    Callback = function(v) CONFIG.LevelFilter = v end })
TabA:CreateSlider({ Name = "Margem de nível", Range = { 20, 300 }, Increment = 10,
    CurrentValue = 100, Flag = "LvlM", Callback = function(v) CONFIG.LevelMargin = v end })

--==================== GRIND ====================
local elfRun = false
local lastKillT = os.time()

local function elfLoop()
    local s = bumpSession()
    lastKillT = os.time()
    local lastBring = 0
    while SESSION == s and elfRun do
        pcall(function()
            if not alive() or paused then task.wait(0.5); return end
            if capFull() then
                if CONFIG.SpendAtCap then pcall(rollOnce) else task.wait(4) end
                return
            end
            if CONFIG.BringMobs and os.clock() - lastBring > CONFIG.BringEvery then
                lastBring = os.clock()
                bringMobs(CONFIG.ElfRadius)
            end
            if crowdCount(50) > CONFIG.AggroMax then
                local p = pointInZone(); if p then tp(p) end
                task.wait(0.5); return
            end
            local candy = nearestIn(CACHE.candy, 400)
            if candy then tp(candy.Position + Vector3.new(0, 2, 0)); touch(candy); return end
            local elf = nearestHostileNamed({ "elf" }, 400)
            if elf then
                LS:Set("Status: ELF")
                if kill(elf, 10) then
                    stats.elves += 1
                    stats.candy = math.min(stats.candy + 4, CONFIG.CandyCap)
                    lastKillT = os.time()
                end
                return
            end
            local mob = nearestHostile(CONFIG.ElfRadius + 120)
            if mob then
                LS:Set("Status: mob " .. mob.Name)
                if kill(mob, 12) then lastKillT = os.time() end
                return
            end
            local p = pointInZone()
            if p then tp(p); task.wait(0.4) else task.wait(1) end
        end)
        task.wait(0.1)
    end
end

TabG:CreateParagraph({ Title = "Farm principal", Content = "Só ataca mob dentro da margem de nível. Bring puxa os mobs até você." })
TabG:CreateButton({ Name = "Marcar zona aqui", Callback = function()
    local r = hrp(); if r then ZONE = r.Position; notify("Grind", "Zona marcada.") end end })
TabG:CreateButton({ Name = "Ir pra zona", Callback = function() if ZONE then tp(ZONE) end end })
TabG:CreateToggle({ Name = "Grind de Elf", CurrentValue = false, Flag = "Elf",
    Callback = function(v)
        if v == elfRun then return end
        elfRun = v
        if v then task.spawn(elfLoop) end
    end })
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

--==================== QUESTS ====================
local questRun = false

local function questLoop()
    local s = bumpSession()
    while SESSION == s and questRun do
        pcall(function()
            if paused then task.wait(0.5); return end
            local g = findModel(CONFIG.QuestGiver)
            if g then talkTo(g) end
            for _ = 1, 6 do
                if SESSION ~= s or not questRun or paused then break end
                local mob = nearestHostileNamed(CONFIG.QuestMobs, 500)
                if mob then LS:Set("Status: quest " .. mob.Name); kill(mob, 25)
                else task.wait(1) end
            end
        end)
        task.wait(1)
    end
end

TabQ:CreateParagraph({ Title = "Candy Cane Quest", Content = "Candy Pirate e Snow Demon. Busca filtra por nome." })
TabQ:CreateButton({ Name = "Pegar quest", Callback = function() talkTo(findModel(CONFIG.QuestGiver)) end })
TabQ:CreateToggle({ Name = "Auto Quest", CurrentValue = false, Flag = "Quest",
    Callback = function(v)
        if v == questRun then return end
        questRun = v
        if v then task.spawn(questLoop) end
    end })

--==================== CAIXAS ====================
local boxRun = false

local function boxLoop()
    local s = bumpSession()
    while SESSION == s and boxRun do
        pcall(function()
            if not alive() or paused then task.wait(0.5); return end
            local candy = nearestIn(CACHE.candy, 2500)
            if candy then tp(candy.Position + Vector3.new(0, 2, 0)); touch(candy); return end
            local part = nearestIn(CACHE.boxes, CONFIG.BoxRadius)
            if part then
                LS:Set("Status: caixa")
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

TabC:CreateToggle({ Name = "Auto Caixas", CurrentValue = false, Flag = "Box",
    Callback = function(v)
        if v == boxRun then return end
        boxRun = v
        if v then task.spawn(boxLoop) end
    end })
TabC:CreateSlider({ Name = "Raio", Range = { 100, 8000 }, Increment = 100, Suffix = " studs",
    CurrentValue = 4000, Flag = "BoxR", Callback = function(v) CONFIG.BoxRadius = v end })

--==================== ENTREGAS ====================
local deliv = false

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
    LS:Set("Status: casa " .. (wi and ("wp " .. wi) or ch.Name))
    tp(ch + Vector3.new(0, 26, 0)); task.wait(0.1)
    tp(ch + Vector3.new(0, 3, 0)); task.wait(0.7)
    local done = houseTask()
    tp(ch + Vector3.new(0, 26, 0)); task.wait(0.1)
    if done then
        stats.deliv += 1
        stats.candy = math.min(stats.candy + math.random(12, 60), CONFIG.CandyCap)
        if wi and CONFIG.WayAuto then WAY.bad[wi] = 0 end
    else
        stats.fails += 1
        if wi then wayFail(wi) end
    end
    return done
end

local function delivLoop()
    local s = bumpSession()
    while SESSION == s and deliv do
        pcall(function()
            if not alive() or paused then task.wait(0.5); return end
            if stats.deliv >= CONFIG.RotDelivMax then stats.deliv = 0; task.wait(3); return end
            if not delivery() then task.wait(2) end
        end)
        task.wait(0.1)
    end
end

TabE:CreateToggle({ Name = "Auto Entregar", CurrentValue = false, Flag = "Deliver",
    Callback = function(v)
        if v == deliv then return end
        deliv = v
        if v then stats.deliv = 0; task.spawn(delivLoop) end
    end })
TabE:CreateToggle({ Name = "Guardar 10 meias", CurrentValue = true, Flag = "Reserve",
    Callback = function(v) CONFIG.ReserveStock = v end })
TabE:CreateToggle({ Name = "Gravar waypoints", CurrentValue = true, Flag = "WayAuto",
    Callback = function(v) CONFIG.WayAuto = v end })
TabE:CreateToggle({ Name = "Gravar andando", CurrentValue = false, Flag = "WayRec",
    Callback = function(v)
        if v == wayRun then return end
        wayRun = v
        if v then task.spawn(wayRecordLoop) end
    end })
TabE:CreateButton({ Name = "Limpar waypoints", Callback = function() WAY.list = {}; WAY.idx = 1; saveWays() end })

--==================== KRAMPUS ====================
local kram = false

local function summon()
    if stockings() < 10 or ornaments() < 30 then
        notify("Krampus", "Falta material: " .. stockings() .. "/10 meias, " .. ornaments() .. "/30 enfeites")
        return false
    end
    local e = findModel(CONFIG.TreeElfNames)
    if not e then return false end
    talkTo(e); return true
end

local function kramLoop()
    local s = bumpSession()
    while SESSION == s and kram do
        pcall(function()
            if not summon() then kram = false; Flags.Kram = false; return end
            local b, w = nil, 0
            repeat b = findModel({ "krampus" }); w += 0.5; task.wait(0.5) until b or w > 20
            if b then
                if kill(b, 60) then stats.krampus += 1 end
                stats.candy = math.min(stats.candy + 40, CONFIG.CandyCap)
            else kram = false; Flags.Kram = false end
        end)
        task.wait(1)
    end
end

TabK:CreateToggle({ Name = "Auto Krampus", CurrentValue = false, Flag = "Kram",
    Callback = function(v)
        if v == kram then return end
        kram = v
        if v then task.spawn(kramLoop) end
    end })
TabK:CreateButton({ Name = "Invocar", Callback = function() summon() end })

--==================== ROTAÇÃO ====================
local rotRun = false

local function rotLoop()
    local s = bumpSession()
    local phase, t0 = "box", os.time()
    while SESSION == s and rotRun do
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
                    summon()
                    local b, w = nil, 0
                    repeat b = findModel({ "krampus" }); w += 0.5; task.wait(0.5) until b or w > 20
                    if b then
                        if kill(b, 60) then stats.krampus += 1 end
                        stats.candy = math.min(stats.candy + 40, CONFIG.CandyCap)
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

TabR:CreateToggle({ Name = "Rotação ligada", CurrentValue = false, Flag = "Rotate",
    Callback = function(v)
        if v == rotRun then return end
        rotRun = v
        if v then task.spawn(rotLoop) end
    end })
TabR:CreateSlider({ Name = "Meias antes do Krampus", Range = { 10, 60 }, Increment = 1,
    CurrentValue = 12, Flag = "RotStock", Callback = function(v) CONFIG.RotStock = v end })

--==================== FRUTA ====================
local fruitRun = false
local LF = TabF:CreateLabel("Próxima fruta: --:--")
task.spawn(function()
    while true do
        local per = math.max(CONFIG.FruitHours, 1) * 3600
        local left = per - (os.time() % per)
        pcall(function() LF:Set(string.format("Próxima fruta: %02d:%02d", left // 60, left % 60)) end)
        task.wait(1)
    end
end)

local function fruitLoop()
    local s = bumpSession()
    local per = math.max(CONFIG.FruitHours, 1) * 3600
    while SESSION == s and fruitRun do
        local left = per - (os.time() % per)
        if left <= 25 then
            local sq = nearestIn(CACHE.boxes, 6000)
            if sq then tp(sq.Position + Vector3.new(0, 6, 0)) end
            task.wait(left + 2)
            if SESSION ~= s then break end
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

TabF:CreateToggle({ Name = "Auto pegar presente", CurrentValue = false, Flag = "Fruit",
    Callback = function(v)
        if v == fruitRun then return end
        fruitRun = v
        if v then task.spawn(fruitLoop) end
    end })
TabF:CreateSlider({ Name = "Intervalo (h)", Range = { 1, 2 }, Increment = 1,
    CurrentValue = 1, Flag = "FruitH", Callback = function(v) CONFIG.FruitHours = v end })

--==================== LOJA ====================
local function gachaLoop()
    local s = bumpSession()
    local n = 0
    while SESSION == s and gachaRun do
        syncCandy()
        if n >= CONFIG.GachaMax or (stats.real and stats.candy < CONFIG.GachaCost) then break end
        if not rollOnce() then break end
        stats.candy = math.max(stats.candy - CONFIG.GachaCost, 0)
        n += 1; task.wait(1.2)
    end
    gachaRun = false; Flags.Gacha = false
end

local function queueLoop()
    local s = bumpSession()
    for _, item in ipairs(CONFIG.BuyQueue) do
        if SESSION ~= s or not queueRun then break end
        syncCandy()
        if countInv({ item.n }) == 0 and stats.real and stats.candy >= item.p + CONFIG.BuyFloor then
            if openShop("santa claws") and clickText(item.n) then
                task.wait(0.6); clickText("buy"); clickText("yes")
            end
        end
        task.wait(1)
    end
    queueRun = false
end

TabL:CreateButton({ Name = "Girar 1x", Callback = function() rollOnce() end })
TabL:CreateToggle({ Name = "Auto gacha", CurrentValue = false, Flag = "Gacha",
    Callback = function(v)
        if v == gachaRun then return end
        gachaRun = v
        if v then task.spawn(gachaLoop) end
    end })
TabL:CreateSlider({ Name = "Custo por giro", Range = { 100, 500 }, Increment = 50,
    CurrentValue = 250, Flag = "GachaCost", Callback = function(v) CONFIG.GachaCost = v end })
TabL:CreateButton({ Name = "Fila de compras", Callback = function() queueRun = true; task.spawn(queueLoop) end })
TabL:CreateButton({ Name = "Listar botões", Callback = function() dumpButtons("loja") end })
TabL:CreateButton({ Name = "Abrir Santa Claws", Callback = function() openShop("santa claws") end })

--==================== HAKI ====================
local function busoLoop()
    local s = bumpSession()
    while SESSION == s and Flags.Buso do
        if alive() then pcall(function() CommF_:InvokeServer("Buso") end) end
        task.wait(CONFIG.BusoInterval + math.random() * 0.4)
    end
end

local function kenLoop()
    local s = bumpSession()
    while SESSION == s and Flags.Ken do
        if alive() then pcall(function() CommF_:InvokeServer("Ken") end) end
        task.wait(CONFIG.KenInterval + math.random() * 0.6)
    end
end

TabH:CreateToggle({ Name = "Auto Buso", CurrentValue = true, Flag = "Buso",
    Callback = function(v) if v then task.spawn(busoLoop) end end })
TabH:CreateToggle({ Name = "Auto Ken", CurrentValue = true, Flag = "Ken",
    Callback = function(v) if v then task.spawn(kenLoop) end end })

--==================== PROTEÇÃO ====================
TabP:CreateToggle({ Name = "Proteção de vida baixa", CurrentValue = true, Flag = "Protect", Callback = function() end })
TabP:CreateToggle({ Name = "Comer fruta ao recuar", CurrentValue = true, Flag = "EatFruit", Callback = function() end })
TabP:CreateSlider({ Name = "Disparar em (%)", Range = { 10, 60 }, Increment = 5, Suffix = "%",
    CurrentValue = 35, Flag = "LowHP", Callback = function(v) CONFIG.LowHP = v end })
TabP:CreateSlider({ Name = "Voltar em (%)", Range = { 40, 100 }, Increment = 5, Suffix = "%",
    CurrentValue = 70, Flag = "RecHP", Callback = function(v) CONFIG.RecoverHP = v end })
TabP:CreateToggle({ Name = "Modo AFK (só entrega)", CurrentValue = false, Flag = "AfkMode",
    Callback = function(v)
        if not v then return end
        elfRun, boxRun, rotRun, questRun = false, false, false, false
        Flags.Elf, Flags.Box, Flags.Rotate, Flags.Quest = false, false, false, false
        if not deliv then deliv = true; stats.deliv = 0; task.spawn(delivLoop) end
        Flags.AutoRejoin = true
    end })
TabP:CreateToggle({ Name = "Reconectar sozinho", CurrentValue = false, Flag = "AutoRejoin", Callback = function() end })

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

task.spawn(function()
    local lastDeliv, t = stats.deliv, os.time()
    while true do
        task.wait(20)
        if Flags.AfkMode and deliv then
            if stats.deliv ~= lastDeliv then lastDeliv, t = stats.deliv, os.time()
            elseif os.time() - t > 600 then t = os.time(); rejoin() end
        else lastDeliv, t = stats.deliv, os.time() end
    end
end)

--==================== CONFIG ====================
TabS:CreateToggle({ Name = "Autosave", CurrentValue = true, Flag = "Autosave", Callback = function(v) CONFIG.AutoSave = v end })
TabS:CreateToggle({ Name = "Travar no teto", CurrentValue = true, Flag = "CapGuard", Callback = function(v) CONFIG.CapGuard = v end })
TabS:CreateSlider({ Name = "Teto de candy", Range = { 500, 10000 }, Increment = 100,
    CurrentValue = 5000, Flag = "Cap", Callback = function(v) CONFIG.CandyCap = v end })
TabS:CreateToggle({ Name = "Gastar no teto", CurrentValue = true, Flag = "SpendCap", Callback = function(v) CONFIG.SpendAtCap = v end })
TabS:CreateButton({ Name = "Calibrar candy", Callback = function() calibrateCandy(false) end })
TabS:CreateButton({ Name = "Testar leitura de candy", Callback = function()
    local ok = syncCandy(); notify("Candy", ok and ("Lido " .. stats.candy) or "Falhou.") end })
TabS:CreateButton({ Name = "Server hop", Callback = function() hop() end })
TabS:CreateButton({ Name = "Salvar tudo", Callback = function() saveConfig(); saveStats(); notify("Perfil", "Salvo.") end })

local espFolder
pcall(function() espFolder = Instance.new("Folder"); espFolder.Parent = game:GetService("CoreGui") end)
local espCache = {}

local function clearEsp()
    for _, h in pairs(espCache) do pcall(function() h:Destroy() end) end
    espCache = {}
end

task.spawn(function()
    while true do
        if Flags.EspBox or Flags.EspChim then
            local want = {}
            if Flags.EspBox then for _, p in ipairs(CACHE.boxes) do want[p] = Color3.fromRGB(255, 210, 60) end end
            if Flags.EspChim then for _, p in ipairs(CACHE.chim) do want[p] = Color3.fromRGB(80, 200, 255) end end
            for p, c in pairs(want) do
                if not espCache[p] or not espCache[p].Parent then
                    local h = Instance.new("Highlight")
                    h.FillColor = c; h.FillTransparency = 0.55
                    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    h.Adornee = p; h.Parent = espFolder
                    espCache[p] = h
                end
            end
            for p, h in pairs(espCache) do
                if not want[p] or not p.Parent then pcall(function() h:Destroy() end); espCache[p] = nil end
            end
        elseif next(espCache) then clearEsp() end
        task.wait(2.5)
    end
end)

TabS:CreateToggle({ Name = "ESP caixas", CurrentValue = false, Flag = "EspBox", Callback = function() end })
TabS:CreateToggle({ Name = "ESP chaminés", CurrentValue = false, Flag = "EspChim", Callback = function() end })
TabS:CreateToggle({ Name = "Anti-AFK", CurrentValue = true, Flag = "Afk", Callback = function() end })

LP.Idled:Connect(function()
    if Flags.Afk then
        pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end)
    end
end)

--==================== SHUTDOWN ====================
local function stopAll(closeUI)
    bumpSession()
    deliv, boxRun, kram, fruitRun, elfRun, rotRun, questRun, paused =
        false, false, false, false, false, false, false, false
    buyRun, sellRun, gachaRun, wayRun, queueRun = false, false, false, false, false
    fastAttack(nil, false)
    for _, f in ipairs({ "Deliver", "Box", "Kram", "Fruit", "Elf", "Rotate", "Quest", "Gacha",
                         "Buso", "Ken", "AfkMode", "Protect", "WayRec" }) do
        Flags[f] = false
    end
    clearEsp()
    if closeUI then
        saveConfig(); saveStats(); snapshot(); saveWays()
        pcall(function() Rayfield:Destroy() end)
    end
end

getgenv().VeniceShutdown = function() pcall(stopAll, true) end

TabS:CreateButton({ Name = "Parar tudo", Callback = function() stopAll(false); notify("Venice", "Parado.") end })
TabS:CreateButton({ Name = "Salvar e fechar", Callback = function()
    stopAll(true); getgenv().VeniceXmasLoaded = nil end })

--==================== BOOT ====================
if LP.Character then
    local h = LP.Character:WaitForChild("Humanoid", 10)
    if h then h.Died:Connect(function() stats.deaths += 1; saveStats() end) end
end
LP.CharacterAdded:Connect(function(ch)
    local h = ch:WaitForChild("Humanoid", 10)
    if h then h.Died:Connect(function() stats.deaths += 1; saveStats() end) end
end)

loadConfig()
loadStats()
loadWays()
syncCandy()
refresh()

FA.cps = CONFIG.FACps
logLine("v11 iniciado")
notify("Natal v11", "Fast attack em 3 canais ativo. Veja o aproveitamento no topo.")

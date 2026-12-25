--[[ Blox Fruits | Farm Natal 2026 | Delta / Mobile
     MODOS: Presentes | Chaminé | Ambos
     KILL AURA, varredura espacial, anti-fling, boost, auto-rejoin, gacha.
     Z liga/desliga. Arraste pelo topo. "-" minimiza.
]]

do
    local old = getgenv().BF_EVENT
    if old then
        pcall(function()
            for _, c in ipairs(old.conns or {}) do pcall(function() c:Disconnect() end) end
            if old.gui then pcall(function() old.gui:Destroy() end) end
        end)
        getgenv().BF_EVENT = nil
    end
end

local function cref(s)
    local ok, v = pcall(function() return cloneref and cloneref(s) or s end)
    return ok and v or s
end

local Players = cref(game:GetService("Players"))
local UIS = cref(game:GetService("UserInputService"))
local VU = cref(game:GetService("VirtualUser"))
local VIM = cref(game:GetService("VirtualInputManager"))
local StarterGui = cref(game:GetService("StarterGui"))
local TeleportService = cref(game:GetService("TeleportService"))
local HttpService = cref(game:GetService("HttpService"))
local RunService = cref(game:GetService("RunService"))
local plr = Players.LocalPlayer

pcall(function() setfpscap(240) end)

local MODES = {"Presentes", "Chaminé", "Ambos"}
local SPEEDS = {{name = "Turbo", d = 0.015}, {name = "Rápido", d = 0.03}, {name = "Normal", d = 0.08}}

local STATE = {
    conns = {}, running = false, target = nil, kind = nil, since = 0, idle = 0, fails = 0,
    boxes = 0, delivered = 0, batch = 0, candy = 0, stock = 0, orn = 0, spins = 0, errors = 0,
    busy = false, waiting = false, mode = 1, speed = 1,
    npc = true, loot = true, gacha = false, santa = true, aura = true, boost = true, rejoin = true,
    style = "-", hover = 16, baseSpeed = 16, baseJump = 50,
}
getgenv().BF_EVENT = STATE

local CFG = {
    ScanInterval = 0.06,
    SpatialInterval = 0.3,
    PruneInterval = 0.25,
    DeepRefresh = 3.0,
    SpatialRadius = 260,
    BoxRadius = 1200,
    SpawnKillRadius = 95,
    AuraRadius = 42,
    AuraMax = 3,
    DropRadius = 220,
    ChimneyRadius = 700,
    RingRadius = 110,
    HouseEnemyRadius = 28,
    SantaRadius = 900,
    Timeout = 3.0,
    Blacklist = 10,
    BatchSize = 8,
    SpinWait = 2.0,
    BoostSpeed = 120,
    SackPattern = {"sack","sac","bag","pacote"},
    BoxPattern = {"gift box","giftbox","present box","presentbox","christmas box","xmas box","caixa"},
    GiftPattern = {"present","gift","box","christmas","natal","noel","xmas"},
    DropPattern = {"stocking","ornament","candy","doce"},
    ChimneyPattern = {"chimney","chamin"},
    RingPattern = {"ring","circle","interact","interagir","deliver","entregar","hand","give","talk","falar"},
    EnemyPattern = {"shipment guard","father tyrant","striking elf","boxed snowman","present goon",
                    "runaway elf","candy pirate","krampus","elf"},
    SantaPattern = {"santa claus","papai noel"},
    StylePattern = {"combat","dark step","black leg","electro","electric claw","fishman karate",
                    "dragon breath","dragon talon","superhuman","death step","godhuman",
                    "sanguine art","sharkman karate","water kung fu","style","fighting"},
}

local HAS_TOUCH = (typeof(firetouchinterest) == "function")
local blacklist, boxes, drops, chimneys, rings, enemies, santas = {}, {}, {}, {}, {}, {}, {}
local usedHouses = {}

local function bind(sig, fn)
    local c = sig:Connect(fn)
    table.insert(STATE.conns, c)
    return c
end

local function safe(fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then
        STATE.errors = STATE.errors + 1
        if STATE.errors <= 3 then warn("[Natal]", err) end
    end
    return ok
end

local function notify(t, d)
    pcall(function() StarterGui:SetCore("SendNotification", {Title = t, Text = d, Duration = 3}) end)
end

local function char()
    local c = plr.Character
    if not c then return nil end
    local h = c:FindFirstChildOfClass("Humanoid")
    local hrp = c:FindFirstChild("HumanoidRootPart")
    if not h or h.Health <= 0 or not hrp then return nil end
    return c, hrp, h
end

local function matches(name, list)
    if type(name) ~= "string" then return false end
    local n = string.lower(name)
    for _, k in ipairs(list) do
        if string.find(n, k, 1, true) then return true end
    end
    return false
end

local function partOf(obj)
    if obj:IsA("BasePart") then return obj end
    if obj:IsA("Model") then return obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart") end
end

local function posOf(obj)
    local p = partOf(obj)
    if p then return p.Position end
    if obj:IsA("Model") then
        local ok, piv = pcall(function() return obj:GetPivot().Position end)
        if ok and piv then return piv end
    end
end

-- anti-fling: trava a velocidade depois de reposicionar
local function place(hrp, cf)
    hrp.CFrame = cf
    pcall(function()
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end)
end

local function touch(a, b)
    if not HAS_TOUCH then return end
    pcall(function()
        firetouchinterest(a, b, 0)
        task.wait(0.01)
        firetouchinterest(a, b, 1)
    end)
end

local function clickAir()
    pcall(function()
        VU:CaptureController()
        VU:Button1Down(Vector2.new(0.5, 0.5))
        VU:Button1Up(Vector2.new(0.5, 0.5))
    end)
end

local function carrying()
    local c = plr.Character
    if not c then return false end
    for _, d in ipairs(c:GetChildren()) do
        if matches(d.Name, CFG.SackPattern) then return true end
    end
end

local function styleTool()
    local bp = plr:FindFirstChild("Backpack")
    if not bp then return end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and matches(t.Name, CFG.StylePattern) then return t end
    end
end

local function ensureStyle()
    local c, _, h = char()
    if not c then return end
    local cur = c:FindFirstChildOfClass("Tool")
    if cur and matches(cur.Name, CFG.StylePattern) then
        STATE.style = cur.Name
        return
    end
    local t = styleTool()
    if t then
        pcall(function() h:EquipTool(t) end)
        STATE.style = t.Name
    else
        STATE.style = "Soco"
    end
end

local function boost(on)
    local _, _, h = char()
    if not h then return end
    pcall(function()
        if on and STATE.boost then
            if h.WalkSpeed < CFG.BoostSpeed then STATE.baseSpeed = h.WalkSpeed end
            h.WalkSpeed = CFG.BoostSpeed
            h.JumpPower = 100
        else
            h.WalkSpeed = STATE.baseSpeed
            h.JumpPower = STATE.baseJump
        end
    end)
end

-- ===== interface =====
local guiParent = plr:FindFirstChild("PlayerGui")
do
    local ok, h = pcall(function() return gethui and gethui() or nil end)
    if ok and h then guiParent = h end
end

local screen = Instance.new("ScreenGui")
screen.Name = "BF_NatalFarm"
screen.ResetOnSpawn = false
screen.IgnoreGuiInset = true
screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screen.DisplayOrder = 99
screen.Parent = guiParent
STATE.gui = screen

local function make(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end

local frame = make("Frame", {
    Size = UDim2.new(0, 218, 0, 352), Position = UDim2.new(0, 10, 0, 40),
    BackgroundColor3 = Color3.fromRGB(16, 18, 24), BorderSizePixel = 0, Active = true,
}, screen)
make("UICorner", {CornerRadius = UDim.new(0, 10)}, frame)
make("UIStroke", {Color = Color3.fromRGB(52, 58, 74), Thickness = 1}, frame)

local head = make("Frame", {Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1}, frame)
make("TextLabel", {
    Size = UDim2.new(1, -30, 1, 0), BackgroundTransparency = 1, Text = "  Natal | Farm Pro",
    TextColor = Color3.fromRGB(242, 245, 252), Font = Enum.Font.GothamBold,
    TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
}, head)
local minBtn = make("TextButton", {
    Size = UDim2.new(0, 26, 0, 22), Position = UDim2.new(1, -26, 0, 1),
    BackgroundTransparency = 1, Text = "-", TextColor = Color3.fromRGB(170, 178, 194),
    Font = Enum.Font.GothamBold, TextSize = 17,
}, head)

local status = make("TextLabel", {
    Size = UDim2.new(1, -16, 0, 14), Position = UDim2.new(0, 8, 0, 25),
    BackgroundTransparency = 1, Text = "Parado", TextColor = Color3.fromRGB(255, 190, 90),
    Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
}, frame)

local info = make("TextLabel", {
    Size = UDim2.new(1, -16, 0, 26), Position = UDim2.new(0, 8, 0, 39),
    BackgroundTransparency = 1, Text = "Box 0 | Ent 0 | Candy 0 | Err 0",
    TextColor = Color3.fromRGB(150, 158, 176), Font = Enum.Font.Gotham, TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
}, frame)

local modeBtn = make("TextButton", {
    Size = UDim2.new(1, -16, 0, 24), Position = UDim2.new(0, 8, 0, 68),
    BackgroundColor3 = Color3.fromRGB(52, 74, 120), BorderSizePixel = 0,
    Text = "Modo: Presentes", TextColor = Color3.fromRGB(224, 232, 248),
    Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false,
}, frame)
make("UICorner", {CornerRadius = UDim.new(0, 6)}, modeBtn)

local speedBtn = make("TextButton", {
    Size = UDim2.new(1, -16, 0, 20), Position = UDim2.new(0, 8, 0, 95),
    BackgroundColor3 = Color3.fromRGB(40, 60, 44), BorderSizePixel = 0,
    Text = "Velocidade: Turbo", TextColor = Color3.fromRGB(190, 230, 200),
    Font = Enum.Font.GothamBold, TextSize = 11, AutoButtonColor = false,
}, frame)
make("UICorner", {CornerRadius = UDim.new(0, 6)}, speedBtn)

local toggle = make("TextButton", {
    Size = UDim2.new(1, -16, 0, 28), Position = UDim2.new(0, 8, 0, 118),
    BackgroundColor3 = Color3.fromRGB(46, 204, 113), BorderSizePixel = 0, Text = "LIGAR",
    TextColor = Color3.fromRGB(12, 18, 14), Font = Enum.Font.GothamBold, TextSize = 13,
    AutoButtonColor = false,
}, frame)
make("UICorner", {CornerRadius = UDim.new(0, 7)}, toggle)

local panel = make("ScrollingFrame", {
    Size = UDim2.new(1, -14, 0, 180), Position = UDim2.new(0, 7, 0, 152),
    BackgroundColor3 = Color3.fromRGB(23, 26, 34), BorderSizePixel = 0,
    ScrollBarThickness = 3, CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarImageColor3 = Color3.fromRGB(70, 78, 96),
}, frame)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, panel)
make("UIPadding", {
    PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5),
    PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5),
}, panel)
make("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3)}, panel)

local order = 0
local function row(text, on, cb)
    order = order + 1
    local h = make("Frame", {
        Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = Color3.fromRGB(31, 35, 45),
        BorderSizePixel = 0, LayoutOrder = order,
    }, panel)
    make("UICorner", {CornerRadius = UDim.new(0, 5)}, h)
    make("TextLabel", {
        Size = UDim2.new(1, -46, 1, 0), Position = UDim2.new(0, 7, 0, 0),
        BackgroundTransparency = 1, Text = text, TextColor = Color3.fromRGB(214, 220, 232),
        Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
    }, h)
    local btn = make("TextButton", {
        Size = UDim2.new(0, 36, 0, 16), Position = UDim2.new(1, -42, 0, 3),
        BackgroundColor3 = on and Color3.fromRGB(46, 204, 113) or Color3.fromRGB(58, 63, 76),
        BorderSizePixel = 0, Text = on and "ON" or "OFF",
        TextColor = on and Color3.fromRGB(10, 16, 12) or Color3.fromRGB(180, 186, 200),
        Font = Enum.Font.GothamBold, TextSize = 10, AutoButtonColor = false,
    }, h)
    make("UICorner", {CornerRadius = UDim.new(0, 4)}, btn)
    local value = on
    bind(btn.MouseButton1Click, function()
        value = not value
        btn.Text = value and "ON" or "OFF"
        btn.BackgroundColor3 = value and Color3.fromRGB(46, 204, 113) or Color3.fromRGB(58, 63, 76)
        btn.TextColor = value and Color3.fromRGB(10, 16, 12) or Color3.fromRGB(180, 186, 200)
        safe(cb, value)
    end)
end

row("Kill aura (multi-alvo)", true, function(v) STATE.aura = v end)
row("FastAttack (click no ar)", true, function(v) STATE.fast = v end)
row("Boost de velocidade", true, function(v)
    STATE.boost = v
    if not v then boost(false) end
end)
row("Matar inimigos da caixa", true, function(v) STATE.npc = v end)
row("Juntar drops", true, function(v) STATE.loot = v end)
row("Renovar no Papai Noel", true, function(v) STATE.santa = v end)
row("Auto-rejoin (se tomar kick)", true, function(v) STATE.rejoin = v end)
row("Girar gacha (Zioles)", false, function(v)
    STATE.gacha = v
    if v then task.spawn(function() safe(STATE.spin) end) end
end)

order = order + 1
local hitRow = make("TextButton", {
    Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = Color3.fromRGB(38, 46, 62),
    BorderSizePixel = 0, Text = "Altura do hit: 16", TextColor = Color3.fromRGB(190, 200, 218),
    Font = Enum.Font.GothamBold, TextSize = 11, LayoutOrder = order,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 5)}, hitRow)
bind(hitRow.MouseButton1Click, function()
    local seq = {8, 16, 24}
    local i = 1
    for k, v in ipairs(seq) do if v == STATE.hover then i = k end end
    STATE.hover = seq[(i % #seq) + 1]
    hitRow.Text = "Altura do hit: " .. STATE.hover
end)

order = order + 1
local resetRow = make("TextButton", {
    Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = Color3.fromRGB(44, 52, 70),
    BorderSizePixel = 0, Text = "Limpar casas usadas", TextColor = Color3.fromRGB(190, 200, 218),
    Font = Enum.Font.GothamBold, TextSize = 11, LayoutOrder = order,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 5)}, resetRow)

order = order + 1
local rescanRow = make("TextButton", {
    Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = Color3.fromRGB(44, 52, 70),
    BorderSizePixel = 0, Text = "Forcar varredura", TextColor = Color3.fromRGB(190, 200, 218),
    Font = Enum.Font.GothamBold, TextSize = 11, LayoutOrder = order,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 5)}, rescanRow)

bind(modeBtn.MouseButton1Click, function()
    STATE.mode = (STATE.mode % #MODES) + 1
    modeBtn.Text = "Modo: " .. MODES[STATE.mode]
    modeBtn.BackgroundColor3 = (STATE.mode == 2) and Color3.fromRGB(120, 74, 52) or Color3.fromRGB(52, 74, 120)
    STATE.target, STATE.kind = nil, nil
    boxes, drops, chimneys, rings = {}, {}, {}, {}
    usedHouses = {}
end)
bind(speedBtn.MouseButton1Click, function()
    STATE.speed = (STATE.speed % #SPEEDS) + 1
    speedBtn.Text = "Velocidade: " .. SPEEDS[STATE.speed].name
end)
bind(resetRow.MouseButton1Click, function()
    usedHouses = {}
    STATE.fails = 0
end)

local dragging, dragStart, startPos
bind(head.InputBegan, function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging, dragStart, startPos = true, i.Position, frame.Position
    end
end)
bind(UIS.InputChanged, function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dragStart
        frame.Position = UDim2.new(0, startPos.X.Offset + d.X, 0, startPos.Y.Offset + d.Y)
    end
end)
bind(UIS.InputEnded, function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

local minimized = false
bind(minBtn.MouseButton1Click, function()
    minimized = not minimized
    frame.Size = minimized and UDim2.new(0, 34, 0, 24) or UDim2.new(0, 218, 0, 352)
    for _, o in ipairs({status, info, modeBtn, speedBtn, toggle, panel}) do o.Visible = not minimized end
    minBtn.Text = minimized and "+" or "-"
    minBtn.Position = minimized and UDim2.new(0, 3, 0, 1) or UDim2.new(1, -26, 0, 1)
    minBtn.Size = minimized and UDim2.new(1, -6, 1, -2) or UDim2.new(0, 26, 0, 22)
end)

-- ===== varredura espacial (rapida) =====
local function sq(a, b)
    local d = a - b
    return d.X * d.X + d.Y * d.Y + d.Z * d.Z
end

local function prune(tbl, origin, limit)
    for obj in pairs(tbl) do
        if not obj.Parent then
            tbl[obj] = nil
        else
            local p = posOf(obj)
            if not p or sq(p, origin) > limit * limit then tbl[obj] = nil end
        end
    end
end

local function isBox(d)
    if d:FindFirstChildOfClass("Humanoid") then return false end
    if not (d:IsA("Model") or d:IsA("BasePart")) then return false end
    if matches(d.Name, CFG.EnemyPattern) then return false end
    if matches(d.Name, CFG.BoxPattern) then return true end
    if matches(d.Name, CFG.GiftPattern) then
        local p = partOf(d)
        if p and p.Size.Magnitude < 30 then return true end
    end
    return false
end

-- classifica um modelo/parte achado perto
local function classify(obj, origin)
    if not obj or blacklist[obj] then return end
    local ok, isObj = pcall(function() return obj:IsA("Model") or obj:IsA("BasePart") end)
    if not ok or not isObj then return end
    local p = posOf(obj)
    if not p then return end
    local nm = obj.Name
    local d2 = sq(p, origin)

    local hum = obj:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health > 0 and not Players:GetPlayerFromCharacter(obj)
        and matches(nm, CFG.EnemyPattern) then
        if d2 <= (CFG.SpawnKillRadius ^ 2) then enemies[nm] = enemies[nm] end
        return
    end
    if matches(nm, CFG.DropPattern) then
        if d2 <= (CFG.DropRadius ^ 2) then drops[obj] = true end
        return
    end
    if matches(nm, CFG.ChimneyPattern) then
        if d2 <= (CFG.ChimneyRadius ^ 2) then chimneys[obj] = true end
        return
    end
    if matches(nm, CFG.SantaPattern) then
        if d2 <= (CFG.SantaRadius ^ 2) then santas[obj] = true end
        return
    end
    if d2 <= (CFG.BoxRadius ^ 2) and isBox(obj) then boxes[obj] = true end
end

-- usa o espaco do motor: muito mais rapido que varrer a arvore
local function spatialScan()
    local _, hrp = char()
    if not hrp then return end
    local origin = hrp.Position

    local ok, parts = pcall(function()
        local params = OverlapParams.new()
        pcall(function() params.FilterType = Enum.RaycastFilterType.Exclude end)
        pcall(function() params.FilterDescendantsInstances = {plr.Character, workspace.CurrentCamera} end)
        params.MaxParts = 300
        return workspace:GetPartBoundsInRadius(origin, CFG.SpatialRadius, params)
    end)
    if not ok or not parts then return end

    local seen = {}
    for _, part in ipairs(parts) do
        local node = part
        for _ = 1, 4 do
            if not node or node == workspace then break end
            if node:IsA("Model") then break end
            node = node.Parent
        end
        if node and not seen[node] then
            seen[node] = true
            classify(node, origin)
        end
    end
end

-- varredura profunda: caixas/chamines longe
local function deepScan()
    local _, hrp = char()
    if not hrp then return end
    local origin = hrp.Position
    local n = 0
    for _, d in ipairs(workspace:GetDescendants()) do
        if not blacklist[d] then
            local ok, cls = pcall(function() return d.ClassName end)
            if ok then
                if cls == "ProximityPrompt" then
                    if matches((d.ActionText or "") .. " " .. (d.ObjectText or ""), CFG.RingPattern) then
                        rings[d] = true
                    end
                else
                    classify(d, origin)
                end
            end
        end
        n = n + 1
        if n % 600 == 0 then task.wait() end
    end
end
STATE.deepScan = deepScan

local function scanEnemies()
    local _, hrp = char()
    if not hrp then return end
    local origin = hrp.Position
    local r = math.max(CFG.SpawnKillRadius, 130)
    enemies = {}

    local function visit(node, depth)
        if depth <= 0 or not node then return end
        local ok, isM = pcall(function() return node:IsA("Model") end)
        if ok and isM and not blacklist[node] then
            local hum = node:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 and not Players:GetPlayerFromCharacter(node)
                and matches(node.Name, CFG.EnemyPattern) then
                local p = partOf(node)
                if p and sq(p.Position, origin) <= r * r then
                    table.insert(enemies, {obj = node, pos = p.Position, d = sq(p.Position, origin)})
                end
            end
        end
        if depth > 1 then
            for _, c in ipairs(node:GetChildren()) do visit(c, depth - 1) end
        end
    end
    for _, c in ipairs(workspace:GetChildren()) do visit(c, 3) end
    table.sort(enemies, function(a, b) return a.d < b.d end)
end

local function nearest(tbl, origin, maxD, skip)
    local best, bestS
    bestS = (maxD or math.huge) ^ 2
    for obj in pairs(tbl) do
        if not (skip and skip[obj]) then
            local p = posOf(obj)
            if p then
                local s = sq(p, origin)
                if s < bestS then best, bestS = obj, s end
            end
        end
    end
    return best
end

local function nearestEnemy(origin, maxD)
    local best, bestS
    bestS = (maxD or math.huge) ^ 2
    for _, e in ipairs(enemies) do
        local s = sq(e.pos, origin)
        if s < bestS then best, bestS = e.obj, s end
    end
    return best
end

-- ===== gacha =====
local function findGachaNpc()
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("Model") and string.find(string.lower(d.Name), "zioles", 1, true) then
            return d
        end
    end
end

local function findSpinButton()
    local pg = plr:FindFirstChild("PlayerGui")
    if not pg then return end
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("TextButton") and d.Visible and d.AbsoluteSize.Magnitude > 0 then
            local t = string.lower(d.Text)
            if (string.find(t, "250", 1, true) or string.find(t, "candy", 1, true))
                and not string.find(t, "random", 1, true) then
                return d
            end
        end
    end
end

STATE.spin = function()
    if STATE.busy then return end
    STATE.busy = true
    local ok, err = pcall(function()
        local npc = findGachaNpc()
        if not npc then error("Zioles nao encontrado") end
        local _, hrp = char()
        if not hrp then error("sem char") end
        local p = partOf(npc)
        if not p then error("npc sem parte") end

        place(hrp, CFrame.lookAt(p.Position + Vector3.new(0, 3, 0), p.Position))
        task.wait(0.3)
        for _, pr in ipairs(npc:GetDescendants()) do
            if pr:IsA("ProximityPrompt") then pcall(fireproximityprompt, pr, 0) end
        end
        task.wait(0.8)

        for _ = 1, 5 do
            local btn = findSpinButton()
            if not btn then break end
            local pos = btn.AbsolutePosition + btn.AbsoluteSize / 2
            pcall(function()
                VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0)
                task.wait(0.05)
                VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 0)
            end)
            STATE.spins = STATE.spins + 1
            task.wait(CFG.SpinWait)
        end
    end)
    STATE.busy = false
    if not ok then
        notify("Gacha", tostring(err))
        STATE.gacha = false
    end
end

-- ===== controle =====
local function setRunning(v)
    STATE.running = v
    STATE.target, STATE.kind, STATE.since, STATE.idle, STATE.fails = nil, nil, 0, 0, 0
    toggle.Text = v and "PARAR" or "LIGAR"
    toggle.BackgroundColor3 = v and Color3.fromRGB(232, 92, 92) or Color3.fromRGB(46, 204, 113)
    status.Text = v and "Procurando..." or "Parado"
    boost(v)
end
STATE.toggle = setRunning

bind(toggle.MouseButton1Click, function() setRunning(not STATE.running) end)
bind(rescanRow.MouseButton1Click, function()
    if STATE.running then
        status.Text = "Varrendo..."
        task.spawn(function() safe(deepScan) end)
    end
end)
bind(UIS.InputBegan, function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.Z then setRunning(not STATE.running) end
end)

bind(plr.Idled, function()
    pcall(function() VU:CaptureController() VU:ClickButton2(Vector2.new()) end)
end)
bind(plr.CharacterAdded, function()
    STATE.target, STATE.kind, STATE.since, STATE.idle = nil, nil, 0, 0
    boxes, drops, chimneys, rings, enemies, santas, blacklist = {}, {}, {}, {}, {}, {}, {}
    usedHouses = {}
    if STATE.running then task.wait(1) boost(true) end
end)

-- auto-rejoin
task.spawn(function()
    while true do
        task.wait(5)
        if STATE.rejoin and STATE.running then
            if not plr or not plr.Parent or not game:IsLoaded() then
                task.wait(6)
                if STATE.rejoin then
                    pcall(function() TeleportService:Teleport(game.PlaceId, plr) end)
                end
            end
        end
    end
end)

-- ===== escolha de alvo =====
local function choose(origin)
    local mode = MODES[STATE.mode]
    local pick, kind

    if mode == "Chaminé" then
        if carrying() then
            if STATE.npc then
                pick = nearestEnemy(origin, CFG.HouseEnemyRadius)
                if pick then return pick, "enemy" end
            end
            return nearest(rings, origin, CFG.RingRadius), "ring"
        end
        if STATE.batch >= CFG.BatchSize or STATE.waiting then
            return nearest(santas, origin, CFG.SantaRadius), "santa"
        end
        if STATE.santa then
            local s = nearest(santas, origin, CFG.SantaRadius)
            if s then return s, "santa" end
        end
        if STATE.npc then
            pick = nearestEnemy(origin, CFG.SpawnKillRadius)
            if pick then return pick, "enemy" end
        end
        if STATE.loot then
            pick = nearest(drops, origin, CFG.DropRadius)
            if pick then return pick, "loot" end
        end
        return nearest(chimneys, origin, CFG.ChimneyRadius, usedHouses), "chimney"
    end

    if mode == "Presentes" then
        if STATE.npc then pick, kind = nearestEnemy(origin, CFG.SpawnKillRadius), "enemy" end
        if not pick and STATE.loot then pick, kind = nearest(drops, origin, CFG.DropRadius), "loot" end
        if not pick then pick, kind = nearest(boxes, origin, CFG.BoxRadius), "gift" end
        return pick, kind
    end

    if carrying() then return nearest(rings, origin, CFG.RingRadius), "ring" end
    if STATE.npc then pick, kind = nearestEnemy(origin, CFG.SpawnKillRadius), "enemy" end
    if not pick and STATE.loot then pick, kind = nearest(drops, origin, CFG.DropRadius), "loot" end
    if not pick then pick, kind = nearest(boxes, origin, CFG.BoxRadius), "gift" end
    if not pick then pick, kind = nearest(chimneys, origin, CFG.ChimneyRadius, usedHouses), "chimney" end
    return pick, kind
end

-- ===== loops =====
task.spawn(function()
    while true do
        task.wait(CFG.DeepRefresh)
        if STATE.running then safe(deepScan) end
    end
end)

task.spawn(function()
    while true do
        task.wait(CFG.SpatialInterval)
        if STATE.running then safe(spatialScan) end
    end
end)

task.spawn(function()
    while true do
        task.wait(CFG.PruneInterval)
        if STATE.running then
            safe(function()
                local _, hrp = char()
                if hrp then
                    prune(boxes, hrp.Position, CFG.BoxRadius)
                    prune(drops, hrp.Position, CFG.DropRadius * 2)
                    prune(chimneys, hrp.Position, CFG.ChimneyRadius)
                    prune(rings, hrp.Position, CFG.RingRadius * 3)
                    prune(santas, hrp.Position, CFG.SantaRadius)
                end
            end)
            safe(scanEnemies)
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(CFG.ScanInterval)
        if STATE.running and not STATE.busy then
            safe(function()
                local _, hrp = char()
                if not hrp then
                    STATE.target = nil
                    status.Text = "Morto, aguardando respawn"
                    return
                end

                if STATE.target and not STATE.target.Parent then
                    if STATE.kind == "gift" then
                        STATE.boxes = STATE.boxes + 1
                        blacklist[STATE.target] = os.clock()
                        task.spawn(function() safe(deepScan) end)
                    elseif STATE.kind == "loot" then
                        local nm = string.lower(STATE.target.Name or "")
                        if string.find(nm, "stocking", 1, true) then STATE.stock = STATE.stock + 1
                        elseif string.find(nm, "ornament", 1, true) then STATE.orn = STATE.orn + 1
                        else STATE.candy = STATE.candy + 1 end
                    end
                    STATE.target, STATE.kind = nil, nil
                end

                if STATE.target and os.clock() - STATE.since > CFG.Timeout then
                    blacklist[STATE.target] = os.clock()
                    if STATE.kind == "chimney" then
                        usedHouses[STATE.target] = true
                        STATE.fails = STATE.fails + 1
                    end
                    STATE.target, STATE.kind = nil, nil
                end

                if not STATE.target then
                    local pick, kind = choose(hrp.Position)
                    if pick then
                        STATE.target, STATE.kind, STATE.idle = pick, kind, 0
                    else
                        STATE.idle = STATE.idle + CFG.ScanInterval
                        status.Text = "Varrendo mapa..."
                        if STATE.idle >= 0.6 then
                            STATE.idle = 0
                            task.spawn(function() safe(deepScan) end)
                        end
                    end
                    STATE.since = os.clock()
                end
            end)
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(SPEEDS[STATE.speed].d)
        if STATE.running and not STATE.busy then
            safe(function()
                local c, hrp = char()
                local t, kind = STATE.target, STATE.kind
                if c and hrp and t and t.Parent then
                    local p = partOf(t)
                    if p then
                        if kind == "gift" then
                            local aim = p.Position + Vector3.new(0, math.min(STATE.hover, p.Size.Y / 2 + 4), 0)
                            status.Text = "Quebrando caixa"
                            place(hrp, CFrame.lookAt(aim, p.Position))
                            touch(hrp, p)
                            ensureStyle()
                            clickAir()
                            local tool = c:FindFirstChildOfClass("Tool")
                            if tool then pcall(function() tool:Activate() end) end
                        elseif kind == "enemy" then
                            -- kill aura: bate em varios de uma vez
                            local list = {t}
                            if STATE.aura then
                                for i = 2, CFG.AuraMax do
                                    local e = enemies[i]
                                    if e and e.obj and e.obj.Parent then
                                        table.insert(list, e.obj)
                                    end
                                end
                            end
                            status.Text = "Matando (" .. #list .. ")"
                            local first = partOf(list[1])
                            if first then
                                place(hrp, CFrame.lookAt(first.Position + Vector3.new(0, STATE.hover, 0), first.Position))
                            end
                            ensureStyle()
                            for _, mob in ipairs(list) do
                                local mp = partOf(mob)
                                if mp and sq(mp.Position, hrp.Position) <= (CFG.AuraRadius ^ 2) then
                                    touch(hrp, mp)
                                end
                            end
                            clickAir()
                            local tool = c:FindFirstChildOfClass("Tool")
                            if tool then pcall(function() tool:Activate() end) end
                        elseif kind == "loot" then
                            status.Text = "Juntando drop"
                            place(hrp, CFrame.new(p.Position + Vector3.new(0, 1, 0)))
                            touch(hrp, p)
                            if t:IsA("ProximityPrompt") then pcall(fireproximityprompt, t, 0) end
                        elseif kind == "chimney" then
                            status.Text = "Descendo pela chamine"
                            place(hrp, CFrame.new(p.Position + Vector3.new(0, p.Size.Y / 2 + 5, 0)))
                            task.wait(0.06)
                            place(hrp, CFrame.new(p.Position))
                            touch(hrp, p)
                            task.wait(0.09)
                            if carrying() then
                                usedHouses[t] = true
                                STATE.target, STATE.kind = nil, nil
                            end
                        elseif kind == "ring" then
                            status.Text = "Entregando presente"
                            place(hrp, CFrame.new(p.Position + Vector3.new(0, 1, 0)))
                            if t:IsA("ProximityPrompt") then pcall(fireproximityprompt, t, 0) end
                            for _, pr in ipairs(t:GetDescendants()) do
                                if pr:IsA("ProximityPrompt") then pcall(fireproximityprompt, pr, 0) end
                            end
                            task.wait(0.12)
                            STATE.delivered = STATE.delivered + 1
                            STATE.batch = STATE.batch + 1
                            STATE.target, STATE.kind = nil, nil
                        else
                            status.Text = "Pegando lote no Papai Noel"
                            place(hrp, CFrame.lookAt(p.Position + Vector3.new(0, 3, 0), p.Position))
                            for _, pr in ipairs(t:GetDescendants()) do
                                if pr:IsA("ProximityPrompt") then pcall(fireproximityprompt, pr, 0) end
                            end
                            task.wait(0.35)
                            if carrying() then
                                STATE.batch = 0
                                STATE.waiting = false
                                usedHouses = {}
                                blacklist = {}
                            else
                                STATE.waiting = true
                            end
                            STATE.target, STATE.kind = nil, nil
                        end
                    end
                elseif STATE.running then
                    status.Text = "Procurando..."
                end
                info.Text = ("Box %d | Ent %d | Candy %d | Err %d"):format(
                    STATE.boxes, STATE.delivered, STATE.candy, STATE.errors)
            end)
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(1.5)
        if STATE.running and STATE.gacha and not STATE.busy then
            safe(STATE.spin)
            task.wait(1)
        end
    end
end)

notify("Carregado", "Kill aura + varredura espacial. Modo no botao azul.")
print("[Natal 2026] Pro: aura, GetPartBoundsInRadius, anti-fling, boost e auto-rejoin.")
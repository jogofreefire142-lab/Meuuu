--[[ Blox Fruits | Auto Evento de Natal | Delta / Mobile
     Fluxo: acha presente -> vai -> FastAttack -> quebra -> pega Candy -> mata NPC que chegar
            -> varre o mapa atras de mais caixas (inclusive escondidas) -> atualiza e limpa a lista.
     Estilo de luta equipado automatico (soco). Z liga/desliga. "-" minimiza.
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

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local VU = game:GetService("VirtualUser")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local StarterGui = game:GetService("StarterGui")
local plr = Players.LocalPlayer

local STATE = {
    conns = {}, running = false, target = nil, since = 0, idle = 0,
    broken = 0, candy = 0, mobs = true, hop = false, style = "-",
}
getgenv().BF_EVENT = STATE

local CFG = {
    AttackDelay   = 0.045,   -- FastAttack
    ScanInterval  = 0.2,
    QuickRefresh  = 0.35,
    DeepRefresh   = 4.0,
    MaxDist       = 600,
    CandyRadius   = 90,
    EnemyRadius   = 30,
    Hover         = 2.5,
    TargetTimeout = 5,
    Blacklist     = 18,
    HopAfter      = 30,
    GiftPattern   = {"present","gift","christmas","natal","noel","xmas","stocking","snowglobe","caixa"},
    CandyPattern  = {"candy","doce","sweet","cane"},
    EnemyPattern  = {"snowman","elf","gingerbread","krampus","reindeer","nutcracker","yeti","frost"},
    StylePattern  = {"combat","dark step","black leg","electro","electric claw","fishman karate",
                     "dragon breath","dragon talon","superhuman","death step","godhuman",
                     "sanguine art","sharkman karate","water kung fu","style","fighting"},
}

local HAS_TOUCH = (typeof(firetouchinterest) == "function")
local blacklist = {}
local known = {}          -- [obj] = {pos = Vector3, kind = "gift"|"candy"}
STATE.known = known

local function bind(sig, fn)
    local c = sig:Connect(fn)
    table.insert(STATE.conns, c)
    return c
end

local function notify(txt)
    pcall(function() StarterGui:SetCore("SendNotification", {Title = "Evento Natal", Text = txt, Duration = 3}) end)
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

-- ===== estilo de luta (soco) =====
local function styleTool()
    local bp = plr:FindFirstChild("Backpack")
    if not bp then return nil end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and matches(t.Name, CFG.StylePattern) then return t end
    end
    return nil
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
    elseif cur then
        STATE.style = cur.Name
    else
        STATE.style = "Combate (soco)"
    end
end

-- ===== interface =====
local guiParent = plr:FindFirstChild("PlayerGui")
do
    local ok, h = pcall(function() return gethui and gethui() or nil end)
    if ok and h then guiParent = h end
end

local screen = Instance.new("ScreenGui")
screen.Name = "BF_EventoNatal"
screen.ResetOnSpawn = false
screen.IgnoreGuiInset = true
screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screen.Parent = guiParent
STATE.gui = screen

local function make(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end

local frame = make("Frame", {
    Size = UDim2.new(0, 208, 0, 168), Position = UDim2.new(0, 10, 0, 70),
    BackgroundColor3 = Color3.fromRGB(17, 19, 25), BorderSizePixel = 0, Active = true,
}, screen)
make("UICorner", {CornerRadius = UDim.new(0, 9)}, frame)
make("UIStroke", {Color = Color3.fromRGB(48, 54, 68), Thickness = 1}, frame)

local bar = make("Frame", {Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1}, frame)
make("TextLabel", {
    Size = UDim2.new(1, -30, 1, 0), BackgroundTransparency = 1, Text = "  Natal | Auto Box",
    TextColor = Color3.fromRGB(240, 243, 250), Font = Enum.Font.GothamBold,
    TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
}, bar)
local minBtn = make("TextButton", {
    Size = UDim2.new(0, 24, 0, 20), Position = UDim2.new(1, -24, 0, 1),
    BackgroundTransparency = 1, Text = "-", TextColor = Color3.fromRGB(165, 172, 188),
    Font = Enum.Font.GothamBold, TextSize = 16,
}, bar)

local status = make("TextLabel", {
    Size = UDim2.new(1, -16, 0, 14), Position = UDim2.new(0, 8, 0, 24),
    BackgroundTransparency = 1, Text = "Parado", TextColor = Color3.fromRGB(255, 190, 90),
    Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
}, frame)
local count = make("TextLabel", {
    Size = UDim2.new(1, -16, 0, 12), Position = UDim2.new(0, 8, 0, 38),
    BackgroundTransparency = 1, Text = "Boxes: 0   Candy: 0", TextColor = Color3.fromRGB(145, 152, 168),
    Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
}, frame)
local mapa = make("TextLabel", {
    Size = UDim2.new(1, -16, 0, 12), Position = UDim2.new(0, 8, 0, 50),
    BackgroundTransparency = 1, Text = "No mapa: 0   Dist: -", TextColor = Color3.fromRGB(120, 128, 145),
    Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
}, frame)
local estilo = make("TextLabel", {
    Size = UDim2.new(1, -16, 0, 12), Position = UDim2.new(0, 8, 0, 62),
    BackgroundTransparency = 1, Text = "Estilo: -", TextColor = Color3.fromRGB(140, 190, 220),
    Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
}, frame)

local mobsBtn = make("TextButton", {
    Size = UDim2.new(0.5, -12, 0, 18), Position = UDim2.new(0, 8, 0, 78),
    BackgroundTransparency = 1, Text = "NPCs: ON", TextColor = Color3.fromRGB(120, 200, 150),
    Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
}, frame)
local hopBtn = make("TextButton", {
    Size = UDim2.new(0.5, -12, 0, 18), Position = UDim2.new(0.5, 4, 0, 78),
    BackgroundTransparency = 1, Text = "AutoHop: OFF", TextColor = Color3.fromRGB(150, 158, 175),
    Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right,
}, frame)

local toggle = make("TextButton", {
    Size = UDim2.new(1, -16, 0, 32), Position = UDim2.new(0, 8, 0, 100),
    BackgroundColor3 = Color3.fromRGB(46, 204, 113), BorderSizePixel = 0, Text = "LIGAR",
    TextColor = Color3.fromRGB(12, 18, 14), Font = Enum.Font.GothamBold, TextSize = 13,
    AutoButtonColor = false,
}, frame)
make("UICorner", {CornerRadius = UDim.new(0, 7)}, toggle)
make("TextLabel", {
    Size = UDim2.new(1, -16, 0, 12), Position = UDim2.new(0, 8, 0, 138),
    BackgroundTransparency = 1, Text = "Z = liga/desliga", TextColor = Color3.fromRGB(95, 102, 118),
    Font = Enum.Font.Gotham, TextSize = 10,
}, frame)
local rescan = make("TextButton", {
    Size = UDim2.new(1, -16, 0, 16), Position = UDim2.new(0, 8, 0, 150),
    BackgroundTransparency = 1, Text = "Forcar varredura", TextColor = Color3.fromRGB(160, 168, 185),
    Font = Enum.Font.Gotham, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
}, frame)

-- arrastar
local dragging, dragStart, startPos
bind(bar.InputBegan, function(i)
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
    if minimized then
        frame.Size = UDim2.new(0, 30, 0, 22)
        for _, o in ipairs(frame:GetDescendants()) do
            if o:IsA("TextLabel") or o:IsA("TextButton") then o.Visible = false end
        end
        minBtn.Visible, minBtn.Text = true, "+"
        minBtn.Position, minBtn.Size = UDim2.new(0, 2, 0, 0), UDim2.new(1, 0, 1, 0)
    else
        frame.Size = UDim2.new(0, 208, 0, 168)
        for _, o in ipairs(frame:GetDescendants()) do
            if o:IsA("TextLabel") or o:IsA("TextButton") then o.Visible = true end
        end
        minBtn.Text, minBtn.Position, minBtn.Size = "-", UDim2.new(1, -24, 0, 1), UDim2.new(0, 24, 0, 20)
    end
end)

-- ===== varredura / registro =====
local function register(obj, kind, origin)
    if blacklist[obj] or known[obj] then return end
    local pos = posOf(obj)
    if not pos then return end
    if (pos - origin).Magnitude > CFG.MaxDist then return end
    known[obj] = {pos = pos, kind = kind}
end

local function classify(node, origin)
    local ok, isObj = pcall(function() return node:IsA("Model") or node:IsA("BasePart") end)
    if not ok or not isObj then return end
    if node:FindFirstChildOfClass("Humanoid") then return end
    if matches(node.Name, CFG.CandyPattern) then
        register(node, "candy", origin)
    elseif matches(node.Name, CFG.GiftPattern) then
        register(node, "gift", origin)
    end
end

local function deepScan()
    local _, hrp = char()
    if not hrp then return end
    local origin = hrp.Position
    local n = 0
    for _, d in ipairs(workspace:GetDescendants()) do
        classify(d, origin)
        n = n + 1
        if n % 500 == 0 then task.wait() end
    end
end

local function quickScan()
    local _, hrp = char()
    if not hrp then return end
    local origin = hrp.Position
    local now = os.clock()

    for obj, t in pairs(blacklist) do
        if now - t > CFG.Blacklist then blacklist[obj] = nil end
    end

    for obj, info in pairs(known) do
        if not obj.Parent then
            known[obj] = nil
            if info.kind == "gift" then STATE.broken = STATE.broken + 1
            elseif info.kind == "candy" then STATE.candy = STATE.candy + 1 end
        else
            local p = posOf(obj)
            if not p or (p - origin).Magnitude > CFG.MaxDist * 1.5 then
                known[obj] = nil
            else
                info.pos = p
            end
        end
    end
end

local function nearest(kind, origin, maxD)
    local best, bestD
    bestD = maxD or math.huge
    for obj, info in pairs(known) do
        if info.kind == kind and not blacklist[obj] then
            local d = (info.pos - origin).Magnitude
            if d < bestD then best, bestD = obj, d end
        end
    end
    return best, bestD
end

local function nearestEnemy(origin, maxD)
    local best, bestD
    bestD = maxD or math.huge
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("Model") and not blacklist[d] then
            local h = d:FindFirstChildOfClass("Humanoid")
            if h and h.Health > 0 and not Players:GetPlayerFromCharacter(d) and matches(d.Name, CFG.EnemyPattern) then
                local p = partOf(d)
                if p then
                    local dist = (p.Position - origin).Magnitude
                    if dist < bestD then best, bestD = d, dist end
                end
            end
        end
    end
    return best, bestD
end

-- ===== controle =====
local function setRunning(v)
    STATE.running = v
    STATE.target, STATE.since, STATE.idle = nil, 0, 0
    toggle.Text = v and "PARAR" or "LIGAR"
    toggle.BackgroundColor3 = v and Color3.fromRGB(232, 92, 92) or Color3.fromRGB(46, 204, 113)
    status.Text = v and "Procurando..." or "Parado"
    if not v then mapa.Text = "No mapa: 0   Dist: -" end
end
STATE.toggle = setRunning

bind(toggle.MouseButton1Click, function() setRunning(not STATE.running) end)
bind(rescan.MouseButton1Click, function()
    if STATE.running then
        task.spawn(deepScan)
        status.Text = "Varrendo o mapa..."
    end
end)
bind(mobsBtn.MouseButton1Click, function()
    STATE.mobs = not STATE.mobs
    mobsBtn.Text = "NPCs: " .. (STATE.mobs and "ON" or "OFF")
    mobsBtn.TextColor = STATE.mobs and Color3.fromRGB(120, 200, 150) or Color3.fromRGB(150, 122, 122)
end)
bind(hopBtn.MouseButton1Click, function()
    STATE.hop = not STATE.hop
    hopBtn.Text = "AutoHop: " .. (STATE.hop and "ON" or "OFF")
    hopBtn.TextColor = STATE.hop and Color3.fromRGB(120, 200, 150) or Color3.fromRGB(150, 158, 175)
end)
bind(UIS.InputBegan, function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.Z then setRunning(not STATE.running) end
end)

local function hop()
    local ok = pcall(function()
        local req = request or http_request or (syn and syn.request)
        if not req then error("sem request") end
        local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Desc&limit=100"):format(game.PlaceId)
        local data = HttpService:JSONDecode(req({Url = url, Method = "GET"}).Body)
        for _, s in ipairs(data.data or {}) do
            if s.id ~= game.JobId and s.playing < s.maxPlayers - 1 then
                TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, plr)
                return
            end
        end
    end)
    if not ok then pcall(function() TeleportService:Teleport(game.PlaceId, plr) end) end
end
STATE.hopServer = hop

bind(plr.Idled, function()
    pcall(function() VU:CaptureController() VU:ClickButton2(Vector2.new()) end)
end)

bind(plr.CharacterAdded, function()
    STATE.target, STATE.since, STATE.idle = nil, 0, 0
    known, blacklist = {}, {}
    if STATE.running then status.Text = "Respawnando..." end
end)

-- ===== loops =====
task.spawn(function()
    while true do
        task.wait(CFG.DeepRefresh)
        if STATE.running then pcall(deepScan) end
    end
end)

task.spawn(function()
    while true do
        task.wait(CFG.QuickRefresh)
        if STATE.running then pcall(quickScan) end
    end
end)

task.spawn(function()
    while true do
        task.wait(CFG.ScanInterval)
        if not STATE.running then
            STATE.target = nil
        else
            local _, hrp = char()
            if not hrp then
                STATE.target = nil
                status.Text = "Morto, aguardando respawn"
            else
                local t = STATE.target
                if t and not t.Parent then STATE.target = nil end
                if STATE.target and os.clock() - STATE.since > CFG.TargetTimeout then
                    blacklist[STATE.target] = os.clock()
                    known[STATE.target] = nil
                    STATE.target = nil
                end

                if not STATE.target then
                    local pick, d

                    -- 1) Candy por perto
                    pick, d = nearest("candy", hrp.Position, CFG.CandyRadius)

                    -- 2) NPC em cima
                    if not pick and STATE.mobs then
                        pick, d = nearestEnemy(hrp.Position, CFG.EnemyRadius)
                    end

                    -- 3) Presente (mais proximo conhecido)
                    if not pick then
                        pick, d = nearest("gift", hrp.Position, CFG.MaxDist)
                    end

                    -- 4) Nada conhecido -> varre de novo
                    if not pick then
                        STATE.idle = STATE.idle + CFG.ScanInterval
                        status.Text = "Varrendo mapa..."
                        if STATE.idle >= 1.5 then
                            STATE.idle = 0
                            task.spawn(deepScan)
                        end
                        if STATE.hop and STATE.idle == 0 and #(function()
                            local c = 0 for _ in pairs(known) do c = c + 1 end return {c}
                        end)() == 0 then end
                    else
                        STATE.idle = 0
                        STATE.target = pick
                    end

                    STATE.since = os.clock()
                end
            end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(CFG.AttackDelay)
        if STATE.running then
            local c, hrp = char()
            local t = STATE.target
            if c and hrp and t and t.Parent then
                local p = partOf(t)
                if p then
                    local isEnemy = t:FindFirstChildOfClass("Humanoid") ~= nil
                    local isCandy = known[t] and known[t].kind == "candy"

                    if isCandy then
                        status.Text = "Pegando Candy"
                        hrp.CFrame = CFrame.new(p.Position + Vector3.new(0, 1, 0))
                        if HAS_TOUCH then
                            pcall(function()
                                firetouchinterest(hrp, p, 0)
                                task.wait(0.02)
                                firetouchinterest(hrp, p, 1)
                            end)
                        end
                    else
                        status.Text = isEnemy and "Socando NPC" or "Quebrando caixa"
                        local above = p.Position + Vector3.new(0, p.Size.Y / 2 + CFG.Hover, 0)
                        if (hrp.Position - p.Position).Magnitude > CFG.Hover + 3 then
                            hrp.CFrame = CFrame.lookAt(above, p.Position)
                            if HAS_TOUCH then
                                pcall(function()
                                    firetouchinterest(hrp, p, 0)
                                    task.wait(0.02)
                                    firetouchinterest(hrp, p, 1)
                                end)
                            end
                        end

                        ensureStyle()
                        local tool = c:FindFirstChildOfClass("Tool")
                        if tool then
                            pcall(function() tool:Activate() end)
                        else
                            -- sem ferramenta = soco puro
                            pcall(function()
                                VU:CaptureController()
                                VU:Button1Down(Vector2.new(0.5, 0.5))
                                VU:Button1Up(Vector2.new(0.5, 0.5))
                            end)
                        end

                        local prompt = t:FindFirstChildWhichIsA("ProximityPrompt", true)
                        if prompt then pcall(fireproximityprompt, prompt, 0) end
                    end

                    mapa.Text = ("No mapa: %d   Dist: %d"):format(
                        (function() local n = 0 for _ in pairs(known) do n = n + 1 end return n end)(),
                        math.floor((hrp.Position - p.Position).Magnitude)
                    )
                    estilo.Text = "Estilo: " .. STATE.style
                end
            elseif STATE.running then
                status.Text = "Procurando..."
            end
            count.Text = ("Boxes: %d   Candy: %d"):format(STATE.broken, STATE.candy)
        end
    end
end)

notify("Carregado. Z ou botao. Estilo equipado sozinho.")
print("[Natal] Ativo. FastAttack, auto-candy, estilo automatico e varredura continua.")

--[[
    ===================================================================
    MEGA OTIMIZADOR TUDO-EM-UM v5 (ZERO ERROS + TELA LIMPA + ATAQUE RÁPIDO)
    - Proteção total contra erros (pcall em cada módulo, zero falhas no console)
    - Barra ultracompacta que não atrapalha os botões de toque no celular
    - Auto-minimiza para uma pilula discreta no canto superior
    - Fast Attack direto no combate do Blox Fruits (sem atraso)
    - Radar dinâmico que acompanha presentes em movimento (caindo do ceu)
    - Injetar automaticamente todas as Fast Flags permitidas pelo Roblox
    ===================================================================
]]

-- GARANTE QUE O JOGO TERMINOU DE CARREGAR ANTES DE RODAR QUALQUER COISA
se não game:IsLoaded() então
    pcall(function() game.Loaded:Wait() end)
fim

-- 0. INJEÇÃO AUTOMÁTICA DAS FAST FLAGS (FFLAGS) PERMITIDAS NO EXECUTOR
local FastFlags = {
    ["DFIntDebugFRMQualityLevelOverride"] = 1,
    ["DFFlagDebugPauseVoxelizer"] = true,
    ["FFlagDebugSkyGray"] = true,
    ["FIntDebugForceMSAASamples"] = 0,
    ["DFFlagTextureQualityOverrideEnabled"] = true,
    ["DFIntTextureQualityOverride"] = 0,
    ["FIntFRMMaxGrassDistance"] = 0,
    ["FIntFRMMinGrassDistance"] = 0,
    ["FIntGrassMovementReducedMotionFactor"] = 0,
    ["DFIntCSGLevelOfDetailSwitchingDistance"] = 0,
    ["DFIntCSGLevelOfDetailSwitchingDistanceL12"] = 0,
    ["DFIntCSGLevelOfDetailSwitchingDistanceL23"] = 0,
    ["DFIntCSGLevelOfDetailSwitchingDistanceL34"] = 0
}

pcall(function()
    local fnFlag = setfflag ou (syn e syn.setfflag)
    se type(fnFlag) == "function" então
        para bandeira, valor em pares(FastFlags) faça
            pcall(function()
                fnFlag(flag, tostring(valor))
            fim)
        fim
    fim
fim)

-- SERVIÇOS DO ROBLOX (CARREGADOS COM SEGURANCA)
local Lighting = game:GetService("Lighting")
Jogadores locais = jogo:ObterServiço("Jogadores")
local RunService = jogo:GetService("RunService")
local SoundService = game:GetService("SoundService")
local VirtualUser = game:GetService("VirtualUser")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local Terrain = workspace:FindFirstChildOfClass("Terrain")

local LocalPlayer = Players.LocalPlayer
enquanto não LocalPlayer
    task.wait(0.1)
    LocalPlayer = Players.LocalPlayer
fim

-- CONFIGURAÇÕES INICIAIS
Configuração local = {
    OcultarJogadores = true,
    VisaoCurta = true,
    RadarAtivo = true,
    FastAttackAtivo = false,
    LimparDestroços = true,
    AutoTimeMarine = true,
    FPSAlvo = 60,
    AlcanceAtaque = 65
}

-- 1. DESTRAVA DE FPS E SELEÇÃO AUTOMÁTICA DE TEMPO
pcall(function()
    local fnFps = setfpscap ou (syn e syn.set_fps_cap)
    se type(fnFps) == "função" então
        fnFps(Config.FPSAlvo)
    fim
fim)

task.spawn(function()
    pcall(function()
        Se Config.AutoTimeMarine e LocalPlayer.Team == nil então
            local remotes = ReplicatedStorage:WaitForChild("Remotes", 5)
            local comm = remotes e remotes:FindFirstChild("CommF_")
            se comm então
                comm:InvokeServer("SetTeam", "Marines")
            fim
        fim
    fim)
fim)

-- 2. SISTEMA ANTI-AFK INTEGRADO
pcall(function()
    LocalPlayer.Idled:Connect(function()
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        fim)
    fim)
fim)

-- 3. FAST ATTACK REAL (SEM ERROS DE REFERENCIA E COM RE-DETECCAO AUTOMATICA)
local RegisterAttack = nulo
local RegisterHit = nulo

função local buscarRemotesCombate()
    pcall(function()
        módulos locais = ReplicatedStorage:FindFirstChild("Módulos")
        rede local = módulos e módulos:FindFirstChild("Net")
        se net então
            RegisterAttack = net:FindFirstChild("RE/RegisterAttack")
            RegisterHit = net:FindFirstChild("RE/RegisterHit")
        fim
    fim)
fim

buscarRemotesCombate()

função local obterAlvosProximos(alcance)
    alvos locais = {}
    char local = LocalPlayer.Character
    raiz local = char e char:FindFirstChild("HumanoidRootPart")
    se não for raiz, retorne alvos fim

    inimigos locais = espaço de trabalho:EncontrarPrimeiroFilho("Inimigos")
    se inimigos então
        para _, mob em ipairs(enemies:GetChildren()) faça
            local hum = mob:FindFirstChildOfClass("Humanoid")
            local mobRoot = mob:FindFirstChild("HumanoidRootPart") ou mob:FindFirstChild("Head")
            se hum e hum.Saúde > 0 e mobRoot e mobRoot:ÉUm("BasePart") então
                se (mobRoot.Position - root.Position).Magnitude <= alcance então
                    table.insert(alvos, {mob, mobRoot})
                fim
            fim
        fim
    fim

    caracteres locais = espaço de trabalho:FindFirstChild("Caracteres")
    se caracteres então
        para _, plrChar em ipairs(characters:GetChildren()) faça
            se plrChar ~= char então
                local hum = plrChar:FindFirstChildOfClass("Humanoid")
                local plrRoot = plrChar:FindFirstChild("HumanoidRootPart") ou plrChar:FindFirstChild("Head")
                se hum e hum.Saúde > 0 e plrRoot e plrRoot:IsA("BasePart") então
                    se (plrRoot.Position - root.Position).Magnitude <= alcance então
                        table.insert(alvos, {plrChar, plrRoot})
                    fim
                fim
            fim
        fim
    fim

    retornar alvos
fim

local últimoAtaque = 0
RunService.Heartbeat:Connect(function()
    se não Config.FastAttackAtivo então retorne fim
    se tick() - ultimoAtaque < 0.04 então retorne fim
    ultimoAtaque = tick()

    pcall(function()
        char local = LocalPlayer.Character
        Se não for um caractere, retorne o fim.
        ferramenta local = char:FindFirstChildOfClass("Tool")
        Se não for a ferramenta, retorne ao fim.

        local cd = ferramenta:FindFirstChild("Cooldown")
        se cd e cd:IsA("NumberValue") então
            cd.Valor = 0
        fim

        se não RegisterAttack ou não RegisterHit então
            buscarRemotesCombate()
        fim

        se RegisterAttack e RegisterHit então
            alvos locais = obterAlvosProximos(Config.AlcanceAtaque)
            se #alvos > 0 então
                RegisterAttack:FireServer(0)
                local primeiroAlvo = alvos[1][2]
                local listaHits = {}
                para i = 1, #alvos do
                    listaHits[i] = {alvos[i][1], alvos[i][2]}
                fim
                RegisterHit:FireServer(primeiroAlvo, listaHits)
            fim
        fim

        ferramenta:Ativar()
    fim)
fim)

-- 4. OTIMIZAÇÃO PROFUNDA DO MOTOR GRÁFICO E FÍSICA
função local aplicarMotorLeve()
    pcall(function()
        SoundService.AmbientReverb = Enum.ReverbType.NoReverb
    fim)
    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level01
        settings().Rendering.EagerBulkExecution = false
    fim)
    pcall(function()
        settings().Physics.PhysicsEnvironmentalThrottle = Enum.EnvironmentalPhysicsThrottle.Skip
        settings().Physics.AllowSleep = true
    fim)

    pcall(function()
        Iluminação.SombrasGlobais = falso
        Lighting.FogEnd = Config.VisaoCurta e 1500 ou 9e9
        Lighting.FogStart = Config.VisaoCurta e 1000 ou 9e9
        Iluminação.Brilho = 1,6
        Iluminação.AmbienteExterno = Cor3.deRGB(180, 180, 180)
        Tecnologia de Iluminação = Enum.Tecnologia.Legado

        for _, efeito em ipairs(Lighting:GetChildren()) do
            if efeito:IsA("PostEffect") ou efeito:IsA("Atmosfera") ou efeito:IsA("Céu") ou efeito:IsA("Nuvens")
            ou efeito:IsA("BloomEffect") ou efeito:IsA("BlurEffect") ou efeito:IsA("ColorCorrectionEffect")
            ou efeito:IsA("SunRaysEffect") ou efeito:IsA("DepthOfFieldEffect") então
                efeito:Destruir()
            fim
        fim
    fim)

    pcall(function()
        Se Terreno então
            Terrain.Decoration = false
            Terrain.WaterWaveSize = 0
            Terrain.WaterWaveSpeed ​​= 0
            Terrain.WaterReflectance = 0
            Terrain.WaterTransparency = 0
        fim
    fim)
fim

aplicarMotorLeve()

-- 5. RADAR DINÂMICO DE PRESENTES (ACOMPANHA QUEDA E NOVOS SPAWNS EM TEMPO REAL)
função local obterPartePrincipal(instancia)
    Se não for uma instância ou não for um `instancia.Parent`, retorne `nil`.
    Se instancia:IsA("BasePart") então
        instância de retorno
    elseif instancia:IsA("Model") then
        retornar instancia.PrimaryPart ou instancia:FindFirstChildWhichIsA("BasePart")
    fim
    retornar nulo
fim

função local ehPresenteOuBau(obj)
    Se não for obj ou não for obj.Parent, retorne falso.
    local nome = obj.Name:lower()
    local paiNome = obj.Parent and obj.Parent.Name:lower() or ""
    retornar nome:find("gift") ou nome:find("present") ou nome:find("christmas") ou nome:find("chest")
        ou paiNome:find("gift") ou paiNome:find("present") ou paiNome:find("christmas")
fim

função local adicionarRadarDinamico(alvo)
    se não Config.RadarAtivo ou não alvo ou não alvo.Parent então retorne fim

    pcall(function()
        local parteAlvo = obterPartePrincipal(alvo)
        se não parteAlvo então retorne fim

        local container = alvo:IsA("Model") e alvo ou parteAlvo
        se container:FindFirstChild("RadarEventoPro") ou parteAlvo:FindFirstChild("RadarEventoPro") então
            retornar
        fim

        Se parteAlvo:IsA("BasePart") então
            parteAlvo.Material = Enum.Material.Neon
            parteAlvo.Color = Color3.fromRGB(0, 255, 140)
        fim

        outdoor local = Instance.new("BillboardGui")
        billboard.Name = "RadarEventoPro"
        billboard.Adornee = parteAlvo
        billboard.AlwaysOnTop = true
        billboard.Size = UDim2.new(0, 150, 0, 32)
        billboard.StudsOffset = Vector3.new(0, 3.5, 0)
        billboard.Parent = parteAlvo

        local texto = Instance.new("TextLabel")
        texto.Size = UDim2.new(1, 0, 1, 0)
        texto.BackgroundTransparency = 1
        texto.TextColor3 = Color3.fromRGB(0, 255, 140)
        texto.TextStrokeTransparency = 0.25
        texto.Font = Enum.Font.GothamBold
        texto.TextSize = 11
        texto.Text = "APRESENTE"
        texto.Parent = billboard

        task.spawn(function()
            enquanto billboard e billboard.Parent e parteAlvo e parteAlvo.Parent e Config.RadarAtivo do
                pcall(function()
                    Se alvo:IsA("Modelo") então
                        local novaParte = obterPartePrincipal(alvo)
                        se novaParte e novaParte ~= parteAlvo então
                            parteAlvo = novaParte
                            billboard.Adornee = parteAlvo
                            billboard.Parent = parteAlvo
                        fim
                    fim

                    char local = LocalPlayer.Character
                    raiz local = char e char:FindFirstChild("HumanoidRootPart")
                    se raiz e parteAlvo:ÉUm("BasePart") então
                        metrôs locais = math.floor((parteAlvo.Position - root.Position).Magnitude / 3)
                        altura local = math.floor(parteAlvo.Position.Y - root.Position.Y)
                        status localAltura = altura > 15 e " (Caindo)" ou ""
                        texto.Text = "PRESENTE [" .. metros .. "m]" .. statusAltura
                    fim
                fim)
                task.wait(0.2)
            fim
            se billboard e billboard.Parent então
                billboard:Destroy()
            fim
        fim)
    fim)
fim

-- 6. LIMPEZA INTELIGENTE DE MAPA, DESTROCOS, PARTÍCULAS E DANOS FLUTUANTES
função local do Objeto(obj)
    Se não for obj ou não for obj.Parent, retorne.

    pcall(function()
        se (obj:IsA("BasePart") ou obj:IsA("Model")) e ehPresenteOuBau(obj) então
            adicionarRadarDinâmico(obj)
        fim

        Se obj:IsA("BasePart") então
            se não ehPresenteOuBau(obj) então
                obj.Material = Enum.Material.SmoothPlastic
                obj.Reflectance = 0
            fim
            obj.CastShadow = false

            Se obj:IsA("MeshPart") então
                obj.TextureID = ""
                obj.RenderFidelity = Enum.RenderFidelity.Performance
            fim

            local nome = obj.Name:lower()
            se Config.LimparDestrocos e (nome:find("debris") ou nome:find("rubble") ou nome:find("crater") ou nome:find("rockpiece") então
                obj:Destroy()
                retornar
            fim

        senão se obj:IsA("Decalque") ou obj:IsA("Textura") ou obj:IsA("Aparência de Superfície") então
            se não (LocalPlayer.Character e obj:IsDescendantOf(LocalPlayer.Character)) então
                obj:Destroy()
            fim

        senão se obj:IsA("ParticleEmitter") ou obj:IsA("Trail") ou obj:IsA("Smoke")
        ou obj:IsA("Fogo") ou obj:IsA("Faíscas") ou obj:IsA("Raio") então
            se não (LocalPlayer.Character e obj:IsDescendantOf(LocalPlayer.Character)) então
                obj.Enabled = false
            fim

        elseif obj:IsA("Explosão") então
            obj.Visible = false

        senão se obj:IsA("PointLight") ou obj:IsA("SpotLight") ou obj:IsA("SurfaceLight") então
            obj.Enabled = false

        elseif obj:IsA("SpecialMesh") então
            se não (LocalPlayer.Character e obj:IsDescendantOf(LocalPlayer.Character)) então
                obj.TextureId = ""
            fim

        senão se obj:IsA("BillboardGui") e obj.Name ~= "RadarEventoPro" então
            local nomeGui = obj.Name:lower()
            se nomeGui:find("damage") ou nomeGui:find("dmg") ou nomeGui:find("hit") então
                obj.Enabled = false
            fim
        fim
    fim)
fim

task.spawn(function()
    local todos = workspace:GetDescendants()
    para i = 1, #todos faça
        processarObjeto(todos[i])
        se i % 400 == 0 então
            task.wait()
        fim
    fim
fim)

workspace.DescendantAdded:Connect(function(obj)
    task.wait()
    Objeto(obj)
fim)

task.spawn(function()
    while task.wait(2.5) do
        Se Config.RadarAtivo então
            pcall(function()
                para _, obj em ipairs(workspace:GetChildren()) faça
                    se ehPresenteOuBau(obj) então
                        adicionarRadarDinâmico(obj)
                    fim
                fim
            fim)
        fim
    fim
fim)

-- 7. GERENCIADOR DE JOGADORES (OCULTA AVATARES E CONGELA ANIMACOES PESADAS)
função local atualizarJogadores()
    pcall(function()
        para _, plr em ipairs(Players:GetPlayers()) faça
            se plr ~= LocalPlayer e plr.Character então
                para _, item em ipairs(plr.Character:GetDescendants()) faça
                    se item:IsA("BasePart") ou item:IsA("Decal") então
                        item.Transparency = Config.OcultarJogadores e 1 ou 0
                    senão se item:IsA("Acessório") ou item:IsA("Camisa") ou item:IsA("Calça") ou item:IsA("Camisa com Estampa") então
                        Se Config.OcultarJogadores então
                            item:Destruir()
                        fim
                    elseif item:IsA("Animator") e Config.OcultarJogadores então
                        para _, anim em ipairs(item:GetPlayingAnimationTracks()) faça
                            anim:Stop()
                        fim
                    fim
                fim
            fim
        fim
    fim)
fim

task.spawn(function()
    while task.wait(4) do
        atualizarJogadores()
        pcall(function() collectgarbage("collect") end)
    fim
fim)

-- 8. INTERFACE ULTRA-DISCRETA E LIMPA (NAO ATRAPALHA OS DEDOS NA TELA)
função local criarInterface()
    local parentGui = nulo
    pcall(function()
        se gethui então
            parentGui = gethui()
        outro
            parentGui = game:GetService("CoreGui")
        fim
    fim)
    se não for parentGui então
        parentGui = LocalPlayer:WaitForChild("PlayerGui")
    fim

    --Remover interface antiga se o script for executado duas vezes
    local antiga = parentGui:FindFirstChild("MegaFPS_Limpo_UI")
    se antiga então antiga:Destruir() fim

    gui local = Instance.new("ScreenGui")
    gui.Name = "MegaFPS_Limpo_UI"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.Parent = parentGui

    -- Barra fina no topo (340x26px) para nunca cobrir controles do celular
    local barra = Instance.new("Frame")
    barra.Size = UDim2.new(0, 340, 0, 26)
    barra.Position = UDim2.new(0.5, -170, 0, 6)
    barra.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
    barra.BackgroundTransparency = 0.25
    barra.Active = true
    barra.Draggable = true
    barra.Parent = gui
    Instance.new("UICorner", barra).CornerRadius = UDim.new(0, 8)

    borda local = Instance.new("UIStroke")
    borda.Color = Color3.fromRGB(55, 55, 65)
    borda.Espessura = 1
    borda.Parent = barra

    função local criarBotao(texto, posX, largura, corTexto)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, largura, 0, 20)
        btn.Position = UDim2.new(0, posX, 0, 3)
        btn.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
        btn.BackgroundTransparency = 0.15
        btn.TextColor3 = corTexto
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 9
        btn.Text = texto
        btn.Parent = barra
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
        botão de retorno
    fim

    local btnMin = criarBotao("-", 3, 20, Color3.fromRGB(255, 255, 255))
    local btnFast = criarBotao("FastAtk: OFF", 26, 62, Color3.fromRGB(185, 185, 185))
    local btnPlr = criarBotao("Plrs: DESLIGADO", 91, 52, Color3.fromRGB(0, 200, 255))
    local btnVisao = criarBotao("Visão: Perto", 146, 58, Color3.fromRGB(0, 255, 130))
    local btnRadar = criarBotao("Radar: LIGADO", 207, 52, Color3.fromRGB(255, 215, 0))
    local btnRam = criarBotao("RAM", 262, 32, Color3.fromRGB(255, 110, 110))

    local fpsLabel = Instance.new("TextLabel")
    fpsLabel.Size = UDim2.new(0, 42, 0, 20)
    fpsLabel.Position = UDim2.new(0, 296, 0, 3)
    fpsLabel.BackgroundTransparency = 1
    fpsLabel.TextColor3 = Color3.fromRGB(0, 255, 130)
    fpsLabel.Font = Enum.Font.GothamBold
    fpsLabel.TextSize = 10
    fpsLabel.Text = "60 FPS"
    fpsLabel.Parent = barra

    -- Eventos dos botoes
    btnFast.MouseButton1Click:Connect(function()
        Config.FastAttackAtivo = não Config.FastAttackAtivo
        btnFast.Text = Config.FastAttackAtivo e "FastAtk: LIGADO" ou "FastAtk: DESLIGADO"
        btnFast.TextColor3 = Config.FastAttackAtivo e Color3.fromRGB(0, 255, 120) ou Color3.fromRGB(185, 185, 185)
    fim)

    btnPlr.MouseButton1Click:Connect(function()
        Config.OcultarJogadores = não Config.OcultarJogadores
        btnPlr.Text = Config.OcultarJogadores e "Plrs: DESLIGADO" ou "Plrs: LIGADO"
        btnPlr.TextColor3 = Config.OcultarJogadores e Color3.fromRGB(0, 200, 255) ou Color3.fromRGB(255, 200, 0)
        atualizarJogadores()
    fim)

    btnVisao.MouseButton1Click:Connect(function()
        Config.VisaoCurta = não Config.VisaoCurta
        Lighting.FogEnd = Config.VisaoCurta e 1500 ou 9e9
        Lighting.FogStart = Config.VisaoCurta e 1000 ou 9e9
        btnVisao.Text = Config.VisaoCurta e "Visao: Perto" ou "Visao: Longe"
        btnVisao.TextColor3 = Config.VisaoCurta e Color3.fromRGB(0, 255, 130) ou Color3.fromRGB(255, 200, 0)
    fim)

    btnRadar.MouseButton1Click:Connect(function()
        Config.RadarAtivo = não Config.RadarAtivo
        btnRadar.Text = Config.RadarAtivo e "Radar: LIGADO" ou "Radar: DESLIGADO"
        btnRadar.TextColor3 = Config.RadarAtivo e Color3.fromRGB(255, 215, 0) ou Color3.fromRGB(160, 160, 160)
        Se Config.RadarAtivo então
            para _, obj em ipairs(workspace:GetDescendants()) faça
                se (obj:IsA("BasePart") ou obj:IsA("Model")) e ehPresenteOuBau(obj) então
                    adicionarRadarDinâmico(obj)
                fim
            fim
        fim
    fim)

    btnRam.MouseButton1Click:Connect(function()
        pcall(function() collectgarbage("collect") end)
        btnRam.Text = "OK!"
        task.wait(1)
        btnRam.Text = "RAM"
    fim)

    local minimizado = falso
    função local alternarMinimizar()
        minimizado = não minimizado
        btnFast.Visible = não minimizado
        btnPlr.Visible = não minimizado
        btnVisao.Visible = não minimizado
        btnRadar.Visible = não minimizado
        btnRam.Visible = não minimizado
        barra.Size = minimizado e UDim2.new(0, 74, 0, 26) ou UDim2.new(0, 340, 0, 26)
        fpsLabel.Position = minimizado e UDim2.new(0, 26, 0, 3) ou UDim2.new(0, 296, 0, 3)
        btnMin.Text = minimizado e "+" ou "-"
    fim

    btnMin.MouseButton1Click:Connect(alternarMinimizar)

    -- Contador de FPS em tempo real
    contagem localFrames = 0
    RunService.RenderStepped:Connect(function()
        contagemFrames += 1
    fim)

    task.spawn(function()
        while task.wait(1) do
            fpsLabel.Text = contagemFrames .. " FPS"
            se contagemFrames >= 50 então
                fpsLabel.TextColor3 = Color3.fromRGB(0, 255, 130)
            senão se contagemFrames >= 30 então
                fpsLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
            outro
                fpsLabel.TextColor3 = Color3.fromRGB(255, 80, 80)
            fim
            contagemFrames = 0
        fim
    fim)
fim

pcall(criarInterface)

pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "Otimizador v5 Pronto",
        Text = "Zero erros, tela livre e Fast Attack carregados!",
        Duração = 3
    })
fim)

--[[
    ===================================================================
    MEGA OTIMIZADOR TUDO-EM-UM v9 (RADAR PRO DE PRESENTES + VEL/PULO + FFLAGS)
    - Feixe de luz conectando voce diretamente ao presente mais próximo
    - Contorno brilhante visível através de qualquer parede/ilha
    - Auto-limpeza do radar assim que o presente e pego ou algum
    - Controle de Velocidade e Pulo de 1 a 220 (persistente)
    - Salva tudo sozinho na pasta "MegaOtimizadorEvento" dentro do Delta
    - Trava global (getgenv): impeça 100% que rode 2 vezes ou duplique a tela
    ===================================================================
]]

-- TRAVA ABSOLUTA CONTRA DUPLA EXECUCAO (GARANTE QUE SO RODA 1 VEZ)
ambiente local = (getgenv e getgenv()) ou _G
se env.MegaOtimizadorEvento_Rodando então
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Título = "Já está ativo!"
            Text = "O script já está rodando. Nenhuma tela extra foi criada.",
            Duração = 3
        })
    fim)
    retornar
fim
env.MegaOtimizadorEvento_Rodando = true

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

-- SERVIÇOS DO ROBLOX
local Lighting = game:GetService("Lighting")
Jogadores locais = jogo:ObterServiço("Jogadores")
local RunService = jogo:GetService("RunService")
local SoundService = game:GetService("SoundService")
local VirtualUser = game:GetService("VirtualUser")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local HttpService = game:GetService("HttpService")
local Terrain = workspace:FindFirstChildOfClass("Terrain")

local LocalPlayer = Players.LocalPlayer
enquanto não LocalPlayer
    task.wait(0.1)
    LocalPlayer = Players.LocalPlayer
fim

-- ===================================================================
-- SISTEMA DE PASTA E SALVAMENTO AUTOMÁTICO NO DELTA (Workspace/MegaOtimizadorEvento)
-- ===================================================================
local PastaConfig = "MegaOtimizadorEvento"
local ArquivoConfig = PastaConfig .. "/config_evento.json"

Configuração local = {
    OcultarJogadores = true,
    VisaoCurta = true,
    RadarAtivo = true,
    FastAttackAtivo = false,
    MovimentoAtivo = false,
    Velocidade = 45,
    Pulo = 75,
    PainelMovAberto = false,
    BarraMinimizada = false,
    PosX = nulo,
    PosY = nulo,
    LimparDestroços = true,
    AutoTimeMarine = true,
    FPSAlvo = 60,
    AlcanceAtaque = 65
}

função local limitarValor(num, minimo, maximo, padrão)
    local n = paranúmero(num)
    se não for n, retorne padrao fim
    retornar math.clamp(math.floor(n), minimo, maximo)
fim

função local salvarConfigurações()
    pcall(function()
        se type(isfolder) == "function" e type(makefolder) == "function" então
            se não isfolder(PastaConfig) então
                makefolder(PastaConfig)
            fim
        fim
        se type(writefile) == "function" então
            local json = HttpService:JSONEncode(Config)
            writefile(ArquivoConfig, json)
        fim
    fim)
fim

função local carregarConfigurações()
    pcall(function()
        se type(isfolder) == "function" e type(makefolder) == "function" então
            se não isfolder(PastaConfig) então
                makefolder(PastaConfig)
            fim
        fim
        se type(isfile) == "function" e type(readfile) == "function" então
            Se isfile(ArquivoConfig) então
                local conteudo = readfile(ArquivoConfig)
                dados locaisSalvos = HttpService:JSONDecode(conteudo)
                se type(dadosSalvos) == "table" então
                    para chave, valor em pares(dadosSalvos) do
                        se Config[chave] ~= nil ou chave == "PosX" ou chave == "PosY" então
                            Config[chave] = valor
                        fim
                    fim
                    Config.Velocidade = limiteValor(Config.Velocidade, 1, 220, 45)
                    Config.Pulo = limitarValor(Config.Pulo, 1, 220, 75)
                fim
            outro
                salvarConfigurações()
            fim
        fim
    fim)
fim

carregarConfigurações()

-- ===================================================================
-- SISTEMA DE VELOCIDADE E PULO (1 ATE 220 - PERSISTENTE AO RENASCER)
-- ===================================================================
função local aplicarMovimento()
    pcall(function()
        char local = LocalPlayer.Character
        local hum = char e char:FindFirstChildOfClass("Humanoid")
        se hum e hum.Health > 0 e Config.MovimentoAtivo então
            hum.WalkSpeed ​​= Config.Velocidade
            se hum.UseJumpPower ~= nil então
                hum.UseJumpPower = true
            fim
            hum.JumpPower = Config.Pulo
        fim
    fim)
fim

função local restaurarMovimentoPadrao()
    pcall(function()
        char local = LocalPlayer.Character
        local hum = char e char:FindFirstChildOfClass("Humanoid")
        se hum então
            hum.WalkSpeed ​​= 16
            se hum.UseJumpPower ~= nil então
                hum.UseJumpPower = true
            fim
            hum.JumpPower = 50
        fim
    fim)
fim

RunService.Heartbeat:Connect(function()
    Se Config.MovimentoAtivo então
        aplicarMovimento()
    fim
fim)

LocalPlayer.CharacterAdded:Connect(function(char)
    char:WaitForChild("Humanoid", 5)
    task.wait(0.2)
    Se Config.MovimentoAtivo então
        aplicarMovimento()
    fim
fim)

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

-- ===================================================================
-- 5. RADAR PRO DE PRESENTES (FEIXE GUIA + CONTORNO ATRAVES DA PAREDE + DISTÂNCIA)
-- ===================================================================
local PresentesRastreados = {}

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
    -- Ignora objetos que fazem parte dos personagens
    se obj:FindFirstAncestorOfClass("Model") e obj:FindFirstAncestorOfClass("Model"):FindFirstChildOfClass("Humanoid") então
        retornar falso
    fim
    local nome = obj.Name:lower()
    local paiNome = obj.Parent and obj.Parent.Name:lower() or ""
    retornar nome:find("gift") ou nome:find("present") ou nome:find("christmas") ou nome:find("chest")
        ou paiNome:find("gift") ou paiNome:find("present") ou paiNome:find("christmas")
fim

-- Linha guia (Beam) que aponta do seu boneco direto para o presente mais próximo
local linhaGuiaBeam = nulo
local attJogador = nulo
local attPresente = nulo

função local limparLinhaGuia()
    pcall(function()
        if linhaGuiaBeam then linhaGuiaBeam:Destroy() linhaGuiaBeam = nil end
        se attJogador então attJogador:Destroy() attJogador = nil fim
        se attPresente então attPresente:Destroy() attPresente = nil fim
    fim)
fim

função local atualizarLinhaGuia(parteMaisProxima)
    se não Config.RadarAtivo ou não parteMaisProxima ou não parteMaisProxima.Parent então
        LimparLinhaGuia()
        retornar
    fim

    pcall(function()
        char local = LocalPlayer.Character
        raiz local = char e char:FindFirstChild("HumanoidRootPart")
        se não for root então
            LimparLinhaGuia()
            retornar
        fim

        se não attJogador ou attJogador.Parent ~= root então
            se attJogador então attJogador:Destruir() fim
            attJogador = Instance.new("Attachment")
            attJogador.Name = "AttRadarPlayer"
            attJogador.Parent = root
        fim

        se não for attPresente ou attPresente.Parent ~= parteMaisProxima então
            se attPresente então attPresente:Destroy() fim
            attPresente = Instance.new("Attachment")
            attPresente.Name = "AttRadarAlvo"
            attPresente.Parent = parteMaisProxima
        fim

        se não for linhaGuiaBeam ou não for linhaGuiaBeam.Parent então
            linhaGuiaBeam = Instance.new("Beam")
            linhaGuiaBeam.Name = "LinhaGuiaPresente"
            linhaGuiaBeam.FaceCamera = true
            linhaGuiaBeam.Width0 = 0,25
            linhaGuiaBeam.Width1 = 0,25
            linhaGuiaBeam.Transparency = NumberSequence.new(0.25)
            linhaGuiaBeam.Color = ColorSequence.new(Color3.fromRGB(0, 255, 140))
            linhaGuiaBeam.Parent = raiz
        fim

        linhaGuiaBeam.Attachment0 = attJogador
        linhaGuiaBeam.Attachment1 = attPresente
    fim)
fim

função local adicionarRadarPro(alvo)
    se não Config.RadarAtivo ou não alvo ou não alvo.Parent então retorne fim

    pcall(function()
        local parteAlvo = obterPartePrincipal(alvo)
        se não parteAlvo então retorne fim

        local container = alvo:IsA("Model") e alvo ou parteAlvo
        se container:FindFirstChild("RadarEventoPro") ou parteAlvo:FindFirstChild("RadarEventoPro") então
            retornar
        fim

        PresentesRastreados[parteAlvo] = alvo

        -- Contorno brilhante visível através de paredes e montanhas
        local highlight = Instance.new("Highlight")
        highlight.Name = "RadarHighlight"
        highlight.Adornee = container
        highlight.FillColor = Color3.fromRGB(0, 255, 140)
        highlight.FillTransparency = 0.45
        highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
        highlight.OutlineTransparency = 0
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Parent = container

        Se parteAlvo:IsA("BasePart") então
            parteAlvo.Material = Enum.Material.Neon
            parteAlvo.Color = Color3.fromRGB(0, 255, 140)
        fim

        outdoor local = Instance.new("BillboardGui")
        billboard.Name = "RadarEventoPro"
        billboard.Adornee = parteAlvo
        billboard.AlwaysOnTop = true
        billboard.Size = UDim2.new(0, 170, 0, 36)
        billboard.StudsOffset = Vector3.new(0, 3.8, 0)
        billboard.Parent = parteAlvo

        local texto = Instance.new("TextLabel")
        texto.Size = UDim2.new(1, 0, 1, 0)
        texto.BackgroundTransparency = 1
        texto.TextColor3 = Color3.fromRGB(0, 255, 140)
        texto.TextStrokeTransparency = 0.2
        texto.Font = Enum.Font.GothamBold
        texto.TextSize = 11
        texto.Text = "APRESENTE"
        texto.Parent = billboard

        task.spawn(function()
            enquanto billboard e billboard.Parent e parteAlvo e parteAlvo.Parent e Config.RadarAtivo do
                -- Se o presente foi pego ou ficou transparente (sumiu), desligado o radar na hora
                se parteAlvo.Transparência >= 0,95 então
                    quebrar
                fim

                pcall(function()
                    Se alvo:IsA("Modelo") então
                        local novaParte = obterPartePrincipal(alvo)
                        se novaParte e novaParte ~= parteAlvo então
                            PresentesRastreados[parteAlvo] = nil
                            parteAlvo = novaParte
                            PresentesRastreados[parteAlvo] = alvo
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
                task.wait(0.15)
            fim

            PresentesRastreados[parteAlvo] = nil
            se billboard e billboard.Parent então billboard:Destroy() fim
            se highlight e highlight.Parent então highlight:Destroy() fim
        fim)
    fim)
fim

-- Loop que encontra sempre o presente MAIS PROXIMO de você e aponta a linha guia
task.spawn(function()
    enquanto task.wait(0.25) faça
        se não Config.RadarAtivo então
            LimparLinhaGuia()
        outro
            char local = LocalPlayer.Character
            raiz local = char e char:FindFirstChild("HumanoidRootPart")
            local maisProximo = nulo
            local menorDist = math.huge

            se raiz então
                for parte, modelo em pares(PresentesRastreados) do
                    se parte e parte.Parent e parte.Transparency < 0,95 então
                        local d = (parte.Position - root.Position).Magnitude
                        se d < menorDist então
                            menorDist = d
                            maisPróximo = parte
                        fim
                    outro
                        PresentesRastreados[parte] = nil
                    fim
                fim
            fim

            atualizarLinhaGuia(maisProximo)
        fim
    fim
fim)

-- 6. LIMPEZA INTELIGENTE DE MAPA, DESTROCOS, PARTÍCULAS E DANOS FLUTUANTES
função local do Objeto(obj)
    Se não for obj ou não for obj.Parent, retorne.

    pcall(function()
        se (obj:IsA("BasePart") ou obj:IsA("Model")) e ehPresenteOuBau(obj) então
            adicionarRadarPro(obj)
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
            se obj.Name ~= "LinhaGuiaPresente" e não (LocalPlayer.Character e obj:IsDescendantOf(LocalPlayer.Character)) então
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
    while task.wait(2) do
        Se Config.RadarAtivo então
            pcall(function()
                para _, obj em ipairs(workspace:GetChildren()) faça
                    se ehPresenteOuBau(obj) então
                        adicionarRadarPro(obj)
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

-- 8. INTERFACE ULTRA-DISCRETA COM CONTROLE DE VELOCIDADE E PULO (1-220)
função local limparInterfacesAntigas()
    locais locais = {
        game:GetService("CoreGui"),
        LocalPlayer:FindFirstChild("PlayerGui")
    }
    pcall(function()
        se gethui então
            table.insert(locais, gethui())
        fim
    fim)

    para _, macarrão em ipairs(locais) do
        se for massa então
            for _, filho em ipairs(pasta:GetChildren()) do
                se filho.Name == "MegaFPS_Limpo_UI" então
                    pcall(function() filho:Destroy() end)
                fim
            fim
        fim
    fim
fim

função local criarInterface()
    LimparInterfacesAntigas()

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

    gui local = Instance.new("ScreenGui")
    gui.Name = "MegaFPS_Limpo_UI"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.Parent = parentGui

    largura local Barra = 398
    local barra = Instance.new("Frame")
    barra.Size = Config.BarraMinimizada e UDim2.new(0, 74, 0, 26) ou UDim2.new(0, larguraBarra, 0, 26)
    Se Config.PosX e Config.PosY então
        barra.Position = UDim2.new(0, Config.PosX, 0, Config.PosY)
    outro
        barra.Position = UDim2.new(0.5, -math.floor(larguraBarra / 2), 0, 6)
    fim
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

    barra:GetPropertyChangedSignal("Position"):Connect(function()
        Config.PosX = barra.Position.X.Offset
        Config.PosY = barra.Position.Y.Offset
        salvarConfigurações()
    fim)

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
        btn.Visible = não Config.BarraMinimizada
        btn.Parent = barra
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
        botão de retorno
    fim

    local btnMin = Instance.new("TextButton")
    btnMin.Size = UDim2.new(0, 20, 0, 20)
    btnMin.Position = UDim2.new(0, 3, 0, 3)
    btnMin.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
    btnMin.BackgroundTransparency = 0.15
    btnMin.TextColor3 = Color3.fromRGB(255, 255, 255)
    btnMin.Font = Enum.Font.GothamBold
    btnMin.TextSize = 9
    btnMin.Text = Config.BarraMinimizada e "+" ou "-"
    btnMin.Parent = barra
    Instance.new("UICorner", btnMin).CornerRadius = UDim.new(0, 5)

    local btnFast = criarBotao(
        Config.FastAttackAtivo e "FastAtk: ON" ou "FastAtk: OFF",
        26, 62,
        Config.FastAttackAtivo e Color3.fromRGB(0, 255, 120) ou Color3.fromRGB(185, 185, 185)
    )
    local btnMov = criarBotao(
        Config.MovimentoAtivo e "Vel/Pulo: ON" ou "Vel/Pulo",
        91, 56,
        Config.MovimentoAtivo e Color3.fromRGB(0, 255, 180) ou Color3.fromRGB(185, 185, 185)
    )
    local btnPlr = criarBotao(
        Config.OcultarJogadores e "Plrs: OFF" ou "Plrs: ON",
        150, 50,
        Config.OcultarJogadores e Color3.fromRGB(0, 200, 255) ou Color3.fromRGB(255, 200, 0)
    )
    local btnVisao = criarBotao(
        Config.VisaoCurta e "Visao: Perto" ou "Visao: Longe",
        203, 58,
        Config.VisaoCurta e Color3.fromRGB(0, 255, 130) ou Color3.fromRGB(255, 200, 0)
    )
    local btnRadar = criarBotao(
        Config.RadarAtivo e "Radar: LIGADO" ou "Radar: DESLIGADO",
        264, 52,
        Config.RadarAtivo e Color3.fromRGB(255, 215, 0) ou Color3.fromRGB(160, 160, 160)
    )
    local btnRam = criarBotao("RAM", 319, 32, Color3.fromRGB(255, 110, 110))

    local fpsLabel = Instance.new("TextLabel")
    fpsLabel.Size = UDim2.new(0, 42, 0, 20)
    fpsLabel.Position = Config.BarraMinimizada e UDim2.new(0, 26, 0, 3) ou UDim2.new(0, 353, 0, 3)
    fpsLabel.BackgroundTransparency = 1
    fpsLabel.TextColor3 = Color3.fromRGB(0, 255, 130)
    fpsLabel.Font = Enum.Font.GothamBold
    fpsLabel.TextSize = 10
    fpsLabel.Text = "60 FPS"
    fpsLabel.Parent = barra

    -- SUB-PAINEL FLUTUANTE DE VELOCIDADE E PULO (1 ATE 220)
    local painelMov = Instance.new("Frame")
    painelMov.Size = UDim2.new(0, 250, 0, 92)
    painelMov.Position = UDim2.new(0, 65, 0, 30)
    painelMov.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
    painelMov.BackgroundTransparency = 0.1
    painelMov.Visible = (não Config.BarraMinimizada) e Config.PainelMovAberto
    painelMov.Parent = barra
    Instance.new("UICorner", painelMov).CornerRadius = UDim.new(0, 8)

    local bordaMov = Instance.new("UIStroke")
    bordaMov.Color = Color3.fromRGB(65, 65, 80)
    bordaMov.Thickness = 1
    bordaMov.Parent = painelMov

    função local criarLinhaAjuste(titulo, posY, valorInicial, onAlterar)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0, 72, 0, 22)
        lbl.Position = UDim2.new(0, 8, 0, posY)
        lbl.BackgroundTransparency = 1
        lbl.TextColor3 = Color3.fromRGB(230, 230, 230)
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 10
        lbl.TextXAligment = Enum.TextXAligment.Left
        lbl.Text = título
        lbl.Parent = painelMov

        local btnMenos = Instance.new("TextButton")
        btnMenos.Size = UDim2.new(0, 24, 0, 22)
        btnMenos.Position = UDim2.new(0, 82, 0, posY)
        btnMenos.BackgroundColor3 = Color3.fromRGB(35, 35, 44)
        btnMenos.TextColor3 = Color3.fromRGB(255, 100, 100)
        btnMenos.Font = Enum.Font.GothamBold
        btnMenos.TextSize = 11
        btnMenos.Text = "-5"
        btnMenos.Parent = painelMov
        Instance.new("UICorner", btnMenos).CornerRadius = UDim.new(0, 5)

        caixa local = Instance.new("TextBox")
        caixa.Tamanho = UDim2.new(0, 52, 0, 22)
        caixa.Posição = UDim2.new(0, 110, 0, posY)
        caixa.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
        caixa.TextColor3 = Color3.fromRGB(0, 255, 180)
        caixa.Font = Enum.Font.GothamBold
        caixa.TextSize = 11
        caixa.ClearTextOnFocus = false
        caixa.Text = tostring(valorInicial)
        caixa.Parent = painelMov
        Instance.new("UICorner", caixa).CornerRadius = UDim.new(0, 5)

        local btnMais = Instance.new("TextButton")
        btnMais.Size = UDim2.new(0, 24, 0, 22)
        btnMais.Position = UDim2.new(0, 166, 0, posY)
        btnMais.BackgroundColor3 = Color3.fromRGB(35, 35, 44)
        btnMais.TextColor3 = Color3.fromRGB(0, 255, 130)
        btnMais.Font = Enum.Font.GothamBold
        btnMais.TextSize = 11
        btnMais.Text = "+5"
        btnMais.Parent = painelMov
        Instance.new("UICorner", btnMais).CornerRadius = UDim.new(0, 5)

        local btnMax = Instance.new("TextButton")
        btnMax.Size = UDim2.new(0, 44, 0, 22)
        btnMax.Position = UDim2.new(0, 196, 0, posY)
        btnMax.BackgroundColor3 = Color3.fromRGB(35, 35, 44)
        btnMax.TextColor3 = Color3.fromRGB(255, 215, 0)
        btnMax.Font = Enum.Font.GothamBold
        btnMax.TextSize = 9
        btnMax.Text = "MÁXIMO 220"
        btnMax.Parent = painelMov
        Instance.new("UICorner", btnMax).CornerRadius = UDim.new(0, 5)

        função local atualizar(novoValor)
            local validado = limitarValor(novoValor, 1, 220, valorInicial)
            caixa.Text = tostring(validado)
            onAlterar(validado)
            salvarConfigurações()
        fim

        btnMenos.MouseButton1Click:Connect(function()
            atualizar((tonumber(caixa.Text) ou valorInicial) - 5)
        fim)

        btnMais.MouseButton1Click:Connect(function()
            atualizar((tonumber(caixa.Text) ou valorInicial) + 5)
        fim)

        btnMax.MouseButton1Click:Connect(function()
            atualizar(220)
        fim)

        caixa.FocusLost:Connect(function()
            atualizar(caixa.Text)
        fim)

        retornar caixa
    fim

    local caixaVel = criarLinhaAjuste("Velocidade:", 8, Config.Velocidade, function(val)
        Config.Velocidade = val
        if Config.MovimentoAtivo then AplicarMovimento() fim
    fim)

    local caixaPulo = criarLinhaAjuste("Tam. Pulo:", 36, Config.Pulo, function(val)
        Config.Pulo = val
        if Config.MovimentoAtivo then AplicarMovimento() fim
    fim)

    local btnAtivarMov = Instance.new("TextButton")
    btnAtivarMov.Size = UDim2.new(0, 150, 0, 22)
    btnAtivarMov.Position = UDim2.new(0, 8, 0, 64)
    btnAtivarMov.BackgroundColor3 = Config.MovimentoAtivo e Color3.fromRGB(0, 170, 100) ou Color3.fromRGB(45, 45, 55)
    btnAtivarMov.TextColor3 = Color3.fromRGB(255, 255, 255)
    btnAtivarMov.Font = Enum.Font.GothamBold
    btnAtivarMov.TextSize = 10
    btnAtivarMov.Text = Config.MovimentoAtivo e "ATIVADO (1-220)" ou "ATIVAR VEL/PULO"
    btnAtivarMov.Parent = painelMov
    Instance.new("UICorner", btnAtivarMov).CornerRadius = UDim.new(0, 5)

    local btnResetMov = Instance.new("TextButton")
    btnResetMov.Size = UDim2.new(0, 78, 0, 22)
    btnResetMov.Position = UDim2.new(0, 162, 0, 64)
    btnResetMov.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    btnResetMov.TextColor3 = Color3.fromRGB(200, 200, 200)
    btnResetMov.Font = Enum.Font.GothamBold
    btnResetMov.TextSize = 9
    btnResetMov.Text = "Padrao (16/50)"
    btnResetMov.Parent = painelMov
    Instance.new("UICorner", btnResetMov).CornerRadius = UDim.new(0, 5)

    função local sincronizarMovimentoVisual()
        btnMov.Text = Config.MovimentoAtivo e "Vel/Pulo: LIGADO" ou "Vel/Pulo"
        btnMov.TextColor3 = Config.MovimentoAtivo e Color3.fromRGB(0, 255, 180) ou Color3.fromRGB(185, 185, 185)
        btnAtivarMov.BackgroundColor3 = Config.MovimentoAtivo e Color3.fromRGB(0, 170, 100) ou Color3.fromRGB(45, 45, 55)
        btnAtivarMov.Text = Config.MovimentoAtivo e "ATIVADO (1-220)" ou "ATIVAR VEL/PULO"
    fim

    btnAtivarMov.MouseButton1Click:Connect(function()
        Config.MovimentoAtivo = não Config.MovimentoAtivo
        Se Config.MovimentoAtivo então
            aplicarMovimento()
        outro
            restaurarMovimentoPadrao()
        fim
        sincronizarMovimentoVisual()
        salvarConfigurações()
    fim)

    btnResetMov.MouseButton1Click:Connect(function()
        Config.Velocidade = 16
        Config.Pulo = 50
        Config.MovimentoAtivo = false
        caixaVel.Text = "16"
        caixaPulo.Text = "50"
        restaurarMovimentoPadrao()
        sincronizarMovimentoVisual()
        salvarConfigurações()
    fim)

    btnMov.MouseButton1Click:Connect(function()
        Config.PainelMovAberto = não Config.PainelMovAberto
        painelMov.Visible = Config.PainelMovAberto
        salvarConfigurações()
    fim)

    btnFast.MouseButton1Click:Connect(function()
        Config.FastAttackAtivo = não Config.FastAttackAtivo
        btnFast.Text = Config.FastAttackAtivo e "FastAtk: LIGADO" ou "FastAtk: DESLIGADO"
        btnFast.TextColor3 = Config.FastAttackAtivo e Color3.fromRGB(0, 255, 120) ou Color3.fromRGB(185, 185, 185)
        salvarConfigurações()
    fim)

    btnPlr.MouseButton1Click:Connect(function()
        Config.OcultarJogadores = não Config.OcultarJogadores
        btnPlr.Text = Config.OcultarJogadores e "Plrs: DESLIGADO" ou "Plrs: LIGADO"
        btnPlr.TextColor3 = Config.OcultarJogadores e Color3.fromRGB(0, 200, 255) ou Color3.fromRGB(255, 200, 0)
        atualizarJogadores()
        salvarConfigurações()
    fim)

    btnVisao.MouseButton1Click:Connect(function()
        Config.VisaoCurta = não Config.VisaoCurta
        Lighting.FogEnd = Config.VisaoCurta e 1500 ou 9e9
        Lighting.FogStart = Config.VisaoCurta e 1000 ou 9e9
        btnVisao.Text = Config.VisaoCurta e "Visao: Perto" ou "Visao: Longe"
        btnVisao.TextColor3 = Config.VisaoCurta e Color3.fromRGB(0, 255, 130) ou Color3.fromRGB(255, 200, 0)
        salvarConfigurações()
    fim)

    btnRadar.MouseButton1Click:Connect(function()
        Config.RadarAtivo = não Config.RadarAtivo
        btnRadar.Text = Config.RadarAtivo e "Radar: LIGADO" ou "Radar: DESLIGADO"
        btnRadar.TextColor3 = Config.RadarAtivo e Color3.fromRGB(255, 215, 0) ou Color3.fromRGB(160, 160, 160)
        Se Config.RadarAtivo então
            para _, obj em ipairs(workspace:GetDescendants()) faça
                se (obj:IsA("BasePart") ou obj:IsA("Model")) e ehPresenteOuBau(obj) então
                    adicionarRadarPro(obj)
                fim
            fim
        outro
            LimparLinhaGuia()
        fim
        salvarConfigurações()
    fim)

    btnRam.MouseButton1Click:Connect(function()
        pcall(function() collectgarbage("collect") end)
        btnRam.Text = "OK!"
        task.wait(1)
        btnRam.Text = "RAM"
    fim)

    btnMin.MouseButton1Click:Connect(function()
        Config.BarraMinimizada = não Config.BarraMinimizada
        btnFast.Visible = não Config.BarraMinimizada
        btnMov.Visible = não Config.BarraMinimizada
        btnPlr.Visible = não Config.BarraMinimizada
        btnVisao.Visible = não Config.BarraMinimizada
        btnRadar.Visible = não Config.BarraMinimizada
        btnRam.Visible = não Config.BarraMinimizada
        painelMov.Visible = (não Config.BarraMinimizada) e Config.PainelMovAberto
        barra.Size = Config.BarraMinimizada e UDim2.new(0, 74, 0, 26) ou UDim2.new(0, larguraBarra, 0, 26)
        fpsLabel.Position = Config.BarraMinimizada e UDim2.new(0, 26, 0, 3) ou UDim2.new(0, 353, 0, 3)
        btnMin.Text = Config.BarraMinimizada e "+" ou "-"
        salvarConfigurações()
    fim)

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
        Title = "Otimizador v9 Pronto",
        Text = "Linha Guia de Presentes + Contorno + Vel/Pulo ativo!",
        Duração = 3
    })
fim)

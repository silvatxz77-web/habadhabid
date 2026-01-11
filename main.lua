--[[
    ZENITH ENGINE V33 - OMNI-INJECTION & FINAL FORM
    BASE: https://raw.githubusercontent.com/silvatxz77-web/nds-jjs/refs/heads/main/main.lua
    UPGRADE: FULL CINEMATIC COMBAT, NDS BYPASS V5, DYNAMIC UI, ADVANCED ANIMATION
    AUTHOR: TOP 1 DEVELOPER
]]

-- // CARREGA A BASE ORIGINAL DO SEU GITHUB (ALICERCE)
loadstring(game:HttpGet("https://raw.githubusercontent.com/silvatxz77-web/nds-jjs/refs/heads/main/main.lua", true))()

-- // INJEÇÃO DE SISTEMAS SOVEREIGN (UPGRADE CRÍTICO)
-- // O código abaixo será INJETADO e SOBRESCREVERÁ/Aprimorará funções chave.

local Players = game:GetService("Players")
local RS = game:GetService("RunService")
local TS = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")

local LP = Players.LocalPlayer
local Cam = workspace.CurrentCamera
local Mouse = LP:GetMouse()

--------------------------------------------------------------------------------
-- // 1. DATABASE EXPANDIDA (PERSONAGENS & SKILLS - AGORA COM ANIMS & VFX)
--------------------------------------------------------------------------------
-- Sobrescreve (ou cria se não existir) a tabela 'Engine' e 'DB'
_G.Engine = _G.Engine or {}
_G.DB = _G.DB or {}

-- Expansão da Tabela Engine (Adicionando novos estados)
_G.Engine.Target = nil
_G.Engine.Char = _G.Engine.Char or "Gojo" -- Mantém o char atual se já definido
_G.Engine.ComboStep = 1
_G.Engine.InCombat = false
_G.Engine.AwakeningMeter = 0
_G.Engine.IsFinisherReady = false
_G.Engine.IsBlocking = false
_G.Engine.LastAttackTime = 0
_G.Engine.InputBuffer = {} -- Fila de inputs para animação
_G.Engine.Cooldowns = {} -- Mapa de cooldowns
_G.Engine.CurrentHitCount = 0 -- Contador de combo
_G.Engine.ArenaY = 110000 -- Camada de bypass para Arena Cell Games
_G.Engine.AnimationPlaying = false

-- Expansão do DB (com dados de animação e VFX por skill)
_G.DB["Gojo"] = {
    Theme = Color3.fromRGB(0, 180, 255), -- Gojo Blue Vibrante
    Icon = "rbxassetid://6031091000", -- ID de um ícone de personagem Gojo
    ComboSequence = {
        [1] = {Anim = "rbxassetid://15132144103", DmgFrame = 0.3, Dmg = 7, Shake = 5, Sound = "rbxassetid://1347069150"}, -- Soco 1 (Som de Soco)
        [2] = {Anim = "rbxassetid://15132144103", DmgFrame = 0.3, Dmg = 8, Shake = 6, Sound = "rbxassetid://1347069150"}, -- Soco 2
        [3] = {Anim = "rbxassetid://15241433602", DmgFrame = 0.4, Dmg = 12, Shake = 10, Sound = "rbxassetid://1347069150"}, -- Chute (Mais dano, mais shake)
        [4] = {Anim = "rbxassetid://15241437145", DmgFrame = 0.5, Dmg = 18, Shake = 15, IsFinisher = true, Sound = "rbxassetid://1347069150"} -- Finalizador
    },
    Skills = {
        [1] = {Name = "Lapso Azul", CD = 6, Dmg = 15, OP = false, Anim = "rbxassetid://15241433602", Shake = 10, VFX = "rbxassetid://13838274643", Sound = "rbxassetid://1548303882"},
        [2] = {Name = "Vermelho", CD = 14, Dmg = 30, OP = true, Anim = "rbxassetid://15241437145", Shake = 20, VFX = "rbxassetid://13838274643", Sound = "rbxassetid://1548303882"},
        [3] = {Name = "Relâmpago", CD = 9, Dmg = 20, OP = false, Anim = "rbxassetid://15241440700", Shake = 12, VFX = "rbxassetid://13838274643", Sound = "rbxassetid://1548303882"},
        [4] = {Name = "Vazio Inf.", CD = 25, Dmg = 5, OP = true, Anim = "rbxassetid://15241444158", Shake = 30, VFX = "rbxassetid://13838274643", Sound = "rbxassetid://1548303882"}
    },
    Ultimate = {Name = "VAZIO INFINITO", Text = "Expansão de Domínio: Vazio Infinito!", Anim = "rbxassetid://15241444158", Sound = "rbxassetid://1548303882"}
}

_G.DB["Sukuna"] = {
    Theme = Color3.fromRGB(255, 0, 0), -- Sukuna Red Sangue
    Icon = "rbxassetid://6031091000", -- ID de um ícone de personagem Sukuna
    ComboSequence = {
        [1] = {Anim = "rbxassetid://15132144103", DmgFrame = 0.2, Dmg = 6, Shake = 4, Sound = "rbxassetid://1347069150"},
        [2] = {Anim = "rbxassetid://15241440700", DmgFrame = 0.2, Dmg = 7, Shake = 5, Sound = "rbxassetid://1347069150"},
        [3] = {Anim = "rbxassetid://15132144103", DmgFrame = 0.3, Dmg = 10, Shake = 8, Sound = "rbxassetid://1347069150"},
        [4] = {Anim = "rbxassetid://15241437145", DmgFrame = 0.4, Dmg = 16, Shake = 14, IsFinisher = true, Sound = "rbxassetid://1347069150"}
    },
    Skills = {
        [1] = {Name = "Cleave", CD = 5, Dmg = 12, OP = false, Anim = "rbxassetid://15132144103", Shake = 8, VFX = "rbxassetid://13838274643", Sound = "rbxassetid://1548303882"},
        [2] = {Name = "Dismantle", CD = 12, Dmg = 25, OP = true, Anim = "rbxassetid://15241433602", Shake = 18, VFX = "rbxassetid://13838274643", Sound = "rbxassetid://1548303882"},
        [3] = {Name = "Fogo", CD = 18, Dmg = 35, OP = true, Anim = "rbxassetid://15241437145", Shake = 25, VFX = "rbxassetid://13838274643", Sound = "rbxassetid://1548303882"},
        [4] = {Name = "Corte Global", CD = 30, Dmg = 50, OP = true, Anim = "rbxassetid://15241444158", Shake = 35, VFX = "rbxassetid://13838274643", Sound = "rbxassetid://1548303882"}
    },
    Ultimate = {Name = "SANTUÁRIO MALEVOLENTE", Text = "Com a minha benção, você cairá!", Anim = "rbxassetid://15241444158", Sound = "rbxassetid://1548303882"}
}


--------------------------------------------------------------------------------
-- // 2. NDS BYPASS V5 (INDETECTÁVEL)
--------------------------------------------------------------------------------
-- Sobrescreve a função de bypass existente ou cria uma mais robusta
function _G.Engine:ApplyAbsoluteBypass()
    task.spawn(function()
        while true do
            local char = LP.Character
            if char and char:FindFirstChildOfClass("Humanoid") then
                -- Anti-Fall/Touch Damage (Remove scripts de dano do mapa)
                for _, obj in ipairs(char:GetDescendants()) do
                    if obj:IsA("Script") and (obj.Name:lower():find("fall") or obj.Name:lower():find("damage")) then
                        obj:Destroy()
                    end
                    if obj:IsA("TouchTransmitter") and obj.Parent and (obj.Parent.Name:lower():find("water") or obj.Parent.Name:lower():find("lava") or obj.Parent.Name:lower():find("acid")) then
                        obj:Destroy()
                    end
                end
                
                -- Anti-Push/Forced Movement (Impede ser jogado por desastres)
                if _G.Engine.InCombat and char.HumanoidRootPart then
                    char.HumanoidRootPart.Velocity = Vector3.new(0, 0, 0)
                    char.HumanoidRootPart.RotVelocity = Vector3.new(0, 0, 0)
                end

                -- Teleporte Persistente para Arena Segura
                if _G.Engine.InCombat and char.HumanoidRootPart.Position.Y < (_G.Engine.ArenaY - 100) then
                    char.HumanoidRootPart.CFrame = CFrame.new(0, _G.Engine.ArenaY + 20, 0) -- Teleporte mais alto
                    char.HumanoidRootPart.Anchored = true -- Ancora temporariamente
                    task.wait(0.1)
                    char.HumanoidRootPart.Anchored = false
                end
            end
            task.wait(0.2)
        end
    end)
end

--------------------------------------------------------------------------------
-- // 3. ANIMATION MANAGER (INPUT BUFFER & DAMAGE FRAMES)
--------------------------------------------------------------------------------
-- Sobrescreve a função de animação para incluir o Input Buffer e o Damage Frame
local _loadedAnims = {} -- Cache de animações para performance

function _G.Engine:PlayAnim(animId)
    local hum = LP.Character:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    if not _loadedAnims[animId] then
        local anim = Instance.new("Animation")
        anim.AnimationId = animId
        _loadedAnims[animId] = hum:LoadAnimation(anim)
    end
    
    local track = _loadedAnims[animId]
    track:Play()
    _G.Engine.AnimationPlaying = true
    
    track.Stopped:Wait() -- Espera a animação terminar (síncrono para o InputBuffer)
    _G.Engine.AnimationPlaying = false
    
    -- Processa o próximo input na fila
    if #_G.Engine.InputBuffer > 0 then
        local nextAction = table.remove(_G.Engine.InputBuffer, 1)
        nextAction()
    end
end

-- Função para executar um ataque (Combo ou Skill)
function _G.Engine:ExecuteAttack(attackData)
    if _G.Engine.AnimationPlaying then
        table.insert(_G.Engine.InputBuffer, function() _G.Engine:ExecuteAttack(attackData) end)
        return
    end

    local charData = _G.DB[_G.Engine.Char]
    local hum = LP.Character.Humanoid
    local targetHum = _G.Engine.Target and _G.Engine.Target.Character and _G.Engine.Target.Character.Humanoid

    -- Inicia a animação (espera ela terminar)
    task.spawn(function()
        _G.Engine:PlayAnim(attackData.Anim)
    end)
    
    -- Aplica VFX e Dano em um frame específico
    task.delay(attackData.DmgFrame, function()
        if targetHum and targetHum.Health > 0 then
            targetHum:TakeDamage(attackData.Dmg)
            _G.Engine.AwakeningMeter = math.clamp(_G.Engine.AwakeningMeter + 5, 0, 100)
            _G.Engine.CurrentHitCount += 1
            
            -- VFX: Impact Frame
            local f = Instance.new("Frame", LP.PlayerGui.ZenithSovereign); f.Size = UDim2.new(1,0,1,0); f.BackgroundTransparency = 0.8; f.BackgroundColor3 = Color3.new(1,1,1)
            TS:Create(f, TweenInfo.new(0.1), {BackgroundTransparency = 1}):Play(); Debris:AddItem(f, 0.1)
            
            -- VFX: Camera Shake
            local originalFOV = Cam.FieldOfView
            TS:Create(Cam, TweenInfo.new(0.05, Enum.EasingStyle.Elastic), {FieldOfView = originalFOV - attackData.Shake}):Play()
            task.delay(0.05, function() TS:Create(Cam, TweenInfo.new(0.15), {FieldOfView = originalFOV}):Play() end)

            -- SFX: Som de ataque
            if attackData.Sound then
                local s = Instance.new("Sound", LP.Character.HumanoidRootPart); s.SoundId = attackData.Sound; s.Volume = 0.8; s:Play(); Debris:AddItem(s, 1)
            end
            
            -- Ragdoll/Finisher Logic
            if attackData.IsFinisher and targetHum.Health <= 25 then
                _G.Engine.IsFinisherReady = true
                targetHum.Sit = true -- Deixa o alvo "ajoelhado"
            end
        end
    end)
end

--------------------------------------------------------------------------------
-- // 4. HUD SOVEREIGN (TSB + JJS POLISH)
--------------------------------------------------------------------------------
-- Sobrescreve a função BuildHUD original
function _G.Engine:BuildPolishedHUD()
    if LP.PlayerGui:FindFirstChild("ZenithSovereign") then LP.PlayerGui.ZenithSovereign:Destroy() end
    local sg = Instance.new("ScreenGui", LP.PlayerGui); sg.Name = "ZenithSovereign"; sg.ResetOnSpawn = false
    
    local charData = _G.DB[_G.Engine.Char]
    local theme = charData.Theme
    
    -- [A] BARRA DE AWAKENING (TSB TOP BAR)
    local awkFrame = Instance.new("Frame", sg)
    awkFrame.Size = UDim2.new(0.4, 0, 0.008, 0); awkFrame.Position = UDim2.new(0.3, 0, 0.02, 0); awkFrame.BackgroundColor3 = Color3.new(0,0,0)
    local awkFill = Instance.new("Frame", awkFrame); awkFill.Size = UDim2.new(0, 0, 1, 0); awkFill.BackgroundColor3 = theme
    local awkGlow = Instance.new("ImageLabel", awkFill); awkGlow.Size = UDim2.new(1, 100, 10, 0); awkGlow.Position = UDim2.new(0, -50, -4.5, 0); awkGlow.BackgroundTransparency = 1; awkGlow.Image = "rbxassetid://4996891624"; awkGlow.ImageColor3 = theme; awkGlow.ImageTransparency = 0.6

    -- [B] TARGET HUD (GHOST HEALTH BAR & NAME)
    local targetHUD = Instance.new("Frame", sg)
    targetHUD.Size = UDim2.new(0.25, 0, 0.04, 0); targetHUD.Position = UDim2.new(0.375, 0, 0.06, 0); targetHUD.BackgroundColor3 = Color3.fromRGB(15,15,15); targetHUD.Visible = false
    CreateElement("UICorner", {CornerRadius = UDim.new(0, 4)}, targetHUD)
    CreateElement("UIStroke", {Color = Color3.new(0,0,0), Thickness = 1.5}, targetHUD)

    local targetName = CreateElement("TextLabel", {Size = UDim2.new(1,0,0.5,0), Position = UDim2.new(0,0,-0.7,0), BackgroundTransparency = 1, TextColor3 = Color3.new(1,1,1), Font = "GothamBold", TextSize = 16, TextXAlignment = "Left"}, targetHUD)
    local ghostBar = CreateElement("Frame", {Name = "GhostBar", Size = UDim2.new(1,0,1,0), BackgroundColor3 = Color3.new(1,1,1), BorderSizePixel = 0}, targetHUD)
    local hpBar = CreateElement("Frame", {Name = "HPBar", Size = UDim2.new(1,0,1,0), BackgroundColor3 = Color3.fromRGB(0,255,100), BorderSizePixel = 0}, targetHUD)

    -- [C] SKILL SLOTS (TSB BOTTOM)
    local skillFrame = CreateElement("Frame", {Size = UDim2.new(0.3, 0, 0.1, 0), Position = UDim2.new(0.35, 0, 0.88, 0), BackgroundTransparency = 1}, sg)
    CreateElement("UIListLayout", {FillDirection = "Horizontal", Padding = UDim.new(0.015, 0), HorizontalAlignment = "Center"}, skillFrame)
    
    for i = 1, 4 do
        local skillData = charData.Skills[i]
        local slot = CreateElement("TextButton", {Size = UDim2.new(0, 65, 0, 65), BackgroundColor3 = Color3.fromRGB(15,15,15), Text = skillData.Name, TextColor3 = theme, Font = "GothamBlack", TextSize = 10, TextScaled = true}, skillFrame)
        CreateElement("UICorner", {CornerRadius = UDim.new(0, 8)}, slot)
        local stroke = CreateElement("UIStroke", {Color = theme, Thickness = (skillData.OP and 3 or 1.5)}, slot) -- Skills OP com stroke mais grosso
        
        slot.MouseButton1Click:Connect(function()
            if _G.Engine.Cooldowns[i] or not _G.Engine.Target then return end
            _G.Engine.Cooldowns[i] = true
            _G.Engine:ExecuteAttack(skillData)
            
            local cdFrame = CreateElement("Frame", {Size = UDim2.new(1,0,1,0), BackgroundColor3 = Color3.new(0,0,0), BackgroundTransparency = 0.5}, slot)
            TS:Create(cdFrame, TweenInfo.new(skillData.CD, Enum.EasingStyle.Linear), {Size = UDim2.new(1,0,0,0)}):Play()
            task.delay(skillData.CD, function() _G.Engine.Cooldowns[i] = false; cdFrame:Destroy() end)
        end)
    end

    -- [D] A ESTRELA (JJS FINALIZER)
    local star = CreateElement("ImageButton", {Size = UDim2.new(0, 110, 0, 110), Position = UDim2.new(0.46, 0, 0.72, 0), BackgroundTransparency = 1, Image = "rbxassetid://10844005077"}, sg)
    
    -- [E] HIT COUNTER
    local hitCounter = CreateElement("TextLabel", {Size = UDim2.new(0.15,0,0.05,0), Position = UDim2.new(0.02,0,0.4,0), BackgroundTransparency = 1, TextColor3 = Color3.new(1,1,0), Font = "GothamBlack", TextSize = 24, Visible = false}, sg)

    -- MAIN RENDER LOOP
    RS.RenderStepped:Connect(function()
        awkFill.Size = UDim2.new(_G.Engine.AwakeningMeter/100, 0, 1, 0)
        
        -- Target HUD Update
        if _G.Engine.Target and _G.Engine.Target.Character then
            targetHUD.Visible = true
            local hum = _G.Engine.Target.Character.Humanoid
            targetName.Text = _G.Engine.Target.DisplayName:upper()
            
            local hpPercent = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
            TS:Create(hpBar, TweenInfo.new(0.1), {Size = UDim2.new(hpPercent,0,1,0)}):Play()
            task.delay(0.3, function() TS:Create(ghostBar, TweenInfo.new(0.4), {Size = UDim2.new(hpPercent,0,1,0)}):Play() end)
            
            -- Star Feedback
            if _G.Engine.IsFinisherReady then
                star.ImageColor3 = (_G.Engine.AwakeningMeter >= 100) and Color3.fromRGB(255, 0, 0) or Color3.fromRGB(255, 255, 0)
                star.Rotation += 2
            else
                star.ImageColor3 = Color3.fromRGB(40,40,40)
                star.Rotation = 0
            end
        else
            targetHUD.Visible = false
        end
        
        -- Hit Counter Update
        if _G.Engine.CurrentHitCount > 0 then
            hitCounter.Text = _G.Engine.CurrentHitCount .. " HITS!"
            hitCounter.Visible = true
        else
            hitCounter.Visible = false
        end
    end)
    
    star.MouseButton1Click:Connect(function()
        if _G.Engine.IsFinisherReady then
            _G.Engine:ActivateUltimate()
        end
    end)
end

--------------------------------------------------------------------------------
-- // 5. CINEMATIC ULTIMATE (EXPANSÃO DE DOMÍNIO)
--------------------------------------------------------------------------------
-- Sobrescreve a função de Ultimate para a versão cinematográfica
function _G.Engine:ActivateUltimate()
    local charData = _G.DB[_G.Engine.Char]
    local ultimateData = charData.Ultimate
    
    -- Desativa inputs e HUD temporariamente
    UserInputService.InputBlocked = true
    LP.PlayerGui.ZenithSovereign.Enabled = false

    -- Cinematic Camera (Zoom In/Out)
    Cam.CameraType = Enum.CameraType.Scriptable
    local originalCF = Cam.CFrame
    local targetChar = _G.Engine.Target and _G.Engine.Target.Character.HumanoidRootPart
    local myChar = LP.Character.HumanoidRootPart

    TS:Create(Cam, TweenInfo.new(1.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {CFrame = myChar.CFrame * CFrame.new(0, 5, -15)}):Play().Completed:Wait()
    
    -- Efeito de Desaturação Global (Mundo Congela)
    local colorCorrection = CreateElement("ColorCorrectionEffect", {Saturation = -1}, Lighting)
    local bloom = CreateElement("BloomEffect", {Intensity = 0.8, Size = 24, Threshold = 0.5}, Lighting)
    
    -- Narração do Ultimate
    local textLabel = CreateElement("TextLabel", {Size = UDim2.new(1,0,0.2,0), Position = UDim2.new(0,0,0.4,0), BackgroundTransparency = 1, TextColor3 = charData.Theme, Text = ultimateData.Text, Font = "GothamBlack", TextScaled = true}, LP.PlayerGui.ZenithSovereign)
    TS:Create(textLabel, TweenInfo.new(1.5), {TextTransparency = 0, BackgroundTransparency = 1}):Play()
    
    -- Som do Ultimate
    local s = CreateElement("Sound", {SoundId = ultimateData.Sound, Volume = 5}, myChar); s:Play()
    
    task.wait(2) -- Tempo para a frase e o efeito
    
    -- Efeito Final (Explosão e Morte)
    if targetChar then
        targetChar.Humanoid.Health = 0
    end
    
    TS:Create(colorCorrection, TweenInfo.new(0.5), {Saturation = 0}):Play(); Debris:AddItem(colorCorrection, 0.5)
    TS:Create(bloom, TweenInfo.new(0.5), {Intensity = 0}):Play(); Debris:AddItem(bloom, 0.5)
    TS:Create(textLabel, TweenInfo.new(0.5), {TextTransparency = 1}):Play(); Debris:AddItem(textLabel, 0.5)

    task.wait(0.5)
    
    -- Reseta a Câmera e Inputs
    Cam.CameraType = Enum.CameraType.Custom
    LP.PlayerGui.ZenithSovereign.Enabled = true
    UserInputService.InputBlocked = false

    _G.Engine.IsFinisherReady = false
    _G.Engine.AwakeningMeter = 0
    _G.Engine.CurrentHitCount = 0
end

--------------------------------------------------------------------------------
-- // 6. ARENA CELL GAMES OMNI (PERSISTENTE)
--------------------------------------------------------------------------------
-- Sobrescreve a função de criação de arena para a versão de alta altitude
function _G.Engine:CreateOmniArena()
    if workspace:FindFirstChild("SovereignArena") then workspace.SovereignArena:Destroy() end
    local folder = Instance.new("Folder", workspace); folder.Name = "SovereignArena"
    local p = CreateElement("Part", {Size = Vector3.new(250, 10, 250), Position = Vector3.new(0, _G.Engine.ArenaY, 0), Anchored = true, Material = "Slate", Color = Color3.fromRGB(60,60,65)}, folder)
    CreateElement("Texture", {Texture = "rbxassetid://131014163", Face = "Top", StudsPerTileU = 20, StudsPerTileV = 20}, p)
    return p
end

--------------------------------------------------------------------------------
-- // 7. INICIAÇÃO FINAL
--------------------------------------------------------------------------------
-- Sobrescreve o listener de clique para o novo sistema de combo
Mouse.Button1Down:Connect(function()
    if _G.Engine.Target then
        _G.Engine:ExecuteAttack(_G.DB[_G.Engine.Char].ComboSequence[_G.Engine.ComboStep])
        _G.Engine.LastAttackTime = tick()
        task.delay(1.5, function() -- Reseta o combo se não houver input em 1.5s
            if tick() - _G.Engine.LastAttackTime >= 1.5 and not _G.Engine.AnimationPlaying then
                _G.Engine.ComboStep = 1
                _G.Engine.CurrentHitCount = 0
            end
        end)
    end
end)

-- Auto-Lock e inicialização de combate
task.spawn(function()
    while true do
        if not _G.Engine.Target then
            local closestDist = 100 -- Distância de lock-on
            local closestPlayer = nil
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                    local dist = (LP.Character.HumanoidRootPart.Position - p.Character.HumanoidRootPart.Position).Magnitude
                    if dist < closestDist then
                        closestDist = dist
                        closestPlayer = p
                    end
                end
            end
            
            if closestPlayer then
                _G.Engine.Target = closestPlayer
                _G.Engine.InCombat = true
                _G.Engine:CreateOmniArena()
            end
        end
        task.wait(2)
    end
end)

_G.Engine:ApplyAbsoluteBypass()
_G.Engine:BuildPolishedHUD()

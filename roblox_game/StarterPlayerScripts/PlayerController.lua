--[[
    ============================================
    PlayerController - Controlador do Jogador
    ============================================
    
    ONDE COLOCAR:
    StarterPlayerScripts → PlayerController (LocalScript)
    
    COMO CRIAR:
    1. No Explorer, encontre "StarterPlayer"
    2. Expanda e encontre "StarterPlayerScripts"
    3. Clique direito → Insert → LocalScript
    4. Renomeie para "PlayerController"
    5. Cole este código
    
    DESCRIÇÃO:
    Este script controla aspectos locais do jogador:
    - Efeitos visuais quando perseguido
    - Sons e feedback
    - Input adicional do jogador
]]

-- ==========================================
-- SERVIÇOS DO ROBLOX
-- ==========================================
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

-- ==========================================
-- REFERÊNCIAS
-- ==========================================
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- ==========================================
-- REMOTE EVENTS
-- ==========================================
local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
local ShowUI = RemoteEvents:WaitForChild("ShowUI")

-- ==========================================
-- VARIÁVEIS DE ESTADO
-- ==========================================
local IsBeingChased = false
local ChaseEffect = nil

-- ==========================================
-- EFEITOS VISUAIS
-- ==========================================

-- Criar efeito de vinheta vermelha (quando perseguido)
local function createChaseVignette()
    local playerGui = LocalPlayer:WaitForChild("PlayerGui")
    
    -- Verifica se já existe
    local existing = playerGui:FindFirstChild("ChaseVignette")
    if existing then
        existing:Destroy()
    end
    
    -- Cria ScreenGui para o efeito
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "ChaseVignette"
    screenGui.IgnoreGuiInset = true
    screenGui.DisplayOrder = 100
    screenGui.Parent = playerGui
    
    -- Frame de vinheta (bordas vermelhas)
    local vignette = Instance.new("ImageLabel")
    vignette.Name = "Vignette"
    vignette.Size = UDim2.new(1, 0, 1, 0)
    vignette.Position = UDim2.new(0, 0, 0, 0)
    vignette.BackgroundTransparency = 1
    vignette.ImageColor3 = Color3.fromRGB(255, 0, 0)
    vignette.ImageTransparency = 0.7
    -- Usando uma imagem de vinheta padrão do Roblox ou gradiente
    vignette.Image = "rbxassetid://1585525337" -- Imagem de vinheta genérica
    vignette.Parent = screenGui
    
    return screenGui
end

-- Iniciar efeito de perseguição
local function startChaseEffect()
    if ChaseEffect then return end
    
    IsBeingChased = true
    ChaseEffect = createChaseVignette()
    
    -- Efeito de pulsação
    local vignette = ChaseEffect:FindFirstChild("Vignette")
    if vignette then
        spawn(function()
            while IsBeingChased and vignette do
                -- Pulsa a vinheta
                TweenService:Create(vignette, TweenInfo.new(0.5, Enum.EasingStyle.Sine), {
                    ImageTransparency = 0.5
                }):Play()
                wait(0.5)
                
                if not IsBeingChased then break end
                
                TweenService:Create(vignette, TweenInfo.new(0.5, Enum.EasingStyle.Sine), {
                    ImageTransparency = 0.8
                }):Play()
                wait(0.5)
            end
        end)
    end
    
    -- Efeito de tremor na câmera
    spawn(function()
        while IsBeingChased do
            local shakeMagnitude = 0.2
            local offset = Vector3.new(
                math.random(-100, 100) / 100 * shakeMagnitude,
                math.random(-100, 100) / 100 * shakeMagnitude,
                0
            )
            
            -- Aplica offset suave na câmera
            local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
            if humanoid then
                humanoid.CameraOffset = humanoid.CameraOffset:Lerp(offset, 0.3)
            end
            
            wait(0.05)
        end
        
        -- Reseta a câmera quando parar
        local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
        if humanoid then
            humanoid.CameraOffset = Vector3.new(0, 0, 0)
        end
    end)
end

-- Parar efeito de perseguição
local function stopChaseEffect()
    IsBeingChased = false
    
    if ChaseEffect then
        ChaseEffect:Destroy()
        ChaseEffect = nil
    end
end

-- ==========================================
-- EVENTOS
-- ==========================================

-- Receber eventos de UI
ShowUI.OnClientEvent:Connect(function(uiType, data)
    if uiType == "WrongAnswer" or uiType == "Caught" then
        -- Inicia efeito de perseguição
        startChaseEffect()
        
    elseif uiType == "Punishment" then
        -- Para efeito de perseguição (já foi pego)
        stopChaseEffect()
        
    elseif uiType == "Released" or uiType == "CorrectAnswer" then
        -- Para qualquer efeito
        stopChaseEffect()
    end
end)

-- ==========================================
-- ATALHOS DE TECLADO
-- ==========================================
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    -- Tecla ESC para ver menu (opcional)
    if input.KeyCode == Enum.KeyCode.Escape then
        -- Pode adicionar lógica de menu aqui
    end
    
    -- Teclas 1-4 para responder rápido (se houver pergunta)
    if input.KeyCode == Enum.KeyCode.One then
        -- Simula clique na opção 1
    elseif input.KeyCode == Enum.KeyCode.Two then
        -- Simula clique na opção 2
    elseif input.KeyCode == Enum.KeyCode.Three then
        -- Simula clique na opção 3
    elseif input.KeyCode == Enum.KeyCode.Four then
        -- Simula clique na opção 4
    end
end)

-- ==========================================
-- LOOP DE DETECÇÃO DO PROFESSOR
-- ==========================================
local function checkProfessorDistance()
    local character = LocalPlayer.Character
    if not character then return end
    
    local playerRoot = character:FindFirstChild("HumanoidRootPart")
    if not playerRoot then return end
    
    local professor = workspace:FindFirstChild("Professor")
    if not professor then return end
    
    local professorRoot = professor:FindFirstChild("HumanoidRootPart")
    if not professorRoot then return end
    
    local distance = (playerRoot.Position - professorRoot.Position).Magnitude
    
    -- Se o professor está perto, intensifica efeitos
    if distance < 20 and IsBeingChased then
        -- Aumenta intensidade da vinheta
        if ChaseEffect then
            local vignette = ChaseEffect:FindFirstChild("Vignette")
            if vignette then
                local intensity = math.clamp(1 - (distance / 20), 0, 1)
                vignette.ImageTransparency = 0.3 + (0.5 * (1 - intensity))
            end
        end
    end
end

-- Loop de verificação
RunService.Heartbeat:Connect(function()
    checkProfessorDistance()
end)

-- ==========================================
-- INICIALIZAÇÃO
-- ==========================================
print("[PlayerController] Controlador do jogador inicializado!")

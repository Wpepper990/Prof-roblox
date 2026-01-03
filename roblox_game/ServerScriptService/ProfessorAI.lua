--[[
    ============================================
    ProfessorAI - Inteligência Artificial do Professor
    ============================================
    
    ONDE COLOCAR:
    ServerScriptService → ProfessorAI (Script)
    
    DESCRIÇÃO:
    Este script controla o comportamento do Professor NPC:
    - Pathfinding para perseguir jogadores
    - Detecção de colisão
    - Velocidade baseada na dificuldade
]]

-- ==========================================
-- SERVIÇOS DO ROBLOX
-- ==========================================
local Players = game:GetService("Players")
local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- ==========================================
-- MÓDULOS
-- ==========================================
local Modules = ReplicatedStorage:WaitForChild("Modules")
local GameConfig = require(Modules:WaitForChild("GameConfig"))

-- ==========================================
-- REMOTE EVENTS
-- ==========================================
local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
local StartChase = RemoteEvents:WaitForChild("StartChase")
local StopChase = RemoteEvents:WaitForChild("StopChase")
local SendToPunishment = RemoteEvents:WaitForChild("SendToPunishment")
local ShowUI = RemoteEvents:WaitForChild("ShowUI")

-- ==========================================
-- REFERÊNCIAS
-- ==========================================
local Professor = workspace:WaitForChild("Professor")
local ProfessorHumanoid = Professor:WaitForChild("Humanoid")
local ProfessorRoot = Professor:WaitForChild("HumanoidRootPart")

-- ==========================================
-- VARIÁVEIS DE ESTADO
-- ==========================================
local CurrentTarget = nil           -- Jogador sendo perseguido
local CurrentDifficulty = "Easy"    -- Dificuldade atual
local IsChasing = false             -- Está perseguindo?
local ChaseConnection = nil         -- Conexão do loop de perseguição

-- ==========================================
-- CONFIGURAÇÕES DE PATHFINDING
-- ==========================================
local PathParams = {
    AgentRadius = 2,
    AgentHeight = 5,
    AgentCanJump = true,
    AgentCanClimb = false,
    WaypointSpacing = 4
}

-- ==========================================
-- FUNÇÃO: Calcular Caminho
-- ==========================================
local function calculatePath(targetPosition)
    local path = PathfindingService:CreatePath(PathParams)
    
    local success, errorMessage = pcall(function()
        path:ComputeAsync(ProfessorRoot.Position, targetPosition)
    end)
    
    if success and path.Status == Enum.PathStatus.Success then
        return path:GetWaypoints()
    else
        warn("[ProfessorAI] Erro ao calcular caminho: " .. tostring(errorMessage))
        return nil
    end
end

-- ==========================================
-- FUNÇÃO: Mover para Posição
-- ==========================================
local function moveToPosition(position)
    ProfessorHumanoid:MoveTo(position)
end

-- ==========================================
-- FUNÇÃO: Verificar Distância
-- ==========================================
local function getDistanceToPlayer(player)
    local character = player.Character
    if not character then return math.huge end
    
    local playerRoot = character:FindFirstChild("HumanoidRootPart")
    if not playerRoot then return math.huge end
    
    return (ProfessorRoot.Position - playerRoot.Position).Magnitude
end

-- ==========================================
-- FUNÇÃO: Pegar Jogador
-- ==========================================
local function catchPlayer(player)
    print("[ProfessorAI] Pegou o jogador: " .. player.Name)
    
    -- Para a perseguição
    stopChase()
    
    -- Notifica o cliente
    ShowUI:FireClient(player, "Caught", {
        Message = GameConfig.Messages.ProfessorCatching
    })
    
    -- Envia para a sala do castigo
    SendToPunishment:Fire(player)
    
    -- Atualiza o GameManager
    if _G.GameManager then
        _G.GameManager.SetPlayerInPunishment(player, true)
    end
end

-- ==========================================
-- FUNÇÃO: Loop de Perseguição
-- ==========================================
local function chaseLoop()
    while IsChasing and CurrentTarget do
        local player = CurrentTarget
        local character = player.Character
        
        if not character then
            stopChase()
            break
        end
        
        local playerRoot = character:FindFirstChild("HumanoidRootPart")
        if not playerRoot then
            stopChase()
            break
        end
        
        -- Verifica distância
        local distance = getDistanceToPlayer(player)
        
        if distance <= GameConfig.Gameplay.CatchDistance then
            -- PEGOU O JOGADOR!
            catchPlayer(player)
            break
        end
        
        -- Calcula novo caminho
        local waypoints = calculatePath(playerRoot.Position)
        
        if waypoints and #waypoints > 0 then
            -- Move através dos waypoints
            for i, waypoint in ipairs(waypoints) do
                if not IsChasing then break end
                
                -- Verifica se pegou durante o movimento
                if getDistanceToPlayer(player) <= GameConfig.Gameplay.CatchDistance then
                    catchPlayer(player)
                    return
                end
                
                -- Move para o waypoint
                moveToPosition(waypoint.Position)
                
                -- Espera chegar no waypoint
                local moveStart = tick()
                repeat
                    wait(0.1)
                until (ProfessorRoot.Position - waypoint.Position).Magnitude < 3 or tick() - moveStart > 2
            end
        else
            -- Se não conseguir calcular caminho, move diretamente
            moveToPosition(playerRoot.Position)
            wait(0.5)
        end
        
        wait(0.1)
    end
end

-- ==========================================
-- FUNÇÃO: Iniciar Perseguição
-- ==========================================
local function startChase(player, difficulty)
    if IsChasing then
        print("[ProfessorAI] Já está perseguindo alguém!")
        return
    end
    
    print("[ProfessorAI] Iniciando perseguição a: " .. player.Name)
    
    CurrentTarget = player
    CurrentDifficulty = difficulty or "Easy"
    IsChasing = true
    
    -- Define a velocidade do Professor baseada na dificuldade
    local diffConfig = GameConfig.Difficulties[CurrentDifficulty]
    if diffConfig then
        ProfessorHumanoid.WalkSpeed = diffConfig.ProfessorSpeed
        print("[ProfessorAI] Velocidade definida para: " .. diffConfig.ProfessorSpeed)
    end
    
    -- Inicia o loop de perseguição em uma coroutine
    spawn(chaseLoop)
end

-- ==========================================
-- FUNÇÃO: Parar Perseguição
-- ==========================================
function stopChase()
    print("[ProfessorAI] Parando perseguição")
    
    IsChasing = false
    CurrentTarget = nil
    
    -- Para o movimento do Professor
    ProfessorHumanoid:MoveTo(ProfessorRoot.Position)
    
    -- Reseta a velocidade
    ProfessorHumanoid.WalkSpeed = 8
end

-- ==========================================
-- EVENTOS
-- ==========================================

-- Evento para iniciar perseguição (chamado pelo GameManager)
StartChase.Event:Connect(function(player, difficulty)
    startChase(player, difficulty)
end)

-- Evento para parar perseguição
StopChase.Event:Connect(function()
    stopChase()
end)

-- Quando jogador sai do jogo
Players.PlayerRemoving:Connect(function(player)
    if CurrentTarget == player then
        stopChase()
    end
end)

-- ==========================================
-- COMPORTAMENTO IDLE (quando não está perseguindo)
-- ==========================================
local function idleBehavior()
    while true do
        if not IsChasing then
            -- Professor fica parado ou faz patrulha simples
            -- Você pode adicionar pontos de patrulha aqui
            wait(1)
        else
            wait(0.5)
        end
    end
end

-- Inicia comportamento idle em background
spawn(idleBehavior)

print("[ProfessorAI] Sistema inicializado com sucesso!")

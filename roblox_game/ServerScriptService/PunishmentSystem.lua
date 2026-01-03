--[[
    ============================================
    PunishmentSystem - Sistema de Castigo
    ============================================
    
    ONDE COLOCAR:
    ServerScriptService → PunishmentSystem (Script)
    
    DESCRIÇÃO:
    Este script gerencia a Sala do Castigo:
    - Teleporta jogadores para a sala
    - Gerencia o timer de 3 minutos
    - Libera jogadores automaticamente ou por pagamento
]]

-- ==========================================
-- SERVIÇOS DO ROBLOX
-- ==========================================
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- ==========================================
-- MÓDULOS
-- ==========================================
local Modules = ReplicatedStorage:WaitForChild("Modules")
local GameConfig = require(Modules:WaitForChild("GameConfig"))

-- ==========================================
-- REMOTE EVENTS
-- ==========================================
local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
local SendToPunishment = RemoteEvents:WaitForChild("SendToPunishment")
local ReleasePunishment = RemoteEvents:WaitForChild("ReleasePunishment")
local UpdateTimer = RemoteEvents:WaitForChild("UpdateTimer")
local ShowUI = RemoteEvents:WaitForChild("ShowUI")

-- ==========================================
-- REFERÊNCIAS DO MAPA
-- ==========================================
-- IMPORTANTE: Você precisa criar estas partes no Workspace:
-- 1. PunishmentRoom - A sala do castigo
-- 2. PunishmentSpawn - Onde o jogador aparece na sala
-- 3. MainSpawn - Spawn principal (para onde o jogador vai quando liberado)

local PunishmentSpawn = workspace:WaitForChild("PunishmentSpawn")
local MainSpawn = workspace:WaitForChild("SpawnLocation")

-- ==========================================
-- DADOS DOS JOGADORES NO CASTIGO
-- ==========================================
local PunishedPlayers = {}
-- Estrutura: { [UserId] = { StartTime = tick(), Timer = coroutine } }

-- ==========================================
-- FUNÇÃO: Teleportar Jogador
-- ==========================================
local function teleportPlayer(player, targetPart)
    local character = player.Character
    if not character then return false end
    
    local humanoidRoot = character:FindFirstChild("HumanoidRootPart")
    if not humanoidRoot then return false end
    
    -- Teleporta para a posição da parte + offset para cima
    humanoidRoot.CFrame = targetPart.CFrame + Vector3.new(0, 3, 0)
    
    return true
end

-- ==========================================
-- FUNÇÃO: Iniciar Timer do Castigo
-- ==========================================
local function startPunishmentTimer(player)
    local userId = player.UserId
    local timeRemaining = GameConfig.PUNISHMENT_TIME -- 180 segundos (3 minutos)
    
    -- Cria uma coroutine para o timer
    local timerCoroutine = coroutine.create(function()
        while timeRemaining > 0 and PunishedPlayers[userId] do
            -- Atualiza o cliente com o tempo restante
            UpdateTimer:FireClient(player, timeRemaining)
            
            wait(1)
            timeRemaining = timeRemaining - 1
        end
        
        -- Se ainda está no castigo (não pagou), libera automaticamente
        if PunishedPlayers[userId] then
            releaseFromPunishment(player, "timeout")
        end
    end)
    
    -- Armazena a coroutine
    PunishedPlayers[userId].Timer = timerCoroutine
    
    -- Inicia o timer
    coroutine.resume(timerCoroutine)
end

-- ==========================================
-- FUNÇÃO: Enviar para o Castigo
-- ==========================================
local function sendToPunishment(player)
    local userId = player.UserId
    
    -- Verifica se já está no castigo
    if PunishedPlayers[userId] then
        warn("[PunishmentSystem] Jogador já está no castigo: " .. player.Name)
        return
    end
    
    print("[PunishmentSystem] Enviando para castigo: " .. player.Name)
    
    -- Registra o jogador
    PunishedPlayers[userId] = {
        StartTime = tick(),
        Timer = nil
    }
    
    -- Teleporta para a Sala do Castigo
    if teleportPlayer(player, PunishmentSpawn) then
        print("[PunishmentSystem] Jogador teleportado com sucesso")
    else
        warn("[PunishmentSystem] Falha ao teleportar jogador")
    end
    
    -- Notifica o cliente
    ShowUI:FireClient(player, "Punishment", {
        Message = GameConfig.Messages.PunishmentEnter,
        SubMessage = GameConfig.Messages.PunishmentEscape,
        TotalTime = GameConfig.PUNISHMENT_TIME
    })
    
    -- Atualiza o GameManager
    if _G.GameManager then
        _G.GameManager.SetPlayerInPunishment(player, true)
    end
    
    -- Inicia o timer
    startPunishmentTimer(player)
end

-- ==========================================
-- FUNÇÃO: Liberar do Castigo
-- ==========================================
function releaseFromPunishment(player, reason)
    local userId = player.UserId
    
    -- Verifica se está no castigo
    if not PunishedPlayers[userId] then
        warn("[PunishmentSystem] Jogador não está no castigo: " .. player.Name)
        return
    end
    
    print("[PunishmentSystem] Liberando jogador: " .. player.Name .. " (" .. reason .. ")")
    
    -- Remove dos punidos
    PunishedPlayers[userId] = nil
    
    -- Teleporta de volta ao spawn principal
    if teleportPlayer(player, MainSpawn) then
        print("[PunishmentSystem] Jogador retornado ao spawn principal")
    end
    
    -- Notifica o cliente
    local message = reason == "paid" 
        and GameConfig.Messages.PunishmentPaid 
        or GameConfig.Messages.PunishmentReleased
    
    ShowUI:FireClient(player, "Released", {
        Message = message,
        Reason = reason
    })
    
    -- Atualiza o GameManager
    if _G.GameManager then
        _G.GameManager.SetPlayerInPunishment(player, false)
        _G.GameManager.ResumeQuestions(player)
    end
end

-- ==========================================
-- FUNÇÃO: Verificar se Está no Castigo
-- ==========================================
local function isInPunishment(player)
    return PunishedPlayers[player.UserId] ~= nil
end

-- ==========================================
-- FUNÇÃO: Obter Tempo Restante
-- ==========================================
local function getTimeRemaining(player)
    local data = PunishedPlayers[player.UserId]
    if not data then return 0 end
    
    local elapsed = tick() - data.StartTime
    local remaining = GameConfig.PUNISHMENT_TIME - elapsed
    
    return math.max(0, remaining)
end

-- ==========================================
-- EVENTOS
-- ==========================================

-- Evento para enviar ao castigo (chamado pelo ProfessorAI)
SendToPunishment.Event:Connect(function(player)
    sendToPunishment(player)
end)

-- Evento para liberar do castigo (chamado pelo ProductHandler)
ReleasePunishment.Event:Connect(function(player, reason)
    releaseFromPunishment(player, reason or "unknown")
end)

-- Quando jogador sai do jogo, limpa os dados
Players.PlayerRemoving:Connect(function(player)
    PunishedPlayers[player.UserId] = nil
end)

-- ==========================================
-- API PÚBLICA
-- ==========================================
local PunishmentSystem = {}

PunishmentSystem.SendToPunishment = sendToPunishment
PunishmentSystem.ReleaseFromPunishment = releaseFromPunishment
PunishmentSystem.IsInPunishment = isInPunishment
PunishmentSystem.GetTimeRemaining = getTimeRemaining

-- Exporta para uso global
_G.PunishmentSystem = PunishmentSystem

print("[PunishmentSystem] Sistema inicializado com sucesso!")

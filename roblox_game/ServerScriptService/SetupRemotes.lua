--[[
============================================
CRIAÇÃO DOS REMOTE EVENTS
============================================

ONDE COLOCAR:
ServerScriptService → SetupRemotes (Script)

DESCRIÇÃO:
Este script cria automaticamente todos os RemoteEvents
e RemoteFunctions necessários para o jogo.
Execute ANTES de todos os outros scripts.

IMPORTANTE:
Você pode criar os RemoteEvents manualmente OU
usar este script para criá-los automaticamente.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- ==========================================
-- CRIAR PASTA DE REMOTES
-- ==========================================
local function createFolder(name, parent)
    local folder = parent:FindFirstChild(name)
    if not folder then
        folder = Instance.new("Folder")
        folder.Name = name
        folder.Parent = parent
    end
    return folder
end

-- ==========================================
-- CRIAR REMOTE EVENT
-- ==========================================
local function createRemoteEvent(name, parent)
    local remote = parent:FindFirstChild(name)
    if not remote then
        remote = Instance.new("RemoteEvent")
        remote.Name = name
        remote.Parent = parent
        print("[SetupRemotes] Criado RemoteEvent: " .. name)
    end
    return remote
end

-- ==========================================
-- CRIAR BINDABLE EVENT (para comunicação servidor-servidor)
-- ==========================================
local function createBindableEvent(name, parent)
    local remote = parent:FindFirstChild(name)
    if not remote then
        remote = Instance.new("BindableEvent")
        remote.Name = name
        remote.Parent = parent
        print("[SetupRemotes] Criado BindableEvent: " .. name)
    end
    return remote
end

-- ==========================================
-- CRIAR REMOTE FUNCTION
-- ==========================================
local function createRemoteFunction(name, parent)
    local remote = parent:FindFirstChild(name)
    if not remote then
        remote = Instance.new("RemoteFunction")
        remote.Name = name
        remote.Parent = parent
        print("[SetupRemotes] Criado RemoteFunction: " .. name)
    end
    return remote
end

-- ==========================================
-- CRIAR PASTA DE MÓDULOS
-- ==========================================
local Modules = createFolder("Modules", ReplicatedStorage)

-- ==========================================
-- CRIAR PASTA DE REMOTE EVENTS
-- ==========================================
local RemoteEvents = createFolder("RemoteEvents", ReplicatedStorage)

-- ==========================================
-- LISTA DE REMOTE EVENTS NECESSÁRIOS
-- ==========================================
local remoteEventsList = {
    -- Comunicação Cliente <-> Servidor
    "AskQuestion",       -- Servidor envia pergunta para cliente
    "AnswerQuestion",    -- Cliente envia resposta para servidor
    "SelectDifficulty", -- Cliente seleciona dificuldade
    "UpdateTimer",       -- Servidor atualiza timer do castigo
    "ShowUI",            -- Servidor solicita exibição de UI
    "RequestPurchase",   -- Cliente solicita compra de produto
}

-- ==========================================
-- LISTA DE BINDABLE EVENTS (servidor-servidor)
-- ==========================================
local bindableEventsList = {
    "StartChase",        -- GameManager -> ProfessorAI
    "StopChase",         -- PunishmentSystem -> ProfessorAI
    "SendToPunishment", -- ProfessorAI -> PunishmentSystem
    "ReleasePunishment", -- ProductHandler -> PunishmentSystem
}

-- ==========================================
-- LISTA DE REMOTE FUNCTIONS
-- ==========================================
local remoteFunctionsList = {
    "GetPlayerData",     -- Cliente solicita dados do jogador
}

-- ==========================================
-- CRIAR TODOS OS REMOTES
-- ==========================================
print("[SetupRemotes] Iniciando criação dos RemoteEvents...")

for _, name in ipairs(remoteEventsList) do
    createRemoteEvent(name, RemoteEvents)
end

for _, name in ipairs(bindableEventsList) do
    createBindableEvent(name, RemoteEvents)
end

for _, name in ipairs(remoteFunctionsList) do
    createRemoteFunction(name, RemoteEvents)
end

print("[SetupRemotes] Todos os RemoteEvents criados com sucesso!")
print("[SetupRemotes] Total: " .. #remoteEventsList .. " RemoteEvents, " .. #bindableEventsList .. " BindableEvents, " .. #remoteFunctionsList .. " RemoteFunctions")

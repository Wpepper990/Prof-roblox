--[[
    ============================================
    GameManager - Gerenciador Principal do Jogo
    ============================================
    
    ONDE COLOCAR:
    ServerScriptService → GameManager (Script)
    
    DESCRIÇÃO:
    Este é o script principal do servidor.
    Ele gerencia todo o fluxo do jogo:
    - Seleção de dificuldade
    - Sistema de perguntas
    - Controle de pontuação
    - Comunicação com outros sistemas
]]

-- ==========================================
-- SERVIÇOS DO ROBLOX
-- ==========================================
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

-- ==========================================
-- MÓDULOS
-- ==========================================
local Modules = ReplicatedStorage:WaitForChild("Modules")
local GameConfig = require(Modules:WaitForChild("GameConfig"))
local MathQuestions = require(Modules:WaitForChild("MathQuestions"))

-- ==========================================
-- REMOTE EVENTS
-- ==========================================
local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
local AskQuestion = RemoteEvents:WaitForChild("AskQuestion")
local AnswerQuestion = RemoteEvents:WaitForChild("AnswerQuestion")
local SelectDifficulty = RemoteEvents:WaitForChild("SelectDifficulty")
local StartChase = RemoteEvents:WaitForChild("StartChase")
local ShowUI = RemoteEvents:WaitForChild("ShowUI")

-- ==========================================
-- DADOS DOS JOGADORES
-- ==========================================
-- Armazena informações de cada jogador
local PlayerData = {}

--[[
    Estrutura do PlayerData:
    {
        Difficulty = "Easy"/"Medium"/"Hard",
        CurrentQuestion = {...},
        CorrectAnswers = 0,
        WrongAnswers = 0,
        IsBeingChased = false,
        IsInPunishment = false,
        LastQuestionTime = 0
    }
]]

-- ==========================================
-- FUNÇÃO: Inicializar Jogador
-- ==========================================
local function initializePlayer(player)
    print("[GameManager] Inicializando jogador: " .. player.Name)
    
    PlayerData[player.UserId] = {
        Difficulty = nil,           -- Ainda não escolheu
        CurrentQuestion = nil,      -- Pergunta atual
        CorrectAnswers = 0,         -- Acertos
        WrongAnswers = 0,           -- Erros
        IsBeingChased = false,      -- Sendo perseguido?
        IsInPunishment = false,     -- Está no castigo?
        LastQuestionTime = 0        -- Última pergunta
    }
    
    -- Mostra a tela de seleção de dificuldade
    wait(2) -- Espera o jogador carregar
    ShowUI:FireClient(player, "DifficultySelect")
end

-- ==========================================
-- FUNÇÃO: Limpar Dados do Jogador
-- ==========================================
local function cleanupPlayer(player)
    print("[GameManager] Limpando dados do jogador: " .. player.Name)
    PlayerData[player.UserId] = nil
end

-- ==========================================
-- FUNÇÃO: Enviar Pergunta
-- ==========================================
local function sendQuestion(player)
    local data = PlayerData[player.UserId]
    
    if not data or not data.Difficulty then
        warn("[GameManager] Jogador sem dificuldade definida: " .. player.Name)
        return
    end
    
    -- Não envia pergunta se está no castigo ou sendo perseguido
    if data.IsInPunishment or data.IsBeingChased then
        return
    end
    
    -- Gera nova pergunta
    local question = MathQuestions.GenerateQuestion(data.Difficulty)
    data.CurrentQuestion = question
    data.LastQuestionTime = tick()
    
    -- Gera opções de resposta
    local options = MathQuestions.GenerateOptions(question.Answer, 4)
    
    print("[GameManager] Enviando pergunta para " .. player.Name .. ": " .. question.Display)
    
    -- Envia para o cliente
    AskQuestion:FireClient(player, {
        Question = question.Question,
        Display = question.Display,
        Options = options,
        TimeLimit = question.TimeLimit,
        Difficulty = data.Difficulty
    })
end

-- ==========================================
-- FUNÇÃO: Processar Resposta
-- ==========================================
local function processAnswer(player, answer)
    local data = PlayerData[player.UserId]
    
    if not data or not data.CurrentQuestion then
        warn("[GameManager] Resposta sem pergunta ativa: " .. player.Name)
        return
    end
    
    local isCorrect = MathQuestions.CheckAnswer(answer, data.CurrentQuestion.Answer)
    
    if isCorrect then
        -- RESPOSTA CORRETA!
        print("[GameManager] " .. player.Name .. " acertou!")
        data.CorrectAnswers = data.CorrectAnswers + 1
        data.CurrentQuestion = nil
        
        -- Notifica o cliente
        ShowUI:FireClient(player, "CorrectAnswer", {
            Message = GameConfig.Messages.ProfessorCorrectAnswer,
            Score = data.CorrectAnswers
        })
        
        -- Agenda próxima pergunta
        delay(GameConfig.Gameplay.QuestionInterval, function()
            if PlayerData[player.UserId] then
                sendQuestion(player)
            end
        end)
    else
        -- RESPOSTA ERRADA!
        print("[GameManager] " .. player.Name .. " errou! Iniciando perseguição...")
        data.WrongAnswers = data.WrongAnswers + 1
        data.CurrentQuestion = nil
        data.IsBeingChased = true
        
        -- Notifica o cliente
        ShowUI:FireClient(player, "WrongAnswer", {
            Message = GameConfig.Messages.ProfessorWrongAnswer,
            CorrectAnswer = data.CurrentQuestion and data.CurrentQuestion.Answer or "?"
        })
        
        -- Inicia a perseguição do Professor
        StartChase:Fire(player, data.Difficulty)
    end
end

-- ==========================================
-- FUNÇÃO: Processar Timeout
-- ==========================================
local function processTimeout(player)
    local data = PlayerData[player.UserId]
    
    if not data or not data.CurrentQuestion then
        return
    end
    
    print("[GameManager] " .. player.Name .. " não respondeu a tempo!")
    
    -- Timeout conta como erro
    processAnswer(player, nil)
end

-- ==========================================
-- EVENTO: Jogador Selecionou Dificuldade
-- ==========================================
SelectDifficulty.OnServerEvent:Connect(function(player, difficulty)
    local data = PlayerData[player.UserId]
    
    if not data then
        warn("[GameManager] Dados não encontrados para: " .. player.Name)
        return
    end
    
    -- Valida a dificuldade
    if not GameConfig.Difficulties[difficulty] then
        warn("[GameManager] Dificuldade inválida: " .. tostring(difficulty))
        return
    end
    
    print("[GameManager] " .. player.Name .. " selecionou dificuldade: " .. difficulty)
    
    data.Difficulty = difficulty
    
    -- Esconde a tela de seleção e mostra mensagem
    ShowUI:FireClient(player, "GameStart", {
        Message = GameConfig.Messages.ProfessorGreeting,
        Difficulty = GameConfig.Difficulties[difficulty].DisplayName
    })
    
    -- Envia a primeira pergunta após um delay
    delay(5, function()
        if PlayerData[player.UserId] then
            sendQuestion(player)
        end
    end)
end)

-- ==========================================
-- EVENTO: Jogador Respondeu
-- ==========================================
AnswerQuestion.OnServerEvent:Connect(function(player, answer)
    processAnswer(player, answer)
end)

-- ==========================================
-- EVENTOS DE CONEXÃO
-- ==========================================
Players.PlayerAdded:Connect(initializePlayer)
Players.PlayerRemoving:Connect(cleanupPlayer)

-- Inicializa jogadores que já estão no jogo
for _, player in ipairs(Players:GetPlayers()) do
    initializePlayer(player)
end

-- ==========================================
-- API PÚBLICA (para outros scripts)
-- ==========================================
local GameManager = {}

function GameManager.GetPlayerData(player)
    return PlayerData[player.UserId]
end

function GameManager.SetPlayerChasing(player, isChasing)
    local data = PlayerData[player.UserId]
    if data then
        data.IsBeingChased = isChasing
    end
end

function GameManager.SetPlayerInPunishment(player, inPunishment)
    local data = PlayerData[player.UserId]
    if data then
        data.IsInPunishment = inPunishment
        data.IsBeingChased = false
    end
end

function GameManager.ResumeQuestions(player)
    local data = PlayerData[player.UserId]
    if data and not data.IsInPunishment and not data.IsBeingChased then
        delay(3, function()
            sendQuestion(player)
        end)
    end
end

-- Exporta o módulo para uso em BindableEvents
_G.GameManager = GameManager

print("[GameManager] Sistema inicializado com sucesso!")

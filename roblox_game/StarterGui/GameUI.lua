--[[
    ============================================
    GameUI - Interface do Usuário (LocalScript)
    ============================================
    
    ONDE COLOCAR:
    StarterGui → GameUI (ScreenGui) → GameUIScript (LocalScript)
    
    COMO CRIAR:
    1. Clique direito em StarterGui
    2. Insert → ScreenGui
    3. Renomeie para "GameUI"
    4. Clique direito no ScreenGui "GameUI"
    5. Insert → LocalScript
    6. Renomeie para "GameUIScript"
    7. Cole este código
    
    DESCRIÇÃO:
    Este script cria e gerencia toda a interface do jogo:
    - Tela de seleção de dificuldade
    - Interface de perguntas
    - Timer do castigo
    - Mensagens e notificações
]]

-- ==========================================
-- SERVIÇOS DO ROBLOX
-- ==========================================
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

-- ==========================================
-- REFERÊNCIAS
-- ==========================================
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local GameUI = script.Parent -- O ScreenGui

-- ==========================================
-- MÓDULOS
-- ==========================================
local Modules = ReplicatedStorage:WaitForChild("Modules")
local GameConfig = require(Modules:WaitForChild("GameConfig"))

-- ==========================================
-- REMOTE EVENTS
-- ==========================================
local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
local AskQuestion = RemoteEvents:WaitForChild("AskQuestion")
local AnswerQuestion = RemoteEvents:WaitForChild("AnswerQuestion")
local SelectDifficulty = RemoteEvents:WaitForChild("SelectDifficulty")
local UpdateTimer = RemoteEvents:WaitForChild("UpdateTimer")
local ShowUI = RemoteEvents:WaitForChild("ShowUI")
local RequestPurchase = RemoteEvents:WaitForChild("RequestPurchase")

-- ==========================================
-- CONFIGURAÇÕES DE UI
-- ==========================================
local UIConfig = GameConfig.UI

-- ==========================================
-- FRAMES DA INTERFACE
-- ==========================================
local MainFrame = nil
local DifficultyFrame = nil
local QuestionFrame = nil
local PunishmentFrame = nil
local MessageFrame = nil
local ScoreLabel = nil

-- ==========================================
-- VARIÁVEIS DE ESTADO
-- ==========================================
local CurrentQuestionData = nil
local AnswerTimer = nil

-- ==========================================
-- FUNÇÕES UTILITÁRIAS
-- ==========================================

-- Cria um Frame básico
local function createFrame(name, size, position, parent, bgColor)
    local frame = Instance.new("Frame")
    frame.Name = name
    frame.Size = size or UDim2.new(0.5, 0, 0.5, 0)
    frame.Position = position or UDim2.new(0.25, 0, 0.25, 0)
    frame.BackgroundColor3 = bgColor or UIConfig.PrimaryColor
    frame.BorderSizePixel = 0
    frame.Parent = parent or GameUI
    frame.Visible = false
    
    -- Bordas arredondadas
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = frame
    
    return frame
end

-- Cria um botão estilizado
local function createButton(name, text, size, position, parent, bgColor)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = size or UDim2.new(0.8, 0, 0, 50)
    button.Position = position or UDim2.new(0.1, 0, 0.5, 0)
    button.BackgroundColor3 = bgColor or UIConfig.AccentColor
    button.BorderSizePixel = 0
    button.Text = text
    button.TextColor3 = Color3.new(1, 1, 1)
    button.TextSize = UIConfig.FontSize
    button.Font = Enum.Font.GothamBold
    button.Parent = parent
    
    -- Bordas arredondadas
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = button
    
    -- Efeito hover
    button.MouseEnter:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.2), {
            BackgroundColor3 = bgColor:Lerp(Color3.new(1,1,1), 0.2)
        }):Play()
    end)
    
    button.MouseLeave:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.2), {
            BackgroundColor3 = bgColor
        }):Play()
    end)
    
    return button
end

-- Cria um texto
local function createLabel(name, text, size, position, parent, textSize)
    local label = Instance.new("TextLabel")
    label.Name = name
    label.Size = size or UDim2.new(1, 0, 0, 40)
    label.Position = position or UDim2.new(0, 0, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextSize = textSize or UIConfig.FontSize
    label.Font = Enum.Font.Gotham
    label.TextWrapped = true
    label.Parent = parent
    
    return label
end

-- ==========================================
-- CRIAR INTERFACE DE DIFICULDADE
-- ==========================================
local function createDifficultyUI()
    DifficultyFrame = createFrame(
        "DifficultyFrame",
        UDim2.new(0, 400, 0, 450),
        UDim2.new(0.5, -200, 0.5, -225),
        GameUI,
        UIConfig.PrimaryColor
    )
    
    -- Título
    local title = createLabel(
        "Title",
        "🏫 ESCAPE DO PROFESSOR 🏫",
        UDim2.new(1, 0, 0, 50),
        UDim2.new(0, 0, 0, 20),
        DifficultyFrame,
        UIConfig.TitleFontSize
    )
    title.Font = Enum.Font.GothamBlack
    
    -- Subtítulo
    createLabel(
        "Subtitle",
        GameConfig.Messages.SelectDifficulty,
        UDim2.new(0.9, 0, 0, 30),
        UDim2.new(0.05, 0, 0, 80),
        DifficultyFrame,
        UIConfig.FontSize
    )
    
    -- Botões de dificuldade
    local difficulties = {"Easy", "Medium", "Hard"}
    local yPositions = {130, 220, 310}
    
    for i, diff in ipairs(difficulties) do
        local config = GameConfig.Difficulties[diff]
        
        local button = createButton(
            diff .. "Button",
            config.DisplayName,
            UDim2.new(0.8, 0, 0, 60),
            UDim2.new(0.1, 0, 0, yPositions[i]),
            DifficultyFrame,
            config.Color
        )
        
        -- Descrição abaixo do botão
        local desc = createLabel(
            diff .. "Desc",
            config.Description,
            UDim2.new(0.8, 0, 0, 20),
            UDim2.new(0.1, 0, 0, yPositions[i] + 62),
            DifficultyFrame,
            14
        )
        desc.TextColor3 = Color3.new(0.8, 0.8, 0.8)
        
        -- Evento de clique
        button.MouseButton1Click:Connect(function()
            SelectDifficulty:FireServer(diff)
            DifficultyFrame.Visible = false
        end)
    end
end

-- ==========================================
-- CRIAR INTERFACE DE PERGUNTAS
-- ==========================================
local function createQuestionUI()
    QuestionFrame = createFrame(
        "QuestionFrame",
        UDim2.new(0, 500, 0, 400),
        UDim2.new(0.5, -250, 0.5, -200),
        GameUI,
        UIConfig.SecondaryColor
    )
    
    -- Título
    createLabel(
        "Title",
        "📚 RESPONDA RÁPIDO! 📚",
        UDim2.new(1, 0, 0, 40),
        UDim2.new(0, 0, 0, 10),
        QuestionFrame,
        UIConfig.TitleFontSize
    ).Font = Enum.Font.GothamBlack
    
    -- Timer
    local timerLabel = createLabel(
        "TimerLabel",
        "Tempo: 30s",
        UDim2.new(0.4, 0, 0, 30),
        UDim2.new(0.3, 0, 0, 55),
        QuestionFrame,
        18
    )
    timerLabel.TextColor3 = UIConfig.WarningColor
    
    -- Pergunta
    local questionLabel = createLabel(
        "QuestionLabel",
        "Quanto é 2 + 2?",
        UDim2.new(0.9, 0, 0, 60),
        UDim2.new(0.05, 0, 0, 95),
        QuestionFrame,
        24
    )
    questionLabel.Font = Enum.Font.GothamBold
    
    -- Container de opções (2x2)
    local optionsContainer = Instance.new("Frame")
    optionsContainer.Name = "OptionsContainer"
    optionsContainer.Size = UDim2.new(0.9, 0, 0, 200)
    optionsContainer.Position = UDim2.new(0.05, 0, 0, 170)
    optionsContainer.BackgroundTransparency = 1
    optionsContainer.Parent = QuestionFrame
    
    -- Grid layout
    local grid = Instance.new("UIGridLayout")
    grid.CellSize = UDim2.new(0.48, 0, 0.45, 0)
    grid.CellPadding = UDim2.new(0.04, 0, 0.1, 0)
    grid.SortOrder = Enum.SortOrder.LayoutOrder
    grid.Parent = optionsContainer
    
    -- Criar 4 botões de opção
    for i = 1, 4 do
        local optButton = createButton(
            "Option" .. i,
            tostring(i),
            UDim2.new(1, 0, 1, 0),
            UDim2.new(0, 0, 0, 0),
            optionsContainer,
            UIConfig.AccentColor
        )
        optButton.LayoutOrder = i
        optButton.TextSize = 28
        
        optButton.MouseButton1Click:Connect(function()
            if CurrentQuestionData then
                AnswerQuestion:FireServer(tonumber(optButton.Text))
                QuestionFrame.Visible = false
                CurrentQuestionData = nil
            end
        end)
    end
end

-- ==========================================
-- CRIAR INTERFACE DE CASTIGO
-- ==========================================
local function createPunishmentUI()
    PunishmentFrame = createFrame(
        "PunishmentFrame",
        UDim2.new(0, 400, 0, 350),
        UDim2.new(0.5, -200, 0.5, -175),
        GameUI,
        Color3.fromRGB(80, 20, 20)
    )
    
    -- Título
    createLabel(
        "Title",
        "⛔ SALA DO CASTIGO ⛔",
        UDim2.new(1, 0, 0, 50),
        UDim2.new(0, 0, 0, 20),
        PunishmentFrame,
        UIConfig.TitleFontSize
    ).Font = Enum.Font.GothamBlack
    
    -- Mensagem
    createLabel(
        "Message",
        GameConfig.Messages.PunishmentEnter,
        UDim2.new(0.9, 0, 0, 50),
        UDim2.new(0.05, 0, 0, 80),
        PunishmentFrame,
        16
    )
    
    -- Timer grande
    local timerDisplay = createLabel(
        "TimerDisplay",
        "3:00",
        UDim2.new(1, 0, 0, 80),
        UDim2.new(0, 0, 0, 140),
        PunishmentFrame,
        48
    )
    timerDisplay.Font = Enum.Font.GothamBlack
    timerDisplay.TextColor3 = UIConfig.AccentColor
    
    -- Botão de compra
    local buyButton = createButton(
        "BuyButton",
        "💰 Sair por 5 Robux 💰",
        UDim2.new(0.8, 0, 0, 50),
        UDim2.new(0.1, 0, 0, 250),
        PunishmentFrame,
        UIConfig.SuccessColor
    )
    
    buyButton.MouseButton1Click:Connect(function()
        RequestPurchase:FireServer()
    end)
    
    -- Texto informativo
    createLabel(
        "Info",
        "Ou espere o tempo acabar...",
        UDim2.new(1, 0, 0, 30),
        UDim2.new(0, 0, 0, 305),
        PunishmentFrame,
        14
    ).TextColor3 = Color3.new(0.7, 0.7, 0.7)
end

-- ==========================================
-- CRIAR INTERFACE DE MENSAGENS
-- ==========================================
local function createMessageUI()
    MessageFrame = createFrame(
        "MessageFrame",
        UDim2.new(0, 400, 0, 150),
        UDim2.new(0.5, -200, 0.1, 0),
        GameUI,
        UIConfig.PrimaryColor
    )
    
    createLabel(
        "MessageText",
        "Mensagem aqui",
        UDim2.new(0.9, 0, 0.8, 0),
        UDim2.new(0.05, 0, 0.1, 0),
        MessageFrame,
        20
    ).Font = Enum.Font.GothamBold
end

-- ==========================================
-- CRIAR SCORE DISPLAY
-- ==========================================
local function createScoreUI()
    local scoreFrame = createFrame(
        "ScoreFrame",
        UDim2.new(0, 150, 0, 50),
        UDim2.new(0, 20, 0, 20),
        GameUI,
        UIConfig.SecondaryColor
    )
    scoreFrame.Visible = true
    
    ScoreLabel = createLabel(
        "ScoreLabel",
        "⭐ Acertos: 0",
        UDim2.new(1, 0, 1, 0),
        UDim2.new(0, 0, 0, 0),
        scoreFrame,
        18
    )
    ScoreLabel.Font = Enum.Font.GothamBold
end

-- ==========================================
-- FUNÇÕES DE EXIBIÇÃO
-- ==========================================

-- Mostrar pergunta
local function showQuestion(data)
    CurrentQuestionData = data
    
    -- Atualiza a pergunta
    local questionLabel = QuestionFrame:FindFirstChild("QuestionLabel")
    if questionLabel then
        questionLabel.Text = data.Display
    end
    
    -- Atualiza as opções
    local container = QuestionFrame:FindFirstChild("OptionsContainer")
    if container and data.Options then
        for i, option in ipairs(data.Options) do
            local btn = container:FindFirstChild("Option" .. i)
            if btn then
                btn.Text = tostring(option)
            end
        end
    end
    
    -- Inicia timer visual
    local timerLabel = QuestionFrame:FindFirstChild("TimerLabel")
    local timeLeft = data.TimeLimit or 30
    
    if AnswerTimer then
        AnswerTimer:Disconnect()
    end
    
    AnswerTimer = game:GetService("RunService").Heartbeat:Connect(function(dt)
        timeLeft = timeLeft - dt
        if timerLabel then
            timerLabel.Text = "Tempo: " .. math.ceil(timeLeft) .. "s"
            
            if timeLeft <= 10 then
                timerLabel.TextColor3 = UIConfig.AccentColor
            else
                timerLabel.TextColor3 = UIConfig.WarningColor
            end
        end
        
        if timeLeft <= 0 then
            AnswerTimer:Disconnect()
            AnswerQuestion:FireServer(nil) -- Timeout
            QuestionFrame.Visible = false
        end
    end)
    
    QuestionFrame.Visible = true
end

-- Atualizar timer do castigo
local function updatePunishmentTimer(seconds)
    local timerDisplay = PunishmentFrame:FindFirstChild("TimerDisplay")
    if timerDisplay then
        local minutes = math.floor(seconds / 60)
        local secs = seconds % 60
        timerDisplay.Text = string.format("%d:%02d", minutes, secs)
    end
end

-- Mostrar mensagem temporária
local function showMessage(message, duration)
    local msgText = MessageFrame:FindFirstChild("MessageText")
    if msgText then
        msgText.Text = message
    end
    
    MessageFrame.Visible = true
    
    delay(duration or 3, function()
        MessageFrame.Visible = false
    end)
end

-- ==========================================
-- EVENTOS DO SERVIDOR
-- ==========================================

-- Receber pergunta
AskQuestion.OnClientEvent:Connect(function(data)
    showQuestion(data)
end)

-- Atualizar timer
UpdateTimer.OnClientEvent:Connect(function(seconds)
    updatePunishmentTimer(seconds)
end)

-- Mostrar UI específica
ShowUI.OnClientEvent:Connect(function(uiType, data)
    data = data or {}
    
    if uiType == "DifficultySelect" then
        DifficultyFrame.Visible = true
        
    elseif uiType == "GameStart" then
        showMessage(data.Message .. "\nDificuldade: " .. (data.Difficulty or "?"), 4)
        
    elseif uiType == "CorrectAnswer" then
        showMessage("✅ " .. data.Message, 2)
        if ScoreLabel then
            ScoreLabel.Text = "⭐ Acertos: " .. (data.Score or 0)
        end
        
    elseif uiType == "WrongAnswer" then
        showMessage("❌ " .. data.Message .. "\nResposta correta: " .. (data.CorrectAnswer or "?"), 3)
        
    elseif uiType == "Caught" then
        showMessage("😱 " .. data.Message, 2)
        
    elseif uiType == "Punishment" then
        PunishmentFrame.Visible = true
        showMessage(data.Message, 3)
        
    elseif uiType == "Released" then
        PunishmentFrame.Visible = false
        showMessage("🎉 " .. data.Message, 3)
        
    elseif uiType == "Message" then
        showMessage(data.Message, 3)
    end
end)

-- ==========================================
-- INICIALIZAÇÃO
-- ==========================================
local function initialize()
    print("[GameUI] Inicializando interface...")
    
    createDifficultyUI()
    createQuestionUI()
    createPunishmentUI()
    createMessageUI()
    createScoreUI()
    
    print("[GameUI] Interface criada com sucesso!")
end

initialize()

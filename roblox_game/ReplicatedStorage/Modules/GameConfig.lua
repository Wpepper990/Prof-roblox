--[[
    ============================================
    GameConfig - Configurações do Jogo
    ============================================
    
    ONDE COLOCAR:
    ReplicatedStorage → Modules → GameConfig (ModuleScript)
    
    DESCRIÇÃO:
    Este módulo contém todas as configurações do jogo,
    incluindo dificuldades, velocidades e IDs de produtos.
]]

local GameConfig = {}

-- ==========================================
-- CONFIGURAÇÃO DO DEVELOPER PRODUCT
-- ==========================================
-- IMPORTANTE: Substitua este ID pelo ID do seu Developer Product!
-- Para obter o ID:
-- 1. Publique o jogo
-- 2. Vá em create.roblox.com
-- 3. Monetization → Developer Products
-- 4. Crie o produto de 5 Robux
-- 5. Copie o ID e cole aqui
GameConfig.ESCAPE_PRODUCT_ID = 0 -- << SUBSTITUA PELO SEU ID!

-- ==========================================
-- TEMPO DE CASTIGO
-- ==========================================
GameConfig.PUNISHMENT_TIME = 180 -- 3 minutos em segundos

-- ==========================================
-- CONFIGURAÇÕES DE DIFICULDADE
-- ==========================================
GameConfig.Difficulties = {
    -- FÁCIL: Soma e subtração, professor lento
    Easy = {
        Name = "Fácil",
        DisplayName = "🟢 Fácil",
        Description = "Soma e subtração. Professor lento.",
        Operations = {"add", "subtract"},  -- Operações permitidas
        MinNumber = 1,                       -- Número mínimo nas contas
        MaxNumber = 20,                      -- Número máximo nas contas
        ProfessorSpeed = 8,                  -- Velocidade do professor
        TimeToAnswer = 30,                   -- Segundos para responder
        Color = Color3.fromRGB(0, 255, 0)    -- Cor verde
    },
    
    -- MÉDIO: Multiplicação, professor médio
    Medium = {
        Name = "Médio",
        DisplayName = "🟡 Médio",
        Description = "Multiplicação. Professor velocidade média.",
        Operations = {"multiply"},
        MinNumber = 2,
        MaxNumber = 12,
        ProfessorSpeed = 14,
        TimeToAnswer = 25,
        Color = Color3.fromRGB(255, 255, 0)  -- Cor amarela
    },
    
    -- DIFÍCIL: Divisão e contas mistas, professor rápido
    Hard = {
        Name = "Difícil",
        DisplayName = "🔴 Difícil",
        Description = "Divisão e contas mistas. Professor rápido!",
        Operations = {"add", "subtract", "multiply", "divide"},
        MinNumber = 2,
        MaxNumber = 15,
        ProfessorSpeed = 20,
        TimeToAnswer = 20,
        Color = Color3.fromRGB(255, 0, 0)    -- Cor vermelha
    }
}

-- ==========================================
-- MENSAGENS DO JOGO
-- ==========================================
GameConfig.Messages = {
    -- Mensagens do Professor
    ProfessorGreeting = "Olá, aluno! Hora de testar seus conhecimentos!",
    ProfessorWrongAnswer = "ERRADO! Você vai se arrepender!",
    ProfessorCorrectAnswer = "Muito bem! Continue assim!",
    ProfessorCatching = "TE PEGUEI! Para a Sala do Castigo!",
    
    -- Mensagens do Castigo
    PunishmentEnter = "Você foi enviado para a Sala do Castigo!",
    PunishmentEscape = "Você pode esperar 3 minutos ou pagar 5 Robux para sair.",
    PunishmentReleased = "Você foi liberado! Não erre mais!",
    PunishmentPaid = "Pagamento recebido! Você está livre!",
    
    -- Mensagens de Dificuldade
    SelectDifficulty = "Escolha a dificuldade do jogo:"
}

-- ==========================================
-- CONFIGURAÇÕES DE GAMEPLAY
-- ==========================================
GameConfig.Gameplay = {
    -- Distância para o Professor começar a perseguir
    ChaseStartDistance = 50,
    
    -- Distância para o Professor "pegar" o jogador
    CatchDistance = 3,
    
    -- Intervalo entre perguntas (segundos)
    QuestionInterval = 45,
    
    -- Número de respostas corretas para "ganhar" temporariamente
    CorrectAnswersToWin = 5
}

-- ==========================================
-- CONFIGURAÇÕES DE INTERFACE
-- ==========================================
GameConfig.UI = {
    -- Cores da interface
    PrimaryColor = Color3.fromRGB(52, 73, 94),
    SecondaryColor = Color3.fromRGB(44, 62, 80),
    AccentColor = Color3.fromRGB(231, 76, 60),
    SuccessColor = Color3.fromRGB(46, 204, 113),
    WarningColor = Color3.fromRGB(241, 196, 15),
    
    -- Tamanhos
    ButtonHeight = 50,
    FontSize = 18,
    TitleFontSize = 28
}

return GameConfig

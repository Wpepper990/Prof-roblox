--[[
    ============================================
    MathQuestions - Sistema de Perguntas Matemáticas
    ============================================
    
    ONDE COLOCAR:
    ReplicatedStorage → Modules → MathQuestions (ModuleScript)
    
    DESCRIÇÃO:
    Este módulo gera perguntas matemáticas baseadas
    na dificuldade selecionada pelo jogador.
]]

local MathQuestions = {}

-- Importa as configurações
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameConfig = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("GameConfig"))

-- ==========================================
-- FUNÇÃO: Gerar número aleatório
-- ==========================================
local function randomNumber(min, max)
    return math.random(min, max)
end

-- ==========================================
-- FUNÇÃO: Gerar pergunta de SOMA
-- ==========================================
local function generateAddition(config)
    local num1 = randomNumber(config.MinNumber, config.MaxNumber)
    local num2 = randomNumber(config.MinNumber, config.MaxNumber)
    local answer = num1 + num2
    local question = string.format("Quanto é %d + %d?", num1, num2)
    
    return {
        Question = question,
        Answer = answer,
        Operation = "add",
        Display = num1 .. " + " .. num2 .. " = ?"
    }
end

-- ==========================================
-- FUNÇÃO: Gerar pergunta de SUBTRAÇÃO
-- ==========================================
local function generateSubtraction(config)
    local num1 = randomNumber(config.MinNumber, config.MaxNumber)
    local num2 = randomNumber(config.MinNumber, config.MaxNumber)
    
    -- Garante que o resultado não seja negativo
    if num1 < num2 then
        num1, num2 = num2, num1
    end
    
    local answer = num1 - num2
    local question = string.format("Quanto é %d - %d?", num1, num2)
    
    return {
        Question = question,
        Answer = answer,
        Operation = "subtract",
        Display = num1 .. " - " .. num2 .. " = ?"
    }
end

-- ==========================================
-- FUNÇÃO: Gerar pergunta de MULTIPLICAÇÃO
-- ==========================================
local function generateMultiplication(config)
    local num1 = randomNumber(config.MinNumber, config.MaxNumber)
    local num2 = randomNumber(config.MinNumber, config.MaxNumber)
    local answer = num1 * num2
    local question = string.format("Quanto é %d × %d?", num1, num2)
    
    return {
        Question = question,
        Answer = answer,
        Operation = "multiply",
        Display = num1 .. " × " .. num2 .. " = ?"
    }
end

-- ==========================================
-- FUNÇÃO: Gerar pergunta de DIVISÃO
-- ==========================================
local function generateDivision(config)
    -- Para divisão, geramos o resultado primeiro para garantir divisão exata
    local answer = randomNumber(config.MinNumber, config.MaxNumber)
    local num2 = randomNumber(2, math.min(10, config.MaxNumber)) -- Divisor
    local num1 = answer * num2 -- Dividendo
    
    local question = string.format("Quanto é %d ÷ %d?", num1, num2)
    
    return {
        Question = question,
        Answer = answer,
        Operation = "divide",
        Display = num1 .. " ÷ " .. num2 .. " = ?"
    }
end

-- ==========================================
-- TABELA DE GERADORES
-- ==========================================
local generators = {
    add = generateAddition,
    subtract = generateSubtraction,
    multiply = generateMultiplication,
    divide = generateDivision
}

-- ==========================================
-- FUNÇÃO PRINCIPAL: Gerar Pergunta
-- ==========================================
--[[
    Gera uma pergunta matemática baseada na dificuldade.
    
    Parâmetros:
    - difficultyName: "Easy", "Medium" ou "Hard"
    
    Retorna:
    - Tabela com Question, Answer, Operation e Display
]]
function MathQuestions.GenerateQuestion(difficultyName)
    -- Obtém a configuração da dificuldade
    local config = GameConfig.Difficulties[difficultyName]
    
    if not config then
        warn("[MathQuestions] Dificuldade inválida: " .. tostring(difficultyName))
        config = GameConfig.Difficulties.Easy -- Fallback para Fácil
    end
    
    -- Escolhe uma operação aleatória das permitidas
    local operations = config.Operations
    local chosenOperation = operations[randomNumber(1, #operations)]
    
    -- Gera a pergunta usando o gerador apropriado
    local generator = generators[chosenOperation]
    
    if generator then
        local questionData = generator(config)
        questionData.Difficulty = difficultyName
        questionData.TimeLimit = config.TimeToAnswer
        return questionData
    else
        warn("[MathQuestions] Operação inválida: " .. tostring(chosenOperation))
        return generateAddition(config) -- Fallback para soma
    end
end

-- ==========================================
-- FUNÇÃO: Verificar Resposta
-- ==========================================
--[[
    Verifica se a resposta do jogador está correta.
    
    Parâmetros:
    - playerAnswer: número respondido pelo jogador
    - correctAnswer: resposta correta
    
    Retorna:
    - true se correto, false se errado
]]
function MathQuestions.CheckAnswer(playerAnswer, correctAnswer)
    -- Converte para número caso seja string
    local numAnswer = tonumber(playerAnswer)
    
    if numAnswer == nil then
        return false
    end
    
    return numAnswer == correctAnswer
end

-- ==========================================
-- FUNÇÃO: Gerar Opções de Resposta
-- ==========================================
--[[
    Gera opções de múltipla escolha para a pergunta.
    Útil para interface mais amigável.
    
    Parâmetros:
    - correctAnswer: resposta correta
    - numOptions: quantas opções gerar (padrão 4)
    
    Retorna:
    - Tabela com as opções embaralhadas
]]
function MathQuestions.GenerateOptions(correctAnswer, numOptions)
    numOptions = numOptions or 4
    local options = {correctAnswer}
    
    -- Gera opções incorretas próximas da resposta correta
    while #options < numOptions do
        local offset = randomNumber(-10, 10)
        if offset == 0 then offset = 1 end
        
        local wrongAnswer = correctAnswer + offset
        
        -- Evita números negativos e duplicatas
        if wrongAnswer >= 0 then
            local isDuplicate = false
            for _, opt in ipairs(options) do
                if opt == wrongAnswer then
                    isDuplicate = true
                    break
                end
            end
            
            if not isDuplicate then
                table.insert(options, wrongAnswer)
            end
        end
    end
    
    -- Embaralha as opções
    for i = #options, 2, -1 do
        local j = randomNumber(1, i)
        options[i], options[j] = options[j], options[i]
    end
    
    return options
end

-- ==========================================
-- FUNÇÃO: Obter Dica
-- ==========================================
--[[
    Retorna uma dica para a pergunta.
    
    Parâmetros:
    - questionData: dados da pergunta
    
    Retorna:
    - String com a dica
]]
function MathQuestions.GetHint(questionData)
    local hints = {
        add = "Dica: Some os dois números!",
        subtract = "Dica: Subtraia o segundo número do primeiro!",
        multiply = "Dica: Multiplique os dois números!",
        divide = "Dica: Divida o primeiro número pelo segundo!"
    }
    
    return hints[questionData.Operation] or "Pense com calma!"
end

return MathQuestions

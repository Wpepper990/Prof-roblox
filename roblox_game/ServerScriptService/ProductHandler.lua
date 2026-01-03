--[[
    ============================================
    ProductHandler - Handler de Developer Products
    ============================================
    
    ONDE COLOCAR:
    ServerScriptService → ProductHandler (Script)
    
    DESCRIÇÃO:
    Este script gerencia compras de Developer Products:
    - Processa a compra de "Sair do Castigo" (5 Robux)
    - Valida e confirma transações
    
    IMPORTANTE:
    Antes de usar, você precisa:
    1. Publicar o jogo no Roblox
    2. Criar um Developer Product de 5 Robux
    3. Copiar o ID do produto
    4. Atualizar o GameConfig.ESCAPE_PRODUCT_ID
]]

-- ==========================================
-- SERVIÇOS DO ROBLOX
-- ==========================================
local MarketplaceService = game:GetService("MarketplaceService")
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
local ReleasePunishment = RemoteEvents:WaitForChild("ReleasePunishment")
local ShowUI = RemoteEvents:WaitForChild("ShowUI")

-- ==========================================
-- ID DO PRODUTO
-- ==========================================
local ESCAPE_PRODUCT_ID = GameConfig.ESCAPE_PRODUCT_ID

-- ==========================================
-- FUNÇÃO: Processar Compra
-- ==========================================
--[[
    Esta função é chamada automaticamente pelo Roblox
    quando um jogador tenta comprar um Developer Product.
    
    IMPORTANTE: 
    - Deve retornar Enum.ProductPurchaseDecision.PurchaseGranted se a compra foi processada
    - Deve retornar Enum.ProductPurchaseDecision.NotProcessedYet se houve erro
]]
local function processReceipt(receiptInfo)
    -- Informações do recibo
    local playerId = receiptInfo.PlayerId
    local productId = receiptInfo.ProductId
    local purchaseId = receiptInfo.PurchaseId
    
    print("[ProductHandler] Processando compra:")
    print("  - Jogador ID: " .. playerId)
    print("  - Produto ID: " .. productId)
    print("  - Compra ID: " .. purchaseId)
    
    -- Encontra o jogador
    local player = Players:GetPlayerByUserId(playerId)
    
    if not player then
        -- Jogador saiu do jogo durante a compra
        warn("[ProductHandler] Jogador não encontrado: " .. playerId)
        return Enum.ProductPurchaseDecision.NotProcessedYet
    end
    
    -- Verifica qual produto foi comprado
    if productId == ESCAPE_PRODUCT_ID then
        -- ==========================================
        -- PRODUTO: Sair do Castigo
        -- ==========================================
        print("[ProductHandler] Produto: Sair do Castigo")
        
        -- Verifica se o jogador está no castigo
        local isInPunishment = false
        
        if _G.PunishmentSystem then
            isInPunishment = _G.PunishmentSystem.IsInPunishment(player)
        end
        
        if isInPunishment then
            -- Libera o jogador do castigo
            ReleasePunishment:Fire(player, "paid")
            print("[ProductHandler] Jogador liberado do castigo: " .. player.Name)
            
            return Enum.ProductPurchaseDecision.PurchaseGranted
        else
            -- Jogador não está no castigo, mas comprou mesmo assim
            -- Ainda concedemos a compra (o Robux não é devolvido)
            warn("[ProductHandler] Jogador comprou mas não está no castigo")
            
            ShowUI:FireClient(player, "Message", {
                Message = "Você não está na Sala do Castigo!",
                Type = "warning"
            })
            
            return Enum.ProductPurchaseDecision.PurchaseGranted
        end
    else
        -- Produto desconhecido
        warn("[ProductHandler] Produto desconhecido: " .. productId)
        return Enum.ProductPurchaseDecision.NotProcessedYet
    end
end

-- ==========================================
-- REGISTRA O CALLBACK DE COMPRA
-- ==========================================
MarketplaceService.ProcessReceipt = processReceipt

-- ==========================================
-- FUNÇÃO: Solicitar Compra
-- ==========================================
--[[
    Chame esta função para abrir a janela de compra
    do Developer Product para um jogador.
]]
local function promptPurchase(player)
    if ESCAPE_PRODUCT_ID == 0 then
        warn("[ProductHandler] ESCAPE_PRODUCT_ID não configurado!")
        ShowUI:FireClient(player, "Message", {
            Message = "Sistema de pagamento não configurado. Aguarde 3 minutos.",
            Type = "error"
        })
        return
    end
    
    print("[ProductHandler] Solicitando compra para: " .. player.Name)
    
    -- Abre a janela de compra do Roblox
    MarketplaceService:PromptProductPurchase(player, ESCAPE_PRODUCT_ID)
end

-- ==========================================
-- REMOTE EVENT PARA SOLICITAR COMPRA
-- ==========================================
-- Cria um RemoteEvent para o cliente solicitar a compra
local RequestPurchase = Instance.new("RemoteEvent")
RequestPurchase.Name = "RequestPurchase"
RequestPurchase.Parent = RemoteEvents

RequestPurchase.OnServerEvent:Connect(function(player)
    -- Verifica se o jogador está no castigo
    if _G.PunishmentSystem and _G.PunishmentSystem.IsInPunishment(player) then
        promptPurchase(player)
    else
        ShowUI:FireClient(player, "Message", {
            Message = "Você não está na Sala do Castigo!",
            Type = "warning"
        })
    end
end)

-- ==========================================
-- VERIFICAÇÃO DE CONFIGURAÇÃO
-- ==========================================
if ESCAPE_PRODUCT_ID == 0 then
    warn("==============================================")
    warn("[ProductHandler] ATENÇÃO!")
    warn("O ESCAPE_PRODUCT_ID não foi configurado!")
    warn("Para ativar o sistema de pagamento:")
    warn("1. Publique o jogo")
    warn("2. Crie um Developer Product de 5 Robux")
    warn("3. Atualize GameConfig.ESCAPE_PRODUCT_ID")
    warn("==============================================")
else
    print("[ProductHandler] Sistema configurado com Product ID: " .. ESCAPE_PRODUCT_ID)
end

print("[ProductHandler] Sistema inicializado com sucesso!")

local QBCore = exports['qb-core']:GetCoreObject()

-- ========================================
-- FUNÇÃO DE DEBUG SERVER
-- ========================================
local function DebugPrint(...)
    if Config.Debug then
        print("^3[DRUG SALE SERVER DEBUG]^7", ...)
    end
end

-- ========================================
-- CONTAR POLICIAIS ONLINE
-- ========================================
local function GetPoliceCount()
    local amount = 0
    local players = QBCore.Functions.GetQBPlayers()
    
    for _, Player in pairs(players) do
        if Player.PlayerData.job.name == "police" and Player.PlayerData.job.onduty then
            amount = amount + 1
        end
    end
    
    DebugPrint("Policiais online:", amount)
    return amount
end

-- ========================================
-- CALLBACK: VERIFICAR NÚMERO DE POLICIAIS
-- ========================================
QBCore.Functions.CreateCallback('drugsale:server:checkPolice', function(source, cb)
    local policeCount = GetPoliceCount()
    local enoughPolice = policeCount >= Config.MinPoliceOnline
    
    DebugPrint("Verificando policiais para source:", source, "| Resultado:", enoughPolice)
    cb(enoughPolice)
end)

-- ========================================
-- OBTER DROGA ALEATÓRIA DO INVENTÁRIO
-- ========================================
local function GetRandomDrugFromInventory(source)
    DebugPrint("========================================")
    DebugPrint("Buscando drogas no inventário do player:", source)
    
    local availableDrugs = {}
    
    -- Verificar quais drogas o jogador possui usando ox_inventory
    for _, drug in pairs(Config.DrugItems) do
        local itemCount = exports.ox_inventory:GetItemCount(source, drug.item)
        
        DebugPrint("Verificando item:", drug.item, "| Quantidade encontrada:", itemCount)
        
        if itemCount and itemCount > 0 then
            table.insert(availableDrugs, {
                itemData = drug,
                currentAmount = itemCount
            })
            DebugPrint("✓ Droga disponível:", drug.item, "| Quantidade:", itemCount)
        end
    end
    
    if #availableDrugs == 0 then
        DebugPrint("✗ Nenhuma droga disponível no inventário")
        return nil
    end
    
    -- Selecionar droga aleatória
    local selectedDrug = availableDrugs[math.random(1, #availableDrugs)]
    DebugPrint("✓ Droga selecionada para venda:", selectedDrug.itemData.item)
    
    return selectedDrug
end

-- ========================================
-- CALCULAR VALORES DA VENDA
-- ========================================
local function CalculateSale(drugConfig, maxAmount)
    local amount = math.random(drugConfig.minAmount, math.min(drugConfig.maxAmount, maxAmount))
    local pricePerUnit = math.random(drugConfig.minPrice, drugConfig.maxPrice)
    local totalPrice = amount * pricePerUnit
    
    DebugPrint("========================================")
    DebugPrint("Calculando venda:")
    DebugPrint("- Item:", drugConfig.item)
    DebugPrint("- Quantidade:", amount)
    DebugPrint("- Preço unitário: $" .. pricePerUnit)
    DebugPrint("- Preço total: $" .. totalPrice)
    DebugPrint("========================================")
    
    return amount, totalPrice
end

-- ========================================
-- PROCESSAR VENDA DE DROGAS
-- ========================================
RegisterNetEvent('drugsale:server:sellDrugs', function(pedNetId)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    
    DebugPrint("========================================")
    DebugPrint("INICIANDO PROCESSO DE VENDA")
    DebugPrint("Player ID:", src)
    
    if not Player then
        DebugPrint("✗ ERRO: Player não encontrado:", src)
        return
    end
    
    DebugPrint("✓ Player encontrado:", Player.PlayerData.name)
    
    -- Obter droga aleatória do inventário
    local selectedDrug = GetRandomDrugFromInventory(src)
    
    if not selectedDrug then
        DebugPrint("✗ Nenhuma droga para vender")
        TriggerClientEvent('QBCore:Notify', src, Config.Texts.no_drugs, 'error')
        return
    end
    
    local drugConfig = selectedDrug.itemData
    local currentAmount = selectedDrug.currentAmount
    
    DebugPrint("✓ Droga selecionada:", drugConfig.item, "| Disponível:", currentAmount)
    
    -- Calcular venda
    local sellAmount, totalPrice = CalculateSale(drugConfig, currentAmount)
    
    DebugPrint("Tentando remover item:", drugConfig.item, "| Quantidade:", sellAmount)
    
    -- Remover droga do inventário usando ox_inventory
    local itemRemoved = exports.ox_inventory:RemoveItem(src, drugConfig.item, sellAmount)
    
    if not itemRemoved then
        DebugPrint("✗ ERRO: Falha ao remover item do inventário")
        TriggerClientEvent('QBCore:Notify', src, 'Erro ao processar venda!', 'error')
        return
    end
    
    DebugPrint("✓ Item removido com sucesso:", drugConfig.item, "x" .. sellAmount)
    
    Wait(100) -- Pequeno delay para garantir sincronização
    
    -- Adicionar dinheiro sujo usando ox_inventory
    DebugPrint("Tentando adicionar dinheiro sujo:", Config.BlackMoneyItem, "| Quantidade: $" .. totalPrice)
    
    local moneyAdded = exports.ox_inventory:AddItem(src, Config.BlackMoneyItem, totalPrice)
    
    if not moneyAdded then
        DebugPrint("✗ ERRO: Falha ao adicionar dinheiro sujo - devolvendo itens")
        exports.ox_inventory:AddItem(src, drugConfig.item, sellAmount)
        TriggerClientEvent('QBCore:Notify', src, 'Erro ao receber pagamento! Itens devolvidos.', 'error')
        return
    end
    
    DebugPrint("✓ Dinheiro sujo adicionado com sucesso: $" .. totalPrice)
    
    -- Notificar sucesso
    local successMsg = string.format(
        Config.Texts.sale_success,
        drugConfig.label,
        sellAmount,
        totalPrice
    )
    
    DebugPrint("✓ VENDA CONCLUÍDA COM SUCESSO!")
    DebugPrint("========================================")
    
    TriggerClientEvent('QBCore:Notify', src, successMsg, 'success', 5000)
    
    -- Log detalhado da venda
    print(string.format(
        "^2[VENDA DE DROGAS]^7 Player: ^3%s^7 [^3%s^7] | Item: ^3%s^7 x^3%s^7 | Recebido: ^2$%s^7 (dinheiro sujo)",
        Player.PlayerData.name,
        src,
        drugConfig.item,
        sellAmount,
        totalPrice
    ))
end)

-- ========================================
-- LOG DE INICIALIZAÇÃO
-- ========================================
CreateThread(function()
    Wait(1000)
    print("^2========================================^7")
    print("^2[DRUG SALE]^7 Sistema de Venda de Drogas Iniciado!")
    print("^3Itens configurados:^7", #Config.DrugItems)
    
    for i, drug in ipairs(Config.DrugItems) do
        print(string.format("  ^3%d.^7 %s (^3%s^7) - $%d~$%d", 
            i, drug.label, drug.item, drug.minPrice, drug.maxPrice))
    end
    
    print("^3Policiais mínimos:^7", Config.MinPoliceOnline)
    print("^3Chance de polícia:^7", Config.PoliceChance .. "%")
    print("^3Cooldown:^7", Config.SellCooldown / 1000 .. " segundos")
    print("^3Item de pagamento:^7", Config.BlackMoneyItem)
    print("^3Debug mode:^7", Config.Debug and "^2ATIVO^7" or "^1DESATIVADO^7")
    print("^2========================================^7")
end)
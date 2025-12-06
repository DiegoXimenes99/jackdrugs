local QBCore = exports['qb-core']:GetCoreObject()
local cooldownActive = false
local usedPeds = {} -- Tabela de peds já usados

-- ========================================
-- FUNÇÃO DE DEBUG
-- ========================================
local function DebugPrint(...)
    if Config.Debug then
        print("^3[DRUG SALE DEBUG]^7", ...)
    end
end

-- ========================================
-- VERIFICAR SE O PED JÁ FOI USADO
-- ========================================
local function IsPedUsed(ped)
    return usedPeds[ped] ~= nil
end

-- ========================================
-- MARCAR PED COMO USADO
-- ========================================
local function MarkPedAsUsed(ped)
    usedPeds[ped] = true
    DebugPrint("PED marcado como usado:", ped)
end

-- ========================================
-- VERIFICAR SE JOGADOR TEM DROGAS
-- ========================================
local function HasDrugsToSell()
    DebugPrint("Verificando se jogador tem drogas...")
    
    for _, drug in pairs(Config.DrugItems) do
        local itemCount = exports.ox_inventory:Search('count', drug.item)
        DebugPrint("Checando item:", drug.item, "| Quantidade:", itemCount)
        
        if itemCount and itemCount > 0 then
            DebugPrint("Jogador tem:", drug.item, "x" .. itemCount)
            return true
        end
    end
    
    DebugPrint("Jogador não tem drogas")
    return false
end

-- ========================================
-- VERIFICAR DISTÂNCIA DO PED
-- ========================================
local function IsPlayerNearPed(ped)
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local pedCoords = GetEntityCoords(ped)
    local distance = #(playerCoords - pedCoords)
    
    DebugPrint("Distância do ped:", distance)
    return distance <= Config.SellDistance
end

-- ========================================
-- ENVIAR ALERTA PARA POLÍCIA
-- ========================================
local function SendPoliceAlert()
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    
    DebugPrint("Enviando alerta para polícia...")
    
    exports['ps-dispatch']:CustomAlert({
        coords = coords,
        message = Config.Texts.police_notify,
        dispatchCode = Config.DispatchCode,
        codeName = Config.DispatchName,
        icon = Config.DispatchIcon,
        priority = Config.DispatchPriority,
        duration = Config.DispatchDuration,
        sound = "Lose_1st",
    })
end

-- ========================================
-- TENTAR VENDER DROGAS
-- ========================================
local function TrySellDrugs(data)
    local ped = data.entity
    
    DebugPrint("========================================")
    DebugPrint("Tentando vender para PED:", ped)
    
    -- Verificar se o ped já foi usado
    if IsPedUsed(ped) then
        DebugPrint("PED já comprou recentemente")
        QBCore.Functions.Notify(Config.Texts.ped_already_bought, 'error')
        return
    end
    
    -- Verificar cooldown
    if cooldownActive then
        DebugPrint("Cooldown ativo")
        QBCore.Functions.Notify(Config.Texts.cooldown_active, 'error')
        return
    end
    
    -- Verificar se tem drogas
    if not HasDrugsToSell() then
        DebugPrint("Sem drogas no inventário")
        QBCore.Functions.Notify(Config.Texts.no_drugs, 'error')
        return
    end
    
    -- Verificar distância
    if not IsPlayerNearPed(ped) then
        DebugPrint("Muito longe do PED")
        QBCore.Functions.Notify(Config.Texts.too_far, 'error')
        return
    end
    
    -- Verificar número de policiais
    QBCore.Functions.TriggerCallback('drugsale:server:checkPolice', function(enoughPolice)
        if not enoughPolice then
            DebugPrint("Policiais insuficientes")
            QBCore.Functions.Notify(string.format(Config.Texts.min_police, Config.MinPoliceOnline), 'error')
            return
        end
        
        DebugPrint("Iniciando venda...")
        
        -- Marcar ped como usado
        MarkPedAsUsed(ped)
        
        -- Animação de negociação
        local playerPed = PlayerPedId()
        
        -- Virar para o ped
        TaskTurnPedToFaceEntity(playerPed, ped, 1000)
        Wait(1000)
        
        -- Fazer o ped olhar para o jogador
        TaskTurnPedToFaceEntity(ped, playerPed, 1000)
        Wait(500)
        
        -- Carregar animação de fumar
        local animDict = "amb@world_human_smoking@male@male_a@enter"
        RequestAnimDict(animDict)
        while not HasAnimDictLoaded(animDict) do
            Wait(10)
        end
        
        DebugPrint("Executando animação de fumar...")
        
        -- Player fuma enquanto negocia
        TaskPlayAnim(playerPed, animDict, "enter", 8.0, 8.0, -1, 49, 0, false, false, false)
        
        -- Ped faz animação de pensar/observar
        TaskPlayAnim(ped, "random@shop_tattoo", "_idle_a", 8.0, 8.0, 3000, 1, 0, false, false, false)
        
        Wait(3000)
        
        -- Verificar se o ped aceita
        local accepted = math.random(1, 100) <= 70 -- 70% de chance de aceitar
        
        if not accepted then
            DebugPrint("PED recusou a oferta")
            
            -- Para a animação
            ClearPedTasks(playerPed)
            ClearPedTasks(ped)
            
            -- Ped faz gesto de recusa
            TaskPlayAnim(ped, "gestures@m@standing@casual", "gesture_no_way", 8.0, 8.0, 2000, 0, 0, false, false, false)
            
            QBCore.Functions.Notify(Config.Texts.ped_not_interested, 'error')
            
            -- Cooldown menor em recusa (5 segundos)
            cooldownActive = true
            SetTimeout(5000, function()
                cooldownActive = false
                DebugPrint("Cooldown desativado")
            end)
            return
        end
        
        DebugPrint("PED aceitou a oferta")
        
        -- Para a animação anterior
        ClearPedTasks(playerPed)
        ClearPedTasks(ped)
        
        -- Animação de troca (handshake)
        local animDict2 = "mp_ped_interaction"
        RequestAnimDict(animDict2)
        while not HasAnimDictLoaded(animDict2) do
            Wait(10)
        end
        
        -- Player entrega a droga
        TaskPlayAnim(playerPed, animDict2, "handshake_guy_a", 8.0, 8.0, 3000, 0, 0, false, false, false)
        TaskPlayAnim(ped, animDict2, "handshake_guy_b", 8.0, 8.0, 3000, 0, 0, false, false, false)
        
        Wait(1500)
        
        QBCore.Functions.Notify(Config.Texts.ped_accepted, 'success')
        
        -- Processar venda no servidor
        TriggerServerEvent('drugsale:server:sellDrugs', PedToNet(ped))
        
        -- Chance de chamar polícia
        if math.random(1, 100) <= Config.PoliceChance then
            DebugPrint("Polícia foi alertada!")
            SendPoliceAlert()
        else
            DebugPrint("Polícia não foi alertada")
        end
        
        -- Ativar cooldown
        cooldownActive = true
        SetTimeout(Config.SellCooldown, function()
            cooldownActive = false
            DebugPrint("Cooldown desativado")
        end)
        
        -- Remover ped da lista de usados após 10 minutos
        SetTimeout(600000, function()
            usedPeds[ped] = nil
            DebugPrint("PED removido da lista de usados:", ped)
        end)
    end)
end

-- ========================================
-- VERIFICAR SE É UM PED VÁLIDO
-- ========================================
local function IsValidPed(entity)
    if not DoesEntityExist(entity) then return false end
    if not IsPedHuman(entity) then return false end
    if IsPedAPlayer(entity) then return false end
    if IsPedDeadOrDying(entity, true) then return false end
    if IsPedInAnyVehicle(entity, false) then return false end
    
    -- Verificar se é um ped de polícia ou EMS
    local pedType = GetPedType(entity)
    if pedType == 6 then return false end -- Cop
    
    return true
end

-- ========================================
-- CONFIGURAR OX_TARGET PARA PEDS
-- ========================================
CreateThread(function()
    DebugPrint("========================================")
    DebugPrint("Iniciando sistema de venda de drogas...")
    DebugPrint("========================================")
    
    exports.ox_target:addGlobalPed({
        {
            name = 'sell_drugs',
            icon = Config.Texts.target_icon,
            label = Config.Texts.target_label,
            distance = Config.TargetDistance,
            onSelect = function(data)
                TrySellDrugs(data)
            end,
            canInteract = function(entity, distance, coords, name, bone)
                if not IsValidPed(entity) then 
                    return false 
                end
                
                if IsPedUsed(entity) then
                    return false
                end
                
                return true
            end
        }
    })
    
    DebugPrint("ox_target configurado para venda de drogas")
end)

-- ========================================
-- LIMPAR TABELA DE PEDS USADOS AO SAIR
-- ========================================
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        usedPeds = {}
        DebugPrint("Recurso parado, limpando dados...")
    end
end)
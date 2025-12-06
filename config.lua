Config = {}

-- ========================================
-- CONFIGURAÇÕES GERAIS
-- ========================================

Config.Debug = true -- Ativa prints de debug no console (F8)

-- ========================================
-- CONFIGURAÇÕES DE VENDA
-- ========================================

Config.SellCooldown = 120000 -- Tempo em ms entre vendas (120000 = 2 minutos)
Config.PoliceChance = 100 -- Chance % de chamar a polícia (0-100)
Config.MinPoliceOnline = 0 -- Número mínimo de policiais online para vender

-- ========================================
-- ITENS PARA VENDA
-- ========================================
-- Configuração:
-- item = Nome do item no inventário
-- label = Nome que aparece para o jogador
-- minPrice = Preço mínimo de venda
-- maxPrice = Preço máximo de venda
-- minAmount = Quantidade mínima vendida por vez
-- maxAmount = Quantidade máxima vendida por vez

Config.DrugItems = {
    {
        item = "joint",
        label = "Baseado",
        minPrice = 50,
        maxPrice = 100,
        minAmount = 1,
        maxAmount = 3
    },
    {
        item = "coke_baggy",
        label = "Cocaína",
        minPrice = 150,
        maxPrice = 250,
        minAmount = 1,
        maxAmount = 2
    },
    {
        item = "weed_baggy",
        label = "Maconha",
        minPrice = 80,
        maxPrice = 150,
        minAmount = 1,
        maxAmount = 3
    },
    {
        item = "meth_baggy",
        label = "Metanfetamina",
        minPrice = 200,
        maxPrice = 350,
        minAmount = 1,
        maxAmount = 2
    },
    -- ADICIONE MAIS ITENS AQUI SEGUINDO O MESMO FORMATO
    -- {
    --     item = "nome_do_item",
    --     label = "Nome Exibido",
    --     minPrice = 100,
    --     maxPrice = 200,
    --     minAmount = 1,
    --     maxAmount = 5
    -- },
}

-- ========================================
-- CONFIGURAÇÕES DE DINHEIRO SUJO
-- ========================================

Config.BlackMoneyItem = "black_money" -- Nome do item de dinheiro sujo no inventário

-- ========================================
-- CONFIGURAÇÕES DE PED (NPC)
-- ========================================

Config.PedModels = {
    "a_m_m_skater_01",
    "a_m_y_skater_01",
    "a_m_y_skater_02",
    "a_m_m_bevhills_02",
    "a_m_y_bevhills_01",
    "a_f_y_bevhills_01",
    "a_m_y_downtown_01",
    "a_f_y_tourist_01",
    "a_m_y_tourist_01",
}

Config.PedBlacklist = {} -- Lista de peds já usados (não editar)

-- ========================================
-- TEXTOS E MENSAGENS
-- ========================================

Config.Texts = {
    target_label = "Oferecer Drogas",
    target_icon = "fas fa-cannabis",
    
    -- Notificações
    no_drugs = "Você não tem drogas para vender!",
    ped_already_bought = "Este cliente já comprou de você recentemente!",
    ped_not_interested = "A pessoa não está interessada...",
    ped_accepted = "A pessoa aceitou a oferta!",
    sale_success = "Você vendeu %s x%s por $%s (dinheiro sujo)",
    cooldown_active = "Aguarde um pouco antes de vender novamente!",
    too_far = "Você está muito longe do cliente!",
    min_police = "Não há policiais suficientes na cidade! (Mínimo: %s)",
    
    -- Alerta para polícia (ps-dispatch)
    police_notify = "Venda de drogas suspeita relatada",
}

-- ========================================
-- CONFIGURAÇÕES DE DISTÂNCIA
-- ========================================

Config.SellDistance = 3.0 -- Distância máxima para vender (metros)
Config.TargetDistance = 2.5 -- Distância para aparecer o ox_target (metros)

-- ========================================
-- CONFIGURAÇÕES DO PS-DISPATCH
-- ========================================

Config.DispatchCode = "10-31" -- Código do dispatch
Config.DispatchName = "Venda de Drogas" -- Nome do evento
Config.DispatchIcon = "cannabis" -- Ícone (Font Awesome)
Config.DispatchPriority = 2 -- 1 = Alta, 2 = Média, 3 = Baixa
Config.DispatchDuration = 5000 -- Duração do alerta em ms
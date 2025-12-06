# 💊 Sistema de Venda de Drogas - FiveM

Sistema completo de venda de drogas para servidores FiveM usando **QBCore**, **ox_inventory**, **ox_target** e **ps-dispatch**. um sistema simples, mas com interação e animações

---

## 📋 Índice

- [Características](#-características)
- [Dependências](#-dependências)
- [Instalação](#-instalação)
- [Configuração](#-configuração)
- [Como Usar](#-como-usar)
- [Funções Principais](#-funções-principais)
- [Debugging](#-debugging)
- [Suporte](#-suporte)

---

## ✨ Características

- ✅ **Sistema de venda realista** com NPCs aleatórios
- ✅ **Animações imersivas** (jogador fumando, aperto de mão, gestos)
- ✅ **Preços dinâmicos** (min/max configurável por item)
- ✅ **Quantidade aleatória** por venda
- ✅ **Sistema anti-spam** - não vende para o mesmo NPC duas vezes
- ✅ **Cooldown entre vendas** (10 segundos padrão)
- ✅ **Integração com ps-dispatch** - chance de alertar a polícia
- ✅ **Verificação de policiais online** (configurável)
- ✅ **Pagamento em dinheiro sujo** (black_money)
- ✅ **Sistema de debug completo** para facilitar troubleshooting
- ✅ **Totalmente configurável** via config.lua

---

## 🔧 Dependências

### Obrigatórias:
- [qb-core](https://github.com/qbcore-framework/qb-core) - Framework base
- [ox_inventory](https://github.com/overextended/ox_inventory) - Sistema de inventário
- [ox_target](https://github.com/overextended/ox_target) - Sistema de interação
- [ps-dispatch](https://github.com/Project-Sloth/ps-dispatch) - Sistema de alertas policiais

## Imagens / GIFs
![gif in-game](https://media4.giphy.com/media/v1.Y2lkPTc5MGI3NjExaGxqejI3OG05dGo2MXhmZ3c3cDkzYjZ0anQ0cjdobmNnbWRwMGttYyZlcD12MV9pbnRlcm5hbF9naWZfYnlfaWQmY3Q9Zw/gDyZB12kBPflGcUXfW/giphy.gif)
![Imagem da venda](https://prnt.sc/-pR4rY7noOL8)
![Imagem da notificação](https://prnt.sc/TK2OHC588Y6-)

---

## 📦 Instalação

### 1. Download e Extração
```bash
# Baixe o script e extraia para sua pasta de resources
[sua_pasta]/resources/[seus_scripts]/drugsale/
```

### 2. Estrutura de Arquivos
```
drugsale/
├── fxmanifest.lua
├── config.lua
├── client.lua
├── server.lua
└── README.md
```

### 3. Adicionar ao server.cfg
```cfg
ensure drugsale
```

### 4. Configurar Items no ox_inventory
Certifique-se que os seguintes itens existem no seu `ox_inventory/data/items.lua`:

```lua
['joint'] = {
    label = 'Baseado',
    weight = 10,
    stack = true,
    close = true,
},

['black_money'] = {
    label = 'Dinheiro Sujo',
    weight = 0,
    stack = true,
    close = true,
},

-- Adicione outros itens de drogas conforme necessário
['coke_baggy'] = {
    label = 'Cocaína',
    weight = 10,
    stack = true,
    close = true,
},
```

### 5. Reiniciar o Servidor
```bash
restart drugsale
# ou
refresh
ensure drugsale
```

---

## ⚙️ Configuração

### Config.lua - Principais Opções

#### **Configurações Gerais**
```lua
Config.Debug = true -- Ativa prints de debug (recomendado para testes)
Config.SellCooldown = 10000 -- Cooldown entre vendas em ms (10 segundos)
Config.PoliceChance = 15 -- Chance de chamar polícia (0-100%)
Config.MinPoliceOnline = 0 -- Policiais mínimos necessários para vender
```

#### **Adicionar Items para Venda**
```lua
Config.DrugItems = {
    {
        item = "joint",              -- Nome do item no inventário
        label = "Baseado",           -- Nome exibido ao jogador
        minPrice = 50,               -- Preço mínimo
        maxPrice = 100,              -- Preço máximo
        minAmount = 1,               -- Quantidade mínima vendida
        maxAmount = 3                -- Quantidade máxima vendida
    },
    -- Adicione mais itens aqui...
}
```

#### **Configurações de Dinheiro**
```lua
Config.BlackMoneyItem = "black_money" -- Item usado como pagamento
```

#### **Textos e Mensagens**
```lua
Config.Texts = {
    target_label = "Oferecer Drogas",
    no_drugs = "Você não tem drogas para vender!",
    sale_success = "Você vendeu %s x%s por $%s (dinheiro sujo)",
    -- ... mais textos configuráveis
}
```

#### **Configurações do ps-dispatch**
```lua
Config.DispatchCode = "10-31"          -- Código do alerta
Config.DispatchName = "Venda de Drogas" -- Nome do evento
Config.DispatchIcon = "cannabis"        -- Ícone (Font Awesome)
Config.DispatchPriority = 2             
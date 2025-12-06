fx_version 'cerulean'
game 'gta5'

author 'Seu Nome'
description 'Sistema de Venda de Drogas com ox_target e ps-dispatch'
version '1.0.0'

shared_scripts {
    'config.lua'
}

client_scripts {
    'client.lua'
}

server_scripts {
    'server.lua'
}

dependencies {
    'qb-core',
    'ox_inventory',
    'ox_target',
    'ps-dispatch'
}

lua54 'yes'
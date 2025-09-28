fx_version 'cerulean'
game 'gta5'

name 'vx_airportrental'
author 'VX'
description 'Airport car rental for QBX with ox_target and qbx_vehiclekeys (server GiveKeys by netId)'
version '1.0.6'

lua54 'yes'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    '@lation_ui/init.lua'
}

client_scripts {
    'client/client.lua'
}

server_scripts {
    'server/server.lua'
}

dependencies {
    'qbx_core',
    'ox_target',
    'qbx_vehiclekeys'
}

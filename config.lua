Config = {}

-- Pricing, model, positions
Config.Price = 250 -- GBP
Config.Vehicle = 'asea'

-- Ped spawn (LSIA example)
Config.Ped = {
    model = 's_m_m_highsec_01',
    coords = vec4(-1037.88, -2737.86, 20.17, 328.0)
}

-- Vehicle spawn
Config.Spawn = vec4(-1032.12, -2730.95, 20.08, 245.17)

-- Discord webhook (put your URL here)
Config.Webhook = '' -- e.g. 'https://discord.com/api/webhooks/....'

-- Debug logging
Config.Debug = false

-- Target label
Config.TargetLabel = function(price)
    return ('Rent a car for £%d'):format(price)
end

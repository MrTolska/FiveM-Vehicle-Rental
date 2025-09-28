-- Server: wire directly to qbx_vehiclekeys documented exports using vehicle entity from NetID
local function dbg(...)
    if Config.Debug then
        print('[vx_airportrental]', ...)
    end
end

local function sendToDiscord(title, description, color)
    if not Config.Webhook or Config.Webhook == '' then
        dbg('webhook not set, skipping')
        return
    end
    local embed = {{
        {{
            ["title"] = title,
            ["description"] = description,
            ["color"] = color or 3066993,
            ["footer"] = {{ ["text"] = os.date("%Y-%m-%d %H:%M:%S") }}
        }}
    }}
    PerformHttpRequest(Config.Webhook, function(err, text, headers) end, 'POST', json.encode({
        username = "Car Rental Log",
        embeds = embed
    }), { ['Content-Type'] = 'application/json' })
end

local function tryCharge(src, amount)
    local cash = exports.qbx_core:GetMoney(src, 'cash') or 0
    if cash >= amount then
        exports.qbx_core:RemoveMoney(src, 'cash', amount, 'rented-vehicle')
        return true, 'cash'
    end
    local bank = exports.qbx_core:GetMoney(src, 'bank') or 0
    if bank >= amount then
        exports.qbx_core:RemoveMoney(src, 'bank', amount, 'rented-vehicle')
        return true, 'bank'
    end
    return false, nil
end

local function getCharacterName(src)
    local player = exports.qbx_core:GetPlayer(src)
    if player then
        local ci = player.charinfo or (player.PlayerData and player.PlayerData.charinfo)
        if ci and ci.firstname and ci.lastname then
            return (ci.firstname .. " " .. ci.lastname)
        end
    end
    return "Unknown Character"
end

RegisterNetEvent('vx_rentacar:giveKeysByNetId', function(netId)
    local src = source
    if not netId then
        dbg('no netId received')
        return
    end
    local veh = NetworkGetEntityFromNetworkId(netId)
    if veh == 0 then
        dbg('failed to resolve entity from netId', netId)
        return
    end
    -- Use qbx_vehiclekeys documented export: GiveKeys(source, vehicle, skipNotification)
    local ok, err = pcall(function()
        exports.qbx_vehiclekeys:GiveKeys(src, veh, true)
    end)
    if not ok then
        dbg('GiveKeys export error:', err or 'unknown')
    else
        dbg('GiveKeys success for', src, 'veh', veh, 'netId', netId)
    end
end)

RegisterNetEvent('vx_rentacar:rentAttempt', function()
    local src = source
    local price = Config.Price

    local ok, method = tryCharge(src, price)
    if not ok then
        TriggerClientEvent('vx_rentacar:notify', src, ('You don\'t have enough money (£%d).'):format(price), 'error')
        return
    end

    local fivemName = GetPlayerName(src) or "Unknown"
    local charName = getCharacterName(src)

    sendToDiscord("Car Rental",
        ("**%s** (%s) rented a vehicle for £%d at the airport [%s]"):format(fivemName, charName, price, method or 'n/a'),
        3066993
    )

    TriggerClientEvent('vx_rentacar:spawnVehicle', src)
end)

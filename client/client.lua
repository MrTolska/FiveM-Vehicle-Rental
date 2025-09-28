-- Client: spawns vehicle and asks server to grant keys using netId (qbx_vehiclekeys spec)
local pedHandle

local function loadModel(model)
    if type(model) == 'string' then model = joaat(model) end
    if lib and lib.requestModel then
        lib.requestModel(model, 5000)
    else
        RequestModel(model)
        local t = GetGameTimer()
        while not HasModelLoaded(model) and GetGameTimer() - t < 5000 do
            Wait(10)
        end
    end
    return model
end

local function makePed()
    if pedHandle and DoesEntityExist(pedHandle) then return pedHandle end
    local m = loadModel(Config.Ped.model)
    local coords = vec3(Config.Ped.coords.x, Config.Ped.coords.y, Config.Ped.coords.z)
    local heading = Config.Ped.coords.w
    pedHandle = CreatePed(0, m, coords.x, coords.y, coords.z - 1.0, heading, false, true)
    SetEntityAsMissionEntity(pedHandle, true, true)
    SetEntityInvincible(pedHandle, true)
    FreezeEntityPosition(pedHandle, true)
    SetBlockingOfNonTemporaryEvents(pedHandle, true)

    exports.ox_target:addLocalEntity(pedHandle, {
        {
            name = 'vx_rentacar:rent',
            icon = 'fa-solid fa-car',
            label = Config.TargetLabel(Config.Price),
            distance = 2.5,
            onSelect = function(_)
                TriggerServerEvent('vx_rentacar:rentAttempt')
            end
        }
    })

    return pedHandle
end

AddEventHandler('onResourceStart', function(res)
    if res == GetCurrentResourceName() then
        makePed()
    end
end)

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    makePed()
end)

RegisterNetEvent('vx_rentacar:notify', function(msg, typ)
    if lib and lib.notify then
        lib.notify({ title = 'Car Rental', description = msg, type = typ or 'inform' })
    else
        print(('[CarRental] %s'):format(msg))
    end
end)

RegisterNetEvent('vx_rentacar:spawnVehicle', function()
    local model = Config.Vehicle
    local m = loadModel(model)
    local spawn = Config.Spawn

    local veh = CreateVehicle(m, spawn.x, spawn.y, spawn.z, spawn.w, true, false) -- networked = true
    SetVehicleOnGroundProperly(veh)
    SetVehicleNumberPlateText(veh, ('RENT%03d'):format(math.random(0,999)))
    SetVehicleDoorsLocked(veh, 1)
    SetVehicleEngineOn(veh, true, true, false)

    -- Do NOT auto seat; let the player walk to it

    -- Ask server to grant keys using the vehicle NetID
    local netId = NetworkGetNetworkIdFromEntity(veh)
    SetNetworkIdCanMigrate(netId, true)
    TriggerServerEvent('vx_rentacar:giveKeysByNetId', netId)

    TriggerEvent('vx_rentacar:notify', 'Your rental car is ready nearby. Keys issued.', 'success')
end)

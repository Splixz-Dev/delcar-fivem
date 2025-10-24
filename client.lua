local enabled = false
local lastDeleteRequest = 0

local Config = {
    maxRayDistance = 30.0,      -- increased for better hit detection
    checkDelay = 100,           -- ms between aim checks
    deleteCooldown = 500        -- ms between delete requests
}

-- game notification
local function notify(msg)
    BeginTextCommandThefeedPost("STRING")
    AddTextComponentSubstringPlayerName(msg)
    EndTextCommandThefeedPostTicker(false, false)
end

local function RaycastVehicle(distance)
    local playerPed = PlayerPedId()
    local camCoords = GetGameplayCamCoord()
    local camRot = GetGameplayCamRot(2)

    local forward = vec3(
        -math.sin(math.rad(camRot.z)) * math.abs(math.cos(math.rad(camRot.x))),
        math.cos(math.rad(camRot.z)) * math.abs(math.cos(math.rad(camRot.x))),
        math.sin(math.rad(camRot.x))
    )

    local destination = camCoords + forward * distance
    local rayHandle = StartShapeTestRay(camCoords.x, camCoords.y, camCoords.z, destination.x, destination.y, destination.z, 10, playerPed, 0)
    local _, hit, _, _, entityHit = GetShapeTestResult(rayHandle)

    if hit == 1 and DoesEntityExist(entityHit) and IsEntityAVehicle(entityHit) then
        return entityHit
    end
    return nil
end

local function RequestDelete(vehicle)
    if not DoesEntityExist(vehicle) then return end
    local netId = NetworkGetNetworkIdFromEntity(vehicle)
    if netId == 0 then return end

    local now = GetGameTimer()
    if (now - lastDeleteRequest) < Config.deleteCooldown then return end
    lastDeleteRequest = now

    TriggerServerEvent('delcar:requestDelete', netId)
end

-- Receive server broadcast to delete
RegisterNetEvent('delcar:doDelete', function(netId)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if not DoesEntityExist(vehicle) then return end

    -- Gain control
    if not NetworkHasControlOfEntity(vehicle) then
        NetworkRequestControlOfEntity(vehicle)
        local start = GetGameTimer()
        while not NetworkHasControlOfEntity(vehicle) and (GetGameTimer() - start) < 1000 do
            Wait(0)
        end
    end

    if DoesEntityExist(vehicle) then
        SetEntityAsMissionEntity(vehicle, true, true)
        DeleteVehicle(vehicle)
        if DoesEntityExist(vehicle) then
            DeleteEntity(vehicle)
        end
    end
end)

-- Toggle commands
RegisterCommand('delcar', function()
    enabled = true
    notify("~g~DelCar enabled. Aim at a car to delete it.")
end)

RegisterCommand('delcaroff', function()
    enabled = false
    notify("~r~DelCar disabled.")
end)

-- Debug message (optional)
local function debug(msg)
    -- Uncomment to test in console
    -- print("[DelCar DEBUG]: " .. msg)
end

CreateThread(function()
    while true do
        if enabled then
            local ped = PlayerPedId()
            if IsPedArmed(ped, 7) and IsPlayerFreeAiming(PlayerId()) and not IsPedInAnyVehicle(ped, false) then
                local veh = RaycastVehicle(Config.maxRayDistance)
                if veh then
                    debug("Vehicle hit! ID: " .. veh)
                    RequestDelete(veh)
                end
            end
            Wait(Config.checkDelay)
        else
            Wait(500)
        end
    end
end)


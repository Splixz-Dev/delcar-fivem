local Config = {
    adminOnly = false,   -- true = only ACE-allowed players
    deleteCooldown = 300 -- ms cooldown per-player
}

local lastUsed = {}

RegisterNetEvent('delcar:requestDelete', function(netId)
    local src = source
    if Config.adminOnly and not IsPlayerAceAllowed(src, "delcar.admin") then
        print(("DelCar: %s tried to delete without permission."):format(GetPlayerName(src)))
        return
    end

    local now = GetGameTimer()
    if lastUsed[src] and (now - lastUsed[src]) < Config.deleteCooldown then return end
    lastUsed[src] = now

    TriggerClientEvent('delcar:doDelete', -1, netId)
end)

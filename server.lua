local clouds, owners = {}, {}
local serial = 0
local cooldowns = {}
local function remove(id)
    local c = clouds[id]
    if not c then return end
    clouds[id] = nil
    owners[c.owner] = nil
end
RegisterCommand(Config.Command, function(source)
    if source == 0 then return end
    if Config.RequireAce and not IsPlayerAceAllowed(source, 'hex.smoke') then return end
    local remaining = (cooldowns[source] or 0) - GetGameTimer()
    if remaining > 0 then
        TriggerClientEvent('chat:addMessage', source, {args = {'Hex-Smoke', ('Smoke is on cooldown. Try again in %d seconds.'):format(math.ceil(remaining / 1000))}})
        return
    end
    if owners[source] then return end
    local ped = GetPlayerPed(source)
    if ped == 0 or not DoesEntityExist(ped) then return end
    local bucket = GetPlayerRoutingBucket(source)
    local count = 0
    for _, c in pairs(clouds) do
        if c.bucket == bucket then count = count + 1 end
    end
    if count >= Config.MaxCloudsPerBucket then return end
    local p = GetEntityCoords(ped)
    serial = serial + 1
    local id = tostring(serial)
    clouds[id] = {owner=source, bucket=bucket, x=p.x, y=p.y, z=p.z, expires=os.time()+Config.Duration}
    owners[source] = id
    cooldowns[source] = GetGameTimer() + Config.Cooldown * 1000
    SetTimeout(Config.Duration * 1000, function() remove(id) end)
    -- Prompt the caster to refresh immediately; others receive the next snapshot.
    TriggerClientEvent('hex-smoke:refresh', source)
end, false)
RegisterNetEvent('hex-smoke:sync', function()
    local src = source
    local bucket = GetPlayerRoutingBucket(src)
    local result = {}
    for id,c in pairs(clouds) do
        local remaining = c.expires - os.time()
        if c.bucket == bucket and remaining > 0 then
            result[id] = {x=c.x,y=c.y,z=c.z,remaining=remaining}
        end
    end
    TriggerClientEvent('hex-smoke:snapshot', src, result)
end)
AddEventHandler('playerDropped', function()
    cooldowns[source] = nil
    local id = owners[source]
    if id then remove(id) end
end)

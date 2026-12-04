local active, desired = {}, {}
local loading = false
local function stop(id)
    if not active[id] then return end
    for _, h in ipairs(active[id]) do StopParticleFxLooped(h, false) end
    active[id] = nil
end
local function start(id,c)
    local handles = {}
    local function emit(x,y)
        UseParticleFxAsset(Config.Asset)
        local h = StartParticleFxLoopedAtCoord(Config.Effect,x,y,c.z+Config.HeightOffset,
            0.0,0.0,0.0,Config.Scale,false,false,false,false)
        if h and h ~= 0 then
            SetParticleFxLoopedAlpha(h,Config.Alpha)
            handles[#handles+1] = h
        end
    end
    emit(c.x,c.y)
    for i=1,Config.RingEmitters do
        local angle=2*math.pi*i/Config.RingEmitters
        local r=Config.Radius*0.65
        emit(c.x+math.cos(angle)*r,c.y+math.sin(angle)*r)
    end
    if #handles>0 then active[id]=handles end
end
local function reconcile()
    if loading then return end
    loading=true
    local pos=GetEntityCoords(PlayerPedId())
    local wanted={}
    for id,c in pairs(desired) do
        if GetGameTimer()<c.deadline and #(pos-vector3(c.x,c.y,c.z))<=Config.RenderDistance then wanted[id]=c end
    end
    for id in pairs(active) do if not wanted[id] then stop(id) end end
    if next(wanted) then
        RequestNamedPtfxAsset(Config.Asset)
        local timeout=GetGameTimer()+3000
        while not HasNamedPtfxAssetLoaded(Config.Asset) and GetGameTimer()<timeout do Wait(50) end
        if HasNamedPtfxAssetLoaded(Config.Asset) then
            for id,c in pairs(wanted) do
                if desired[id] and GetGameTimer()<desired[id].deadline and not active[id] then start(id,c) end
            end
        end
    elseif HasNamedPtfxAssetLoaded(Config.Asset) then
        RemoveNamedPtfxAsset(Config.Asset)
    end
    loading=false
end
RegisterNetEvent('hex-smoke:snapshot',function(snapshot)
    desired=snapshot
    for _,c in pairs(desired) do c.deadline=GetGameTimer()+c.remaining*1000 end
    reconcile()
end)
RegisterNetEvent('hex-smoke:refresh',function() TriggerServerEvent('hex-smoke:sync') end)
CreateThread(function()
    while true do
        TriggerServerEvent('hex-smoke:sync')
        Wait(1500)
    end
end)
AddEventHandler('onResourceStop',function(resource)
    if resource~=GetCurrentResourceName() then return end
    for _,handles in pairs(active) do
        for _,h in ipairs(handles) do RemoveParticleFx(h,false) end
    end
    if HasNamedPtfxAssetLoaded(Config.Asset) then RemoveNamedPtfxAsset(Config.Asset) end
end)

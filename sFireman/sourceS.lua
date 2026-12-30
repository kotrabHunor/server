local createdFires = 0
local fireTable = {}

if not fireZones then
    fireZones = {}
    local status, zones = pcall(function() return exports and exports.sourceG and exports.sourceG.fireZones or {} end)
    if status and type(zones) == "table" then
        fireZones = zones
    end
end

function getBlipData()
    local blipData = {}
    for i = 1, #fireZones do
        if fireZones[i] then
            table.insert(blipData, i)
        end
    end
    return blipData
end

addEvent("requestFireBlips", true)
addEventHandler("requestFireBlips", root, function()
    local blipData = getBlipData()
    triggerClientEvent(client, "gotFireBlips", client, blipData)
end)

addEvent("createFire", true)
addEventHandler("createFire", root, function(zoneId, health)
    if tonumber(zoneId) and fireZones[zoneId] and health then
        if not fireTable[zoneId] then
            fireTable[zoneId] = {health = health}
            createdFires = createdFires + 1
        end
    end
end)

addEvent("updateFire", true)
addEventHandler("updateFire", root, function(zoneId, fireId, health)
    if zoneId and fireId and health and fireTable[zoneId] then
        fireTable[zoneId].health = health
    end
end)

addEvent("destroyFire", true)
addEventHandler("destroyFire", root, function(zoneId, fireId)
    if zoneId and fireTable[zoneId] then
        fireTable[zoneId] = nil
        createdFires = createdFires - 1
    end
end)
addEvent("makeSnowball", true)
addEventHandler("makeSnowball", getRootElement(), function()
    local client = source

    triggerClientEvent("makeSnowball", client)

    return true
end)

local activeSnowmen = {}
local maxSnowmenPerPlayer = 1

addEvent("requestPlaceSnowman", true)
addEventHandler("requestPlaceSnowman", getRootElement(), function(x, y, z, rotation, interior, dimension)
    local client = source

    if getElementData(client, "isPlayerDeath") then
        outputChatBox("[color=sightred][SeelMTA - Snow]: #FFFFFFHalott állapotban nem helyezhetsz le hóembert!", client, 255, 100, 100)
        return false
    end

    local vehicle = getPedOccupiedVehicle(client)
    if vehicle and getVehicleType(vehicle) == "Automobile" then
        outputChatBox("[color=sightred][SeelMTA - Snow]: #FFFFFFAutóban nem helyezhetsz le hóembert!", client, 255, 100, 100)
        return false
    end

    if activeSnowmen[client] and #activeSnowmen[client] >= maxSnowmenPerPlayer then
        outputChatBox("[color=sightred][SeelMTA - Snow]: #FFFFFFEgyszerre csak egy hóembert helyezhetsz le!", client, 255, 100, 100)
        return false
    end

    local snowmanId = math.random(100000, 999999)
    local snowmanData = {x, y, z, rotation, interior, dimension, 1}

    if not activeSnowmen[client] then
        activeSnowmen[client] = {}
    end
    table.insert(activeSnowmen[client], snowmanId)

    triggerClientEvent("placeSnowman", getRootElement(), snowmanId, snowmanData)

    setTimer(function()

        if activeSnowmen[client] then
            for i, id in ipairs(activeSnowmen[client]) do
                if id == snowmanId then
                    table.remove(activeSnowmen[client], i)
                    break
                end
            end

            if #activeSnowmen[client] == 0 then
                activeSnowmen[client] = nil
            end
        end
        triggerClientEvent("decaySnowman", getRootElement(), snowmanId)
    end, 300000, 1)
    
    return snowmanId
end)

addEventHandler("onPlayerQuit", getRootElement(), function()
    if activeSnowmen[source] then
        activeSnowmen[source] = nil
    end
end)


function placeSnowman(player, x, y, z, rotation, interior, dimension)
    if getElementData(player, "isPlayerDeath") then
        outputChatBox("[color=sightred][SeelMTA - Snow]: #FFFFFFHalott állapotban nem helyezhetsz le hóembert!", player, 255, 100, 100)
        return false
    end
    
    -- Új ellenőrzés: autóban nem lehet hóembert építeni
    local vehicle = getPedOccupiedVehicle(player)
    if vehicle and getVehicleType(vehicle) == "Automobile" then
        outputChatBox("[color=sightred][SeelMTA - Snow]: #FFFFFFAutóban nem helyezhetsz le hóembert!", player, 255, 100, 100)
        return false
    end

    if activeSnowmen[player] and #activeSnowmen[player] >= maxSnowmenPerPlayer then
        outputChatBox("[color=sightred][SeelMTA - Snow]: #FFFFFFEgyszerre csak egy hóembert helyezhetsz le!", player, 255, 100, 100)
        return false
    end

    local snowmanId = math.random(100000, 999999)
    local snowmanData = {x, y, z, rotation, interior, dimension, 1}

    if not activeSnowmen[player] then
        activeSnowmen[player] = {}
    end
    table.insert(activeSnowmen[player], snowmanId)

    triggerClientEvent("placeSnowman", getRootElement(), snowmanId, snowmanData)

    setTimer(function()
        if activeSnowmen[player] then
            for i, id in ipairs(activeSnowmen[player]) do
                if id == snowmanId then
                    table.remove(activeSnowmen[player], i)
                    break
                end
            end

            if #activeSnowmen[player] == 0 then
                activeSnowmen[player] = nil
            end
        end
        triggerClientEvent("decaySnowman", getRootElement(), snowmanId)
    end, 300000, 1)
    
    return snowmanId
end

addEventHandler("onPlayerJoin", getRootElement(), function()
end)

addEventHandler("onPlayerLogin", getRootElement(), function()
end)

addEventHandler("onResourceStart", getResourceRootElement(), function()
    setTimer(function()
        for _, player in ipairs(getElementsByType("player")) do
            if isElement(player) then
                triggerClientEvent("checkInitialSnowZone", player)
            end
        end
    end, 2000, 1)
end)
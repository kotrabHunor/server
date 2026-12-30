function createPeds()
    for k, v in ipairs(peds) do 
        local ped = createPed(v[1], v[2], v[3], v[4], v[5])
        setElementData(ped, "visibleName", v[6])
        setElementFrozen(ped, true)
        setElementData(ped, "easterPed", true)
    end
end
createPeds()

addEvent("getServerTick", true)
addEventHandler("getServerTick", resourceRoot, function()
    triggerClientEvent(client, "returnServerTickFromServer", client, getTickCount())
end)

addEvent("giveEasterEgg", true)
addEventHandler("giveEasterEgg", root, function(itemId, amount)
    if client and isElement(client) then
        exports.sItems:giveItem(client, itemId, amount, false, 1)
    end
end)

addEvent("useKolni", true)
addEventHandler("useKolni", root, function(itemDBID)
    if client and isElement(client) then
        local currentUses = tonumber(exports.sItems:getItemData1(client, itemDBID)) or 0
        local newUses = currentUses + 1
        
        if newUses >= 20 then
            exports.sItems:takeItem(client, "dbID", itemDBID)
            exports.sChat:localAction(source, "eldobta az üres kölnis üveget.")
        else
            exports.sItems:updateItemData1(client, itemDBID, newUses)
            local remainingUses = 20 - newUses
            outputChatBox("[color=sightgreen][Seel Easter]: #FFFFFFMég " .. remainingUses .. " fújásra elég a kölni.", client, 255, 255, 255, true)
        end
    end
end)

addEvent("useKolniAndGiveReward", true)
addEventHandler("useKolniAndGiveReward", root, function(category, poemIndex)
    local kolniItem = exports.sItems:hasItem(source, 195)
    if not kolniItem then
        return
    end

    local itemId, successChance, successMsg, failMsg
    
    if category == "good" then
        itemId = 415
        successChance = 85
        successMsg = "[color=sightgreen][Seel Easter]: #FFFFFFA lánynak nagyon tetszett a vers! Különleges ajándékot kaptál!"
    elseif category == "medium" then
        itemId = 416
        successChance = 70
        successMsg = "[color=sightgreen][Seel Easter]: #FFFFFFA lánynak tetszett a vers, húsvéti tojást kaptál!"
    else
        itemId = 417
        successChance = 30
        successMsg = "[color=sightyellow][Seel Easter]: #FFFFFFA lánynak nem tetszett a vers, de sajnált téged..."
    end
    
    failMsg = "[color=sightred][Seel Easter]: #FFFFFFA lánynak nem tetszett a vers ezért nem kaptál tőle semmit."

    if math.random(100) < successChance then 

        local currentUses = tonumber(exports.sItems:getItemData1(source, kolniItem.dbID)) or 0
        local newUses = currentUses + 1
        
        if newUses >= 20 then
            exports.sItems:takeItem(source, "dbID", kolniItem.dbID)
            exports.sChat:localAction(source, "eldobta az üres kölnis üveget.")
        else
            exports.sItems:updateItemData1(source, kolniItem.dbID, newUses)
            local remainingUses = 20 - newUses
            outputChatBox("[color=sightgreen][Seel Easter]: #FFFFFFMég " .. remainingUses .. " fújásra elég a kölni.", source, 255, 255, 255, true)
        end
        
        outputChatBox(successMsg, source, 255, 255, 255, true)
        exports.sItems:giveItem(source, itemId, 1)
    else

        outputChatBox(failMsg, source, 255, 255, 255, true)
    end
end)
local sx, sy = guiGetScreenSize()
local myX, myY = 1768, 992
local randomPoems = {}
local randomPoemsCategories = {}
local poemsCache = {}
local alpha, tick, animType = 0, 0, "open"

function isInSlot(x, y, w, h)
    local cx, cy = getCursorPosition()
    if cx and cy then
        local sx, sy = guiGetScreenSize()
        cx, cy = cx * sx, cy * sy
        return cx >= x and cx <= x + w and cy >= y and cy <= y + h
    end
    return false
end

function renderPanel()
    if animType == "open" then 
        alpha = interpolateBetween(alpha, 0, 0, 1, 0, 0, (getTickCount() - tick) / 250, "Linear")
    else
        alpha = interpolateBetween(alpha, 0, 0, 0, 0, 0, (getTickCount() - tick) / 250, "Linear")
    end

    dxDrawRectangle(sx*0.15, sy*0.25, sx*0.7, sy*0.4, tocolor(30, 30, 30, 100 * alpha))
    dxDrawRectangle(sx*0.15 + 2/myX*sx, sy*0.25 + 2/myY*sy, sx*0.7 - 4/myX*sx, sy*0.4 - 4/myY*sy, tocolor(35, 35, 35, 255 * alpha))
    dxDrawRectangle(sx*0.15 + 2/myX*sx, sy*0.25 + 2/myY*sy, sx*0.7 - 4/myX*sx, sy*0.025, tocolor(30, 30, 30, 255 * alpha))
    dxDrawText("Válassz locsolóverset!", sx*0.15 + 2/myX*sx, sy*0.25 + 2/myY*sy, sx*0.15 + 2/myX*sx + sx*0.7 - 4/myX*sx, sy*0.25 + 2/myY*sy + sy*0.025, tocolor(255, 255, 255, 100 * alpha), 1, "default", "center", "center")

    local startX = sx*0.15 + 4/myX*sx
    local buttonWidth = (sx*0.7 - 16/myX*sx) / 3
    local buttonHeight = sy*0.32
    local spacing = 4/myX*sx
    
    for i = 1, 3 do 
        local currentX = startX + (i-1) * (buttonWidth + spacing)
        local currentY = sy*0.28
        
        if isInSlot(currentX, currentY, buttonWidth, buttonHeight) then 
            dxDrawRectangle(currentX, currentY, buttonWidth, buttonHeight, tocolor(100, 150, 255, 100 * alpha))
        else
            dxDrawRectangle(currentX, currentY, buttonWidth, buttonHeight, tocolor(37, 37, 37, 255 * alpha))
        end

        dxDrawText(randomPoems[i], currentX + 10/myX*sx, currentY, currentX + buttonWidth - 10/myX*sx, currentY + buttonHeight, tocolor(255, 255, 255, 200 * alpha), 1, "default", "center", "center", false, true)
    end

    showCursor(true)
end

function getPlayerItem(itemId)
    if exports.sItems:playerHasItem(itemId) then
        local playerItems = exports.sItems:getPlayerItems()
        if playerItems then
            for k, v in pairs(playerItems) do
                if v.itemId == itemId then
                    return v
                end
            end
        end
    end
    return false
end

function keyPanel(key, state)
    if key == "mouse1" then
        local sx, sy = guiGetScreenSize()
        local myX, myY = 1600, 900
        local startX = sx*0.15 + 4/myX*sx
        local buttonWidth = (sx*0.7 - 16/myX*sx) / 3
        local buttonHeight = sy*0.32
        local spacing = 4/myX*sx
        
        for i = 1, 3 do 
            local currentX = startX + (i-1) * (buttonWidth + spacing)
            local currentY = sy*0.28
            
            if isInSlot(currentX, currentY, buttonWidth, buttonHeight) then 
                if not exports.sItems:playerHasItem(195) then
                    outputChatBox("[color=sightred][Seel Easter]: #FFFFFFNincs nálad kölni!", 255, 255, 255, true)
                    closePanel()
                    return
                end
                
                exports.sChat:localActionC(localPlayer, "meglocsolt egy lányt.")
                exports.sChat:sendLocalSay(localPlayer, randomPoems[i])

                triggerServerEvent("useKolniAndGiveReward", localPlayer, randomPoemsCategories[i], i)

                closePanel()
                break
            end
        end
    end
end

function openPanel()
    randomPoems = {}
    randomPoemsCategories = {}

    local goodPoem = poemsGood[math.random(#poemsGood)]
    local mediumPoem = poemsMedium[math.random(#poemsMedium)]
    local badPoem = poemsBad[math.random(#poemsBad)]

    local poemsList = {
        {goodPoem, "good"},
        {mediumPoem, "medium"},
        {badPoem, "bad"}
    }

    for i = #poemsList, 2, -1 do
        local j = math.random(i)
        poemsList[i], poemsList[j] = poemsList[j], poemsList[i]
    end
    
    for i = 1, 3 do
        randomPoems[i] = poemsList[i][1]
        randomPoemsCategories[i] = poemsList[i][2]
    end
    
    tick = getTickCount()
    animType = "open"
    
    addEventHandler("onClientRender", root, renderPanel)
    addEventHandler("onClientKey", root, keyPanel)
end

function closePanel()
    showCursor(false)
    tick = getTickCount()
    animType = "close"
    removeEventHandler("onClientKey", root, keyPanel)

    setTimer(function()
        removeEventHandler("onClientRender", root, renderPanel)
        showCursor(false)
    end, 250, 1)
end

local serverTick = 0
local selectedPed = false
local floodClick = 0 
local floodTimer = false

addEventHandler("onClientClick", root, function(key, state, _, _, _, _, _, element)
    if key == "right" and state == "up" then 
        if element then 
            if getElementData(element, "easterPed") then 
                local px, py, pz = getElementPosition(localPlayer)
                local ex, ey, ez = getElementPosition(element)
                if getDistanceBetweenPoints3D(px, py, pz, ex, ey, ez) < 3 then 
                    if not isTimer(floodTimer) then
                        local hasItem = exports.sItems:playerHasItem(195)
                        if hasItem then 
                            selectedPed = element
                            triggerServerEvent("getServerTick", resourceRoot)
                        else
                            outputChatBox("[color=sightred][Seel Easter]: #FFFFFFNincs nálad kölni!", 255, 255, 255, true)
                        end
                    end
                end
            end 
        end
    end
end)

addEvent("returnServerTickFromServer", true)
addEventHandler("returnServerTickFromServer", root, function(sTick)
    serverTick = math.floor(sTick/1000)

    local pedLast = getElementData(selectedPed, "easterPed:last:"..getElementData(localPlayer, "char.ID")) or 0

    if pedLast + 3600 < serverTick then 
        print(pedLast, serverTick)

        local hasItem = exports.sItems:playerHasItem(204)
        if hasItem then 
            exports.sItems:setItemState(hasItem[3], hasItem[2].state - 1)
        end

        openPanel()

        setElementData(selectedPed, "easterPed:last:"..getElementData(localPlayer, "char.ID"), serverTick)
    else
        floodClick = floodClick + 1

        outputChatBox("[color=sightred][Seel Easter]: #FFFFFFEgy lányt csak [color=sightgreen]1 óránként #FFFFFFlocsolhatsz meg.", 255, 255, 255, true)

        if floodClick >= 10 then 
            floodClick = 0
            floodTimer = setTimer(function()
                if isTimer(floodTimer) then killTimer(floodTimer) end
            end, 60000, 1)

            outputChatBox("[color=sightred][Seel Easter]: #FFFFFFFlood miatt a funkció [color=sightgreen]1 percig #FFFFFFletiltásra került.", 255, 255, 255, true)


        end

    end
end)

setTimer(function()
    if floodClick > 0 then 
        floodClick = floodClick - 1
    end
end, 2000, 0)
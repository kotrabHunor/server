local connection = nil
local playersWithOpenCalendar = {}
local playersCalendarData = {}

local sightexports = {
    sConnection = false,
}

local function updateExports()
    for resourceName in pairs(sightexports) do
        local resource = getResourceFromName(resourceName)
        if resource and getResourceState(resource) == "running" then
            sightexports[resourceName] = exports[resourceName]
        else
            sightexports[resourceName] = false
        end
    end
end

updateExports()

if sightexports.sConnection then
    connection = sightexports.sConnection:getConnection()
end

addEventHandler("onDatabaseConnected", root, function(newConnection)
    connection = newConnection
end)

addEventHandler("onResourceStart", resourceRoot, function()
    if connection then

        dbExec(connection, [[
            CREATE TABLE IF NOT EXISTS advent_calendar (
                id INT AUTO_INCREMENT PRIMARY KEY,
                characterId INT NOT NULL,
                dayIndex INT NOT NULL,
                itemId INT NOT NULL,
                opened BOOLEAN DEFAULT FALSE,
                given BOOLEAN DEFAULT FALSE,
                UNIQUE KEY unique_char_day (characterId, dayIndex)
            )
        ]])

        dbExec(connection, [[
            CREATE TABLE IF NOT EXISTS advent_calendar_config (
                id INT PRIMARY KEY DEFAULT 1,
                start_date DATE NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        ]])

        dbQuery(function(qh)
            local result = dbPoll(qh, 0)
            if not result or #result == 0 then
                local currentDate = getRealTime().yearday
                local year = getRealTime().year + 1900
                local month = getRealTime().month + 1
                local day = getRealTime().monthday
                local dateString = string.format("%04d-%02d-%02d", year, month, day)
                
                dbExec(connection, "INSERT INTO advent_calendar_config (start_date) VALUES (?)", dateString)
                outputDebugString("[sAdvent] Kalendárium kezdő dátuma beállítva: " .. dateString)
            else
                outputDebugString("[sAdvent] Kalendárium kezdő dátuma már be van állítva: " .. result[1].start_date)
            end
        end, {}, connection, "SELECT start_date FROM advent_calendar_config WHERE id = 1")
    end
end)

function loadPlayerCalendarData(thePlayer)
    local characterId = getElementData(thePlayer, "char.ID")
    if not characterId or not connection then
        return
    end

    playersCalendarData[thePlayer] = {}

    for i = 1, 24 do
        local itemId
        if i == 6 or i == 24 then
            itemId = 683
        else
            itemId = adventTierItems[1][math.random(1, #adventTierItems[1])]
        end
        
        playersCalendarData[thePlayer][i] = {
            item = itemId,
            opened = false,
            given = false
        }
    end

    dbQuery(function(qh, thePlayer)
        local result = dbPoll(qh, 0)
        
        if result and #result > 0 then
            for _, row in pairs(result) do
                if playersCalendarData[thePlayer] and playersCalendarData[thePlayer][row.dayIndex] then
                    playersCalendarData[thePlayer][row.dayIndex] = {
                        item = row.itemId,
                        opened = row.opened == 1,
                        given = row.given == 1
                    }
                end
            end
        end
    end, {thePlayer}, connection, "SELECT * FROM advent_calendar WHERE characterId = ?", characterId)
end

function saveCalendarDay(thePlayer, dayIndex)
    local characterId = getElementData(thePlayer, "char.ID")
    if not characterId or not connection or not playersCalendarData[thePlayer] or not playersCalendarData[thePlayer][dayIndex] then
        return
    end
    
    local dayData = playersCalendarData[thePlayer][dayIndex]
    local openedValue = dayData.opened and 1 or 0
    local givenValue = dayData.given and 1 or 0

    dbExec(connection, [[
        INSERT INTO advent_calendar (characterId, dayIndex, itemId, opened, given) 
        VALUES (?, ?, ?, ?, ?) 
        ON DUPLICATE KEY UPDATE 
        opened = VALUES(opened), 
        given = VALUES(given)
    ]], characterId, dayIndex, dayData.item, openedValue, givenValue)
end

addEvent("gotAdventKalendarItem", true)
addEventHandler("gotAdventKalendarItem", root, 
    function(kalendarIndex)
        if kalendarIndex and playersCalendarData[client] and playersCalendarData[client][kalendarIndex] then
            isCalendarDayAvailable(kalendarIndex, function(available)
                if not available then
                    outputChatBox("[color=sightred][SeelMTA - Advent]: #FFFFFFEz a nap már nem elérhető!", client, 255, 0, 0)
                    return
                end

                if playersCalendarData[client][kalendarIndex].given then
                    outputChatBox("[color=sightred][SeelMTA - Advent]: #FFFFFFEzt a tárgyat már kivetted!", client, 255, 0, 0)
                    return
                end
                
                local itemId = playersCalendarData[client][kalendarIndex].item
                local itemName = exports.sItems:getItemName(itemId)

                exports.sItems:giveItem(client, itemId, 1)
                exports.sChat:localAction(client, "Kivett egy tárgyat a kalendáriumból: " .. itemName)


                updateCalendarDayState(client, kalendarIndex, nil, true)
                
                saveCalendarDay(client, kalendarIndex)
                triggerClientEvent(client, "gotAdventKalendarGiven", client, kalendarIndex)
            end)
        end
    end
)

addEvent("gotAdventKalendaOpened", true)
addEventHandler("gotAdventKalendaOpened", root, 
    function(kalendarIndex)
        if kalendarIndex then

            updateCalendarDayState(client, kalendarIndex, true, nil)

            saveCalendarDay(client, kalendarIndex)
        end
    end
)

function openAdventCalendar(thePlayer)

    if playersWithOpenCalendar[thePlayer] then
        closeAdventCalendar(thePlayer)
        return
    end
    
    getCurrentCalendarDay(function(currentDay)
        if currentDay <= 0 then
            outputChatBox("[color=sightred][SeelMTA - Advent]: #FFFFFFKalendárium jelenleg nem elérhető!", thePlayer, 255, 0, 0)
            return
        end
        
        playersWithOpenCalendar[thePlayer] = true

        if not playersCalendarData[thePlayer] then
            loadPlayerCalendarData(thePlayer)

            setTimer(function()
                if playersCalendarData[thePlayer] then
                    triggerClientEvent(thePlayer, "gotAdventKalendar", thePlayer, playersCalendarData[thePlayer], currentDay)
                end
            end, 100, 1)
        else
            triggerClientEvent(thePlayer, "gotAdventKalendar", thePlayer, playersCalendarData[thePlayer], currentDay)
        end
    end)
end

function closeAdventCalendar(thePlayer)
    playersWithOpenCalendar[thePlayer] = nil
    triggerClientEvent(thePlayer, "gotAdventKalendar", thePlayer, nil)
end

addCommandHandler("calendaropen", function(thePlayer)
    if playersWithOpenCalendar[thePlayer] then
        closeAdventCalendar(thePlayer)
    else
        openAdventCalendar(thePlayer)
    end
end)

addEventHandler("onPlayerQuit", root, function()
    playersWithOpenCalendar[source] = nil

    playersCalendarData[source] = nil
end)

addEventHandler("onPlayerResourceStart", root, function(res)
    if res == getThisResource() then
        local thePlayer = source

        setTimer(function()
            if isElement(thePlayer) and getElementData(thePlayer, "char.ID") then
                loadPlayerCalendarData(thePlayer)
            end
        end, 1000, 1)
    end
end)

function updateCalendarDayState(thePlayer, dayIndex, opened, given)
    if playersCalendarData[thePlayer] and playersCalendarData[thePlayer][dayIndex] then
        if opened ~= nil then
            playersCalendarData[thePlayer][dayIndex].opened = opened
        end
        if given ~= nil then
            playersCalendarData[thePlayer][dayIndex].given = given
        end
    end
end

function isCalendarOpen(thePlayer)
    return playersWithOpenCalendar[thePlayer] == true
end

addCommandHandler("clearallcalendars", function(thePlayer)
    if not connection then
        outputChatBox("[color=sightred][SeelMTA - Advent]: #FFFFFFAdatbázis kapcsolat nem elérhető!", thePlayer, 255, 0, 0)
        return
    end

    local adminLevel = getElementData(thePlayer, "acc.adminLevel") or 0
    if adminLevel < 10 then
        outputChatBox("[color=sightred][SeelMTA - Advent]: #FFFFFFNincs jogosultságod ehhez a parancshoz! [color=sightgreen](Minimum egy fejlesztő kellene azért haver!)", thePlayer, 255, 0, 0)
        return
    end

    dbExec(connection, "DELETE FROM advent_calendar")

    playersCalendarData = {}
    
    outputChatBox("[color=sightgreen][SeelMTA - Advent]: #FFFFFFMinden játékos kalendárium adata törölve lett az adatbázisból!", thePlayer, 0, 255, 0)
    outputServerLog("ADMIN: " .. getPlayerName(thePlayer) .. " törölte az összes kalendárium adatot")
end)

addCommandHandler("clearcalendar", function(thePlayer, cmd, targetAccountID)
    if not connection then
        outputChatBox("[color=sightred][SeelMTA - Advent]: #FFFFFFAdatbázis kapcsolat nem elérhető!", thePlayer, 255, 0, 0)

        return
    end

    local adminLevel = getElementData(thePlayer, "acc.adminLevel") or 0
    if adminLevel < 10 then
        outputChatBox("[color=sightred][SeelMTA - Advent]: #FFFFFFNincs jogosultságod ehhez a parancshoz! [color=sightgreen](Minimum egy fejlesztő kellene azért haver!)", thePlayer, 255, 0, 0)
        return
    end
    
    if not targetAccountID or targetAccountID == "" then
        outputChatBox("[color=sightorange]Használat: [color=sightgreen]/clearcalendar [color=sightorange][accountID]", thePlayer, 255, 255, 0)


        return
    end
    
    local accountID = tonumber(targetAccountID)
    if not accountID then
        outputChatBox("[color=sightred][SeelMTA - Advent]: #FFFFFFÉrvénytelen accountID! Csak számot adj meg.", thePlayer, 255, 0, 0)

        return
    end

    dbQuery(function(qh, thePlayer, accountID)
        local result = dbPoll(qh, 0)
        if result and #result > 0 then
            local characterIds = {}
            for _, row in ipairs(result) do
                table.insert(characterIds, row.characterId)
            end

            local characterIdList = table.concat(characterIds, ",")
            dbQuery(function(qh2, thePlayer, accountID, characterIds)
                local calendarResult = dbPoll(qh2, 0)
                if calendarResult and #calendarResult > 0 then
                    for _, characterId in ipairs(characterIds) do
                        dbExec(connection, "DELETE FROM advent_calendar WHERE characterId = ?", characterId)

                        for player, data in pairs(playersCalendarData) do
                            local playerCharId = getElementData(player, "char.ID")
                            if playerCharId == characterId then
                                playersCalendarData[player] = nil
                                break
                            end
                        end
                    end
                    
                    outputChatBox("[color=sightgreen][SeelMTA - Advent]: #FFFFFFAccountID [color=sightorange]" .. accountID .. " #FFFFFFkalendárium adatai törölve lettek! ([color=sightorange]" .. #calendarResult .. " #FFFFFFbejegyzés)", thePlayer, 0, 255, 0)
                    outputServerLog("ADMIN: " .. getPlayerName(thePlayer) .. " törölte az accountID " .. accountID .. " kalendárium adatait")
                else
                    outputChatBox("[color=sightyellow][SeelMTA - Advent]: #FFFFFFAccountID [color=sightorange]" .. accountID .. " #FFFFFFkaraktereihez nem található kalendárium adat az adatbázisban.", thePlayer, 255, 255, 0)
                end
            end, {thePlayer, accountID, characterIds}, connection, "SELECT * FROM advent_calendar WHERE characterId IN (" .. characterIdList .. ")")
        else
            outputChatBox("[color=sightred][SeelMTA - Advent]: #FFFFFFNem található karakter ezzel az accountID-val: [color=sightorange]" .. accountID, thePlayer, 255, 0, 0)
        end
    end, {thePlayer, accountID}, connection, "SELECT characterId FROM characters WHERE accountID = ?", accountID)
end)

local calendarStartDate = nil

function getCalendarStartDate(callback)
    if calendarStartDate then
        callback(calendarStartDate)
        return
    end
    
    dbQuery(function(qh)
        local result = dbPoll(qh, 0)
        if result and #result > 0 then
            calendarStartDate = result[1].start_date
            callback(calendarStartDate)
        else
            callback(nil)
        end
    end, {}, connection, "SELECT start_date FROM advent_calendar_config WHERE id = 1")
end

function getCurrentCalendarDay(callback)
    getCalendarStartDate(function(startDate)
        if not startDate then
            callback(0)
            return
        end
        
        local currentTime = getRealTime()
        local currentYear = currentTime.year + 1900
        local currentMonth = currentTime.month + 1
        local currentDay = currentTime.monthday

        local startYear, startMonth, startDay = startDate:match("(%d+)-(%d+)-(%d+)")
        startYear, startMonth, startDay = tonumber(startYear), tonumber(startMonth), tonumber(startDay)

        local startTimestamp = os.time({year = startYear, month = startMonth, day = startDay})
        local currentTimestamp = os.time({year = currentYear, month = currentMonth, day = currentDay})
        
        local dayDifference = math.floor((currentTimestamp - startTimestamp) / 86400) + 1

        if dayDifference > 24 then
            dayDifference = 0
        elseif dayDifference < 1 then
            dayDifference = 0
        end
        
        callback(dayDifference)
    end)
end

function isCalendarDayAvailable(dayIndex, callback)
    getCurrentCalendarDay(function(currentDay)
        callback(dayIndex == currentDay and currentDay > 0)
    end)
end

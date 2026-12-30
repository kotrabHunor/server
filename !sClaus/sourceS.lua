sentSMS = {}
santaObjs = {}
calledSanta = {}
colshapes = {}

callTimers = {}

function sendOutSMS(player)
    if not isElement(player) then
        return
    end
    local charID = getElementData(player, "char.ID")
    sentSMS[charID] = true
    exports.sMobile:sendEventSMS(player, "Ho Ho Ho! Nagy segítségre van szükségem. Valahol elhagytam az ajándékaim. Ha tudnál nekem segíteni megkeresni, hívj fel, és jutalmad nem marad el!", 38760000001)
    if isTimer(callTimers[charID]) then
        killTimer(callTimers[charID])
    end
    callTimers[charID] = nil
end
--[[]]
for k, v in pairs(getElementsByType("player")) do
    local charID = getElementData(v, "char.ID")
    if calledSanta[charID] then
        gotClausCall(v)
        return
    end
    if not isTimer(callTimers[charID]) then
        callTimers[charID] = setTimer(sendOutSMS, (1000 * 1) * math.random(1, 10), 1, v)
    end
end

function onDataChange(key, oValue, nValue)
    if key == "loggedIn" and nValue then
        local charID = getElementData(source, "char.ID")
        if calledSanta[charID] then
            gotClausCall(source)
            return
        end
        if not isTimer(callTimers[charID]) then
            callTimers[charID] = setTimer(sendOutSMS, (1000 * 60) * math.random(10, 30), 1, source)
        end
    end
end
addEventHandler("onElementDataChange", root, onDataChange)

function isClausCallable(player)
    local charID = getElementData(player, "char.ID")
    if sentSMS[charID] and not calledSanta[charID] then
        return true
    end
    return false
end

addEvent("gotClausCall", true)
function gotClausCall(player)
    if player then
        source = player
    end
    local charID = getElementData(source, "char.ID")
    triggerClientEvent(source, "showInfobox", source, "info", "A Mikulás ajándékainak helyszíne megjelölve a térképen.", 4000)
    local cP = clausPos[math.random(1, #clausPos)]
    local pP = presentPos[math.random(1, #presentPos)]
    local x, y, z = unpack(cP)
    local x, y = x + math.random(-10, 10), y + math.random(-10, 10)
    santaObjs[charID] = createObject(2269, x, y, z)
    calledSanta[charID] = true
    triggerClientEvent(source, "gotClausTask", source, cP, pP)
    setElementFrozen(santaObjs[charID], true)
    setObjectBreakable(santaObjs[charID], false)
    triggerClientEvent(source, "testAgainstGround", source, santaObjs[charID])
end
addEventHandler("gotClausCall", root, gotClausCall)

addEvent("gotAgainstGround", true)
function gotAgainstGround(obj, x, y, z)
    setElementPosition(obj, x, y, z + 1)
    setObjectScale(obj, 2)
    local charID = getElementData(source, "char.ID")
    colshapes[charID] = createColSphere(x, y, z, 3)
end
addEventHandler("gotAgainstGround", root, gotAgainstGround)

addEvent("finishedClaus", true)
function finishedClaus()
    local charID = getElementData(source, "char.ID")
    if calledSanta[charID] then
        if isElement(santaObjs[charID]) then
            destroyElement(santaObjs[charID])
            exports.sItems:giveItem(source, 156, 1)
            triggerClientEvent(source, "showInfobox", source, "success", "Segítettél a Mikulásnak. Jutalmad egy ajándék.", 4000)
            calledSanta[charID] = false
            sentSMS[charID] = false
            callTimers[charID] = setTimer(sendOutSMS, (1000 * 60) * math.random(10, 30), 1, source)
        end
    end
end
addEventHandler("finishedClaus", root, finishedClaus)

function hitCol(hitElement, matchDim)
    if hitElement then
        local charID = getElementData(hitElement, "char.ID")
        if colshapes[charID] == source then
            destroyElement(santaObjs[charID])
            destroyElement(source)
            local pP = presentPos[math.random(1, #presentPos)]
            triggerClientEvent(hitElement, "gotClausTaskPresent", hitElement, pP)
            local x, y, z = getElementPosition(hitElement)
            santaObjs[charID] = createObject(2386, x, y, z)
            setElementFrozen(santaObjs[charID], false)
            setObjectBreakable(santaObjs[charID], false)
            setElementCollisionsEnabled(santaObjs[charID], false)
            triggerClientEvent(hitElement, "showInfobox", hitElement, "info", "Vidd el az ajándékokat a Mikulás úticéljához! Keresd a piros ajándék ikont a térképen.", 4000)
            exports.pattach:attach(santaObjs[charID], hitElement, 24, 0, 0, 0.2, -90, 0, 0)            
        end
    end
end
addEventHandler("onColShapeHit", root, hitCol)

function szar(player)
    gotClausCall(player)
end
addCommandHandler("calendar", szar)
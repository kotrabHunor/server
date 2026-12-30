local function triggerAntiCheatEvent(name, ...)
    triggerServerEvent(config.prefix .. name, localPlayer, ...)
end

local function safeCloseFile(fileHandle)
    if fileHandle and isElement(fileHandle) then
        fileClose(fileHandle)
        return true
    end
    return false
end

local function safeOpenFile(filePath)
    local fileHandle = fileOpen(filePath)
    if fileHandle then
        return fileHandle
    else
        outputDebugString("[sAnticheat] Failed to open file: " .. tostring(filePath))
        return false
    end
end

local function validateFileHandle()
    if f and not isElement(f) then
        outputDebugString("[sAnticheat] File handle became invalid, resetting")
        f = false
    end
end

setTimer(validateFileHandle, 10000, 0)

addEventHandler("onClientResourceStop", getRootElement(), 
function(stoppedResource)
    if getResourceName(stoppedResource) == "sAnticheat" then
        if f then
            safeCloseFile(f)
            f = false
        end
        
        triggerAntiCheatEvent("reportPlayer", "0x10", {
            banReason = "Stopped resource (sAnticheat)",
            resource = "sAnticheat"
        })
    end
end
)

f = false
if fileExists(":sVehiclemods/vehs_seel_2.img") then
    f = safeOpenFile(":sVehiclemods/vehs_seel_2.img")
end

addEvent("onPlayerCacheInfo", true)
addEventHandler("onPlayerCacheInfo", root, function(info, hashed, hasher)
    if info ~= getPlayerSerial(localPlayer) then
        triggerServerEvent("sight::reportPlayer", localPlayer, "changedSerial#1", {})
        return
    end
    if f then
        if isElement(f) and getFileSize(f) then
            local fileSize = getFileSize(f)
            if fileSize and fileSize > 0 then
                local data = base64Decode(fileRead(f, fileSize))
                if data then
                    local d = hashed[1]
                    local encrypted, ivData = data:match("^(.-):://(.-)$")
                    if encrypted and ivData then
                        local valid = decodeString("aes128", encrypted, {key = hasher, iv = ivData})
                        local s = getPlayerSerial(localPlayer)
                        if s ~= valid then
                            triggerServerEvent("sight::reportPlayer", localPlayer, "changedSerial#1", {})
                            return
                        end
                    else
                        outputDebugString("[sAnticheat] Invalid data format in file")
                    end
                else
                    outputDebugString("[sAnticheat] Failed to read file data")
                end
            else
                outputDebugString("[sAnticheat] File is empty or invalid size")
            end
        else
            f = false
            outputDebugString("[sAnticheat] Invalid file handle detected, resetting")
        end
    else
        local newFile = fileCreate(":sVehiclemods/vehs_seel_2.img")
        if newFile then
            local i = hashed[2]
            local writeData = base64Encode(hashed[1] .. ":://" .. i)
            if fileWrite(newFile, writeData) then
                fileClose(newFile)
                f = safeOpenFile(":sVehiclemods/vehs_seel_2.img")
            else
                outputDebugString("[sAnticheat] Failed to write to file: :sVehiclemods/vehs_seel_2.img")
                fileClose(newFile)
            end
        else
            outputDebugString("[sAnticheat] Failed to create file: :sVehiclemods/vehs_seel_2.img")
        end
    end
end)

addDebugHook("preFunction", function(sourceResource, functionName, isAllowedByACL, luaFilename, luaLineNumber, ...)
    local args = {...}
    local resourceName = sourceResource and getResourceName(sourceResource)
    
    if (functionName == "addDebugHook") then
        triggerServerEvent("sight::reportPlayer", localPlayer, "addDebugHook", {})
        return "skip"
    end

    if (functionName == "addEventHandler" and args[1] == "onPlayerCacheInfo") then
        return "skip"
    end
    
    if (functionName == "removeDebugHook") then
        triggerServerEvent("sight::reportPlayer", localPlayer, "removeDebugHook", {})
        return "skip"
    end

    if args and args[1] == "sendACHeartBeat" then
        
        triggerServerEvent(getResourceName(getThisResource()) .."::gotFrenkStatus", localPlayer, anticheatState, "debughook")
    end
    
    if not (sourceResource and resourceName) then
        triggerAntiCheatEvent("reportPlayer", "0x05", {
            sourceResource = sourceResource,
            resourceName = resourceName,
            functionName = functionName,
        })
        
        return "skip"
    end
end, config.protectedFunctions)

function heartBeat()
    triggerServerEvent("sendACHeartBeat", localPlayer)
end

heartBeatTimer = false

addEvent("startHeartBeat", true)
addEventHandler("startHeartBeat", root, function()
    heartBeatTimer = setTimer(heartBeat, 2000, 0)
end)

addEventHandler("onClientPreRender", getRootElement(), function()
    for propertyName, propertyState in pairs(config.illegalWorldSpecialProperties) do
        if isWorldSpecialPropertyEnabled(propertyName) then
            setWorldSpecialPropertyEnabled(propertyName, false)
        end
    end
    
    if isPedOnFire(localPlayer) then
        setPedOnFire(localPlayer, false)
    end
    
    local health = getElementHealth(localPlayer)
    local armor = getPedArmor(localPlayer)
    
    if config.last.health ~= health then
        config.last.health = health
        
        if config.last.health >= 150 then
            triggerAntiCheatEvent("reportPlayer", "0x06", {
                banReason = "Illegal health value",
                health = config.last.health
            })
        end
    end
    
    if config.last.armor ~= armor then
        config.last.armor = armor
        
        if config.last.armor >= 150 then
            triggerAntiCheatEvent("reportPlayer", "0x06", {
                banReason = "Illegal armor value",
                armor = config.last.armor
            })
        end
    end
end)

addEventHandler("onClientExplosion", getRootElement(), function(x, y, z, type)
    if config.illegalExplosions[type] and getElementType(source) == "player" then
        cancelEvent() 
    end
end)

addEventHandler("onClientPlayerDamage", getRootElement(), function(attacker, weaponId, bodypart, loss)
    if weaponId and config.blockedWeapons[weaponId] then
        local health = getElementHealth(source)
        setElementHealth(localPlayer, health + loss)
        cancelEvent()
    end
end)
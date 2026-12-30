local budSpencers = {}
local carCarrys = {}

function setBudSpencer(client)
    if exports.sPermission:hasPermission(client, "setbudspencer") then
        budSpencers[client] = not budSpencers[client]
        outputChatBox("[color=sightgreen][SeelMTA]: #FFFFFFBudspencer " .. (budSpencers[client] and "[color=sightgreen]bekapcsolva" or "[color=sightred]kikapcsolva") .. "#ffffff.", client, 255, 255, 255, true)
    end
end
addCommandHandler("setbudspencer", setBudSpencer)
addCommandHandler("budspencer", setBudSpencer)

function carCarry(client)
    if exports.sPermission:hasPermission(client, "setbudspencer") then
        -- Ellenőrizzük, hogy a játékos kocsiban van-e
        if isPedInVehicle(client) then
            outputChatBox("[color=sightred][SeelMTA]: #FFFFFFNem használhatod ezt a parancsot kocsiban!", client, 255, 255, 255, true)
            return
        end
        if carCarrys[client] then
            setElementCollisionsEnabled(carCarrys[client], true)
            triggerClientEvent(getRootElement(), "gotCarCarryData", client, false)
            carCarrys[client] = false
        else
            local contactElement = getPedContactElement(client)
            local targetVehicle = nil
            
            -- Először próbáljuk a kontakt elemet
            if contactElement and getElementType(contactElement) == "vehicle" then
                targetVehicle = contactElement
            else
                -- Ha nincs kontakt elem, keressünk közeli járművet
                local x, y, z = getElementPosition(client)
                local nearbyElements = getElementsWithinRange(x, y, z, 3, "vehicle")
                
                for _, vehicle in ipairs(nearbyElements) do
                    if isElement(vehicle) then
                        targetVehicle = vehicle
                        break
                    end
                end
            end
            
            if targetVehicle then
                carCarrys[client] = targetVehicle
                setElementCollisionsEnabled(targetVehicle, false)
                triggerClientEvent(getRootElement(), "gotCarCarryData", client, targetVehicle)
            else
                outputChatBox("[color=sightred][SeelMTA]: #FFFFFFNincs jármű a közelben!", client, 255, 255, 255, true)
            end
        end
    end
end
addCommandHandler("carcarry", carCarry)
addCommandHandler("cipel", carCarry)
addCommandHandler("carry", carCarry)

addEventHandler("onPlayerDamage", getRootElement(), function(attacker, damage, bodypart, loss)
    if budSpencers[attacker] then
        triggerClientEvent(getRootElement(), "playBudSpencerSound", source, math.random(1, 10))
    end
end)